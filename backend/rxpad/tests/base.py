"""Shared fixtures for the handwritten prescription tests (synthetic data only)."""

import shutil
import tempfile

from django.test import TestCase, override_settings
from rest_framework.test import APIClient

from encounters.models import Visit
from hospital.models import Hospital
from patients.models import Patient, PatientHospital
from security_tests.test_tenant_isolation import make_staff, put_in_care
from users.models import StaffRole

BASE = "/api/rxpad/handwritten-prescriptions/"


def stroke(stroke_id="s1", x=100.0, y=300.0, tool="pen", color="#0b2a6f", width=2.0, points=4, opacity=1.0):
    pts = []
    for step in range(points):
        pts.extend([x + step * 5, y + step * 2, 0.5])
    return {"id": stroke_id, "tool": tool, "color": color, "width": width, "opacity": opacity, "pts": pts}


def document(*strokes):
    return {"schema": 1, "width": 794, "height": 1123, "strokes": list(strokes) or [stroke()]}


class PadTestCase(TestCase):
    @classmethod
    def setUpClass(cls):
        cls._media = tempfile.mkdtemp(prefix="rxpad-test-")
        cls._override = override_settings(MEDIA_ROOT=cls._media)
        cls._override.enable()
        super().setUpClass()

    @classmethod
    def tearDownClass(cls):
        super().tearDownClass()
        cls._override.disable()
        shutil.rmtree(cls._media, ignore_errors=True)

    @classmethod
    def setUpTestData(cls):
        cls.hospital = Hospital.objects.create(
            name="Synthetic Pad Hospital", address="12 Test Road", city="Testville", state="TS",
            phone="0120000000", email="pad@example.test", is_active=True,
        )
        cls.other_hospital = Hospital.objects.create(name="Synthetic Other Pad Hospital", is_active=True)
        cls.patient = Patient.objects.create(name="Synthetic Pad Patient", age=41, gender="Female",
                                             phone="9000009601", hospital=cls.hospital)
        PatientHospital.objects.create(patient=cls.patient, hospital=cls.hospital, uhid="SPH-2026-000001")
        cls.second_patient = Patient.objects.create(name="Synthetic Pad Two", age=30, gender="Male",
                                                    phone="9000009602", hospital=cls.hospital)
        cls.doc_user, _ = make_staff("pad_doc", cls.hospital, role=StaffRole.DOCTOR)
        cls.other_doc_user, _ = make_staff("pad_doc2", cls.hospital, role=StaffRole.DOCTOR)
        cls.admin_user, _ = make_staff("pad_admin", cls.hospital, role=StaffRole.ADMIN)
        cls.nurse_user, _ = make_staff("pad_nurse", cls.hospital, role=StaffRole.NURSE)
        cls.pharmacist_user, _ = make_staff("pad_pharm", cls.hospital, role=StaffRole.PHARMACIST)
        cls.foreign_admin, _ = make_staff("pad_foreign", cls.other_hospital, role=StaffRole.ADMIN)
        cls.doctor = put_in_care(cls.doc_user, cls.hospital, cls.patient, cls.second_patient)
        cls.doctor.qualification = "MBBS, MD (Medicine)"
        cls.doctor.registration_number = "MCI-12345"
        cls.doctor.save()
        cls.other_doctor = put_in_care(cls.other_doc_user, cls.hospital, cls.second_patient)
        cls.visit = Visit.objects.filter(patient=cls.patient, doctor=cls.doctor).first()
        cls.second_visit = Visit.objects.filter(patient=cls.second_patient, doctor=cls.doctor).first()
        cls.other_visit = Visit.objects.filter(patient=cls.second_patient, doctor=cls.other_doctor).first()

    def client_for(self, user, hospital=None):
        client = APIClient(raise_request_exception=False)
        client.force_authenticate(user)
        client.credentials(HTTP_X_HOSPITAL_ID=str((hospital or self.hospital).id))
        return client

    def open_pad(self, user=None, visit=None):
        resp = self.client_for(user or self.doc_user).post(BASE, {"visit": (visit or self.visit).id}, format="json")
        self.assertIn(resp.status_code, (200, 201), resp.content)
        return resp.json()

    def save(self, client, rx, page, doc=None, base=None):
        return client.put(
            f"{BASE}{rx['id']}/pages/{page['page_id']}/",
            {"base_revision": page["revision"] if base is None else base, "document": doc or document()},
            format="json",
        )

    def write_and_finalize(self, user=None):
        client = self.client_for(user or self.doc_user)
        rx = self.open_pad(user)
        self.assertEqual(self.save(client, rx, rx["pages"][0]).status_code, 200)
        resp = client.post(f"{BASE}{rx['id']}/finalize/")
        self.assertEqual(resp.status_code, 200, resp.content)
        return client, resp.json()
