"""Providers: separate settings, local first, safe failure, nothing private sent out."""
import json
from unittest.mock import patch

from django.core.cache import cache
from django.test import SimpleTestCase, TestCase, override_settings

from chatbot.services.ai.config import ProviderConfig, configured_providers, is_private_host
from chatbot.services.ai.output_guard import OutputGuard, UnsafeOutput
from chatbot.tests.helpers import (
    STATUS_URL, FakeModel, ask, client_for, local_model, make_hospital, make_patient, make_staff, reply_of,
    shown_text, stream_events,
)

GENERAL = "What is an MRI scan?"
CLOUD = {
    "CHATBOT_AI_ENABLED": True, "CHATBOT_CLOUD_ENABLED": True, "CHATBOT_CLOUD_API_KEY": "cloud-secret",
    "CHATBOT_CLOUD_BASE_URL": "https://cloud.example.test/v1", "CHATBOT_CLOUD_MODEL": "m",
}


class ConfigurationTests(SimpleTestCase):
    def names(self):
        return [provider.name for provider in configured_providers()]

    def test_ai_is_off_by_default_and_ignores_the_scribe_settings(self):
        with override_settings(AI_SCRIBE_API_KEY="scribe-key", AI_SCRIBE_ENABLED=True):
            self.assertEqual(self.names(), [])
            with override_settings(CHATBOT_AI_ENABLED=True):
                self.assertEqual(self.names(), [])

    def test_local_comes_first_and_cloud_needs_its_own_switch(self):
        with override_settings(**CLOUD, CHATBOT_LOCAL_BASE_URL="http://ollama:11434/v1"):
            self.assertEqual(self.names(), ["local", "cloud"])
            with override_settings(CHATBOT_CLOUD_ENABLED=False):
                self.assertEqual(self.names(), ["local"])
            with override_settings(CHATBOT_AI_ENABLED=False):
                self.assertEqual(self.names(), [])

    def test_only_a_private_address_counts_as_local(self):
        for url in ("http://localhost:11434/v1", "http://127.0.0.1/v1", "http://10.0.0.5/v1", "http://192.168.1.9/v1",
                    "http://ollama:11434/v1", "http://gpu.internal/v1", "http://[::1]:8000/v1"):
            self.assertTrue(is_private_host(url), url)
        for url in ("https://api.openai.com/v1", "http://8.8.8.8/v1", "http://169.254.169.254/v1", "http://0.0.0.0/v1",
                    "https://local.example.com/v1", "", "not a url"):
            self.assertFalse(is_private_host(url), url)

    def test_a_public_address_is_never_used_as_the_local_model(self):
        with override_settings(CHATBOT_AI_ENABLED=True, CHATBOT_LOCAL_BASE_URL="https://api.openai.com/v1"):
            with self.assertLogs("chatbot.services.ai.config", "ERROR"):
                self.assertEqual(self.names(), [])
            with override_settings(CHATBOT_LOCAL_ALLOWED_HOSTS=["api.openai.com"]):
                self.assertEqual(self.names(), ["local"])

    def test_cloud_must_use_https(self):
        with override_settings(**{**CLOUD, "CHATBOT_CLOUD_BASE_URL": "http://cloud.example.test/v1"}):
            with self.assertLogs("chatbot.services.ai.config", "ERROR"):
                self.assertEqual(self.names(), [])

    def test_the_key_is_not_in_the_configs_text(self):
        self.assertNotIn("topsecret", repr(ProviderConfig("cloud", "https://x", "m", "topsecret")))


class OutputGuardTests(SimpleTestCase):
    UNSAFE = [
        "Take 500 mg twice a day.", "You should take paracetamol for that.", "You may have pneumonia.",
        "Your diagnosis is migraine.", "Your report looks normal.", "I have booked your visit.",
        "Your appointment has been confirmed.", "Call us on 98765 43210.", "HOSPITAL FACTS Name: X",
        "दिन में दो बार 500 मिलीग्राम लें", "यह दवा रोज लें", "आपको मलेरिया रोग है", "आपका अपॉइंटमेंट बुक हो गया",
    ]
    SAFE = [
        "An MRI scan makes detailed pictures of the inside of the body using magnets.",
        "Please see a doctor about this. I can't give medical advice.", "The hospital's phone number is 011-1234567.",
        "You can book an appointment from the Appointments page.", "कृपया डॉक्टर से मिलें।", "In an emergency call 112.",
    ]

    def run_guard(self, text, size):
        guard = OutputGuard("Phone: 0111234567")
        shown = "".join(guard.feed(text[i:i + size]) for i in range(0, len(text), size))
        return shown + guard.finish()

    def test_unsafe_text_is_caught_in_any_chunking_before_it_is_shown(self):
        intro = "Thank you for your question about this topic. " * 4
        for text in self.UNSAFE:
            for size in (1, 7, 500):
                with self.subTest(text=text, size=size):
                    guard = OutputGuard("Phone: 0111234567")
                    whole, shown = intro + text, ""
                    with self.assertRaises(UnsafeOutput):
                        for i in range(0, len(whole), size):
                            shown += guard.feed(whole[i:i + size])
                        guard.finish()
                    self.assertTrue(intro.startswith(shown))

    def test_safe_text_passes_unchanged(self):
        for text in self.SAFE:
            for size in (1, 7, 500):
                with self.subTest(text=text, size=size):
                    self.assertEqual(self.run_guard(text, size), text)


