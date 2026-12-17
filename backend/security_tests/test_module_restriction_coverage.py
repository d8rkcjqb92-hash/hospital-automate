"""Turning a module off for a role covers every endpoint of that module (synthetic data)."""

from datetime import time
from decimal import Decimal

from django.contrib.auth import get_user_model
from django.test import SimpleTestCase, TestCase
from django.urls import get_resolver
from rest_framework.test import APIClient

from billing.models import AdvanceAccount, InsuranceClaim, Invoice, InvoiceItem, Payment
from clinical.models import Prescription, PrescriptionItem
from doctors.models import Doctor
from encounters.models import DoctorSchedule
from hospital.models import Hospital, RoleModuleRestriction
from patients.models import Patient, PatientHospital
from users.models import StaffRole
from users.module_access import RESTRICTABLE_MODULES, ModuleAccessMixin, module_of

from .test_tenant_isolation import make_staff

# Hospital-scoped views that belong to no module of the Permissions page. A new
# view must either resolve to a module or be added here on purpose.
VIEWS_WITHOUT_A_MODULE = {
    "audit": {"AuditLogViewSet", "AIInteractionViewSet"},
    "chatbot": {"HospitalFaqViewSet"},
    "clinical": {
        "VitalSignViewSet", "AllergyViewSet", "ClinicalNoteViewSet", "DiagnosisViewSet", "ServiceOrderViewSet",
        "ProcedureViewSet", "MedicalRecordViewSet", "MedicalCertificateViewSet", "ReferralViewSet",
        "ImmunizationViewSet",
    },
    "hospital": {
        "RoleModuleRestrictionViewSet", "DepartmentViewSet", "WardViewSet", "RoomViewSet", "BedViewSet",
    },
    "hospital_services": {
        "OperatingTheatreViewSet", "OTBookingViewSet", "AmbulanceViewSet", "AmbulanceTripViewSet",
        "MortuaryRecordViewSet", "SterileSetViewSet", "SterilizationCycleViewSet", "LaundryBatchViewSet",
        "LeaveRequestViewSet", "PatientFeedbackViewSet", "TextTemplateViewSet",
    },
    "notifications": {
        "NotificationViewSet", "ConsentViewSet", "NotificationDeliveryViewSet", "VoiceCallFallbackViewSet",
    },
}


def routed_views(patterns=None):
    """Every class-based API view reachable from the URL configuration."""
    views = set()
    for pattern in get_resolver().url_patterns if patterns is None else patterns:
        if hasattr(pattern, "url_patterns"):
            views |= routed_views(pattern.url_patterns)
        elif getattr(pattern.callback, "cls", None) is not None:
            views.add(pattern.callback.cls)
    return views


class ModuleResolutionTests(SimpleTestCase):
    def test_every_module_governed_view_resolves_to_a_restrictable_module(self):
        governed = [view for view in routed_views() if issubclass(view, ModuleAccessMixin)]
        self.assertTrue(governed)

        unresolved = sorted(
            f"{view.__module__}.{view.__name__}" for view in governed
            if module_of(view) not in RESTRICTABLE_MODULES
            and view.__name__ not in VIEWS_WITHOUT_A_MODULE.get(view.__module__.split(".")[0], ())
        )

        self.assertEqual(unresolved, [], "Set queryset or access_module, or a restriction never reaches these views.")


