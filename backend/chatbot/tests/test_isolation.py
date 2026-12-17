"""Hospital and user isolation: nothing crosses a hospital, a membership or an account."""
import uuid

from django.test import TestCase

from chatbot.models import ChatConversation, ChatGeneration, ChatMessage
from chatbot.tests.helpers import (
    CHAT_URL, CONVERSATIONS_URL, STREAM_URL, ask, client_for, conversation_url, generation_url, make_hospital,
    make_patient, make_staff, reply_of,
)
from patients.models import Patient, PatientHospital
from users.models import StaffHospitalMembership


class HospitalAccessTests(TestCase):
    def setUp(self):
        self.a, self.b = make_hospital("Hospital A"), make_hospital("Hospital B")

    def assert_refused(self, user, hospital):
        before = ChatConversation.objects.count()
        for url in (CHAT_URL, STREAM_URL):
            response = ask(user, hospital, "hello", url=url)
            self.assertEqual(response.status_code, 403, url)
            self.assertIn("access", response.json()["message"])
        self.assertEqual(ChatConversation.objects.count(), before)

    def test_staff_and_patients_are_refused_in_another_hospital(self):
        self.assert_refused(make_staff(self.a), self.b)
        self.assert_refused(make_patient(self.a)[0], self.b)

    def test_an_unknown_hospital_and_a_user_without_any_role_are_refused(self):
        from django.contrib.auth import get_user_model
        user = make_staff(self.a)
        self.assertEqual(client_for(user).post(CHAT_URL, {"message": "hi", "hospital_id": 999999}, format="json").status_code, 403)
        self.assert_refused(get_user_model().objects.create_user("nobody"), self.a)

    def test_deactivated_staff_membership_is_refused(self):
        user = make_staff(self.a)
        StaffHospitalMembership.objects.filter(staff__user=user).update(is_active=False)
        self.assert_refused(user, self.a)

    def test_suspended_staff_are_refused_even_with_an_active_membership(self):
        self.assert_refused(make_staff(self.a, is_active_staff=False), self.a)

    def test_deactivated_patient_membership_is_refused_even_at_the_registering_hospital(self):
        user, patient = make_patient(self.a)
        PatientHospital.objects.filter(patient=patient).update(is_active=False)
        self.assert_refused(user, self.a)

    def test_a_suspended_hospital_is_refused(self):
        user, _ = make_patient(self.a)
        type(self.a).objects.filter(pk=self.a.pk).update(is_active=False)
        self.assert_refused(user, self.a)

    def test_the_header_names_the_hospital_and_must_agree_with_the_body(self):
        client = client_for(make_staff(self.a))
        ok = client.post(CHAT_URL, {"message": "hello"}, format="json", headers={"X-Hospital-ID": str(self.a.pk)})
        self.assertEqual(ok.status_code, 200)
        self.assertEqual(ChatConversation.objects.get().hospital_id, self.a.pk)
        mixed = client.post(CHAT_URL, {"message": "hello", "hospital_id": self.a.pk}, format="json",
                            headers={"X-Hospital-ID": str(self.b.pk)})
        self.assertEqual(mixed.status_code, 400)

    def test_signing_in_is_required_everywhere(self):
        client = client_for(None)
        pk = uuid.uuid4()
        for method, url in (
            ("post", CHAT_URL), ("post", STREAM_URL), ("get", CONVERSATIONS_URL), ("post", CONVERSATIONS_URL),
            ("get", conversation_url(pk)), ("patch", conversation_url(pk)), ("delete", conversation_url(pk)),
            ("get", generation_url(pk)), ("post", generation_url(pk, "stop/")), ("get", "/api/chatbot/status/"),
        ):
            self.assertEqual(getattr(client, method)(url, {}, format="json").status_code, 401, f"{method} {url}")


class RecordIsolationTests(TestCase):
    def test_a_patient_of_two_hospitals_sees_each_ones_records_only_there(self):
        from billing.models import Invoice
        a, b = make_hospital("A"), make_hospital("B")
        user, patient = make_patient(a)
        PatientHospital.objects.create(patient=patient, hospital=b, uhid="B-1")
        Invoice.objects.create(patient=patient, hospital=a, invoice_number="INV-A", total="10.00")
        Invoice.objects.create(patient=patient, hospital=b, invoice_number="INV-B", total="20.00")
        in_a, in_b = reply_of(user, a, "Show my bill"), reply_of(user, b, "Show my bill")
        self.assertTrue("INV-A" in in_a and "INV-B" not in in_a)
        self.assertTrue("INV-B" in in_b and "INV-A" not in in_b)

    def test_staff_never_see_another_hospitals_patient_by_uhid(self):
        a, b = make_hospital("A"), make_hospital("B")
        make_patient(b, name="Secret Person", uhid="BBB-2026-000001")
        for role in ("Admin", "Doctor", "Receptionist", "Lab Staff"):
            user = make_staff(a, role)
            for question in ("Show patient BBB-2026-000001", "lab reports for patient BBB-2026-000001"):
                with self.subTest(role=role, question=question):
                    self.assertNotIn("Secret", reply_of(user, a, question))

    def test_the_role_held_in_the_acting_hospital_decides(self):
        """An Admin of A who is Lab Staff in B has no billing in B."""
        from billing.models import Invoice
        a, b = make_hospital("A"), make_hospital("B")
        user = make_staff(a, "Admin")
        StaffHospitalMembership.objects.create(staff=user.staff_profile, hospital=b, role="Lab Staff", is_active=True)
        _, patient = make_patient(b)
        Invoice.objects.create(patient=patient, hospital=b, invoice_number="INV-B", total="20.00")
        self.assertIn("role", reply_of(user, b, "Show unpaid invoices"))


