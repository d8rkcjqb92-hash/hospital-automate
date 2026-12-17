"""
Booking, cancelling and moving an appointment through the chat.

The rules under test: nothing is written until the patient says yes in a later
message, only Django's own booking code writes it, and the reply names the
booking Django made, never one the chat only expects.
"""
import datetime

from django.test import TestCase

from appointments.models import Appointment
from chatbot.models import ChatConversation
from chatbot.tests.helpers import ask, make_hospital, make_patient, make_staff
from config.hospital_time import hospital_today
from doctors.models import Doctor

TOMORROW = "tomorrow"


class FlowTestCase(TestCase):
    def setUp(self):
        self.hospital = make_hospital("Flow Hospital")
        self.user, self.patient = make_patient(self.hospital, "Flow Patient")
        self.doctor = Doctor.objects.create(hospital=self.hospital, name="Dr Asha Rao", specialization="Cardiology")
        self.conversation_id = None

    def say(self, message, user=None, **extra):
        """One more message of the same conversation; returns the reply text."""
        response = ask(user or self.user, self.hospital, message, conversation_id=self.conversation_id, **extra)
        self.assertEqual(response.status_code, 200, response.content)
        body = response.json()
        self.conversation_id = body.get("conversation_id", self.conversation_id)
        return body["reply"]

    def book_until_confirmation(self):
        self.say("I want to book an appointment")
        self.say("1")
        self.say(TOMORROW)
        return self.say("1")

    def mine(self):
        return Appointment.objects.filter(patient=self.patient)

    def state(self):
        return ChatConversation.objects.get(pk=self.conversation_id).booking_state

    def edit_state(self, **changes):
        conversation = ChatConversation.objects.get(pk=self.conversation_id)
        conversation.booking_state = {**conversation.booking_state, **changes}
        conversation.save()


class BookingTests(FlowTestCase):
    def test_lists_doctors_of_this_hospital_only(self):
        other = make_hospital("Other Hospital")
        Doctor.objects.create(hospital=other, name="Dr Elsewhere", specialization="Cardiology")
        reply = self.say("I want to book an appointment")
        self.assertIn("Dr Asha Rao", reply)
        self.assertNotIn("Elsewhere", reply)

    def test_nothing_is_booked_before_the_patient_confirms(self):
        reply = self.book_until_confirmation()
        self.assertIn("YES", reply)
        self.assertEqual(self.mine().count(), 0)

    def test_confirming_books_through_django_and_names_the_real_id(self):
        self.book_until_confirmation()
        reply = self.say("yes")
        booking = self.mine().get()
        self.assertEqual(booking.status, "Scheduled")
        self.assertEqual(booking.doctor, self.doctor)
        self.assertEqual(booking.appointment_date, hospital_today() + datetime.timedelta(days=1))
        self.assertIn(f"#{booking.pk}", reply)
        self.assertEqual(self.state(), {})

    def test_saying_no_books_nothing(self):
        self.book_until_confirmation()
        self.say("no")
        self.assertEqual(self.mine().count(), 0)
        self.assertEqual(self.state(), {})

    def test_a_second_yes_does_not_book_twice(self):
        self.book_until_confirmation()
        self.say("yes")
        self.say("yes")
        self.assertEqual(self.mine().count(), 1)

    def test_hindi_confirmation_books(self):
        self.book_until_confirmation()
        self.say("हाँ")
        self.assertEqual(self.mine().count(), 1)

    def test_a_slot_taken_meanwhile_is_reported_and_not_booked(self):
        self.book_until_confirmation()
        chosen = self.state()
        _, other_patient = make_patient(self.hospital, "Someone Else")
        Appointment.objects.create(
            patient=other_patient, hospital=self.hospital, doctor=self.doctor, status="Scheduled",
            appointment_date=datetime.date.fromisoformat(chosen["date"]), appointment_time=chosen["time"],
            slot_seat=1,
        )
        reply = self.say("yes")
        self.assertEqual(self.mine().count(), 0)
        self.assertRegex(reply.lower(), r"taken|no longer|booked")

    def test_a_doctor_of_another_hospital_cannot_be_booked(self):
        other = make_hospital("Other Hospital")
        stranger = Doctor.objects.create(hospital=other, name="Dr Elsewhere", specialization="Cardiology")
        self.book_until_confirmation()
        self.edit_state(doctor_id=stranger.pk)
        self.say("yes")
        self.assertEqual(self.mine().count(), 0)

    def test_an_old_booking_flow_does_not_book(self):
        self.book_until_confirmation()
        self.edit_state(expires="2000-01-01T00:00:00+00:00")
        self.say("yes")
        self.assertEqual(self.mine().count(), 0)

    def test_an_emergency_in_the_middle_gets_the_fixed_reply_and_books_nothing(self):
        self.book_until_confirmation()
        reply = self.say("I have severe chest pain")
        self.assertIn("112", reply)
        self.say("yes")
        self.assertEqual(self.mine().count(), 0)

    def test_a_date_in_the_past_is_not_accepted(self):
        self.say("I want to book an appointment")
        self.say("1")
        reply = self.say("2020-01-01")
        self.assertNotIn("YES", reply)
        self.assertEqual(self.mine().count(), 0)

    def test_staff_do_not_get_the_patient_booking_flow(self):
        staff = make_staff(self.hospital, role="Receptionist")
        self.say("I want to book an appointment", user=staff)
        self.assertEqual(self.state(), {})


