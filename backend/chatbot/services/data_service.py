"""
Secure, hospital-scoped data retrieval for the chatbot.

All queries verify that the requesting user is authorised to see the data.
Patients see only their own records; staff see records scoped to their hospital.
"""
from __future__ import annotations

import logging
from dataclasses import dataclass, field
from typing import Any, Optional

from django.contrib.auth import get_user_model

from users.permissions import get_linked_patient, get_user_hospital_ids

logger = logging.getLogger(__name__)
User = get_user_model()

# Max rows fetched per query — protects against huge prompts.
_MAX_APPOINTMENTS = 5
_MAX_DOCTORS = 10
_MAX_INVOICES = 3
_MAX_PRESCRIPTIONS = 5
_MAX_LAB_REPORTS = 5


@dataclass
class HospitalContext:
    id: int
    name: str
    address: str = ""
    city: str = ""
    state: str = ""
    phone: str = ""
    email: str = ""
    departments: list[str] = field(default_factory=list)


@dataclass
class PatientContext:
    id: int
    name: str
    uhid: str = ""
    phone: str = ""
    email: str = ""


@dataclass
class AppointmentContext:
    id: int
    doctor_name: str
    specialization: str
    date: str
    time: str
    status: str
    reason: str = ""


@dataclass
class DoctorContext:
    id: int
    name: str
    specialization: str
    department: str = ""
    availability: str = ""
    status: str = ""


@dataclass
class InvoiceContext:
    id: int
    invoice_number: str
    total: str
    status: str


@dataclass
class PrescriptionItemContext:
    name: str
    dosage: str = ""
    frequency: str = ""
    instructions: str = ""


@dataclass
class PrescriptionContext:
    id: int
    date: str
    status: str
    doctor_name: str = ""
    items: list[PrescriptionItemContext] = field(default_factory=list)


@dataclass
class LabReportContext:
    id: int
    test_name: str
    test_date: str
    status: str
    result: str = ""


@dataclass
class StaffContext:
    name: str
    role: str
    department: str = ""


def _safe_str(value: Any, default: str = "") -> str:
    return str(value) if value else default


def get_hospital_context(hospital_id: int) -> Optional[HospitalContext]:
    """Return public information about a hospital."""
    try:
        from hospital.models import Hospital, Department
        hosp = Hospital.objects.get(pk=hospital_id, is_active=True)
        depts = list(
            Department.objects.filter(hospital=hosp, is_active=True)
            .values_list("name", flat=True)[:20]
        )
        return HospitalContext(
            id=hosp.pk,
            name=_safe_str(hosp.name),
            address=_safe_str(getattr(hosp, "address", "")),
            city=_safe_str(getattr(hosp, "city", "")),
            state=_safe_str(getattr(hosp, "state", "")),
            phone=_safe_str(getattr(hosp, "phone", "")),
            email=_safe_str(getattr(hosp, "email", "")),
            departments=depts,
        )
    except Exception:
        logger.exception("get_hospital_context(%s) failed", hospital_id)
        return None


def get_patient_context(user: User, hospital_id: int) -> Optional[PatientContext]:
    """Return the calling user's patient record, scoped to hospital_id."""
    try:
        patient = get_linked_patient(user)
        if patient is None:
            return None
        from patients.models import PatientHospital
        membership = PatientHospital.objects.filter(
            patient=patient, hospital_id=hospital_id
        ).first()
        uhid = _safe_str(membership.uhid if membership else "")
        return PatientContext(
            id=patient.pk,
            name=_safe_str(getattr(patient, "name", "")),
            uhid=uhid,
            phone=_safe_str(getattr(patient, "phone", "")),
            email=_safe_str(getattr(patient, "email", "")),
        )
    except Exception:
        logger.exception("get_patient_context failed for user %s", user.pk)
        return None


def get_patient_appointments(
    user: User,
    hospital_id: int,
    *,
    upcoming_only: bool = False,
) -> list[AppointmentContext]:
    """Return a patient's appointments, capped at _MAX_APPOINTMENTS rows."""
    try:
        patient = get_linked_patient(user)
        if patient is None:
            return []
        from appointments.models import Appointment
        qs = Appointment.objects.filter(
            patient=patient,
            hospital_id=hospital_id,
        ).select_related("doctor").order_by("-appointment_date", "-appointment_time")

        if upcoming_only:
            from appointments.models import Appointment as _A
            qs = qs.filter(status__in=getattr(_A, "ACTIVE_STATUSES", ("Scheduled", "Checked In", "In Consultation")))
            # Upcoming means today or later; soonest first.
            from django.utils import timezone
            qs = qs.filter(appointment_date__gte=timezone.localdate()).order_by("appointment_date", "appointment_time")

        results = []
        for appt in qs[:_MAX_APPOINTMENTS]:
            doc = appt.doctor
            results.append(AppointmentContext(
                id=appt.pk,
                doctor_name=_safe_str(getattr(doc, "name", "Unknown")),
                specialization=_safe_str(getattr(doc, "specialization", "")),
                date=str(appt.appointment_date),
                time=str(appt.appointment_time),
                status=_safe_str(appt.status),
                reason=_safe_str(getattr(appt, "reason", "")),
            ))
        return results
    except Exception:
        logger.exception("get_patient_appointments failed for user %s", user.pk)
        return []


