"""Blood request workflow used by the Blood bank page (synthetic data only)."""

from django.test import TestCase
from rest_framework.test import APIClient

from bloodbank.models import BloodInventory, BloodRequest
from hospital.models import Hospital
from patients.models import Patient, PatientHospital
from users.models import StaffRole

from bloodbank.models import BloodTransaction

from .test_tenant_isolation import make_staff, put_in_care


class BloodBankFlowTests(TestCase):
    def setUp(self):
        self.hospital = Hospital.objects.create(name="Synthetic Blood Hospital", is_active=True)
        self.user, _ = make_staff("bb_staff", self.hospital, role=StaffRole.DOCTOR)
        self.patient = Patient.objects.create(name="Synthetic Blood Patient", age=30, gender="Female", phone="9000000092", hospital=self.hospital)
        PatientHospital.objects.create(patient=self.patient, hospital=self.hospital, uhid="BB-1")
        put_in_care(self.user, self.hospital, self.patient)
        self.stock = BloodInventory.objects.create(hospital=self.hospital, blood_group="O+", component="Whole Blood", units=5)
        self.client = APIClient(raise_request_exception=False)
        self.client.force_authenticate(self.user)
        self.client.credentials(HTTP_X_HOSPITAL_ID=str(self.hospital.id))
        self.bb_user, _ = make_staff("bb_tech", self.hospital, role=StaffRole.BLOOD_BANK_STAFF)
        self.bb = APIClient(raise_request_exception=False)
        self.bb.force_authenticate(self.bb_user)
        self.bb.credentials(HTTP_X_HOSPITAL_ID=str(self.hospital.id))

    def crossmatch(self, req, group, result, notes="Major and minor crossmatch done", client=None):
        return (client or self.bb).post(
            f"/api/bloodbank/requests/{req}/crossmatch/",
            {"recipient_blood_group": group, "result": result, "notes": notes},
            format="json",
        )

    def create(self, units, **extra):
        extra = {"indication": "Post-operative anaemia, Hb 6.1 g/dL", **extra}
        r = self.client.post(
            "/api/bloodbank/requests/",
            {"hospital": self.hospital.id, "patient": self.patient.id, "blood_group": "O+", "component": "Whole Blood", "units": units, **extra},
            format="json",
        )
        self.assertEqual(r.status_code, 201, getattr(r, "data", r))
        return r.data["id"]

    def test_request_approve_issue_deducts_stock(self):
        req = self.create(2)
        self.assertEqual(self.client.post(f"/api/bloodbank/requests/{req}/approve/").status_code, 200)
        self.assertEqual(self.crossmatch(req, "O+", "Compatible").status_code, 200)
        self.assertEqual(self.client.post(f"/api/bloodbank/requests/{req}/issue/").status_code, 200)
        self.stock.refresh_from_db()
        self.assertEqual(self.stock.units, 3)
        self.assertEqual(BloodRequest.objects.get(id=req).status, "Issued")

    def test_cannot_approve_more_than_stock(self):
        req = self.create(9)
        self.assertEqual(self.client.post(f"/api/bloodbank/requests/{req}/approve/").status_code, 400)
        self.stock.refresh_from_db()
        self.assertEqual(self.stock.units, 5)

    def test_reject(self):
        req = self.create(1)
        self.assertEqual(self.client.post(f"/api/bloodbank/requests/{req}/reject/").status_code, 200)
        self.assertEqual(BloodRequest.objects.get(id=req).status, "Rejected")


