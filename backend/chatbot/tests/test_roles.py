"""Each role sees in the chat what its pages show, and the read is audited."""
import datetime

from django.test import TestCase

from appointments.models import Appointment
from audit.models import AuditLog
from billing.models import Invoice
from chatbot.tests.helpers import ask, make_hospital, make_patient, make_staff, reply_of
from clinical.models import Prescription, PrescriptionItem
from config.hospital_time import hospital_today
from doctors.models import Doctor
from hospital.models import RoleModuleRestriction
from laboratory.models import LabTest
from pharmacy.models import Medicine

NOT_PERMITTED = "Your role at this hospital doesn't include that information."
QUESTIONS = {
    "appointments": ("Show today's appointments", "Asha Rao"),
    "lab": ("Show pending lab tests", "Lipid Profile"),
    "invoices": ("Show unpaid invoices", "INV-501"),
    "prescriptions": ("Show prescriptions waiting to be dispensed", "Metformin"),
    "stock": ("Show medicines low in stock", "Paracetamol"),
    "patient": ("Show patient TST-2026-000009", "Asha Rao"),
}
# What the portal's permission classes allow each role to list.
EXPECTED = {
    "Admin": {"appointments", "lab", "invoices", "prescriptions", "stock", "patient"},
    "Hospital Manager": {"appointments", "lab", "invoices", "stock", "patient"},
    "Doctor": {"appointments", "lab", "prescriptions", "patient"},
    "Nurse": {"appointments", "lab", "prescriptions", "patient"},
    "Compounder": {"prescriptions", "stock"},
    "Receptionist": {"appointments", "invoices", "prescriptions", "patient"},
    "Pharmacist": {"prescriptions", "stock"},
    "Lab Staff": {"lab"},
}


class RoleTestCase(TestCase):
    def setUp(self):
        self.hospital = make_hospital()
        self.login, self.patient = make_patient(self.hospital, name="Asha Rao", uhid="TST-2026-000009", gender="Female", age=40)
        self.doctor_user = make_staff(self.hospital, "Doctor")
        self.doctor = Doctor.objects.create(
            hospital=self.hospital, user=self.doctor_user, name="Dr Meera Nair", specialization="Cardiology", status="Available")
        self.appointment = Appointment.objects.create(
            patient=self.patient, hospital=self.hospital, doctor=self.doctor, appointment_date=hospital_today(),
            appointment_time=datetime.time(10, 0), status="Scheduled")
        self.lab_test = LabTest.objects.create(hospital=self.hospital, patient=self.patient, name="Lipid Profile", status="Ordered")
        Invoice.objects.create(hospital=self.hospital, patient=self.patient, invoice_number="INV-501", total="900.00")
        self.prescription = Prescription.objects.create(hospital=self.hospital, patient=self.patient, doctor=self.doctor)
        PrescriptionItem.objects.create(prescription=self.prescription, name="Metformin")
        Medicine.objects.create(hospital=self.hospital, name="Paracetamol", quantity=2, reorder_level=10, price="1.00")

    def user_with(self, role):
        if role == "Doctor":
            return self.doctor_user
        user = make_staff(self.hospital, role)
        if role == "Nurse":
            # In care today through the OPD queue (users/care_scope.py).
            from encounters.models import QueueToken
            from security_tests.factory import SyntheticFactory
            if not QueueToken.objects.exists():
                SyntheticFactory({"hospital.Hospital": self.hospital, "patients.Patient": self.patient,
                                  "doctors.Doctor": self.doctor}).make(QueueToken, token_date=hospital_today())
        return user


class RoleMatrixTests(RoleTestCase):
    def test_every_role_gets_exactly_its_own_records(self):
        for role, allowed in EXPECTED.items():
            user = self.user_with(role)
            for topic, (question, marker) in QUESTIONS.items():
                with self.subTest(role=role, topic=topic):
                    reply = reply_of(user, self.hospital, question)
                    if topic in allowed:
                        self.assertIn(marker, reply)
                    else:
                        self.assertEqual(reply, NOT_PERMITTED)

    def test_a_patient_gets_none_of_the_staff_lists(self):
        login, _ = make_patient(self.hospital, name="Other Patient")
        for question, marker in QUESTIONS.values():
            with self.subTest(question=question):
                self.assertNotIn(marker, reply_of(login, self.hospital, question))

    def test_suggestions_offer_only_what_the_role_can_open(self):
        body = ask(self.user_with("Lab Staff"), self.hospital, "hello").json()
        self.assertEqual(body["suggested_questions"], ["Show pending lab tests"])

    def test_a_module_switched_off_for_a_role_is_off_in_the_chat(self):
        user = self.user_with("Receptionist")
        RoleModuleRestriction.objects.create(
            hospital=self.hospital, role="Receptionist", module="Billing", access=RoleModuleRestriction.NONE)
        self.assertEqual(reply_of(user, self.hospital, "Show unpaid invoices"), NOT_PERMITTED)

    def test_the_chat_cannot_change_anything(self):
        for role in EXPECTED:
            reply_of(self.user_with(role), self.hospital, "Cancel the appointment of patient TST-2026-000009")
        self.appointment.refresh_from_db()
        self.assertEqual(self.appointment.status, "Scheduled")


