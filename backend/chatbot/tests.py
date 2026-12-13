"""
Chatbot backend tests.

Coverage: authentication, hospital isolation, intent classification,
medical safety guardrail, conversation history, mock LLM responses.

Run with:
  python manage.py test chatbot --settings=config.settings.testing
"""
import uuid
from unittest.mock import patch

from django.contrib.auth import get_user_model
from django.test import TestCase
from rest_framework.test import APIClient

User = get_user_model()

CHAT_URL = "/api/chatbot/chat/"
CONV_LIST_URL = "/api/chatbot/conversations/"


def _conv_detail_url(pk: str) -> str:
    return f"/api/chatbot/conversations/{pk}/"


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def _make_hospital(name: str = "Test Hospital", **kwargs):
    from hospital.models import Hospital
    return Hospital.objects.create(
        name=name,
        code=f"H{uuid.uuid4().hex[:6].upper()}",
        **kwargs,
    )


def _make_staff_user(hospital, role: str = "Admin"):
    from users.models import StaffProfile, StaffHospitalMembership
    uid = uuid.uuid4().hex[:8]
    user = User.objects.create_user(
        username=f"staff_{uid}",
        password="TestPass!123",
        email=f"staff_{uid}@test.com",
    )
    profile = StaffProfile.objects.create(
        user=user,
        role=role,
        is_active_staff=True,
        employee_id=f"EMP{uid}",
    )
    StaffHospitalMembership.objects.create(staff=profile, hospital=hospital, role=role, is_active=True)
    return user


def _make_patient_user(hospital):
    from patients.models import Patient, PatientHospital
    user = User.objects.create_user(
        username=f"patient_{uuid.uuid4().hex[:8]}",
        password="TestPass!123",
        email=f"patient_{uuid.uuid4().hex[:8]}@test.com",
    )
    patient = Patient.objects.create(
        user=user,
        name="Test Patient",
        hospital=hospital,
    )
    PatientHospital.objects.create(
        patient=patient,
        hospital=hospital,
        uhid=f"TP{uuid.uuid4().hex[:6].upper()}",
    )
    return user, patient


# ---------------------------------------------------------------------------
# Auth tests
# ---------------------------------------------------------------------------

