"""The limit on model calls, calls that are cut, and where a "local" model may really be."""
import socket
import threading
import time
from datetime import timedelta
from unittest.mock import patch

from django.test import SimpleTestCase, TestCase, override_settings
from django.utils import timezone

from chatbot.models import ChatAiSlot, ChatGeneration
from chatbot.services import ai_slots, turn_service
from chatbot.services.access import resolve_actor
from chatbot.services.ai.client import ProviderClient, ProviderError
from chatbot.services.ai.config import ProviderConfig, is_private_host
from chatbot.services.ai.connection import Cancellation
from chatbot.tests.helpers import (
    STREAM_URL, FakeModel, ask, hang_up, local_model, make_hospital, make_patient, reply_of,
)
from chatbot.sse import event_stream_response

GENERAL = "What is an MRI scan?"


def reader_threads():
    return [thread for thread in threading.enumerate() if thread.name == "chatbot-ai-reader"]


class SlotTests(TestCase):
    def setUp(self):
        self.hospital = make_hospital()
        self.user, _ = make_patient(self.hospital)

    def generation(self):
        pk = ask(make_patient(self.hospital)[0], self.hospital, "hello").json()["generation_id"]
        return ChatGeneration.objects.get(pk=pk)

    def held(self):
        return ChatAiSlot.objects.exclude(holder=None).count()

    @override_settings(CHATBOT_MAX_ACTIVE_AI_REPLIES=2)
    def test_there_are_exactly_as_many_slots_as_allowed(self):
        a, b, c = self.generation(), self.generation(), self.generation()
        self.assertEqual([ai_slots.claim(a), ai_slots.claim(b), ai_slots.claim(c)], [True, True, False])
        ai_slots.release(a)
        self.assertTrue(ai_slots.claim(c))
        ai_slots.release(a)  # Again: it must not free someone else's.
        self.assertEqual(self.held(), 2)
        with override_settings(CHATBOT_MAX_ACTIVE_AI_REPLIES=1):
            ai_slots.release(c)
            self.assertTrue(ai_slots.claim(a))
            self.assertFalse(ai_slots.claim(c))

    @override_settings(CHATBOT_MAX_ACTIVE_AI_REPLIES=1)
    def test_a_slot_of_a_dead_worker_becomes_free(self):
        self.assertTrue(ai_slots.claim(self.generation()))
        ChatAiSlot.objects.update(expires_at=timezone.now() - timedelta(seconds=1))
        self.assertTrue(ai_slots.claim(self.generation()))

    def test_every_ending_gives_the_slot_back(self):
        with local_model(["Done."], ["take 500 mg"], 400):
            for _ in range(3):
                reply_of(self.user, self.hospital, GENERAL)
                self.assertEqual(self.held(), 0)

    def test_hanging_up_on_a_silent_model_ends_its_thread_at_once(self):
        with local_model([threading.Event()]) as model:
            response = ask(self.user, self.hospital, GENERAL, url=STREAM_URL)
            next(iter(response.streaming_content))
            frames = iter(response.streaming_content)
            with patch.object(turn_service, "HEARTBEAT_SECONDS", 0):
                next(frames)  # A heartbeat: the call is open and the model silent.
            self.assertEqual((len(model.requests), self.held(), len(reader_threads())), (1, 1, 1))
            started = time.monotonic()
            hang_up(response)
            self.assertLess(time.monotonic() - started, 1)
            self.assertEqual((self.held(), reader_threads()), (0, []))

    def test_a_call_that_cannot_be_ended_keeps_its_slot(self):
        with local_model(["Done."]), patch.object(turn_service._ProviderReader, "cancel", return_value=False):
            with self.assertLogs("chatbot.services.turn_service", "WARNING"):
                reply_of(self.user, self.hospital, GENERAL)
        self.assertEqual(self.held(), 1)

    def test_a_client_that_leaves_before_the_first_event_frees_its_conversation(self):
        actor = resolve_actor(self.user, self.hospital.pk)
        response = event_stream_response(turn_service.start_turn(turn_service.Question(actor, GENERAL)))
        self.assertEqual(ChatGeneration.objects.get().status, "running")
        for close in response._resource_closers:  # What a server does, without ending the test's connection.
            close()
        self.assertEqual(ChatGeneration.objects.get().status, "interrupted")


class CancellationTests(SimpleTestCase):
    def test_a_call_cancelled_while_connecting_is_cut_when_connected(self):
        near, far = socket.socketpair()
        with near, far:
            cancelled = Cancellation()
            cancelled.cancel()
            cancelled.attach(near)
            self.assertEqual(far.recv(1), b"")
            cancelled.cancel()


class WhereLocalIsTests(SimpleTestCase):
    def test_disguised_and_metadata_addresses_are_not_local(self):
        for url in (
            "http://134744072/v1", "http://0x08080808/v1", "http://8.8.2056/v1", "http://010.8.8.8/v1", "http://0x8.8.8.8/v1",
            "http://evil.com\\@10.0.0.1/v1", "http://10.0.0.1@evil.com/v1", "http://user:pw@10.0.0.1/v1",
            "http://metadata/v1", "http://metadata.google.internal/v1", "http://METADATA.google.internal./v1",
            "http://[::ffff:8.8.8.8]/v1", "http://[fe80::1]/v1", "ftp://10.0.0.1/v1", "http://10.0.0.1:99999/v1",
            "http://10.0.0.1 .evil.com/v1", "http://ⓔvil/v1", "//10.0.0.1/v1", "http://[bad/v1",
        ):
            with self.subTest(url=url):
                self.assertFalse(is_private_host(url))
        self.assertTrue(is_private_host("http://[::ffff:10.0.0.1]/v1"))

    def call(self, host, resolves_to):
        """Ask a "local" model at ``host`` while its name resolves to ``resolves_to``."""
        with FakeModel(["reached"]) as model:
            config = ProviderConfig("local", model.url.replace("127.0.0.1", host), "m")
            real = socket.getaddrinfo
            with patch("socket.getaddrinfo", side_effect=lambda _h, *a, **k: real("127.0.0.1", *a, **k)), \
                    patch("chatbot.services.ai.client.is_private_address", side_effect=resolves_to):
                try:
                    return "".join(ProviderClient(config).stream([{"role": "user", "content": "secret"}], Cancellation())), model
                except ProviderError as exc:
                    return exc, model

    def test_a_local_name_that_leads_outside_receives_nothing(self):
        outcome, model = self.call("ollama", lambda _ip: False)
        self.assertIsInstance(outcome, ProviderError)
        self.assertEqual(model.requests, [])

    def test_a_local_name_that_leads_inside_and_a_listed_host_are_used(self):
        self.assertEqual(self.call("ollama", lambda ip: ip == "127.0.0.1")[0], "reached")
        with override_settings(CHATBOT_LOCAL_ALLOWED_HOSTS=["gpu.example.test"]):
            self.assertEqual(self.call("gpu.example.test", lambda _ip: False)[0], "reached")

    def test_the_provider_check_never_prints_the_address(self):
        from config.provider_checks import check_chatbot_llm
        with FakeModel(["x"]) as model:
            for url, status in ((model.url, "PASS"), ("http://127.0.0.1:9/v1", "FAIL")):
                with override_settings(CHATBOT_AI_ENABLED=True, CHATBOT_LOCAL_BASE_URL=url, CHATBOT_LOCAL_MODEL="m"):
                    result = check_chatbot_llm()
                self.assertEqual(result.status, status)
                self.assertNotIn("127.0.0.1", result.detail)