class BloodBankSafetyTests(BloodBankFlowTests):
    """A request needs an indication, issue needs a recorded compatible cross-match,
    and only screened units can enter stock."""

    def test_request_needs_an_indication(self):
        r = self.client.post(
            "/api/bloodbank/requests/",
            {"hospital": self.hospital.id, "patient": self.patient.id, "blood_group": "O+", "component": "Whole Blood", "units": 1},
            format="json",
        )
        self.assertEqual(r.status_code, 400)
        self.assertIn("indication", r.data.get("details", r.data))

    def test_issue_blocked_without_crossmatch(self):
        req = self.create(1)
        self.assertEqual(self.client.post(f"/api/bloodbank/requests/{req}/approve/").status_code, 200)
        r = self.client.post(f"/api/bloodbank/requests/{req}/issue/")
        self.assertEqual(r.status_code, 400)
        self.stock.refresh_from_db()
        self.assertEqual(self.stock.units, 5)
        self.assertEqual(BloodRequest.objects.get(id=req).status, "Approved")

    def test_issue_blocked_after_incompatible_crossmatch(self):
        req = self.create(1)
        self.client.post(f"/api/bloodbank/requests/{req}/approve/")
        self.assertEqual(self.crossmatch(req, "O+", "Incompatible").status_code, 200)
        self.assertEqual(self.client.post(f"/api/bloodbank/requests/{req}/issue/").status_code, 400)
        self.stock.refresh_from_db()
        self.assertEqual(self.stock.units, 5)

    def test_group_alone_is_not_enough_abo_mismatch_refused(self):
        req = self.create(1)  # O+ red cells
        r = self.crossmatch(req, "A+", "Compatible")  # an O+ unit... recipient A+ is fine
        self.assertEqual(r.status_code, 200)
        req2 = self.create(1)  # O+ whole blood into an O- recipient is Rh incompatible
        r2 = self.crossmatch(req2, "O-", "Compatible")
        self.assertEqual(r2.status_code, 400)

    def test_crossmatch_is_blood_bank_staff_only_and_recorded(self):
        req = self.create(1)
        self.assertEqual(self.crossmatch(req, "O+", "Compatible", client=self.client).status_code, 403)
        r = self.crossmatch(req, "O+", "Compatible")
        self.assertEqual(r.status_code, 200)
        row = BloodRequest.objects.get(id=req)
        self.assertEqual(row.crossmatch_result, "Compatible")
        self.assertEqual(row.compatibility_verified_by_id, self.bb_user.id)
        self.assertIsNotNone(row.compatibility_verified_at)

    def test_crossmatch_input_validated(self):
        req = self.create(1)
        self.assertEqual(self.crossmatch(req, "Z+", "Compatible").status_code, 400)
        self.assertEqual(self.crossmatch(req, "O+", "Maybe").status_code, 400)

    def test_cannot_crossmatch_issued_or_rejected(self):
        req = self.create(1)
        self.client.post(f"/api/bloodbank/requests/{req}/reject/")
        self.assertEqual(self.crossmatch(req, "O+", "Compatible").status_code, 400)

    def test_approve_requires_indication_on_legacy_rows(self):
        legacy = BloodRequest.objects.create(hospital=self.hospital, patient=self.patient, blood_group="O+", component="Whole Blood", units=1)
        self.assertEqual(self.client.post(f"/api/bloodbank/requests/{legacy.id}/approve/").status_code, 400)

    def receive(self, **extra):
        return self.bb.post(
            "/api/bloodbank/transactions/receive/",
            {"hospital": self.hospital.id, "blood_group": "O+", "component": "Whole Blood", "units": 2, **extra},
            format="json",
        )

    def test_receive_needs_screening_status(self):
        self.assertEqual(self.receive().status_code, 400)
        self.stock.refresh_from_db()
        self.assertEqual(self.stock.units, 5)

    def test_unscreened_or_failed_units_never_enter_stock(self):
        for status_value in ("Pending", "Failed", "bogus"):
            self.assertEqual(self.receive(screening_status=status_value).status_code, 400, status_value)
        self.stock.refresh_from_db()
        self.assertEqual(self.stock.units, 5)
        self.assertEqual(BloodTransaction.objects.filter(transaction_type="Receive").count(), 0)

    def test_screened_units_are_stocked_and_traceable(self):
        r = self.receive(screening_status="Passed", screening_notes="HIV/HBV/HCV/syphilis/malaria non-reactive")
        self.assertEqual(r.status_code, 201, getattr(r, "data", r))
        self.stock.refresh_from_db()
        self.assertEqual(self.stock.units, 7)
        t = BloodTransaction.objects.get(transaction_type="Receive")
        self.assertEqual(t.screening_status, "Passed")
        self.assertEqual(t.performed_by_id, self.bb_user.id)