def get_doctors(
    hospital_id: int,
    *,
    specialization_filter: Optional[str] = None,
    available_only: bool = False,
) -> list[DoctorContext]:
    """Return doctors at a hospital, optionally filtered by specialization."""
    try:
        from doctors.models import Doctor
        qs = Doctor.objects.filter(hospital_id=hospital_id)
        if available_only:
            qs = qs.filter(status="Available")
        if specialization_filter:
            qs = qs.filter(specialization__icontains=specialization_filter)
        results = []
        for doc in qs.select_related("department")[:_MAX_DOCTORS]:
            dept_name = ""
            if doc.department:
                dept_name = _safe_str(doc.department.name)
            results.append(DoctorContext(
                id=doc.pk,
                name=_safe_str(doc.name),
                specialization=_safe_str(doc.specialization),
                department=dept_name,
                availability=_safe_str(getattr(doc, "availability", "")),
                status=_safe_str(getattr(doc, "status", "")),
            ))
        return results
    except Exception:
        logger.exception("get_doctors(%s) failed", hospital_id)
        return []


def get_patient_billing(user: User, hospital_id: int) -> list[InvoiceContext]:
    """Return a patient's recent invoices, capped at _MAX_INVOICES rows."""
    try:
        patient = get_linked_patient(user)
        if patient is None:
            return []
        from billing.models import Invoice
        results = []
        for inv in Invoice.objects.filter(
            patient=patient, hospital_id=hospital_id
        ).order_by("-created_at")[:_MAX_INVOICES]:
            results.append(InvoiceContext(
                id=inv.pk,
                invoice_number=_safe_str(getattr(inv, "invoice_number", "")),
                total=str(getattr(inv, "total", "0")),
                status=_safe_str(getattr(inv, "status", "")),
            ))
        return results
    except Exception:
        logger.exception("get_patient_billing failed for user %s", user.pk)
        return []


def user_belongs_to_hospital(user: User, hospital_id: int) -> bool:
    """Return True if user is a patient or staff member at hospital_id."""
    patient = get_linked_patient(user)
    if patient is not None:
        from patients.models import PatientHospital
        return PatientHospital.objects.filter(
            patient=patient, hospital_id=hospital_id
        ).exists()
    # staff check
    allowed_ids = get_user_hospital_ids(user)
    return hospital_id in allowed_ids


def get_patient_prescriptions(user: User, hospital_id: int) -> list[PrescriptionContext]:
    """Return a patient's recent prescriptions with their items, hospital-scoped."""
    try:
        patient = get_linked_patient(user)
        if patient is None:
            return []
        from clinical.models import Prescription, PrescriptionItem
        results = []
        for rx in (
            Prescription.objects.filter(patient=patient, hospital_id=hospital_id)
            .select_related("doctor")
            .order_by("-created_at")[:_MAX_PRESCRIPTIONS]
        ):
            doc = rx.doctor
            items = []
            for item in PrescriptionItem.objects.filter(prescription=rx):
                items.append(PrescriptionItemContext(
                    name=_safe_str(item.name),
                    dosage=_safe_str(getattr(item, "dosage", "")),
                    frequency=_safe_str(getattr(item, "frequency", "")),
                    instructions=_safe_str(getattr(item, "instructions", "")),
                ))
            results.append(PrescriptionContext(
                id=rx.pk,
                date=str(rx.created_at.date()) if hasattr(rx, "created_at") else "",
                status=_safe_str(getattr(rx, "status", "")),
                doctor_name=_safe_str(getattr(doc, "name", "")) if doc else "",
                items=items,
            ))
        return results
    except Exception:
        logger.exception("get_patient_prescriptions failed for user %s", user.pk)
        return []


def get_patient_lab_reports(user: User, hospital_id: int) -> list[LabReportContext]:
    """Return a patient's recent lab tests and results, hospital-scoped."""
    try:
        patient = get_linked_patient(user)
        if patient is None:
            return []
        from laboratory.models import LabTest
        results = []
        for test in (
            LabTest.objects.filter(patient=patient, hospital_id=hospital_id)
            .order_by("-test_date")[:_MAX_LAB_REPORTS]
        ):
            results.append(LabReportContext(
                id=test.pk,
                test_name=_safe_str(test.name),
                test_date=str(test.test_date) if test.test_date else "",
                status=_safe_str(test.status),
                result=_safe_str(getattr(test, "result", "")),
            ))
        return results
    except Exception:
        logger.exception("get_patient_lab_reports failed for user %s", user.pk)
        return []


def get_staff_context(user: User, hospital_id: int) -> Optional[StaffContext]:
    """Return staff profile info if user is a staff member at hospital_id."""
    try:
        from users.models import StaffProfile, StaffHospitalMembership
        profile = getattr(user, "staff_profile", None)
        if profile is None:
            profile = StaffProfile.objects.filter(user=user).first()
        if profile is None:
            return None
        membership = StaffHospitalMembership.objects.filter(
            staff=profile, hospital_id=hospital_id, is_active=True
        ).first()
        if membership is None:
            return None
        return StaffContext(
            name=_safe_str(getattr(user, "get_full_name", lambda: "")() or getattr(user, "username", "")),
            role=_safe_str(getattr(profile, "role", "")),
            department=_safe_str(getattr(profile, "department", "")),
        )
    except Exception:
        logger.exception("get_staff_context failed for user %s", user.pk)
        return None
