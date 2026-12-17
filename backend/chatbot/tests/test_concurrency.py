"""Simultaneous requests on real connections: the database constraints decide, not timing."""
import threading
import unittest
import uuid
from concurrent.futures import ThreadPoolExecutor

from django.db import connection
from django.test import TransactionTestCase

from chatbot.models import ChatConversation, ChatGeneration, ChatMessage
from chatbot.tests.helpers import ask, make_hospital, make_patient

PARALLEL = 6


@unittest.skipUnless(connection.vendor == "postgresql", "needs real concurrency (set TEST_DATABASE_URL)")
class SimultaneousRequestTests(TransactionTestCase):
    def setUp(self):
        self.hospital = make_hospital()
        self.user, _ = make_patient(self.hospital)

    def send_together(self, **extra):
        barrier = threading.Barrier(PARALLEL)

        def send(_):
            try:
                barrier.wait()
                return ask(self.user, self.hospital, "Show my bill", **extra).status_code
            finally:
                connection.close()

        with ThreadPoolExecutor(PARALLEL) as pool:
            return list(pool.map(send, range(PARALLEL)))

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
