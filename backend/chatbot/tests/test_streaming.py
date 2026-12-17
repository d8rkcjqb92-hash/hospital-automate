"""Streaming over a real connection to a stand-in model: order, stop, disconnect, retry, lost access."""
import threading
import uuid
from datetime import timedelta
from unittest.mock import patch

from django.test import TestCase, override_settings
from django.utils import timezone

from chatbot.models import ChatGeneration, ChatMessage
from chatbot.services import turn_service
from chatbot.tests.helpers import (
    CHAT_URL, STREAM_URL, ask, client_for, conversation_url, generation_url, hang_up, local_model, make_hospital,
    make_patient, parse_events, shown_text, stream_events,
)
from users.models import StaffHospitalMembership

GENERAL = "What is an MRI scan?"
LONG = "An MRI scanner uses strong magnets and radio waves to make detailed pictures of the body. "


class StreamTestCase(TestCase):
    def setUp(self):
        self.hospital = make_hospital("City Care")
        self.user, self.patient = make_patient(self.hospital)

    def open_stream(self, message=GENERAL, **extra):
        response = ask(self.user, self.hospital, message, url=STREAM_URL, **extra)
        self.assertEqual(response.status_code, 200, getattr(response, "content", b""))
        return response, (frame.decode() for frame in response.streaming_content)

    def read_until(self, frames, kind):
        for frame in frames:
            for found, data in parse_events(frame):
                if found == kind:
                    return data
        self.fail(f"the stream ended without {kind}")


class StreamTests(StreamTestCase):
    def test_text_is_delivered_while_the_model_is_still_writing(self):
        rest = threading.Event()
        with local_model([LONG, LONG, rest, "The end."]):
            _, frames = self.open_stream()
            first = self.read_until(frames, "delta")["text"]
            # The model is still waiting, and text is already here.
            self.assertFalse(rest.is_set())
            self.assertTrue(LONG.startswith(first[:20]))
            rest.set()
            done = self.read_until(frames, "done")
        self.assertEqual(done["status"], "completed")
        self.assertEqual(done["reply"], LONG + LONG + "The end.")

    def test_events_add_up_to_the_stored_reply(self):
        whole = LONG * 3
        with local_model([whole[i:i + 5] for i in range(0, len(whole), 5)]):
            events = stream_events(self.user, self.hospital, GENERAL)
        kinds = [kind for kind, _ in events]
        self.assertEqual((kinds[0], kinds[-1]), ("start", "done"))
        self.assertGreater(kinds.count("delta"), 10)
        stored = ChatMessage.objects.get(role="assistant")
        self.assertEqual(shown_text(events), stored.content)
        self.assertEqual((stored.status, stored.provider, stored.provider_model), ("complete", "local", "medgemma2"))

    def test_headers_stop_proxies_from_buffering(self):
        response, frames = self.open_stream("hello")
        list(frames)
        self.assertEqual(response["Content-Type"], "text/event-stream; charset=utf-8")
        self.assertEqual(response["X-Accel-Buffering"], "no")
        self.assertIn("no-store", response["Cache-Control"])

    def test_an_event_stream_accept_header_works_and_errors_stay_json(self):
        client = client_for(self.user)
        body = {"message": "hello", "hospital_id": self.hospital.pk}
        self.assertEqual(client.post(STREAM_URL, body, format="json", headers={"Accept": "text/event-stream"}).status_code, 200)
        refused = client.post(STREAM_URL, {**body, "message": ""}, format="json", headers={"Accept": "text/event-stream"})
        self.assertEqual((refused.status_code, refused["Content-Type"]), (400, "application/json"))

    def test_a_reply_from_records_is_one_event_not_a_simulated_stream(self):
        kinds = [kind for kind, _ in stream_events(self.user, self.hospital, "Show my bill")]
        self.assertEqual(kinds, ["start", "delta", "done"])

    def test_line_breaks_and_hindi_survive_the_encoding(self):
        with local_model(["पहली पंक्ति\n\nevent: done\n", "दूसरी"]):
            events = stream_events(self.user, self.hospital, GENERAL)
        self.assertEqual(shown_text(events), "पहली पंक्ति\n\nevent: done\nदूसरी")

    def test_an_internal_failure_ends_the_stream_with_an_error_event(self):
        with patch.object(turn_service._Answer, "_write", side_effect=RuntimeError("secret detail")):
            with self.assertLogs("chatbot.sse", "ERROR"):
                events = stream_events(self.user, self.hospital, "hello")
        self.assertEqual(events[-1][0], "error")
        self.assertNotIn("secret", str(events))
        self.assertEqual(ChatGeneration.objects.get().status, "interrupted")


