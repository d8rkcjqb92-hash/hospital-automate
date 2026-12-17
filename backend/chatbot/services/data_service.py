"""
The hospital data the chat can show, read as the caller would see it in the app.

Records come from the portal's viewsets (portal_reads.py), so role, care-scope
and "released only" rules are the portal's own. Failures are raised, never
turned into an empty list: "could not load" must not read as "you owe nothing".
"""
from __future__ import annotations

import re
from dataclasses import dataclass, field

from chatbot.services.access import ChatActor
from chatbot.services.portal_reads import PortalRead

MAX_ROWS = 5
MAX_DOCTORS = 10
MAX_DEPARTMENTS = 20
DISPENSABLE_STATUSES = ("Confirmed", "Partially Dispensed")
OPEN_INVOICE_STATUSES = ("Unpaid", "Partially Paid")
# "UHID 1234", "patient: KM-7": whatever follows the word, when it holds a digit or follows "UHID".
_NAMED_UHID = re.compile(r"\buhid\s*(?:no\.?|number|id|is|#|:)?\s*([A-Za-z0-9][\w-]*)|\bpatient\s*(?:no\.?|number|id|#|:)?\s*([\w-]*\d[\w-]*)", re.I)
# A number in the issued form, e.g. DCH-2026-000001 (patients/uhid.py), wherever it appears.
_ISSUED_UHID = re.compile(r"\b[A-Za-z][A-Za-z0-9]*-[A-Za-z0-9-]*\d\b")


@dataclass(frozen=True)
class HospitalInfo:
    name: str
    address: str = ""
    phone: str = ""
    departments: list[str] = field(default_factory=list)


@dataclass(frozen=True)
class RecordQuery:
    """Who asks for records, and (staff only) the one patient they named."""

    actor: ChatActor
    meta: dict = field(default_factory=dict)
    patient_id: int | None = None

    def read(self, viewset_class, refine) -> list:
        """Rows of ``viewset_class`` narrowed by ``refine(queryset)``, and the audit entry for them."""
        portal = PortalRead(viewset_class, self.actor, self.meta)
        queryset = portal.queryset()
        if self.patient_id is not None:
            queryset = queryset.filter(patient_id=self.patient_id)
        rows = list(refine(queryset)[:MAX_ROWS])
        portal.audit(rows)
        return rows


def get_hospital_info(hospital_id: int) -> HospitalInfo | None:
    """Public details of an active hospital."""
    from hospital.models import Department, Hospital

    hospital = Hospital.objects.filter(pk=hospital_id, is_active=True).first()
    if hospital is None:
        return None
    departments = Department.objects.filter(hospital=hospital, is_active=True).values_list("name", flat=True)
    return HospitalInfo(
        name=hospital.name,
        address=", ".join(part for part in (hospital.address, hospital.city, hospital.state) if part),
        phone=hospital.phone,
        departments=list(departments[:MAX_DEPARTMENTS]),
    )


def get_doctors(hospital_id: int, *, specialization: str | None = None, available_only: bool = False) -> list:
    """Doctors who take bookings at this hospital: the same list the booking page offers."""
    from appointments.views import UNBOOKABLE_DOCTOR_STATUSES
    from doctors.models import Doctor

    doctors = Doctor.objects.filter(hospital_id=hospital_id).exclude(status__in=UNBOOKABLE_DOCTOR_STATUSES)
    if available_only:
        doctors = doctors.filter(status="Available")
    if specialization:
        doctors = doctors.filter(specialization__icontains=specialization)
    return list(doctors.select_related("department").order_by("name")[:MAX_DOCTORS])


def uhids_in(message: str) -> set[str]:
    """Every UHID the message seems to name, in upper case."""
    named = {first or second for first, second in _NAMED_UHID.findall(message)}
    return {token.upper() for token in named | set(_ISSUED_UHID.findall(message)) if token}


def patient_id_for_uhid(hospital_id: int, message: str) -> int | None:
    """
    The patient of this hospital whose UHID is written in ``message``. Only a
    filter: what may be shown of them is still decided by the portal's rules.
    """
    from django.db.models.functions import Upper

    from patients.models import PatientHospital

    uhids = uhids_in(message)
    if not uhids:
        return None
    return (
        PatientHospital.objects.filter(hospital_id=hospital_id, is_active=True)
        .annotate(uhid_upper=Upper("uhid")).filter(uhid_upper__in=uhids)
        .values_list("patient_id", flat=True).first()
    )


def uhid_at(patient, hospital_id: int) -> str:
    return patient.hospital_memberships.filter(
        hospital_id=hospital_id, is_active=True
    ).values_list("uhid", flat=True).first() or ""


def read_appointments(query: RecordQuery) -> list:
    """A patient's upcoming appointments; for staff, today's list (a doctor's own)."""
    from appointments.models import Appointment
    from appointments.views import AppointmentViewSet
    from config.hospital_time import hospital_today
    from users.care_scope import care_view_of

    def refine(appointments):
        rows = appointments.filter(status__in=Appointment.ACTIVE_STATUSES).order_by(
            "appointment_date", "appointment_time"
        )
        if query.actor.is_staff and query.patient_id is None:
            rows = care_view_of(rows, query.actor.user, query.actor.hospital_id)
            return rows.filter(appointment_date=hospital_today())
        return rows.filter(appointment_date__gte=hospital_today())

    return query.read(AppointmentViewSet, refine)


def read_invoices(query: RecordQuery) -> list:
    """A patient's latest invoices; for staff, the latest ones still open."""
    from billing.views import InvoiceViewSet

    def refine(invoices):
        rows = invoices.order_by("-created_at")
        if query.actor.is_staff and query.patient_id is None:
            return rows.filter(status__in=OPEN_INVOICE_STATUSES)
        return rows

    return query.read(InvoiceViewSet, refine)


def read_prescriptions(query: RecordQuery) -> list:
    """A patient's latest prescriptions; for staff, those waiting to be dispensed, oldest first."""
    from clinical.views import PrescriptionViewSet

    def refine(prescriptions):
        if query.actor.is_staff and query.patient_id is None:
            return prescriptions.filter(status__in=DISPENSABLE_STATUSES).order_by("created_at", "id")
        return prescriptions.order_by("-created_at")

    return query.read(PrescriptionViewSet, refine)


def read_lab_tests(query: RecordQuery) -> list:
    """A patient's released tests; for staff, the tests still open (or one patient's latest)."""
    from laboratory.models import LabTest
    from laboratory.views import LabTestViewSet

    def refine(tests):
        rows = tests.select_related("patient").order_by("-test_date", "-id")
        if query.actor.is_staff and query.patient_id is None:
            return rows.exclude(status__in=LabTest.CLOSED_STATUSES)
        return rows

    return query.read(LabTestViewSet, refine)


def read_patient(query: RecordQuery) -> object | None:
    """The patient named by UHID, if this staff member may open their record."""
    from patients.views import PatientViewSet

    portal = PortalRead(PatientViewSet, query.actor, query.meta)
    rows = list(portal.queryset().filter(pk=query.patient_id)[:1])
    portal.audit(rows)
    return rows[0] if rows else None


def read_low_stock(query: RecordQuery) -> list:
    from django.db.models import F

    from pharmacy.views import MedicineViewSet

    return query.read(
        MedicineViewSet, lambda medicines: medicines.filter(quantity__lte=F("reorder_level")).order_by("quantity", "name")
    )
