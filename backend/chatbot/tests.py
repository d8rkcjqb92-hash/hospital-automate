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
# New intent classification tests (prescriptions + lab)
# ---------------------------------------------------------------------------

class TestNewIntentClassification(TestCase):
    def _classify(self, text: str) -> str:
        from chatbot.services.intent_service import classify
        return classify(text).intent

    def test_prescription_history_intent(self):
        self.assertEqual(self._classify("Show my prescriptions"), "PRESCRIPTION_HISTORY")
        self.assertEqual(self._classify("Show my prescription history"), "PRESCRIPTION_HISTORY")
        self.assertEqual(self._classify("List my tablets"), "PRESCRIPTION_HISTORY")

    def test_lab_results_intent(self):
        self.assertEqual(self._classify("Show my lab reports"), "LAB_RESULTS")
        self.assertEqual(self._classify("What are my blood test results?"), "LAB_RESULTS")
        self.assertEqual(self._classify("Show my lab test results"), "LAB_RESULTS")

    def test_prescription_does_not_trigger_medical_advice(self):
        # "prescription" in context of "my prescriptions" should be PRESCRIPTION_HISTORY,
        # but "what prescription should I take" triggers MEDICAL_ADVICE first (higher priority)
        result = self._classify("What prescription should I take for fever?")
        self.assertEqual(result, "MEDICAL_ADVICE")

    def test_lab_results_does_not_trigger_medical_advice(self):
        result = self._classify("Show my lab report results")
        self.assertEqual(result, "LAB_RESULTS")


# ---------------------------------------------------------------------------
# Data service unit tests (prescriptions + lab)
# ---------------------------------------------------------------------------

class TestPrescriptionDataService(TestCase):
    def setUp(self):
        self.hospital = _make_hospital()
        self.user, self.patient = _make_patient_user(self.hospital)

    def test_returns_empty_for_non_patient_user(self):
        staff = _make_staff_user(self.hospital)
        from chatbot.services.data_service import get_patient_prescriptions
        result = get_patient_prescriptions(staff, self.hospital.pk)
        self.assertEqual(result, [])

    def test_returns_empty_when_no_prescriptions(self):
        from chatbot.services.data_service import get_patient_prescriptions
        result = get_patient_prescriptions(self.user, self.hospital.pk)
        self.assertEqual(result, [])

    def test_hospital_isolation(self):
        other_hospital = _make_hospital("Other Hospital")
        from chatbot.services.data_service import get_patient_prescriptions
        result = get_patient_prescriptions(self.user, other_hospital.pk)
        self.assertEqual(result, [])


class TestLabReportDataService(TestCase):
    def setUp(self):
        self.hospital = _make_hospital()
        self.user, self.patient = _make_patient_user(self.hospital)

    def test_returns_empty_for_non_patient_user(self):
        staff = _make_staff_user(self.hospital)
        from chatbot.services.data_service import get_patient_lab_reports
        result = get_patient_lab_reports(staff, self.hospital.pk)
        self.assertEqual(result, [])

    def test_returns_empty_when_no_lab_tests(self):
        from chatbot.services.data_service import get_patient_lab_reports
        result = get_patient_lab_reports(self.user, self.hospital.pk)
        self.assertEqual(result, [])

    def test_hospital_isolation(self):
        other_hospital = _make_hospital("Other Hospital")
        from chatbot.services.data_service import get_patient_lab_reports
        result = get_patient_lab_reports(self.user, other_hospital.pk)
        self.assertEqual(result, [])


# ---------------------------------------------------------------------------
# End-to-end chat tests for new intents
# ---------------------------------------------------------------------------

