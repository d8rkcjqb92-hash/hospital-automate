"""Simultaneous requests on real connections: the database constraints decide, not timing."""
import threading
import unittest
import uuid
from concurrent.futures import ThreadPoolExecutor

from django.db import connection
from django.test import TransactionTestCase, override_settings
from rest_framework.exceptions import Throttled

from chatbot.models import ChatConversation, ChatGeneration, ChatMessage
from chatbot.services import ai_slots, generations
from chatbot.services.access import resolve_actor
from chatbot.tests.helpers import ask, make_hospital, make_patient

PARALLEL = 6


@unittest.skipUnless(connection.vendor == "postgresql", "needs real concurrency (set TEST_DATABASE_URL)")
class SimultaneousRequestTests(TransactionTestCase):
    def setUp(self):
        self.hospital = make_hospital()
        self.user, _ = make_patient(self.hospital)

    def together(self, work):
        """The results of ``work`` done PARALLEL times at once, each on its own connection."""
        barrier = threading.Barrier(PARALLEL)

        def run(number):
            try:
                barrier.wait()
                return work(number)
            finally:
                connection.close()

        with ThreadPoolExecutor(PARALLEL) as pool:
            return list(pool.map(run, range(PARALLEL)))

    def send_together(self, **extra):
        return self.together(lambda _: ask(self.user, self.hospital, "Show my bill", **extra).status_code)

    def test_one_request_id_sent_many_times_is_answered_once(self):
        codes = self.send_together(client_request_id=str(uuid.uuid4()))
        self.assertIn(200, codes)
        self.assertLessEqual(set(codes), {200, 409, 429})
        self.assertEqual(ChatGeneration.objects.count(), 1)
        self.assertEqual(ChatConversation.objects.count(), 1)
        self.assertEqual(ChatMessage.objects.filter(role="user").count(), 1)
        self.assertEqual(ChatMessage.objects.filter(role="assistant").count(), 1)

    def test_parallel_questions_in_one_conversation_never_overlap(self):
        chat = ask(self.user, self.hospital, "hello").json()["conversation_id"]
        codes = self.send_together(conversation_id=chat)
        self.assertLessEqual(set(codes), {200, 409, 429})
        # Every accepted question has exactly one answer; every refused one left nothing.
        answered = 1 + codes.count(200)
        self.assertEqual(ChatMessage.objects.filter(role="user").count(), answered)
        self.assertEqual(ChatMessage.objects.filter(role="assistant").count(), answered)
        self.assertFalse(ChatGeneration.objects.filter(status="running").exists())

    def test_a_user_never_has_more_than_two_answers_running(self):
        """Counting and then inserting would let all of them through."""
        actor = resolve_actor(self.user, self.hospital.pk)

        def begin(_):
            try:
                return generations.begin(actor, "hello", "UNKNOWN").generation.pk
            except Throttled:
                return None

        started = [pk for pk in self.together(begin) if pk]
        self.assertEqual(len(started), generations.MAX_RUNNING_PER_USER)

        # Nor by repeating interrupted questions.
        ids = [uuid.uuid4() for _ in range(PARALLEL)]
        ChatGeneration.objects.all().delete()
        for request_id in ids:
            begun = generations.begin(actor, "hello", "UNKNOWN", client_request_id=request_id)
            generations.finish(begun.generation, "interrupted", "")

        def repeat(number):
            try:
                return generations.begin(actor, "hello", "UNKNOWN", client_request_id=ids[number]).generation.pk
            except Throttled:
                return None

        self.assertEqual(len([pk for pk in self.together(repeat) if pk]), generations.MAX_RUNNING_PER_USER)

    @override_settings(CHATBOT_MAX_ACTIVE_AI_REPLIES=2)
    def test_only_as_many_model_calls_as_there_are_slots(self):
        pks = [ask(make_patient(self.hospital)[0], self.hospital, "hello").json()["generation_id"] for _ in range(PARALLEL)]
        found = list(ChatGeneration.objects.filter(pk__in=pks))
        self.assertEqual(self.together(lambda number: ai_slots.claim(found[number])).count(True), 2)
