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
from chatbot.services.reply_texts import HINDI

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

    def read(self, viewset_class, refine, patient_field: str = "patient_id") -> list:
        """Rows of ``viewset_class`` narrowed by ``refine(queryset)``, and the audit entry for them."""
        portal = PortalRead(viewset_class, self.actor, self.meta)
        queryset = portal.queryset()
        if self.patient_id is not None:
            queryset = queryset.filter(**{patient_field: self.patient_id})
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


def read_lab_tests(query: RecordQuery, include_closed: bool = False) -> list:
    """A patient's released tests; for staff, the tests still open (or all of them when asked for)."""
    from laboratory.models import LabTest
    from laboratory.views import LabTestViewSet

    def refine(tests):
        rows = tests.select_related("patient").order_by("-test_date", "-id")
        if query.actor.is_staff and query.patient_id is None and not include_closed:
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


# --- Worklists that the portal opens to nurses and doctors ---------------------

OPEN_TASK_STATUSES = ("Pending", "In Progress")
OPEN_QUEUE_STATUSES = ("Waiting", "Called", "Acknowledged", "Ready", "In Consultation")


def read_care_tasks(query: RecordQuery) -> list:
    """Nursing tasks still to do, soonest first (or one patient's, when named)."""
    from nurses.views import CareTaskViewSet

    return query.read(
        CareTaskViewSet, lambda tasks: tasks.filter(status__in=OPEN_TASK_STATUSES).order_by("scheduled_at", "id")
    )


def read_queue(query: RecordQuery) -> list:
    """People waiting to be seen, in queue order."""
    from encounters.views import QueueTokenViewSet

    return query.read(
        QueueTokenViewSet,
        lambda tokens: tokens.filter(status__in=OPEN_QUEUE_STATUSES).order_by("queue_position", "token_number"),
    )


def read_assignments(query: RecordQuery) -> list:
    """Patients assigned to nurses for today's shifts."""
    from config.hospital_time import hospital_today
    from nurses.views import PatientAssignmentViewSet

    return query.read(
        PatientAssignmentViewSet,
        lambda rows: rows.filter(shift_date=hospital_today()).order_by("shift", "patient__name"),
    )


def read_vitals(query: RecordQuery) -> list:
    """The latest readings of the patient named, or the latest across the caller's own scope."""
    from clinical.views import VitalSignViewSet

    def refine(vitals):
        return vitals.select_related("visit__patient").order_by("-recorded_at", "-id")

    if query.patient_id is None:
        return query.read(VitalSignViewSet, refine)
    return query.read(VitalSignViewSet, refine, patient_field="visit__patient_id")


def read_ward_vitals(query: RecordQuery) -> list:
    """Ward readings the nursing record holds, newest first (the nurse's own scope, or one patient's)."""
    from nurses.views import NursingAssessmentViewSet

    return query.read(
        NursingAssessmentViewSet,
        lambda rows: rows.exclude(vitals={}).filter(entered_in_error_at__isnull=True)
        .select_related("patient").order_by("-assessed_at", "-id"),
    )


OPEN_BLOOD_REQUEST_STATUSES = ("Requested", "Approved")


def read_blood_requests(query: RecordQuery) -> list:
    """Blood requests still open (requested or approved), oldest first."""
    from bloodbank.views import BloodRequestViewSet

    return query.read(
        BloodRequestViewSet,
        lambda rows: rows.filter(status__in=OPEN_BLOOD_REQUEST_STATUSES).select_related("patient")
        .order_by("created_at", "id"),
    )


def read_blood_inventory(query: RecordQuery) -> list:
    """Blood groups and components with units in stock."""
    from bloodbank.views import BloodInventoryViewSet

    return query.read(
        BloodInventoryViewSet, lambda rows: rows.filter(units__gt=0).order_by("blood_group", "component"),
    )


# --- The hospital's own answers ---------------------------------------------------

MAX_FAQ_SCAN = 200
MIN_FAQ_SCORE = 2
_FAQ_SPLIT = re.compile(r"[\s,.;:!?()\"'/।-]+")
_FAQ_STOP_WORDS = frozenset({
    "the", "and", "for", "are", "what", "when", "where", "how", "does", "can", "you", "your", "have", "has", "with",
    "about", "please", "tell", "hospital", "this", "that", "there", "from", "any", "who", "which", "show", "give",
    "need", "want", "know", "\u0915\u094d\u092f\u093e", "\u0939\u0948", "\u0939\u0948\u0902", "\u0915\u093e", "\u0915\u0940", "\u0915\u0947", "\u092e\u0947\u0902",
    "\u0938\u0947", "\u0915\u092c", "\u0915\u0948\u0938\u0947", "\u092e\u0947\u0930\u093e", "\u092e\u0941\u091d\u0947", "\u0915\u0943\u092a\u092f\u093e",
    "\u092c\u0924\u093e\u0907\u090f", "\u092c\u0924\u093e\u090f\u0902", "\u0905\u0938\u094d\u092a\u0924\u093e\u0932", "\u0915\u0939\u093e\u0901", "\u0915\u0939\u093e\u0902",
    "\u0914\u0930", "\u0915\u094b", "\u092a\u0930",
})


def _faq_terms(value: str) -> set[str]:
    return {term for term in _FAQ_SPLIT.split(value.lower()) if len(term) >= 3 and term not in _FAQ_STOP_WORDS}


def search_knowledge(hospital_id: int, message: str, language: str) -> str | None:
    """
    The hospital's own answer to this question, or None. Only this hospital's
    active entries are read, so another hospital's text can never appear. A
    keyword hit counts double; one keyword or two question words are enough.
    """
    from chatbot.models import HospitalFaq

    wanted = _faq_terms(message)
    if not wanted:
        return None
    best, best_score = None, 0
    for entry in HospitalFaq.objects.filter(hospital_id=hospital_id, is_active=True)[:MAX_FAQ_SCAN]:
        keyword_hits = len(wanted & _faq_terms(entry.keywords))
        question_hits = len(wanted & _faq_terms(f"{entry.question} {entry.question_hi} {entry.category}"))
        score = 2 * keyword_hits + question_hits
        if score > best_score:
            best, best_score = entry, score
    if best is None or best_score < MIN_FAQ_SCORE:
        return None
    return best.answer_hi if language == HINDI and best.answer_hi else best.answer