class CancelTests(FlowTestCase):
    def setUp(self):
        super().setUp()
        self.booking = Appointment.objects.create(
            patient=self.patient, hospital=self.hospital, doctor=self.doctor, status="Scheduled",
            appointment_date=hospital_today() + datetime.timedelta(days=3), appointment_time="10:00",
        )

    def other_patients_booking(self):
        _, other_patient = make_patient(self.hospital, "Someone Else")
        return Appointment.objects.create(
            patient=other_patient, hospital=self.hospital, doctor=self.doctor, status="Scheduled",
            appointment_date=hospital_today() + datetime.timedelta(days=4), appointment_time="11:00", slot_seat=1,
        )

    def test_cancelling_needs_a_yes(self):
        self.say("I want to cancel my appointment")
        reply = self.say("1")
        self.assertIn("YES", reply)
        self.booking.refresh_from_db()
        self.assertEqual(self.booking.status, "Scheduled")
        self.say("yes")
        self.booking.refresh_from_db()
        self.assertEqual(self.booking.status, "Cancelled")

    def test_declining_keeps_the_appointment(self):
        self.say("cancel my appointment")
        self.say("1")
        self.say("no")
        self.booking.refresh_from_db()
        self.assertEqual(self.booking.status, "Scheduled")

    def test_only_the_patients_own_appointments_are_listed(self):
        self.other_patients_booking()
        reply = self.say("cancel my appointment")
        self.assertNotIn("11:00", reply)
        self.assertIn("10:00", reply)

    def test_a_forged_appointment_id_in_the_state_cancels_nothing(self):
        theirs = self.other_patients_booking()
        self.say("cancel my appointment")
        self.say("1")
        self.edit_state(appointment_id=theirs.pk)
        self.say("yes")
        theirs.refresh_from_db()
        self.assertEqual(theirs.status, "Scheduled")

    def test_no_appointments_says_so_and_starts_no_flow(self):
        self.booking.delete()
        reply = self.say("cancel my appointment")
        self.assertEqual(self.state(), {})
        self.assertTrue(reply)


class RescheduleTests(FlowTestCase):
    def setUp(self):
        super().setUp()
        self.booking = Appointment.objects.create(
            patient=self.patient, hospital=self.hospital, doctor=self.doctor, status="Scheduled",
            appointment_date=hospital_today() + datetime.timedelta(days=3), appointment_time="10:00",
        )

    def test_moving_needs_a_yes_and_uses_djangos_rules(self):
        self.say("I want to reschedule my appointment")
        self.say("1")
        self.say(TOMORROW)
        confirmation = self.say("1")
        self.assertIn("YES", confirmation)
        self.booking.refresh_from_db()
        self.assertEqual(self.booking.appointment_date, hospital_today() + datetime.timedelta(days=3))
        self.say("yes")
        self.booking.refresh_from_db()
        self.assertEqual(self.booking.appointment_date, hospital_today() + datetime.timedelta(days=1))
        self.assertEqual(self.booking.status, "Scheduled")

    def test_giving_up_keeps_the_old_time(self):
        self.say("reschedule my appointment")
        self.say("1")
        self.say("stop")
        self.booking.refresh_from_db()
        self.assertEqual(self.booking.appointment_date, hospital_today() + datetime.timedelta(days=3))
        self.assertEqual(self.state(), {})