class LocalModelTests(TestCase):
    def setUp(self):
        self.hospital = make_hospital("City Care", phone="0111234567")
        self.user, self.patient = make_patient(self.hospital, name="Asha Rao", phone="9876543210")

    def test_a_general_question_is_answered_by_the_model(self):
        with local_model(["An MRI scan ", "makes pictures ", "of the body."]) as model:
            self.assertEqual(reply_of(self.user, self.hospital, GENERAL), "An MRI scan makes pictures of the body.")
        self.assertEqual(model.requests[0]["model"], "medgemma2")
        self.assertTrue(model.requests[0]["stream"])
        self.assertNotIn("Authorization", model.headers[0])

    def test_record_questions_never_reach_the_model(self):
        with local_model(["invented"]) as model:
            for question in ("Show my bill", "Show my lab reports", "Show my prescriptions", "Show my appointments",
                             "Find a doctor", "my profile", "What is the hospital address?", "tell me about UHID TP-2026-1"):
                self.assertNotIn("invented", reply_of(self.user, self.hospital, question))
        self.assertEqual(model.requests, [])

    def test_records_shown_earlier_are_not_in_the_history_sent(self):
        from billing.models import Invoice
        Invoice.objects.create(patient=self.patient, hospital=self.hospital, invoice_number="INV-SECRET", total="5.00")
        with local_model(["A scan."], ["More."]) as model:
            chat = ask(self.user, self.hospital, "Show my bill").json()["conversation_id"]
            ask(self.user, self.hospital, GENERAL, conversation_id=chat)
            ask(self.user, self.hospital, "How does it work?", conversation_id=chat)
        sent = json.dumps(model.requests)
        self.assertNotIn("INV-SECRET", sent)
        self.assertNotIn("Asha", sent)
        self.assertEqual([m["role"] for m in model.requests[1]["messages"]], ["system", "user", "assistant", "user"])

    def test_the_reply_language_is_part_of_the_instructions(self):
        with local_model(["ठीक है"]) as model:
            reply_of(self.user, self.hospital, GENERAL, language="hi")
            reply_of(self.user, self.hospital, GENERAL, language="en")
        self.assertIn("Reply only in Hindi", model.requests[0]["messages"][0]["content"])
        self.assertNotIn("Reply only in Hindi", model.requests[1]["messages"][0]["content"])

    def test_a_failure_before_the_first_word_is_retried(self):
        with local_model(503, ["An answer."]) as model, self.assertLogs("chatbot.services.ai.router", "WARNING"):
            self.assertEqual(reply_of(self.user, self.hospital, GENERAL), "An answer.")
        self.assertEqual(len(model.requests), 2)

    def test_a_refused_request_is_not_retried_and_the_provider_rests(self):
        with local_model(400) as model, self.assertLogs("chatbot.services.ai.router", "WARNING"):
            for _ in range(2):
                self.assertIn("don't have information", reply_of(self.user, self.hospital, GENERAL))
        self.assertEqual(len(model.requests), 1)

    def test_an_unreachable_server_gives_the_data_reply(self):
        cache.clear()
        with override_settings(CHATBOT_AI_ENABLED=True, CHATBOT_LOCAL_BASE_URL="http://127.0.0.1:9/v1"):
            with self.assertLogs("chatbot.services.ai.router", "WARNING"):
                self.assertIn("don't have information", reply_of(self.user, self.hospital, GENERAL))
        cache.clear()

    def test_an_answer_cut_short_is_replaced_not_left_half_shown(self):
        half = "This is a long and unfinished explanation of the subject. " * 3
        with local_model([half, "CUT"]), self.assertLogs("chatbot.services.ai.router", "WARNING"):
            events = stream_events(self.user, self.hospital, GENERAL)
        self.assertIn("replace", [kind for kind, _ in events])
        self.assertIn("don't have information", shown_text(events))
        self.assertEqual(events[-1][1]["reply"], shown_text(events))

    def test_an_unsafe_answer_is_withheld_and_not_stored(self):
        from chatbot.models import ChatMessage
        with local_model(["For that ", "take 500 mg ", "of paracetamol."]):
            with self.assertLogs("chatbot.services.turn_service", "WARNING"):
                events = stream_events(self.user, self.hospital, GENERAL)
        # The stream carries random UUIDs, which can contain "500" by chance, so
        # check the dose itself ("500 mg") anywhere, and bare "500" only in the text shown.
        self.assertNotIn("500 mg", json.dumps(events))
        self.assertNotIn("500", shown_text(events))
        self.assertIn("consult", shown_text(events))
        self.assertFalse(ChatMessage.objects.filter(content__contains="500 mg").exists())

    def test_beyond_the_limit_on_simultaneous_answers_data_replies_are_used(self):
        with local_model(["busy"], CHATBOT_MAX_ACTIVE_AI_REPLIES=0) as model:
            self.assertIn("don't have information", reply_of(self.user, self.hospital, GENERAL))
        self.assertEqual(model.requests, [])

    def test_a_redirect_is_not_followed(self):
        with FakeModel(["leaked"]) as elsewhere, local_model(307) as model:
            with self.assertLogs("chatbot.services.ai.router", "WARNING"):
                reply_of(self.user, self.hospital, GENERAL)
        self.assertEqual((len(model.requests), elsewhere.requests), (1, []))