class TestChatAuthRequired(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.hospital = _make_hospital()

    def test_unauthenticated_returns_401(self):
        resp = self.client.post(
            CHAT_URL,
            {"message": "hello", "hospital_id": self.hospital.pk},
            format="json",
        )
        self.assertEqual(resp.status_code, 401)

    def test_missing_hospital_id_returns_400(self):
        user = _make_staff_user(self.hospital)
        self.client.force_authenticate(user=user)
        resp = self.client.post(CHAT_URL, {"message": "hello"}, format="json")
        self.assertEqual(resp.status_code, 400)


# ---------------------------------------------------------------------------
# Intent / guardrail tests
# ---------------------------------------------------------------------------

class TestMedicalSafetyGuardrail(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.hospital = _make_hospital()
        self.user = _make_staff_user(self.hospital)
        self.client.force_authenticate(user=self.user)

    def _post(self, message: str) -> dict:
        resp = self.client.post(
            CHAT_URL,
            {"message": message, "hospital_id": self.hospital.pk},
            format="json",
        )
        self.assertEqual(resp.status_code, 200)
        return resp.json()

    def test_diagnosis_request_is_blocked(self):
        data = self._post("Can you diagnose my symptoms?")
        self.assertEqual(data["intent"], "MEDICAL_ADVICE")
        self.assertIn("consult", data["reply"].lower())

    def test_prescription_request_is_blocked(self):
        data = self._post("What prescription should I take for fever?")
        self.assertEqual(data["intent"], "MEDICAL_ADVICE")

    def test_medication_query_is_blocked(self):
        data = self._post("What medication should I use for headache?")
        self.assertEqual(data["intent"], "MEDICAL_ADVICE")


# ---------------------------------------------------------------------------
# Multi-hospital isolation tests
# ---------------------------------------------------------------------------

class TestHospitalIsolation(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.hospital_a = _make_hospital("Hospital A")
        self.hospital_b = _make_hospital("Hospital B")
        # user_a belongs only to hospital_a
        self.user_a = _make_staff_user(self.hospital_a)
        self.client.force_authenticate(user=self.user_a)

    def test_user_cannot_access_other_hospital_chat(self):
        resp = self.client.post(
            CHAT_URL,
            {"message": "hello", "hospital_id": self.hospital_b.pk},
            format="json",
        )
        self.assertEqual(resp.status_code, 200)
        data = resp.json()
        # The reply should indicate access denied (not a normal chatbot reply)
        self.assertIn("access", data["reply"].lower())

    def test_conversation_list_scoped_to_user(self):
        # Create a conversation for user_b at hospital_b
        from chatbot.models import ChatConversation
        user_b = _make_staff_user(self.hospital_b)
        ChatConversation.objects.create(user=user_b, hospital=self.hospital_b)
        # user_a should see zero conversations
        resp = self.client.get(CONV_LIST_URL)
        self.assertEqual(resp.status_code, 200)
        self.assertEqual(len(resp.json()["conversations"]), 0)


# ---------------------------------------------------------------------------
# Intent classification unit tests
# ---------------------------------------------------------------------------

class TestIntentClassification(TestCase):
    def _classify(self, text: str) -> str:
        from chatbot.services.intent_service import classify
        return classify(text).intent

    def test_greeting(self):
        self.assertEqual(self._classify("Hi there!"), "GENERAL_GREETING")
        self.assertEqual(self._classify("Hello, good morning"), "GENERAL_GREETING")

    def test_book_appointment(self):
        self.assertEqual(self._classify("I want to book an appointment"), "BOOK_APPOINTMENT")
        self.assertEqual(self._classify("Can I schedule a visit?"), "BOOK_APPOINTMENT")

    def test_check_appointment(self):
        self.assertEqual(self._classify("What are my upcoming appointments?"), "CHECK_APPOINTMENT")

    def test_cancel_appointment(self):
        self.assertEqual(self._classify("I need to cancel my appointment"), "CANCEL_APPOINTMENT")

    def test_find_doctor(self):
        self.assertEqual(self._classify("Show me the list of doctors"), "FIND_DOCTOR")

    def test_billing(self):
        self.assertEqual(self._classify("What is my outstanding bill?"), "BILLING_STATUS")

    def test_medical_advice(self):
        self.assertEqual(self._classify("I have symptoms of flu, diagnose me"), "MEDICAL_ADVICE")
        self.assertEqual(self._classify("What prescription should I take?"), "MEDICAL_ADVICE")

    def test_hospital_location(self):
        self.assertEqual(self._classify("What is the address of the hospital?"), "HOSPITAL_LOCATION")


# ---------------------------------------------------------------------------
# Conversation history tests
# ---------------------------------------------------------------------------

class TestConversationHistory(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.hospital = _make_hospital()
        self.user = _make_staff_user(self.hospital)
        self.client.force_authenticate(user=self.user)

    @patch("chatbot.services.response_service.call_llm")
    def test_conversation_continues_across_turns(self, mock_llm):
        from chatbot.services.llm_service import LLMReply
        mock_llm.return_value = LLMReply(text="How can I help?", provider="mock", model="mock")

        # First turn — no conversation_id
        resp1 = self.client.post(
            CHAT_URL,
            {"message": "Hello", "hospital_id": self.hospital.pk},
            format="json",
        )
        self.assertEqual(resp1.status_code, 200)
        conv_id = resp1.json()["conversation_id"]
        self.assertIsNotNone(conv_id)

        # Second turn — same conversation_id
        resp2 = self.client.post(
            CHAT_URL,
            {"message": "What are my appointments?", "hospital_id": self.hospital.pk, "conversation_id": conv_id},
            format="json",
        )
        self.assertEqual(resp2.status_code, 200)
        self.assertEqual(resp2.json()["conversation_id"], conv_id)

        # Verify 4 messages stored (2 user + 2 assistant)
        resp_detail = self.client.get(_conv_detail_url(conv_id))
        self.assertEqual(resp_detail.status_code, 200)
        self.assertEqual(len(resp_detail.json()["messages"]), 4)

    def test_delete_conversation(self):
        from chatbot.models import ChatConversation
        conv = ChatConversation.objects.create(user=self.user, hospital=self.hospital)
        resp = self.client.delete(_conv_detail_url(str(conv.id)))
        self.assertEqual(resp.status_code, 204)
        conv.refresh_from_db()
        self.assertFalse(conv.is_active)


# ---------------------------------------------------------------------------
# Mock LLM response test
# ---------------------------------------------------------------------------

class TestLLMReplyStructure(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.hospital = _make_hospital()
        self.user = _make_staff_user(self.hospital)
        self.client.force_authenticate(user=self.user)

    @patch("chatbot.services.response_service.call_llm")
    def test_reply_contains_required_fields(self, mock_llm):
        from chatbot.services.llm_service import LLMReply
        mock_llm.return_value = LLMReply(
            text="Welcome to the hospital chatbot!", provider="openai_compatible", model="gpt-4o-mini"
        )
        resp = self.client.post(
            CHAT_URL,
            {"message": "Hello", "hospital_id": self.hospital.pk},
            format="json",
        )
        self.assertEqual(resp.status_code, 200)
        data = resp.json()
        self.assertIn("reply", data)
        self.assertIn("conversation_id", data)
        self.assertIn("intent", data)
        self.assertEqual(data["reply"], "Welcome to the hospital chatbot!")
