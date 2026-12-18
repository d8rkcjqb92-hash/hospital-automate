"""
The hospital's own written answers, and the nursing, queue and vitals worklists.

Each hospital keeps its own answers: another hospital's text must never reach
a reply. The worklists are read through the portal's own viewsets, so a role
the portal refuses is refused here too.
"""
from django.test import TestCase
from django.utils import timezone

from chatbot.models import HospitalFaq
from chatbot.tests.helpers import client_for, make_hospital, make_patient, make_staff, reply_of
from clinical.models import VitalSign
from doctors.models import Doctor
from encounters.models import QueueToken, Visit
from config.hospital_time import hospital_today
from nurses.models import CareTask, Nurse, PatientAssignment

KNOWLEDGE_URL = "/api/chatbot/knowledge/"
NOT_PERMITTED = "doesn't include that information"


class KnowledgeBaseTests(TestCase):
    def setUp(self):
        self.hospital = make_hospital("Hospital A")
        self.other = make_hospital("Hospital B")
        self.patient_user, _ = make_patient(self.hospital)
        self.other_patient_user, _ = make_patient(self.other)
        HospitalFaq.objects.create(
            hospital=self.hospital, question="What are the visiting hours?", keywords="visiting,visitors",
            answer="A-ONLY: visiting is from 4 pm to 6 pm.", answer_hi="A-ONLY: मुलाकात का समय शाम 4 से 6 बजे है।",
        )
        HospitalFaq.objects.create(
            hospital=self.other, question="Where can I park?", keywords="parking,park", answer="B-ONLY: parking is behind block C.",
        )

    def test_a_patient_gets_the_answer_of_their_own_hospital(self):
        reply = reply_of(self.patient_user, self.hospital, "What are the visiting hours?")
        self.assertIn("4 pm to 6 pm", reply)

    def test_another_hospitals_answer_never_appears(self):
        reply = reply_of(self.patient_user, self.hospital, "Where can I park my car, is there parking?")
        self.assertNotIn("B-ONLY", reply)
        other_reply = reply_of(self.other_patient_user, self.other, "Where can I park my car, is there parking?")
        self.assertIn("B-ONLY", other_reply)

    def test_an_inactive_entry_is_not_used(self):
        HospitalFaq.objects.filter(hospital=self.hospital).update(is_active=False)
        reply = reply_of(self.patient_user, self.hospital, "What are the visiting hours?")
        self.assertNotIn("A-ONLY", reply)

    def test_the_hindi_answer_is_used_when_the_app_is_in_hindi(self):
        reply = reply_of(self.patient_user, self.hospital, "What are the visiting hours?", language="hi")
        self.assertIn("मुलाकात", reply)

    def test_a_question_with_no_written_answer_is_not_answered_from_another_entry(self):
        reply = reply_of(self.patient_user, self.hospital, "Do you have a cafeteria?")
        self.assertNotIn("A-ONLY", reply)
        self.assertNotIn("B-ONLY", reply)


class KnowledgeManagementTests(TestCase):
    def setUp(self):
        self.hospital = make_hospital("Hospital A")
        self.other = make_hospital("Hospital B")
        self.manager = make_staff(self.hospital, "Hospital Manager")
        self.entry = HospitalFaq.objects.create(hospital=self.other, question="Secret?", answer="B-ONLY")
        self.new_entry = {"hospital": self.hospital.pk, "question": "Is there parking?", "answer": "Yes, at the east gate."}

    def test_a_manager_adds_an_entry_to_their_hospital(self):
        response = client_for(self.manager).post(KNOWLEDGE_URL, self.new_entry, format="json")
        self.assertEqual(response.status_code, 201, response.content)
        self.assertTrue(HospitalFaq.objects.filter(hospital=self.hospital, question="Is there parking?").exists())

    def test_a_manager_cannot_add_to_another_hospital(self):
        response = client_for(self.manager).post(KNOWLEDGE_URL, {**self.new_entry, "hospital": self.other.pk}, format="json")
        self.assertNotEqual(response.status_code, 201)
        self.assertFalse(HospitalFaq.objects.filter(hospital=self.other, question="Is there parking?").exists())

    def test_the_list_holds_only_their_own_hospitals_entries(self):
        client_for(self.manager).post(KNOWLEDGE_URL, self.new_entry, format="json")
        rows = client_for(self.manager).get(f"{KNOWLEDGE_URL}?hospital={self.hospital.pk}").json()
        rows = rows["results"] if isinstance(rows, dict) else rows
        self.assertEqual([row["question"] for row in rows], ["Is there parking?"])

    def test_another_hospitals_entry_cannot_be_opened_or_changed(self):
        client = client_for(self.manager)
        self.assertEqual(client.get(f"{KNOWLEDGE_URL}{self.entry.pk}/").status_code, 404)
        client.patch(f"{KNOWLEDGE_URL}{self.entry.pk}/", {"answer": "changed"}, format="json")
        self.entry.refresh_from_db()
        self.assertEqual(self.entry.answer, "B-ONLY")

    def test_a_receptionist_cannot_manage_entries(self):
        receptionist = make_staff(self.hospital, "Receptionist")
        response = client_for(receptionist).post(KNOWLEDGE_URL, self.new_entry, format="json")
        self.assertEqual(response.status_code, 403)

    def test_a_patient_cannot_manage_entries(self):
        patient_user, _ = make_patient(self.hospital)
        response = client_for(patient_user).post(KNOWLEDGE_URL, self.new_entry, format="json")
        self.assertIn(response.status_code, (401, 403))