class TestPrescriptionAndLabChatIntents(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.hospital = _make_hospital()
        self.user, _ = _make_patient_user(self.hospital)
        self.client.force_authenticate(user=self.user)

    @patch("chatbot.services.response_service.call_llm")
    def test_prescription_intent_returns_correct_intent(self, mock_llm):
        from chatbot.services.llm_service import LLMReply
        mock_llm.return_value = LLMReply(text="Here are your prescriptions.", provider="mock", model="mock")
        resp = self.client.post(
            CHAT_URL,
            {"message": "Show my prescriptions", "hospital_id": self.hospital.pk},
            format="json",
        )
        self.assertEqual(resp.status_code, 200)
        data = resp.json()
        self.assertEqual(data["intent"], "PRESCRIPTION_HISTORY")
        self.assertIn("suggested_questions", data)
        self.assertIsInstance(data["suggested_questions"], list)

    @patch("chatbot.services.response_service.call_llm")
    def test_lab_results_intent_returns_correct_intent(self, mock_llm):
        from chatbot.services.llm_service import LLMReply
        mock_llm.return_value = LLMReply(text="Here are your lab results.", provider="mock", model="mock")
        resp = self.client.post(
            CHAT_URL,
            {"message": "Show my lab reports", "hospital_id": self.hospital.pk},
            format="json",
        )
        self.assertEqual(resp.status_code, 200)
        data = resp.json()
        self.assertEqual(data["intent"], "LAB_RESULTS")
        self.assertIn("suggested_questions", data)

    @patch("chatbot.services.response_service.call_llm")
    def test_suggested_questions_in_all_replies(self, mock_llm):
        from chatbot.services.llm_service import LLMReply
        mock_llm.return_value = LLMReply(text="Hello!", provider="mock", model="mock")
        resp = self.client.post(
            CHAT_URL,
            {"message": "Hello", "hospital_id": self.hospital.pk},
            format="json",
        )
        self.assertEqual(resp.status_code, 200)
        data = resp.json()
        self.assertIn("suggested_questions", data)
        self.assertIsInstance(data["suggested_questions"], list)
        self.assertGreater(len(data["suggested_questions"]), 0)

    def test_medical_advice_guardrail_includes_suggested_questions(self):
        resp = self.client.post(
            CHAT_URL,
            {"message": "What medication should I take for headache?", "hospital_id": self.hospital.pk},
            format="json",
        )
        self.assertEqual(resp.status_code, 200)
        data = resp.json()
        self.assertEqual(data["intent"], "MEDICAL_ADVICE")
        self.assertIn("suggested_questions", data)
        self.assertGreater(len(data["suggested_questions"]), 0)


# ---------------------------------------------------------------------------
# Staff context test
# ---------------------------------------------------------------------------

class TestStaffContextDataService(TestCase):
    def setUp(self):
        self.hospital = _make_hospital()
        self.staff_user = _make_staff_user(self.hospital, role="Doctor")

    def test_staff_context_returned_for_staff_user(self):
        from chatbot.services.data_service import get_staff_context
        ctx = get_staff_context(self.staff_user, self.hospital.pk)
        self.assertIsNotNone(ctx)
        self.assertEqual(ctx.role, "Doctor")

    def test_staff_context_none_for_patient(self):
        _, patient_user = _make_patient_user(self.hospital), _make_hospital()
        # Use a fresh patient user with no staff profile
        user2, _ = _make_patient_user(self.hospital)
        from chatbot.services.data_service import get_staff_context
        ctx = get_staff_context(user2, self.hospital.pk)
        self.assertIsNone(ctx)

    def test_staff_context_none_for_other_hospital(self):
        other = _make_hospital("Other")
        from chatbot.services.data_service import get_staff_context
        ctx = get_staff_context(self.staff_user, other.pk)
        self.assertIsNone(ctx)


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


# ---------------------------------------------------------------------------
# Data-grounded replies when no AI model answers
# ---------------------------------------------------------------------------

def _unavailable_llm():
    from chatbot.services.llm_service import LLMReply, PROVIDER_UNAVAILABLE
    return LLMReply(text=PROVIDER_UNAVAILABLE, is_fallback=True)


class TestDataReplyWhenLLMUnavailable(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.hospital = _make_hospital(name="City Care")
        self.user, self.patient = _make_patient_user(self.hospital)
        self.client.force_authenticate(user=self.user)

    def _ask(self, message):
        resp = self.client.post(
            CHAT_URL, {"message": message, "hospital_id": self.hospital.pk}, format="json"
        )
        self.assertEqual(resp.status_code, 200)
        return resp.json()

    @patch("chatbot.services.response_service.call_llm")
    def test_billing_question_lists_patient_invoices(self, mock_llm):
        from billing.models import Invoice
        mock_llm.return_value = _unavailable_llm()
        Invoice.objects.create(
            patient=self.patient, hospital=self.hospital, invoice_number="INV-77", total="1500.00", status="Unpaid"
        )
        data = self._ask("What is my current billing status?")
        self.assertEqual(data["intent"], "BILLING_STATUS")
        self.assertIn("INV-77", data["reply"])
        self.assertIn("1 invoice(s) not yet fully paid", data["reply"])
        self.assertNotIn("trouble connecting", data["reply"])

    @patch("chatbot.services.response_service.call_llm")
    def test_billing_question_without_invoices_says_nothing_due(self, mock_llm):
        mock_llm.return_value = _unavailable_llm()
        data = self._ask("What is my current billing status?")
        self.assertIn("no invoices", data["reply"])

    @patch("chatbot.services.response_service.call_llm")
    def test_other_patients_invoices_are_never_shown(self, mock_llm):
        from billing.models import Invoice
        mock_llm.return_value = _unavailable_llm()
        _other_user, other_patient = _make_patient_user(self.hospital)
        Invoice.objects.create(
            patient=other_patient, hospital=self.hospital, invoice_number="INV-OTHER", total="9.00"
        )
        data = self._ask("Show my bill")
        self.assertNotIn("INV-OTHER", data["reply"])

    @patch("chatbot.services.response_service.call_llm")
    def test_appointment_question_without_appointments(self, mock_llm):
        mock_llm.return_value = _unavailable_llm()
        data = self._ask("Show my upcoming appointments.")
        self.assertIn("no upcoming appointments", data["reply"])

    @patch("chatbot.services.response_service.call_llm")
    def test_greeting_names_the_hospital(self, mock_llm):
        mock_llm.return_value = _unavailable_llm()
        data = self._ask("Hello")
        self.assertIn("City Care", data["reply"])

    @patch("chatbot.services.response_service.call_llm")
    def test_unknown_question_says_what_the_assistant_can_do(self, mock_llm):
        mock_llm.return_value = _unavailable_llm()
        data = self._ask("Can I bring my dog?")
        self.assertIn("don't have information on that", data["reply"])
        self.assertIn("appointments", data["reply"])

    @patch("chatbot.services.response_service.call_llm")
    def test_real_llm_reply_is_not_replaced(self, mock_llm):
        from chatbot.services.llm_service import LLMReply
        mock_llm.return_value = LLMReply(text="From the model.", provider="openai_compatible", model="m")
        data = self._ask("What is my current billing status?")
        self.assertEqual(data["reply"], "From the model.")

    def test_staff_without_patient_record_gets_clear_message(self):
        staff = _make_staff_user(self.hospital)
        self.client.force_authenticate(user=staff)
        with patch("chatbot.services.response_service.call_llm", return_value=_unavailable_llm()):
            data = self._ask("What is my current billing status?")
        self.assertIn("couldn't find a patient record", data["reply"])

    @patch("chatbot.services.response_service.call_llm")
    def test_upcoming_appointments_skip_past_dates_and_double_dr(self, mock_llm):
        import datetime
        from appointments.models import Appointment
        from doctors.models import Doctor
        mock_llm.return_value = _unavailable_llm()
        doctor = Doctor.objects.create(hospital=self.hospital, name="Dr Rohan Verma", specialization="Orthopaedics")
        today = datetime.date.today()
        for days, time in ((-10, "09:00"), (5, "11:30")):
            Appointment.objects.create(
                patient=self.patient, hospital=self.hospital, doctor=doctor,
                appointment_date=today + datetime.timedelta(days=days), appointment_time=time, status="Scheduled",
            )
        data = self._ask("Show my upcoming appointments.")
        self.assertIn(str(today + datetime.timedelta(days=5)), data["reply"])
        self.assertNotIn(str(today - datetime.timedelta(days=10)), data["reply"])
        self.assertIn("Dr. Rohan Verma", data["reply"])
        self.assertNotIn("Dr. Dr", data["reply"])

    def test_development_stub_text_never_reaches_the_user(self):
        with self.settings(AI_SCRIBE_API_KEY="", AI_SCRIBE_ALLOW_MOCK_PROVIDERS=True):
            data = self._ask("Can I bring my dog?")
        self.assertNotIn("development mode", data["reply"])

    @patch("chatbot.services.response_service.call_llm")
    def test_questions_the_records_cannot_answer_are_not_answered_with_departments(self, mock_llm):
        from hospital.models import Department
        mock_llm.return_value = _unavailable_llm()
        Department.objects.create(hospital=self.hospital, name="Cardiology")
        for question, expected in (
            ("What are the visiting hours?", "don't have information on that"),
            ("What are the hospital timings?", "don't have information on that"),
            ("Do you accept insurance?", "don't have information on that"),
            ("अस्पताल का समय क्या है?", "इसकी जानकारी नहीं है"),
        ):
            with self.subTest(question=question):
                reply = self._ask(question)["reply"]
                self.assertIn(expected, reply)
                self.assertNotIn("Cardiology", reply)

    @patch("chatbot.services.response_service.call_llm")
    def test_department_questions_list_departments(self, mock_llm):
        from hospital.models import Department
        mock_llm.return_value = _unavailable_llm()
        Department.objects.create(hospital=self.hospital, name="Cardiology")
        for question in ("What departments are available?", "अस्पताल में कौन से विभाग हैं?"):
            with self.subTest(question=question):
                self.assertIn("Cardiology", self._ask(question)["reply"])


class TestHindiIntentClassification(TestCase):
    CASES = {
        "BILLING_STATUS": ["मेरा बिल कितना है?", "कितना भुगतान बकाया है?", "mera kitna bakaya hai"],
        "CHECK_APPOINTMENT": ["मेरी अपॉइंटमेंट कब है?", "meri appointment kab hai", "Is my appointment booked?"],
        "BOOK_APPOINTMENT": ["अपॉइंटमेंट कैसे बुक करें?", "मुझे अपॉइंटमेंट चाहिए", "appointment kaise book karu"],
        "CANCEL_APPOINTMENT": ["मेरी अपॉइंटमेंट रद्द करो"],
        "RESCHEDULE_APPOINTMENT": ["अपॉइंटमेंट की तारीख बदलनी है"],
        "DOCTOR_AVAILABILITY": ["कौन सा डॉक्टर उपलब्ध है?", "kaunsa doctor available hai"],
        "FIND_DOCTOR": ["डॉक्टर दिखाओ", "doctor dikhao"],
        "PRESCRIPTION_HISTORY": ["मेरी दवाइयां दिखाओ", "मेरा पर्चा दिखाओ", "meri dawai dikhao"],
        "LAB_RESULTS": ["मेरी लैब रिपोर्ट दिखाओ", "मेरी जाँच रिपोर्ट", "meri lab report dikhao"],
        "MEDICAL_ADVICE": [
            "बुखार में कौन सी दवा लूं?", "मुझे सिर दर्द है क्या करूं", "मेरे बुखार की दवा बताओ",
            "bukhar ki dawa batao", "मेरी दवा की खुराक कितनी है?", "डॉक्टर, कौन सी दवा लूं?",
        ],
        "HOSPITAL_LOCATION": ["अस्पताल का पता क्या है?", "अस्पताल कहाँ है?"],
        "HOSPITAL_FAQ": ["कौन से विभाग हैं?"],
        "PATIENT_PROFILE": ["मेरी प्रोफाइल दिखाओ"],
        "GENERAL_GREETING": ["नमस्ते"],
        "UNKNOWN": ["बिल्कुल", "मुझे पता नहीं"],
    }

    def test_hindi_and_hinglish_questions_get_the_right_intent(self):
        from chatbot.services.intent_service import classify
        for intent, questions in self.CASES.items():
            for question in questions:
                with self.subTest(question=question):
                    self.assertEqual(classify(question).intent, intent)


class TestReplyLanguage(TestCase):
    """The header's English/Hindi switch is sent as `language` and decides the reply language."""

    def setUp(self):
        self.client = APIClient()
        self.hospital = _make_hospital(name="City Care")
        self.user, self.patient = _make_patient_user(self.hospital)
        self.client.force_authenticate(user=self.user)

    def _ask(self, message, llm=None, **extra):
        with patch("chatbot.services.response_service.call_llm", return_value=llm or _unavailable_llm()) as mock_llm:
            resp = self.client.post(
                CHAT_URL, {"message": message, "hospital_id": self.hospital.pk, **extra}, format="json"
            )
        self.assertEqual(resp.status_code, 200)
        self.mock_llm = mock_llm
        return resp.json()

    def test_hindi_mode_answers_english_questions_in_hindi(self):
        import datetime
        from appointments.models import Appointment
        from billing.models import Invoice
        from doctors.models import Doctor
        Invoice.objects.create(
            patient=self.patient, hospital=self.hospital, invoice_number="INV-77", total="1500.00", status="Unpaid"
        )
        doctor = Doctor.objects.create(hospital=self.hospital, name="Dr Rohan Verma", specialization="Orthopaedics")
        Appointment.objects.create(
            patient=self.patient, hospital=self.hospital, doctor=doctor, status="Scheduled",
            appointment_date=datetime.date.today() + datetime.timedelta(days=5), appointment_time="11:30",
        )
        cases = {
            "Show my bill": ["INV-77", "₹1500.00", "अदत्त"],
            "Show my upcoming appointments": ["आने वाले अपॉइंटमेंट", "डॉ. Rohan Verma", "11:30", "निर्धारित"],
            "Find a doctor": ["डॉ. Rohan Verma", "Orthopaedics"],
            "Show my prescriptions": ["पर्चा"],
            "Show my lab reports": ["लैब"],
            "Hello": ["नमस्ते", "City Care"],
            "Can I bring my dog?": ["इसकी जानकारी नहीं है"],
            "What medicine should I take for fever?": ["डॉक्टर से सलाह"],
        }
        for question, expected in cases.items():
            with self.subTest(question=question):
                reply = self._ask(question, language="hi")["reply"]
                for text in expected:
                    self.assertIn(text, reply)

    def test_every_staff_role_gets_hindi_in_hindi_mode(self):
        for role in ("Admin", "Doctor", "Nurse", "Receptionist", "Billing Staff", "Pharmacist", "Lab Staff"):
            with self.subTest(role=role):
                self.client.force_authenticate(user=_make_staff_user(self.hospital, role=role))
                self.assertIn("मरीज़ रिकॉर्ड नहीं मिला", self._ask("Show my bill", language="hi")["reply"])
                self.assertIn("नमस्ते", self._ask("Hello", language="hi")["reply"])

    def test_english_mode_and_missing_language_answer_in_english(self):
        for extra in ({}, {"language": "en"}):
            with self.subTest(extra=extra):
                self.assertIn("no invoices", self._ask("Show my bill", **extra)["reply"])

    def test_question_in_hindi_script_is_answered_in_hindi_in_english_mode(self):
        self.assertIn("कोई बिल नहीं", self._ask("मेरा बिल कितना है?", language="en")["reply"])

    def test_language_can_change_within_one_conversation(self):
        first = self._ask("Show my bill", language="en")
        second = self._ask("Show my bill", language="hi", conversation_id=first["conversation_id"])
        self.assertEqual(second["conversation_id"], first["conversation_id"])
        self.assertIn("कोई बिल नहीं", second["reply"])

    def test_model_is_told_to_answer_in_hindi_only_in_hindi_mode(self):
        from chatbot.services.llm_service import LLMReply
        reply = LLMReply(text="ठीक है", provider="openai_compatible", model="m")
        self._ask("Find a doctor", llm=reply, language="hi")
        self.assertIn("Reply only in Hindi", self.mock_llm.call_args.args[0])
        self._ask("Find a doctor", llm=reply, language="en")
        self.assertNotIn("Reply only in Hindi", self.mock_llm.call_args.args[0])

    def test_unknown_language_is_rejected(self):
        resp = self.client.post(
            CHAT_URL, {"message": "hi", "hospital_id": self.hospital.pk, "language": "xx"}, format="json"
        )
        self.assertEqual(resp.status_code, 400)

    def test_no_access_message_follows_the_language(self):
        data = self.client.post(
            CHAT_URL, {"message": "hi", "hospital_id": _make_hospital().pk, "language": "hi"}, format="json"
        ).json()
        self.assertIn("सत्यापित नहीं", data["reply"])

    def test_both_languages_define_the_same_texts_and_placeholders(self):
        import re
        from chatbot.services.reply_texts import TEXTS
        self.assertEqual(TEXTS["en"].keys(), TEXTS["hi"].keys())
        for key, english in TEXTS["en"].items():
            with self.subTest(key=key):
                self.assertEqual(
                    sorted(re.findall(r"{\w+}", english)), sorted(re.findall(r"{\w+}", TEXTS["hi"][key]))
                )

    def test_hindi_suggested_questions_mean_the_same_as_the_english_ones(self):
        from chatbot.services.intent_service import classify
        from chatbot.services.reply_texts import HINDI_QUESTIONS
        from chatbot.services.response_service import _FOLLOW_UP_MAP, _suggest_follow_ups
        for intent, questions in _FOLLOW_UP_MAP.items():
            hindi = _suggest_follow_ups(intent, "hi")
            self.assertEqual(hindi, [HINDI_QUESTIONS[q] for q in questions])
        for english, hindi in HINDI_QUESTIONS.items():
            with self.subTest(question=english):
                self.assertNotEqual(classify(hindi).intent, "UNKNOWN")

    def test_hindi_quick_questions_of_the_chat_widget_are_understood(self):
        from chatbot.services.intent_service import classify
        for question, intent in {
            "मेरे आने वाले अपॉइंटमेंट दिखाएँ।": "CHECK_APPOINTMENT",
            "उपलब्ध डॉक्टर खोजें।": "DOCTOR_AVAILABILITY",
            "मेरे बिल की स्थिति क्या है?": "BILLING_STATUS",
            "अपॉइंटमेंट कैसे बुक करूँ?": "BOOK_APPOINTMENT",
            "कौन-कौन से विभाग उपलब्ध हैं?": "HOSPITAL_FAQ",
        }.items():
            with self.subTest(question=question):
                self.assertEqual(classify(question).intent, intent)
