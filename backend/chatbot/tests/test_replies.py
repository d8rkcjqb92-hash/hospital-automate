"""
Replies written by Django: intents, languages and wording, with the AI off.

Run with:
  python manage.py test chatbot --settings=config.settings.testing
"""
from django.test import TestCase
from rest_framework.test import APIClient

from chatbot.tests.helpers import CHAT_URL, conversation_url as _conv_detail_url
from chatbot.tests.helpers import make_hospital as _make_hospital
from chatbot.tests.helpers import make_patient as _make_patient_user
from chatbot.tests.helpers import make_staff as _make_staff_user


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

    def test_conversation_continues_across_turns(self):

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
        conv = ChatConversation.objects.create(user=self.user, hospital=self.hospital, opened_as="staff:Admin")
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
# End-to-end chat tests for new intents
# ---------------------------------------------------------------------------

class TestPrescriptionAndLabChatIntents(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.hospital = _make_hospital()
        self.user, _ = _make_patient_user(self.hospital)
        self.client.force_authenticate(user=self.user)

    def test_prescription_intent_returns_correct_intent(self):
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

    def test_lab_results_intent_returns_correct_intent(self):
        resp = self.client.post(
            CHAT_URL,
            {"message": "Show my lab reports", "hospital_id": self.hospital.pk},
            format="json",
        )
        self.assertEqual(resp.status_code, 200)
        data = resp.json()
        self.assertEqual(data["intent"], "LAB_RESULTS")
        self.assertIn("suggested_questions", data)

    def test_suggested_questions_in_all_replies(self):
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
# Data-grounded replies when no AI model answers
# ---------------------------------------------------------------------------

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

    def test_billing_question_lists_patient_invoices(self):
        from billing.models import Invoice
        Invoice.objects.create(
            patient=self.patient, hospital=self.hospital, invoice_number="INV-77", total="1500.00", status="Unpaid"
        )
        data = self._ask("What is my current billing status?")
        self.assertEqual(data["intent"], "BILLING_STATUS")
        self.assertIn("INV-77", data["reply"])
        self.assertIn("1 invoice(s) not yet fully paid", data["reply"])
        self.assertNotIn("trouble connecting", data["reply"])

    def test_billing_question_without_invoices_says_nothing_due(self):
        data = self._ask("What is my current billing status?")
        self.assertIn("no invoices", data["reply"])

    def test_other_patients_invoices_are_never_shown(self):
        from billing.models import Invoice
        _other_user, other_patient = _make_patient_user(self.hospital)
        Invoice.objects.create(
            patient=other_patient, hospital=self.hospital, invoice_number="INV-OTHER", total="9.00"
        )
        data = self._ask("Show my bill")
        self.assertNotIn("INV-OTHER", data["reply"])

    def test_appointment_question_without_appointments(self):
        data = self._ask("Show my upcoming appointments.")
        self.assertIn("no upcoming appointments", data["reply"])

    def test_greeting_names_the_hospital(self):
        data = self._ask("Hello")
        self.assertIn("City Care", data["reply"])

    def test_unknown_question_says_what_the_assistant_can_do(self):
        data = self._ask("Can I bring my dog?")
        self.assertIn("don't have information on that", data["reply"])
        self.assertIn("appointments", data["reply"])

    def test_staff_without_patient_record_gets_clear_message(self):
        staff = _make_staff_user(self.hospital)
        self.client.force_authenticate(user=staff)
        data = self._ask("What is my current billing status?")
        self.assertIn("couldn't find a patient record", data["reply"])

    def test_upcoming_appointments_skip_past_dates_and_double_dr(self):
        import datetime
        from appointments.models import Appointment
        from doctors.models import Doctor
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

    def test_questions_the_records_cannot_answer_are_not_answered_with_departments(self):
        from hospital.models import Department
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

    def test_department_questions_list_departments(self):
        from hospital.models import Department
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

    def _ask(self, message, **extra):
        resp = self.client.post(
            CHAT_URL, {"message": message, "hospital_id": self.hospital.pk, **extra}, format="json"
        )
        self.assertEqual(resp.status_code, 200)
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

    def test_unknown_language_is_rejected(self):
        resp = self.client.post(
            CHAT_URL, {"message": "hi", "hospital_id": self.hospital.pk, "language": "xx"}, format="json"
        )
        self.assertEqual(resp.status_code, 400)

    def test_no_access_message_follows_the_language(self):
        resp = self.client.post(
            CHAT_URL, {"message": "hi", "hospital_id": _make_hospital().pk, "language": "hi"}, format="json"
        )
        self.assertEqual(resp.status_code, 403)
        self.assertIn("सत्यापित नहीं", resp.json()["message"])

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
        from chatbot.services.follow_ups import PATIENT_FOLLOW_UPS, STAFF_QUESTIONS
        offered = {q for questions in PATIENT_FOLLOW_UPS.values() for q in questions} | {q for _, q in STAFF_QUESTIONS}
        self.assertLessEqual(offered, set(HINDI_QUESTIONS))
        for english, hindi in HINDI_QUESTIONS.items():
            with self.subTest(question=english):
                self.assertNotIn(classify(english).intent, ("UNKNOWN", "MEDICAL_ADVICE"))
                self.assertNotIn(classify(hindi).intent, ("UNKNOWN", "MEDICAL_ADVICE"))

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