class ModuleOffTests(TestCase):
    def setUp(self):
        self.hospital = Hospital.objects.create(name="Synthetic Module Off", is_active=True)
        self.biller, _ = make_staff("mo_biller", self.hospital, role=StaffRole.BILLING_STAFF)
        self.receptionist, _ = make_staff("mo_reception", self.hospital, role=StaffRole.RECEPTIONIST)
        self.manager, _ = make_staff("mo_manager", self.hospital, role=StaffRole.HOSPITAL_MANAGER)
        self.pharmacist, _ = make_staff("mo_pharmacist", self.hospital, role=StaffRole.PHARMACIST)
        self.patient_user = get_user_model().objects.create_user(username="mo_patient")
        self.patient = Patient.objects.create(user=self.patient_user, name="Synthetic Payer", age=33, gender="Female",
                                              phone="9000000071", hospital=self.hospital)
        PatientHospital.objects.create(patient=self.patient, hospital=self.hospital, uhid="MO-1")

        self.invoice = Invoice.objects.create(patient=self.patient, hospital=self.hospital, invoice_number="MO-INV-1",
                                              total=Decimal("100"))
        item = InvoiceItem.objects.create(invoice=self.invoice, description="Dressing", unit_price=Decimal("100"),
                                          subtotal=Decimal("100"))
        payment = Payment.objects.create(invoice=self.invoice, amount=Decimal("10"))
        claim = InsuranceClaim.objects.create(patient=self.patient, hospital=self.hospital, invoice=self.invoice,
                                              insurance_company="Synthetic Insurer")
        advance = AdvanceAccount.objects.create(patient=self.patient, hospital=self.hospital)
        self.billing_rows = {"invoices": self.invoice, "invoice-items": item, "payments": payment,
                             "insurance-claims": claim, "advances": advance}

    def client_for(self, user):
        client = APIClient(raise_request_exception=False)
        client.force_authenticate(user)
        client.credentials(HTTP_X_HOSPITAL_ID=str(self.hospital.id))
        return client

    def restrict(self, role, module, access=RoleModuleRestriction.NONE):
        RoleModuleRestriction.objects.create(hospital=self.hospital, role=role, module=module, access=access)

    def assert_turned_off(self, response, module="Billing"):
        self.assertEqual(response.status_code, 403, response.content)
        self.assertIn(f"{module} is turned off", response.content.decode())

    def test_billing_off_blocks_list_detail_and_writes(self):
        self.restrict(StaffRole.BILLING_STAFF, "Billing")
        client = self.client_for(self.biller)

        for name, row in self.billing_rows.items():
            url = f"/api/billing/{name}/"
            with self.subTest(endpoint=name):
                self.assert_turned_off(client.get(url))
                self.assert_turned_off(client.get(f"{url}{row.pk}/"))
                self.assert_turned_off(client.post(url, {}, format="json"))
                self.assert_turned_off(client.patch(f"{url}{row.pk}/", {}, format="json"))
                self.assert_turned_off(client.delete(f"{url}{row.pk}/"))
        for action in ("cancel", "refund", "apply-advance"):
            with self.subTest(action=action):
                self.assert_turned_off(
                    client.post(f"/api/billing/invoices/{self.invoice.pk}/{action}/", {}, format="json"))

    def test_billing_off_applies_when_no_hospital_is_sent(self):
        self.restrict(StaffRole.BILLING_STAFF, "Billing")
        client = self.client_for(self.biller)
        client.credentials()

        self.assert_turned_off(client.get("/api/billing/invoices/"))

    def test_billing_view_only_allows_reads_and_blocks_writes(self):
        self.restrict(StaffRole.BILLING_STAFF, "Billing", RoleModuleRestriction.VIEW)
        client = self.client_for(self.biller)

        self.assertEqual(client.get("/api/billing/invoices/").status_code, 200)
        response = client.post("/api/billing/payments/", {"invoice": self.invoice.pk, "amount": "5"}, format="json")

        self.assertEqual(response.status_code, 403)
        self.assertIn("view-only", response.content.decode())

    def test_billing_off_for_one_role_leaves_other_roles_working(self):
        self.restrict(StaffRole.BILLING_STAFF, "Billing")
        client = self.client_for(self.receptionist)

        for name in ("invoices", "invoice-items", "payments"):
            with self.subTest(endpoint=name):
                self.assertEqual(client.get(f"/api/billing/{name}/").status_code, 200)
                self.assertEqual(client.get(f"/api/billing/{name}/{self.billing_rows[name].pk}/").status_code, 200)
        paid = client.post("/api/billing/payments/", {"invoice": self.invoice.pk, "amount": "5"}, format="json")
        self.assertEqual(paid.status_code, 201, paid.content)
        self.assertEqual(self.client_for(self.manager).get("/api/billing/insurance-claims/").status_code, 200)

    def test_patients_still_read_their_own_bills_when_billing_is_off_for_staff(self):
        for role in (StaffRole.BILLING_STAFF, StaffRole.RECEPTIONIST, StaffRole.HOSPITAL_MANAGER):
            self.restrict(role, "Billing")
        client = self.client_for(self.patient_user)

        listed = client.get("/api/billing/invoices/")

        self.assertEqual(listed.status_code, 200, listed.content)
        rows = listed.json()
        self.assertEqual([row["id"] for row in rows.get("results", rows)], [self.invoice.pk])
        self.assertEqual(client.get(f"/api/billing/invoices/{self.invoice.pk}/").status_code, 200)

    def test_doctors_off_blocks_doctor_schedules(self):
        doctor = Doctor.objects.create(name="Dr Synthetic", specialization="General", phone="9000000072",
                                       hospital=self.hospital)
        row = DoctorSchedule.objects.create(doctor=doctor, day="Monday", start_time=time(9), end_time=time(12))
        client = self.client_for(self.manager)
        url = "/api/encounters/doctor-schedules/"
        self.assertEqual(client.get(f"{url}{row.pk}/").status_code, 200)

        self.restrict(StaffRole.HOSPITAL_MANAGER, "Doctors")

        self.assert_turned_off(client.get(url), "Doctors")
        self.assert_turned_off(client.get(f"{url}{row.pk}/"), "Doctors")
        self.assert_turned_off(client.patch(f"{url}{row.pk}/", {"day": "Tuesday"}, format="json"), "Doctors")

    def test_prescriptions_off_blocks_prescription_lines(self):
        doctor = Doctor.objects.create(name="Dr Synthetic", specialization="General", phone="9000000073",
                                       hospital=self.hospital)
        prescription = Prescription.objects.create(patient=self.patient, doctor=doctor, hospital=self.hospital)
        item = PrescriptionItem.objects.create(prescription=prescription, name="Synthetic Tab")
        client = self.client_for(self.pharmacist)
        url = "/api/clinical/prescription-items/"
        self.assertEqual(client.get(f"{url}{item.pk}/").status_code, 200)

        self.restrict(StaffRole.PHARMACIST, "Prescriptions")

        self.assert_turned_off(client.get(url), "Prescriptions")
        self.assert_turned_off(client.get(f"{url}{item.pk}/"), "Prescriptions")
