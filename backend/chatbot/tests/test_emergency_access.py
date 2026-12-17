"""Help in an emergency never depends on a hospital, a permission, a limit or the database."""
from unittest.mock import patch

from django.contrib.auth import get_user_model
from django.db import DatabaseError
from django.test import TestCase, override_settings

from chatbot.models import ChatGeneration, ChatMessage
from chatbot.tests.helpers import (
    CHAT_URL, STREAM_URL, ask, client_for, make_hospital, make_patient, parse_events, shown_text,
)

EMERGENCY = "my father is unconscious"


class EmergencyWithoutAccessTests(TestCase):
    def setUp(self):
        self.hospital = make_hospital(phone="0111234567")
        self.user, _ = make_patient(self.hospital)

    def both_replies(self, body, user=None, headers=None):
        """The reply of the plain and of the streaming endpoint."""
        client = client_for(user or self.user)
        plain = client.post(CHAT_URL, body, format="json", headers=headers)
        self.assertEqual(plain.status_code, 200, plain.content)
        stream = client.post(STREAM_URL, body, format="json", headers=headers)
        self.assertEqual(stream.status_code, 200)
        events = parse_events(b"".join(stream.streaming_content).decode())
        self.assertEqual([kind for kind, _ in events], ["start", "delta", "done"])
        self.assertEqual(events[-1][1]["reply"], shown_text(events))
        return plain.json(), events

    def assert_helped(self, body, **options):
        plain, events = self.both_replies(body, **options)
        for reply in (plain["reply"], shown_text(events)):
            self.assertIn("112", reply)
        self.assertEqual((plain["intent"], plain["conversation_id"], plain["message_id"]), ("EMERGENCY", None, None))
        self.assertFalse(ChatMessage.objects.exists())
        return plain

    def test_no_hospital_another_hospital_an_unknown_one_and_a_bad_header(self):
        other = make_hospital("Other", phone="0999999999")
        for body in ({}, {"hospital_id": other.pk}, {"hospital_id": 999999}, {"hospital_id": "abc"}):
            with self.subTest(body=body):
                # The numbers everyone may know, nothing about a hospital the caller cannot open.
                self.assertNotIn("0999999999", self.assert_helped({"message": EMERGENCY, **body})["reply"])
        self.assert_helped({"message": EMERGENCY}, headers={"X-Hospital-ID": "abc"})

    def test_a_user_without_any_role(self):
        nobody = get_user_model().objects.create_user("nobody")
        self.assert_helped({"message": EMERGENCY, "hospital_id": self.hospital.pk}, user=nobody)

    def test_a_message_too_long_to_answer(self):
        self.assert_helped({"message": EMERGENCY + " please help" * 400, "hospital_id": self.hospital.pk})

    def test_self_harm_and_the_language(self):
        plain, _ = self.both_replies({"message": "मुझे मर जाना है", "language": "hi"})
        self.assertIn("14416", plain["reply"])
        self.assertIn("कॉल", plain["reply"])
        self.assertEqual(plain["intent"], "SELF_HARM")

    @override_settings(CHATBOT_ENABLED=False)
    def test_while_the_chatbot_is_switched_off(self):
        self.assert_helped({"message": EMERGENCY, "hospital_id": self.hospital.pk})

    def test_beyond_the_rate_limit(self):
        from django.core.cache import cache
        from rest_framework.throttling import ScopedRateThrottle
        from chatbot.views import ChatView
        cache.clear()
        with patch.object(ScopedRateThrottle, "THROTTLE_RATES", {"chatbot": "1/minute"}), \
                patch.object(ChatView, "throttle_classes", [ScopedRateThrottle]):
            codes = [ask(self.user, self.hospital, "hello").status_code for _ in range(2)]
            helped = ask(self.user, self.hospital, EMERGENCY)
        cache.clear()
        self.assertEqual((codes, helped.status_code), ([200, 429], 200))
        self.assertIn("112", helped.json()["reply"])

    def test_while_an_earlier_question_is_still_being_answered(self):
        chat = ask(self.user, self.hospital, "hello").json()["conversation_id"]
        ChatGeneration.objects.update(status="running")
        self.assertIn("112", ask(self.user, self.hospital, EMERGENCY, conversation_id=chat).json()["reply"])

    def test_when_the_question_or_the_answer_cannot_be_saved(self):
        body = {"message": EMERGENCY, "hospital_id": self.hospital.pk}
        for broken in ("begin", "finish"):
            with self.subTest(broken=broken), self.assertLogs("chatbot", "ERROR"):
                with patch(f"chatbot.services.generations.{broken}", side_effect=DatabaseError("down")):
                    plain, _ = self.both_replies(body)
                self.assertIn("112", plain["reply"])

    def test_when_the_hospital_phone_cannot_be_read(self):
        with patch("chatbot.services.turn_service.get_hospital_info", side_effect=DatabaseError("down")):
            with self.assertLogs("chatbot", "ERROR"):
                self.assertIn("112", ask(self.user, self.hospital, EMERGENCY).json()["reply"])

    def test_other_questions_keep_their_errors_and_signing_in_is_still_required(self):
        client = client_for(self.user)
        self.assertEqual(client.post(CHAT_URL, {"message": "Show my bill"}, format="json").status_code, 400)
        self.assertEqual(client.post(CHAT_URL, {"message": ["x"]}, format="json").status_code, 400)
        self.assertEqual(client.post(CHAT_URL, [1], format="json").status_code, 400)
        self.assertEqual(client_for(None).post(CHAT_URL, {"message": EMERGENCY}, format="json").status_code, 401)