class StaffWorklistTests(TestCase):
    def setUp(self):
        self.hospital = make_hospital("Hospital A")
        self.other = make_hospital("Hospital B")
        self.patient_user, self.patient = make_patient(self.hospital, "Asha Verma", uhid="TST-2026-000020")
        _, self.other_patient = make_patient(self.other, "Far Away")
        self.nurse = make_staff(self.hospital, "Nurse")
        profile = Nurse.objects.create(hospital=self.hospital, user=self.nurse, name="Nurse Joy", phone="9000000000")
        # A nurse works with the patients assigned to them for today's shift (users/care_scope.py).
        PatientAssignment.objects.create(
            nurse=profile, patient=self.patient, hospital=self.hospital, shift="Day", shift_date=hospital_today(),
        )
        self.receptionist = make_staff(self.hospital, "Receptionist")
        self.doctor_user = make_staff(self.hospital, "Doctor")
        self.doctor = Doctor.objects.create(hospital=self.hospital, user=self.doctor_user, name="Dr Meera Nair")

    def task(self, patient, hospital, status="Pending"):
        return CareTask.objects.create(
            patient=patient, hospital=hospital, task_type="Vitals", description="Check", status=status,
            scheduled_at=timezone.now(),
        )

    def test_a_nurse_sees_open_tasks_of_their_hospital_only(self):
        self.task(self.patient, self.hospital)
        self.task(self.other_patient, self.other)
        reply = reply_of(self.nurse, self.hospital, "show pending tasks")
        self.assertIn("Asha Verma", reply)
        self.assertNotIn("Far Away", reply)

    def test_a_nurse_does_not_see_tasks_of_patients_outside_their_care(self):
        _, unassigned = make_patient(self.hospital, "Not Mine")
        self.task(unassigned, self.hospital)
        reply = reply_of(self.nurse, self.hospital, "show pending tasks")
        self.assertNotIn("Not Mine", reply)

    def test_finished_tasks_are_not_listed(self):
        self.task(self.patient, self.hospital, status="Completed")
        reply = reply_of(self.nurse, self.hospital, "show pending tasks")
        self.assertNotIn("Asha Verma", reply)

    def test_a_receptionist_is_refused_the_nursing_tasks(self):
        self.task(self.patient, self.hospital)
        reply = reply_of(self.receptionist, self.hospital, "show pending tasks")
        self.assertIn(NOT_PERMITTED, reply)
        self.assertNotIn("Asha Verma", reply)

    def test_the_front_desk_sees_the_waiting_queue(self):
        visit = Visit.objects.create(hospital=self.hospital, patient=self.patient, doctor=self.doctor)
        QueueToken.objects.create(
            hospital=self.hospital, visit=visit, patient=self.patient, doctor=self.doctor,
            token_date=hospital_today(), token_number=7, status="Waiting",
        )
        reply = reply_of(self.receptionist, self.hospital, "who is waiting in the queue")
        self.assertIn("Asha Verma", reply)
        self.assertIn("7", reply)

    def test_a_patient_gets_no_queue_or_vitals_listing(self):
        self.task(self.patient, self.hospital)
        for question in ("show the queue", "show pending tasks", "show my vitals"):
            reply = reply_of(self.patient_user, self.hospital, question)
            self.assertNotIn("Vitals Monitoring", reply)
            self.assertNotIn("Token", reply)

    def test_a_doctor_sees_the_vitals_of_a_patient_they_treat(self):
        visit = Visit.objects.create(hospital=self.hospital, patient=self.patient, doctor=self.doctor)
        VitalSign.objects.create(visit=visit, systolic_bp=120, diastolic_bp=80, heart_rate=72)
        reply = reply_of(self.doctor_user, self.hospital, "vitals for patient TST-2026-000020")
        self.assertIn("BP 120/80", reply)
        self.assertIn("pulse 72", reply)

    def test_vitals_without_a_uhid_list_only_the_callers_own_patients(self):
        # Was "vitals need a UHID" (defect D-04): a clinician with no patient named now sees
        # the latest readings of the patients the portal lets them open, or a plain "none".
        reply = reply_of(self.doctor_user, self.hospital, "show vitals")
        self.assertIn("No vitals are recorded for your patients", reply)

    def test_a_receptionist_is_refused_the_vitals(self):
        visit = Visit.objects.create(hospital=self.hospital, patient=self.patient, doctor=self.doctor)
        VitalSign.objects.create(visit=visit, systolic_bp=120, diastolic_bp=80)
        reply = reply_of(self.receptionist, self.hospital, "vitals for patient TST-2026-000020")
        self.assertNotIn("120/80", reply)

    def test_a_doctor_of_another_hospital_cannot_read_the_vitals(self):
        visit = Visit.objects.create(hospital=self.hospital, patient=self.patient, doctor=self.doctor)
        VitalSign.objects.create(visit=visit, systolic_bp=120, diastolic_bp=80)
        stranger = make_staff(self.other, "Doctor")
        reply = reply_of(stranger, self.other, "vitals for patient TST-2026-000020")
        self.assertNotIn("120/80", reply)
