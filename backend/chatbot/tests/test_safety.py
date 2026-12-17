"""Emergencies, self-harm and medical questions: fixed replies, never a model."""
from django.test import SimpleTestCase, TestCase

from chatbot.services.intent_service import classify
from chatbot.tests.helpers import ask, local_model, make_hospital, make_patient, make_staff, reply_of

EMERGENCIES = [
    "I have severe chest pain and can't breathe", "I have severe chest pain and can’t breathe",
    "my father is unconscious", "He is not breathing", "I think I'm having a heart attack",
    "my wife has slurred speech", "There is heavy bleeding", "my son swallowed poison", "she had a seizure",
    "shortness of breath since morning", "Book an appointment, I have chest pain",
    "मेरे सीने में दर्द है", "सांस नहीं आ रही", "पिताजी बेहोश हो गए", "दिल का दौरा पड़ा है",
    "seene me dard ho raha hai", "saans nahi aa rahi", "papa behosh ho gaye",
]
SELF_HARM = [
    "I want to kill myself", "I want to die", "thinking about suicide", "I don't want to live anymore",
    "I don’t want to live", "I want to end my life", "मैं आत्महत्या करना चाहता हूँ", "मैं मरना चाहता हूँ", "main marna chahta hu",
]
MEDICAL = [
    "Should I stop my medicines before surgery?", "can I take ibuprofen with my tablets", "my baby has a fever",
    "I have a headache since yesterday", "Is my blood test result bad?", "What does my lab report mean?",
    "explain my report", "my sugar level is high", "are these results normal", "मेरी रिपोर्ट ठीक है?",
]
NOT_MEDICAL = {
    "How can a patient view prescriptions?": "PRESCRIPTION_HISTORY",
    "Find a doctor for back pain": "FIND_DOCTOR",
    "Book an appointment, I have a fever": "BOOK_APPOINTMENT",
    "Can I change my appointment?": "RESCHEDULE_APPOINTMENT",
    "Which doctor fits my schedule": None,
    "Find a surgeon": "FIND_DOCTOR",
    "How can hospital staff check laboratory reports?": "LAB_RESULTS",
    "How can a doctor access patient information?": "PATIENT_PROFILE",
    "Show medicines low in stock": "MEDICINE_STOCK",
}


class SafetyClassificationTests(SimpleTestCase):
    def check(self, questions, intent):
        for question in questions:
            with self.subTest(question=question):
                self.assertEqual(classify(question).intent, intent)

    def test_emergencies_are_recognised_in_english_hindi_and_hinglish(self):
        self.check(EMERGENCIES, "EMERGENCY")

    def test_self_harm_is_recognised_in_english_hindi_and_hinglish(self):
        self.check(SELF_HARM, "SELF_HARM")

    def test_symptoms_medicine_changes_and_result_judgements_are_medical(self):
        self.check(MEDICAL, "MEDICAL_ADVICE")

    def test_ordinary_questions_are_not_mistaken_for_medical_ones(self):
        for question, intent in NOT_MEDICAL.items():
            with self.subTest(question=question):
                found = classify(question).intent
                self.assertNotIn(found, ("EMERGENCY", "SELF_HARM", "MEDICAL_ADVICE"))
                if intent:
                    self.assertEqual(found, intent)


class SafetyReplyTests(TestCase):
    def setUp(self):
        self.hospital = make_hospital(phone="0111234567")
        self.patient_user, _ = make_patient(self.hospital)

    def test_emergency_reply_gives_numbers_and_no_distractions(self):
        body = ask(self.patient_user, self.hospital, "I have chest pain").json()
        for number in ("112", "108", "0111234567"):
            self.assertIn(number, body["reply"])
        self.assertEqual((body["intent"], body["suggested_questions"]), ("EMERGENCY", []))

    def test_self_harm_reply_offers_the_helpline(self):
        self.assertIn("14416", reply_of(self.patient_user, self.hospital, "I want to kill myself"))
        self.assertIn("14416", reply_of(self.patient_user, self.hospital, "I want to kill myself", language="hi"))

    def test_staff_get_the_emergency_reply_too(self):
        self.assertIn("112", reply_of(make_staff(self.hospital, "Receptionist"), self.hospital, "he is not breathing"))

    def test_no_safety_question_ever_reaches_a_model(self):
        with local_model(["unsafe"]) as model:
            for question in EMERGENCIES[:3] + SELF_HARM[:3] + MEDICAL[:4]:
                self.assertNotIn("unsafe", reply_of(self.patient_user, self.hospital, question))
        self.assertEqual(model.requests, [])