class CareScopeTests(RoleTestCase):
    def test_a_doctor_sees_only_patients_in_their_care(self):
        stranger = make_staff(self.hospital, "Doctor")
        for question, marker in (QUESTIONS["appointments"], QUESTIONS["lab"], QUESTIONS["patient"]):
            with self.subTest(question=question):
                self.assertNotIn(marker, reply_of(stranger, self.hospital, question))

    def test_a_patient_out_of_care_and_an_unknown_uhid_get_the_same_answer(self):
        stranger = make_staff(self.hospital, "Doctor")
        for question in ("Show patient {}", "lab reports for patient {}", "prescriptions for patient {}"):
            with self.subTest(question=question):
                self.assertEqual(
                    reply_of(stranger, self.hospital, question.format("TST-2026-000009")),
                    reply_of(stranger, self.hospital, question.format("TST-2026-999999")),
                )

    def test_a_uhid_narrows_the_list_to_that_patient(self):
        _, other = make_patient(self.hospital, name="Second Person", uhid="TST-2026-000010")
        LabTest.objects.create(hospital=self.hospital, patient=other, name="Thyroid", status="Ordered")
        reply = reply_of(make_staff(self.hospital, "Lab Staff"), self.hospital, "lab tests for patient tst-2026-000010")
        self.assertIn("Thyroid", reply)
        self.assertNotIn("Lipid", reply)


class PatientRecordTests(RoleTestCase):
    def test_lab_tests_appear_only_once_released_exactly_as_in_the_portal(self):
        from chatbot.tests.helpers import client_for
        for status, _ in LabTest.STATUS_CHOICES:
            LabTest.objects.filter(pk=self.lab_test.pk).update(status=status, result="SECRET-VALUE")
            with self.subTest(status=status):
                reply = reply_of(self.login, self.hospital, "Show my lab reports")
                listed = client_for(self.login).get("/api/laboratory/", headers={"X-Hospital-ID": str(self.hospital.pk)})
                self.assertEqual(listed.status_code, 200)
                self.assertEqual("Lipid Profile" in reply, "Lipid Profile" in listed.content.decode())
                self.assertEqual("Lipid Profile" in reply, status == "Released")
                self.assertNotIn("SECRET-VALUE", reply)

    def test_own_records_are_shown_and_a_removed_prescription_is_not(self):
        self.assertIn("Metformin", reply_of(self.login, self.hospital, "Show my prescriptions"))
        self.prescription.mark_entered_in_error(None, "wrong patient")
        self.assertNotIn("Metformin", reply_of(self.login, self.hospital, "Show my prescriptions"))

    def test_naming_another_patient_changes_nothing_for_a_patient(self):
        make_patient(self.hospital, name="Second Person", uhid="TST-2026-000010")
        self.assertNotIn("Second", reply_of(self.login, self.hospital, "Show patient TST-2026-000010"))

    def test_a_failed_lookup_is_not_reported_as_nothing_due(self):
        from unittest.mock import patch
        with patch("chatbot.services.data_service.read_invoices", side_effect=RuntimeError("db down")):
            with self.assertLogs("chatbot.services.data_replies", "ERROR"):
                reply = reply_of(self.login, self.hospital, "Show my bill")
        self.assertIn("couldn't load", reply)


class AuditTests(RoleTestCase):
    def test_staff_reads_are_recorded_like_the_portal_list(self):
        user = make_staff(self.hospital, "Lab Staff")
        reply_of(user, self.hospital, "Show pending lab tests")
        entry = AuditLog.objects.get(user=user, action="laboratory.labtest.list")
        self.assertEqual(entry.hospital_id, self.hospital.pk)
        self.assertIn(str(self.patient.pk), entry.details)

    def test_patient_reads_are_recorded_and_refusals_are_not_reads(self):
        reply_of(self.login, self.hospital, "Show my bill")
        self.assertEqual(AuditLog.objects.filter(user=self.login, action="chatbot.own_records_read").count(), 1)
        lab = make_staff(self.hospital, "Lab Staff")
        reply_of(lab, self.hospital, "Show unpaid invoices")
        self.assertFalse(AuditLog.objects.filter(user=lab).exists())