class ConversationIsolationTests(TestCase):
    def setUp(self):
        self.a, self.b = make_hospital("A"), make_hospital("B")
        self.owner = make_staff(self.a)
        StaffHospitalMembership.objects.create(
            staff=self.owner.staff_profile, hospital=self.b, role="Admin", is_active=True)
        self.chat = ChatConversation.objects.create(user=self.owner, hospital=self.a, title="Private", opened_as="staff:Admin")
        message = ChatMessage.objects.create(conversation=self.chat, role="user", content="private words")
        from django.utils import timezone
        self.generation = ChatGeneration.objects.create(
            conversation=self.chat, user=self.owner, user_message=message, status="running", started_at=timezone.now())

    def assert_hidden(self, user, **headers):
        client = client_for(user)
        for method, url in (
            ("get", conversation_url(self.chat.pk)), ("patch", conversation_url(self.chat.pk)),
            ("delete", conversation_url(self.chat.pk)), ("get", generation_url(self.generation.pk)),
            ("post", generation_url(self.generation.pk, "stop/")),
        ):
            response = getattr(client, method)(url, {"title": "x"}, format="json", headers=headers)
            self.assertEqual(response.status_code, 404, f"{method} {url}")
        self.assertEqual(client.get(CONVERSATIONS_URL, headers=headers).json()["conversations"], [])
        self.chat.refresh_from_db()
        self.generation.refresh_from_db()
        self.assertEqual((self.chat.title, self.chat.is_active, self.generation.stop_requested), ("Private", True, False))

    def test_a_colleague_in_the_same_hospital_cannot_reach_it(self):
        self.assert_hidden(make_staff(self.a, "Admin"))

    def test_the_owner_cannot_reach_it_while_acting_in_another_hospital(self):
        self.assert_hidden(self.owner, **{"X-Hospital-ID": str(self.b.pk)})

    def test_the_owner_loses_it_with_the_membership(self):
        StaffHospitalMembership.objects.filter(staff__user=self.owner, hospital=self.a).update(is_active=False)
        self.assert_hidden(self.owner)

    def test_a_question_sent_to_someone_elses_conversation_starts_a_new_one(self):
        other = make_staff(self.a)
        body = ask(other, self.a, "hello", conversation_id=str(self.chat.pk)).json()
        self.assertNotEqual(body["conversation_id"], str(self.chat.pk))
        self.assertEqual(self.chat.messages.count(), 1)

    def test_a_question_sent_from_another_hospital_never_joins_the_conversation(self):
        ChatGeneration.objects.update(status="completed")
        body = ask(self.owner, self.b, "hello", conversation_id=str(self.chat.pk)).json()
        self.assertNotEqual(body["conversation_id"], str(self.chat.pk))
        self.assertEqual(ChatConversation.objects.get(pk=body["conversation_id"]).hospital_id, self.b.pk)

    def test_a_request_id_is_private_to_its_user(self):
        request_id = str(uuid.uuid4())
        first = ask(self.owner, self.a, "hello", client_request_id=request_id).json()
        second = ask(make_staff(self.a), self.a, "hello", client_request_id=request_id).json()
        self.assertNotEqual(first["conversation_id"], second["conversation_id"])


class FamilyAccessTests(TestCase):
    def test_a_family_member_may_not_ask_questions(self):
        """Chat writes; apply_proxy_scope refuses every write, whatever the endpoint."""
        from rest_framework.exceptions import PermissionDenied
        from rest_framework.test import APIRequestFactory
        from patients.models import ProxyAccess
        from users.proxy_access import PROXY_CLAIM, apply_proxy_scope, proxy_user_for
        _, patient = make_patient(make_hospital())
        relative = proxy_user_for("9000000051")
        grant = ProxyAccess.objects.create(patient=patient, name="Ravi", phone="9000000051", proxy_user=relative)
        for url in (CHAT_URL, STREAM_URL, CONVERSATIONS_URL):
            with self.assertRaises(PermissionDenied):
                apply_proxy_scope(APIRequestFactory().post(url), relative, {PROXY_CLAIM: grant.pk})
        self.assertTrue(Patient.objects.filter(pk=patient.pk).exists())