class StopTests(StreamTestCase):
    def stop(self, generation_id):
        return client_for(self.user).post(generation_url(generation_id, "stop/"), headers={"X-Hospital-ID": str(self.hospital.pk)})

    def test_stop_keeps_what_was_shown_and_ends_the_model_call(self):
        more = threading.Event()
        with local_model([LONG, LONG, more] + [LONG] * 200) as model:
            _, frames = self.open_stream()
            generation = self.read_until(frames, "start")["generation_id"]
            shown = self.read_until(frames, "delta")["text"]
            self.assertEqual(self.stop(generation).json()["status"], "stopping")
            done = self.read_until(frames, "done")
            more.set()
            self.assertTrue(model.disconnected.wait(5), "the model was left writing")
        self.assertEqual(done["status"], "stopped")
        self.assertTrue(done["reply"].startswith(shown))
        self.assertEqual(ChatMessage.objects.get(role="assistant").status, "stopped")

    def test_stop_works_before_the_first_word(self):
        loading = threading.Event()
        with local_model([loading, "late"]):
            _, frames = self.open_stream()
            self.stop(self.read_until(frames, "start")["generation_id"])
            done = self.read_until(frames, "done")
            loading.set()
        self.assertEqual((done["status"], done["message_id"], done["reply"]), ("stopped", None, ""))

    def test_stopping_a_finished_reply_changes_nothing(self):
        generation = ask(self.user, self.hospital, "hello").json()["generation_id"]
        self.assertEqual(self.stop(generation).json()["status"], "completed")

    def test_a_stopped_reply_is_not_given_back_to_the_model(self):
        with local_model([LONG, LONG, threading.Event()], ["Second answer."]) as model:
            _, frames = self.open_stream()
            start = self.read_until(frames, "start")
            self.read_until(frames, "delta")
            self.stop(start["generation_id"])
            self.read_until(frames, "done")
            ask(self.user, self.hospital, GENERAL, conversation_id=start["conversation_id"])
        self.assertEqual([m["role"] for m in model.requests[1]["messages"]], ["system", "user"])


class InterruptionTests(StreamTestCase):
    def test_a_disconnect_saves_the_part_shown_and_a_retry_answers_in_full(self):
        request_id = str(uuid.uuid4())
        with local_model([LONG, LONG, threading.Event()], ["The whole answer."]) as model:
            response, frames = self.open_stream(client_request_id=request_id)
            self.read_until(frames, "start")
            shown = self.read_until(frames, "delta")["text"]
            hang_up(response)
            generation = ChatGeneration.objects.get()
            self.assertEqual(generation.status, "interrupted")
            self.assertEqual(generation.assistant_message.status, "interrupted")
            self.assertEqual(generation.assistant_message.content, shown)

            state = client_for(self.user).get(generation_url(generation.pk)).json()
            self.assertEqual((state["status"], state["message"]["content"]), ("interrupted", shown))

            events = stream_events(self.user, self.hospital, GENERAL, client_request_id=request_id)
        self.assertEqual(shown_text(events), "The whole answer.")
        # One question and one answer: the retry did not repeat either.
        self.assertEqual(list(ChatMessage.objects.order_by("pk").values_list("role", "status")),
                         [("user", "complete"), ("assistant", "complete")])
        self.assertEqual(len(model.requests), 2)

    def test_a_silent_model_hits_the_time_limit_and_the_data_reply_follows(self):
        with local_model([threading.Event()], CHATBOT_BLOCKING_TIMEOUT_SECONDS=1):
            response = ask(self.user, self.hospital, GENERAL, url=CHAT_URL)
        self.assertIn("don't have information", response.json()["reply"])

    @patch.object(turn_service, "HEARTBEAT_SECONDS", 0)
    def test_heartbeats_are_sent_while_the_model_is_silent(self):
        waiting = threading.Event()
        with local_model([waiting, "ok"]):
            _, frames = self.open_stream()
            self.read_until(frames, "start")
            self.assertEqual(next(frames), ": ping\n\n")
            waiting.set()
            self.read_until(frames, "done")

    @patch.object(turn_service, "ACCESS_CHECK_SECONDS", 0)
    def test_losing_the_membership_ends_the_stream_and_keeps_nothing(self):
        from patients.models import PatientHospital
        with local_model([LONG, LONG, threading.Event()]):
            _, frames = self.open_stream()
            self.read_until(frames, "delta")
            PatientHospital.objects.filter(patient=self.patient).update(is_active=False)
            error = self.read_until(frames, "error")
        self.assertEqual(error["code"], "access_lost")
        self.assertFalse(ChatMessage.objects.filter(role="assistant").exists())

    def test_signing_out_ends_access(self):
        from chatbot.services.access import still_allowed
        self.assertTrue(still_allowed(self.user.pk, self.hospital.pk))
        with patch("users.tokens.is_session_revoked", return_value=True):
            self.assertFalse(still_allowed(self.user.pk, self.hospital.pk, session_id="s"))
        type(self.user).objects.filter(pk=self.user.pk).update(is_active=False)
        self.assertFalse(still_allowed(self.user.pk, self.hospital.pk))
        self.assertFalse(StaffHospitalMembership.objects.exists())