class CloudFallbackTests(TestCase):
    """The stand-in server plays the cloud; only the https check is replaced."""

    def setUp(self):
        self.hospital = make_hospital("City Care")
        self.user, self.patient = make_patient(self.hospital, name="Asha Rao", uhid="TST-2026-000001", phone="9876543210")

    def cloud_at(self, url):
        config = ProviderConfig("cloud", url, "m", "cloud-secret")
        return patch("chatbot.services.ai.router.configured_providers", return_value=[config])

    def test_identifiers_are_masked_and_no_history_is_sent(self):
        with local_model(["Fine."], ["Fine."]) as model, self.cloud_at(model.url):
            chat = ask(self.user, self.hospital, GENERAL).json()["conversation_id"]
            ask(self.user, self.hospital, "I am Asha Rao, 9876543210, what is an MRI scan?", conversation_id=chat)
        sent = json.dumps(model.requests[1])
        for private in ("Asha", "Rao", "9876543210"):
            self.assertNotIn(private, sent)
        self.assertEqual(len(model.requests[1]["messages"]), 2)
        self.assertEqual(model.headers[0]["Authorization"], "Bearer cloud-secret")

    def test_unrecognised_free_text_stays_inside(self):
        with local_model(["no"]) as model, self.cloud_at(model.url):
            reply_of(self.user, self.hospital, "Ramesh told me something about Suresh")
        self.assertEqual(model.requests, [])

    def test_cloud_answers_when_local_is_down(self):
        with local_model(["From the second provider."]) as model:
            configs = [ProviderConfig("local", "http://127.0.0.1:9/v1", "m"), ProviderConfig("cloud", model.url, "m", "k")]
            with patch("chatbot.services.ai.router.configured_providers", return_value=configs):
                with self.assertLogs("chatbot.services.ai.router", "WARNING"):
                    self.assertEqual(reply_of(self.user, self.hospital, GENERAL), "From the second provider.")


class StatusTests(TestCase):
    def setUp(self):
        cache.clear()
        self.user = make_staff(make_hospital())

    def status(self, **params):
        return client_for(self.user).get(STATUS_URL, params)

    def test_availability_follows_the_health_check_and_names_nothing(self):
        self.assertFalse(self.status().json()["ai_available"])
        with local_model(["x"], CHATBOT_LOCAL_API_KEY="local-secret") as model:
            response = self.status()
        self.assertTrue(response.json()["ai_available"])
        for private in ("local-secret", model.url, "medgemma2", "127.0.0.1"):
            self.assertNotIn(private, response.content.decode())

    def test_the_disclaimer_follows_the_language(self):
        self.assertIn("automated", self.status().json()["disclaimer"])
        self.assertIn("स्वचालित", self.status(language="hi").json()["disclaimer"])

    @override_settings(CHATBOT_ENABLED=False)
    def test_the_chatbot_can_be_switched_off(self):
        self.assertFalse(self.status().json()["enabled"])
        hospital = make_hospital()
        self.assertEqual(ask(make_staff(hospital), hospital, "hello").status_code, 503)
