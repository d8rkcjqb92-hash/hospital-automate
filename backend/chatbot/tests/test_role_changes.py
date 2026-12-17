"""A conversation opens only with the access it was begun with."""
import uuid
from unittest.mock import patch

from django.test import TestCase

from chatbot.models import ChatConversation, ChatMessage
from chatbot.services import turn_service
from chatbot.services.access import still_allowed
from chatbot.tests.helpers import (
    CONVERSATIONS_URL, ask, client_for, conversation_url, generation_url, local_model, make_hospital, make_patient,
    make_staff, stream_events,
)
from patients.models import Patient, PatientHospital
from users.models import StaffHospitalMembership, StaffProfile


class RoleChangeTests(TestCase):
    def setUp(self):
        self.hospital = make_hospital()
        self.user = make_staff(self.hospital, "Doctor")
        self.request_id = str(uuid.uuid4())
        self.first = self.ask("hello", client_request_id=self.request_id).json()
        self.assertEqual(ChatConversation.objects.get().opened_as, "staff:Doctor")

    def ask(self, message, **extra):
        return ask(self.user, self.hospital, message, **extra)

    def set_roles(self, *roles):
        StaffHospitalMembership.objects.filter(staff__user=self.user).delete()
        for role in roles:
            StaffHospitalMembership.objects.create(
                staff=self.user.staff_profile, hospital=self.hospital, role=role, is_active=True)
        StaffProfile.objects.filter(user=self.user).update(role=roles[0])
        self.user = type(self.user).objects.get(pk=self.user.pk)

    def assert_open(self, is_open):
        client = client_for(self.user)
        chat, generation = self.first["conversation_id"], self.first["generation_id"]
        expected = 200 if is_open else 404
        self.assertEqual(client.get(conversation_url(chat)).status_code, expected)
        self.assertEqual(client.get(generation_url(generation)).status_code, expected)
        self.assertEqual(len(client.get(CONVERSATIONS_URL).json()["conversations"]), int(is_open))
        # The saved answer again
        replay = self.ask("hello", client_request_id=self.request_id)
        self.assertEqual(replay.status_code, 200 if is_open else 409)
        # Going on in the old conversation
        going_on = self.ask("hello", conversation_id=chat).json()["conversation_id"]
        self.assertEqual(going_on == chat, is_open)

    def test_it_stays_open_in_the_same_role(self):
        self.assert_open(True)

    def test_another_role_does_not_open_it_and_the_old_role_does_again(self):
        self.set_roles("Receptionist")
        self.assert_open(False)
        ChatConversation.objects.exclude(pk=self.first["conversation_id"]).delete()
        self.set_roles("Doctor")
        self.assert_open(True)

    def test_former_staff_who_are_patients_there_do_not_see_staff_chats(self):
        patient = Patient.objects.create(user=self.user, name="Former Doctor", hospital=self.hospital)
        PatientHospital.objects.create(patient=patient, hospital=self.hospital, uhid="TP-2026-1")
        StaffProfile.objects.filter(user=self.user).update(is_active_staff=False)
        StaffHospitalMembership.objects.filter(staff__user=self.user).update(is_active=False)
        self.user = type(self.user).objects.get(pk=self.user.pk)
        self.assertEqual(self.ask("hello").status_code, 200)
        ChatConversation.objects.exclude(pk=self.first["conversation_id"]).delete()
        self.assert_open(False)

    def test_losing_the_role_ends_a_running_stream(self):
        self.assertTrue(still_allowed(self.user.pk, self.hospital.pk, opened_as="staff:Doctor"))
        self.set_roles("Receptionist")
        self.assertFalse(still_allowed(self.user.pk, self.hospital.pk, opened_as="staff:Doctor"))

    @patch.object(turn_service, "ACCESS_CHECK_SECONDS", 0)
    def test_a_stream_passes_the_role_to_the_check(self):
        with local_model(["An answer."]), patch("chatbot.views.still_allowed", return_value=False) as check:
            events = stream_events(self.user, self.hospital, "What is an MRI scan?")
        self.assertEqual(events[-1][0], "error")
        self.assertIn("staff:Doctor", check.call_args.args)


class ConversationsFromBeforeTests(TestCase):
    """Rows saved before the role was recorded."""

    def opened(self, user, hospital):
        chat = ChatConversation.objects.create(user=user, hospital=hospital)
        ChatMessage.objects.create(conversation=chat, role="user", content="old")
        return client_for(user).get(conversation_url(chat.pk)).status_code

    def test_a_patients_open_and_staff_ones_do_not(self):
        hospital = make_hospital()
        self.assertEqual(self.opened(make_patient(hospital)[0], hospital), 200)
        self.assertEqual(self.opened(make_staff(hospital), hospital), 404)