class DuplicateTests(StreamTestCase):
    def test_a_repeated_request_gets_the_saved_answer(self):
        request_id = str(uuid.uuid4())
        with local_model(["First."], ["Second."]) as model:
            first = ask(self.user, self.hospital, GENERAL, client_request_id=request_id).json()
            again = ask(self.user, self.hospital, GENERAL, client_request_id=request_id).json()
            streamed = stream_events(self.user, self.hospital, GENERAL, client_request_id=request_id)
        self.assertEqual(first, again)
        self.assertEqual(shown_text(streamed), "First.")
        self.assertEqual((len(model.requests), ChatMessage.objects.count()), (1, 2))

    def test_a_request_id_cannot_be_reused_for_another_question(self):
        request_id = str(uuid.uuid4())
        ask(self.user, self.hospital, "hello", client_request_id=request_id)
        self.assertEqual(ask(self.user, self.hospital, "Show my bill", client_request_id=request_id).status_code, 409)

    def test_one_answer_at_a_time_per_conversation_then_free_again(self):
        with local_model([LONG, LONG, threading.Event()]):
            response, frames = self.open_stream()
            chat = self.read_until(frames, "start")["conversation_id"]
            self.assertEqual(ask(self.user, self.hospital, "Show my bill", conversation_id=chat).status_code, 409)
            hang_up(response)
            self.assertEqual(ask(self.user, self.hospital, "Show my bill", conversation_id=chat).status_code, 200)

    def test_one_user_cannot_hold_many_answers_open(self):
        with local_model([LONG, threading.Event()]):
            opened = [self.open_stream()[0] for _ in range(2)]
            self.assertEqual(ask(self.user, self.hospital, "hello").status_code, 429)
            for response in opened:
                next(iter(response.streaming_content))
                hang_up(response)

    def test_a_reply_whose_worker_died_does_not_block_the_conversation(self):
        chat = ask(self.user, self.hospital, "hello").json()["conversation_id"]
        ChatGeneration.objects.update(status="running", started_at=timezone.now() - timedelta(minutes=5))
        self.assertEqual(ask(self.user, self.hospital, "hello", conversation_id=chat).status_code, 200)

    def test_deleting_a_conversation_stops_its_reply(self):
        with local_model([LONG, LONG, threading.Event()]):
            _, frames = self.open_stream()
            chat = self.read_until(frames, "start")["conversation_id"]
            self.read_until(frames, "delta")
            self.assertEqual(client_for(self.user).delete(conversation_url(chat)).status_code, 204)
            self.assertEqual(self.read_until(frames, "done")["status"], "stopped")


@override_settings(CHATBOT_AI_ENABLED=False)
class ThrottleTests(TestCase):
    def test_questions_are_limited_per_user(self):
        from django.core.cache import cache
        from rest_framework.throttling import ScopedRateThrottle
        from chatbot.views import ChatStreamView, ChatView
        hospital = make_hospital()
        user, _ = make_patient(hospital)
        cache.clear()
        with patch.object(ScopedRateThrottle, "THROTTLE_RATES", {"chatbot": "2/minute"}), \
                patch.object(ChatView, "throttle_classes", [ScopedRateThrottle]), \
                patch.object(ChatStreamView, "throttle_classes", [ScopedRateThrottle]):
            codes = [ask(user, hospital, "hello").status_code for _ in range(3)]
            other = ask(make_patient(hospital)[0], hospital, "hello").status_code
        cache.clear()
        self.assertEqual((codes, other), ([200, 200, 429], 200))

    def test_every_deployed_settings_file_defines_the_rate(self):
        from pathlib import Path
        from django.conf import settings
        for name in ("base", "production"):
            text = (Path(settings.BASE_DIR) / "config" / "settings" / f"{name}.py").read_text()
            self.assertIn("'chatbot': '30/minute'", text, name)
