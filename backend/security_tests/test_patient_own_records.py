"""
A portal patient reads their own vitals, signed consultation summaries and blood
request status, and nothing more (synthetic data only).

What a patient must not get: other patients' rows, draft or entered-in-error
notes, the clinical indication, cross-match results or compatibility notes of a
blood request, who took a reading, and any write.
"""
from django.contrib.auth import get_user_model
from django.test import TestCase
from django.utils import timezone
from rest_framework.test import APIClient

from bloodbank.models import BloodRequest
from clinical.models import ClinicalNote, Diagnosis, VitalSign
from doctors.models import Doctor
from encounters.models import Visit
from hospital.models import Hospital
from patients.models import Patient, PatientHospital
from users.models import StaffRole

from .test_tenant_isolation import make_staff

VITALS_URL = "/api/clinical/my/vitals/"
CONSULTATIONS_URL = "/api/clinical/my/consultations/"
BLOOD_URL = "/api/bloodbank/my-requests/"


class PatientOwnRecordsTests(TestCase):
    def setUp(self):
        User = get_user_model()
        self.hospital = Hospital.objects.create(name="Synthetic Own Records Hospital", is_active=True)
        self.user = User.objects.create_user("own_records_patient", password="synthetic-Pass-123")
        self.patient = Patient.objects.create(
            user=self.user, name="Own Patient", age=40, gender="Female", phone="9000000601", hospital=self.hospital)
        PatientHospital.objects.create(patient=self.patient, hospital=self.hospital, uhid="OR-1")
        self.stranger = Patient.objects.create(
            name="Other Patient", age=41, gender="Male", phone="9000000602", hospital=self.hospital)
        PatientHospital.objects.create(patient=self.stranger, hospital=self.hospital, uhid="OR-2")
        self.doc_user, _ = make_staff("own_records_doc", self.hospital, role=StaffRole.DOCTOR)
        self.doctor = Doctor.objects.create(hospital=self.hospital, user=self.doc_user, name="Dr Synthetic")
        self.visit = Visit.objects.create(patient=self.patient, doctor=self.doctor, hospital=self.hospital)
        self.other_visit = Visit.objects.create(patient=self.stranger, doctor=self.doctor, hospital=self.hospital)
        self.client = APIClient(raise_request_exception=False)
        self.client.force_authenticate(self.user)

    # --- vitals -------------------------------------------------------------

    def test_a_patient_reads_their_own_vitals_only(self):
        VitalSign.objects.create(visit=self.visit, systolic_bp=118, diastolic_bp=76, heart_rate=72,
                                 comments="staff-only remark", recorded_by=self.doc_user)
        VitalSign.objects.create(visit=self.other_visit, systolic_bp=190, diastolic_bp=120)
        response = self.client.get(VITALS_URL)
        self.assertEqual(response.status_code, 200, response.content)
        rows = response.json()["results"]
        self.assertEqual([row["systolic_bp"] for row in rows], [118])
        for hidden in ("comments", "recorded_by", "injuries"):
            self.assertNotIn(hidden, rows[0])

    def test_vitals_are_read_only(self):
        self.assertIn(self.client.post(VITALS_URL, {"visit": self.visit.id}, format="json").status_code, (403, 405))

    def test_staff_and_anonymous_cannot_use_the_patient_endpoint(self):
        self.assertIn(APIClient().get(VITALS_URL).status_code, (401, 403))
        staff = APIClient(raise_request_exception=False)
        staff.force_authenticate(self.doc_user)
        self.assertEqual(staff.get(VITALS_URL).status_code, 403)

    # --- consultations ------------------------------------------------------

    def note(self, visit, signed=True, **fields):
        return ClinicalNote.objects.create(
            visit=visit, doctor=self.doctor, assessment="Viral fever", plan="Rest and fluids",
            signed_at=timezone.now() if signed else None, **fields)

    def test_only_signed_notes_reach_the_patient(self):
        self.note(self.visit, signed=False)
        self.assertEqual(self.client.get(CONSULTATIONS_URL).json()["results"], [])
        self.note(self.visit)
        rows = self.client.get(CONSULTATIONS_URL).json()["results"]
        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0]["assessment"], "Viral fever")
        self.assertEqual(rows[0]["plan"], "Rest and fluids")

    def test_another_patients_consultation_never_appears(self):
        self.note(self.other_visit)
        self.assertEqual(self.client.get(CONSULTATIONS_URL).json()["results"], [])

    def test_an_entered_in_error_note_is_not_shown(self):
        record = self.note(self.visit)
        ClinicalNote.objects.filter(pk=record.pk).update(entered_in_error_at=timezone.now())
        self.assertEqual(self.client.get(CONSULTATIONS_URL).json()["results"], [])

    def test_signed_diagnoses_of_the_visit_are_listed(self):
        self.note(self.visit)
        Diagnosis.objects.create(visit=self.visit, name="Viral fever", signed_at=timezone.now())
        Diagnosis.objects.create(visit=self.visit, name="Unsigned guess")
        rows = self.client.get(CONSULTATIONS_URL).json()["results"]
        self.assertEqual(rows[0]["diagnoses"], ["Viral fever"])

    # --- blood requests -----------------------------------------------------

    def blood(self, patient, **extra):
        return BloodRequest.objects.create(
            hospital=self.hospital, patient=patient, blood_group="O+", component="Whole Blood", units=2,
            requested_by=self.doctor, indication="Confidential clinical reason",
            crossmatch_result="Compatible", compatibility_notes="Lab-internal note", **extra)

    def test_a_patient_sees_the_status_of_their_own_blood_request_only(self):
        self.blood(self.patient)
        self.blood(self.stranger)
        response = self.client.get(BLOOD_URL)
        self.assertEqual(response.status_code, 200, response.content)
        rows = response.json()["results"]
        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0]["status"], "Requested")
        self.assertEqual(rows[0]["units"], 2)

    def test_the_patient_never_gets_the_clinical_indication_or_crossmatch(self):
        self.blood(self.patient)
        row = self.client.get(BLOOD_URL).json()["results"][0]
        for hidden in ("indication", "crossmatch_result", "compatibility_notes", "recipient_blood_group",
                       "compatibility_verified_by"):
            self.assertNotIn(hidden, row)
        self.assertNotIn("Confidential", str(row))

    def test_blood_requests_are_read_only_for_the_patient(self):
        self.assertIn(self.client.post(BLOOD_URL, {}, format="json").status_code, (403, 405))
        self.assertEqual(self.client.get("/api/bloodbank/requests/").status_code, 403)
        self.assertEqual(self.client.get("/api/bloodbank/inventory/").status_code, 403)
