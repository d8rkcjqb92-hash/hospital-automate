"""
Data-grounded answers for when no AI model can answer (no API key configured,
provider down, timeout). Each reply is built only from the caller's own
hospital-scoped records, so the assistant still answers correctly instead of
saying it cannot connect.
"""
from __future__ import annotations

import re
from typing import Callable

from chatbot.services.data_service import (
    get_doctors,
    get_hospital_context,
    get_patient_appointments,
    get_patient_billing,
    get_patient_context,
    get_patient_lab_reports,
    get_patient_prescriptions,
)
from chatbot.services.intent_service import Intent, extract_doctor_specialization

_PAID_STATUSES = frozenset({"paid", "settled", "closed", "cancelled", "refunded", "void"})
_NO_PATIENT_RECORD = (
    "I couldn't find a patient record linked to your account at this hospital, "
    "so I can't show personal details. Please contact the front desk."
)


_CAN_HELP_WITH = (
    "I can show your appointments, bills, prescriptions and lab tests, "
    "list available doctors, or share the hospital's departments and contact details."
)
# "पता" (address) must not match inside "अस्पताल" (hospital).
# The hospital facts on record; anything else asked about the hospital is not answered by them.
_HOSPITAL_FACTS = re.compile(
    r"depart|service|facilit|address|locat|where|direct|reach|\bmap\b|contact|phone|emerg"
    r"|विभाग|सुविधा|(?<!्)पता|कहा[ंँ]|फोन|फ़ोन|नंबर|\b(?:vibhag|suvidha|kaha|pata)",
    re.I,
)


def _doctor(name: str) -> str:
    """'Dr. X' whether or not the stored name already starts with 'Dr'."""
    bare = re.sub(r"^\s*dr\.?\s+", "", name, flags=re.I)
    return f"Dr. {bare}"


def _hospital_name(hospital_id: int) -> str:
    hosp = get_hospital_context(hospital_id)
    return hosp.name if hosp else "the hospital"


def _billing_reply(user, hospital_id: int, _message: str) -> str:
    if get_patient_context(user, hospital_id) is None:
        return _NO_PATIENT_RECORD
    invoices = get_patient_billing(user, hospital_id)
    if not invoices:
        return "You have no invoices at this hospital yet, so nothing is due."
    unpaid = [inv for inv in invoices if inv.status.lower() not in _PAID_STATUSES]
    lines = [f"- Invoice #{inv.invoice_number}: ₹{inv.total} ({inv.status})" for inv in invoices]
    if unpaid:
        summary = f"You have {len(unpaid)} invoice(s) not yet fully paid."
    else:
        summary = "All your recent invoices are paid."
    return f"{summary} Your recent invoices:\n" + "\n".join(lines)


def _appointments_reply(user, hospital_id: int, _message: str) -> str:
    if get_patient_context(user, hospital_id) is None:
        return _NO_PATIENT_RECORD
    appointments = get_patient_appointments(user, hospital_id, upcoming_only=True)
    if not appointments:
        return (
            "You have no upcoming appointments. You can book one from the "
            "Appointments page or ask me to show available doctors."
        )
    lines = [
        f"- {a.date} at {a.time[:5]} with {_doctor(a.doctor_name)}"
        + (f" ({a.specialization})" if a.specialization else "")
        + f" — {a.status}"
        for a in appointments
    ]
    return "Your upcoming appointments:\n" + "\n".join(lines)


def _doctors_reply(intent: str) -> Callable[[object, int, str], str]:
    def reply(_user, hospital_id: int, message: str) -> str:
        spec = extract_doctor_specialization(message)
        doctors = get_doctors(
            hospital_id,
            specialization_filter=spec,
            available_only=(intent == Intent.DOCTOR_AVAILABILITY),
        )
        if not doctors:
            which = f" for {spec}" if spec else ""
            return f"I couldn't find an available doctor{which} right now. Please check with the front desk."
        lines = [
            f"- {_doctor(d.name)} ({d.specialization})"
            + (f", {d.department}" if d.department and d.department != d.specialization else "")
            for d in doctors
        ]
        footer = ""
        if intent == Intent.BOOK_APPOINTMENT:
            footer = "\nTo book, open the Appointments page and pick a doctor and a free slot."
        return "Doctors you can see:\n" + "\n".join(lines) + footer
    return reply


def _prescriptions_reply(user, hospital_id: int, _message: str) -> str:
    if get_patient_context(user, hospital_id) is None:
        return _NO_PATIENT_RECORD
    prescriptions = get_patient_prescriptions(user, hospital_id)
    if not prescriptions:
        return "You have no prescriptions on record at this hospital."
    lines = []
    for rx in prescriptions:
        doctor = f" by {_doctor(rx.doctor_name)}" if rx.doctor_name else ""
        names = ", ".join(item.name for item in rx.items) or "no items listed"
        lines.append(f"- {rx.date}{doctor}: {names}")
    return "Your recent prescriptions:\n" + "\n".join(lines)


def _lab_reply(user, hospital_id: int, _message: str) -> str:
    if get_patient_context(user, hospital_id) is None:
        return _NO_PATIENT_RECORD
    reports = get_patient_lab_reports(user, hospital_id)
    if not reports:
        return "You have no lab tests on record at this hospital."
    lines = [f"- {r.test_name} ({r.test_date}): {r.status}" for r in reports]
    return "Your recent lab tests:\n" + "\n".join(lines) + "\nPlease discuss results with your doctor."


def _profile_reply(user, hospital_id: int, _message: str) -> str:
    patient = get_patient_context(user, hospital_id)
    if patient is None:
        return _NO_PATIENT_RECORD
    uhid = f", UHID {patient.uhid}" if patient.uhid else ""
    return f"Your profile: {patient.name}{uhid}."


def _hospital_reply(_user, hospital_id: int, _message: str) -> str:
    hosp = get_hospital_context(hospital_id)
    if hosp is None:
        return "I couldn't load this hospital's details right now. Please contact the front desk."
    parts = [hosp.name]
    address = ", ".join(p for p in (hosp.address, hosp.city, hosp.state) if p)
    if address:
        parts.append(f"Address: {address}")
    if hosp.phone:
        parts.append(f"Phone: {hosp.phone}")
    if hosp.departments:
        parts.append("Departments: " + ", ".join(hosp.departments))
    return "\n".join(parts)


def _no_information_reply(_user, hospital_id: int, _message: str) -> str:
    hosp = get_hospital_context(hospital_id)
    phone = f" on {hosp.phone}" if hosp and hosp.phone else ""
    return f"I don't have information on that. Please ask the front desk{phone}. {_CAN_HELP_WITH}"


def _hospital_question_reply(user, hospital_id: int, message: str) -> str:
    """Hospital details when they answer the question; otherwise say so (e.g. visiting hours)."""
    if _HOSPITAL_FACTS.search(message):
        return _hospital_reply(user, hospital_id, message)
    return _no_information_reply(user, hospital_id, message)


def _cancel_or_reschedule_reply(user, hospital_id: int, message: str) -> str:
    listing = _appointments_reply(user, hospital_id, message)
    return listing + "\nTo cancel or reschedule, open the Appointments page and choose the appointment."


def _greeting_reply(_user, hospital_id: int, _message: str) -> str:
    return f"Hello! Welcome to {_hospital_name(hospital_id)}. {_CAN_HELP_WITH}"


_HANDLERS: dict[str, Callable[[object, int, str], str]] = {
    Intent.BILLING_STATUS: _billing_reply,
    Intent.CHECK_APPOINTMENT: _appointments_reply,
    Intent.CANCEL_APPOINTMENT: _cancel_or_reschedule_reply,
    Intent.RESCHEDULE_APPOINTMENT: _cancel_or_reschedule_reply,
    Intent.BOOK_APPOINTMENT: _doctors_reply(Intent.BOOK_APPOINTMENT),
    Intent.FIND_DOCTOR: _doctors_reply(Intent.FIND_DOCTOR),
    Intent.DOCTOR_AVAILABILITY: _doctors_reply(Intent.DOCTOR_AVAILABILITY),
    Intent.PRESCRIPTION_HISTORY: _prescriptions_reply,
    Intent.LAB_RESULTS: _lab_reply,
    Intent.PATIENT_PROFILE: _profile_reply,
    Intent.HOSPITAL_LOCATION: _hospital_question_reply,
    Intent.HOSPITAL_FAQ: _hospital_question_reply,
    Intent.GENERAL_GREETING: _greeting_reply,
}


def build_data_reply(intent: str, user, hospital_id: int, user_message: str) -> str:
    """Answer from the caller's records, or say plainly that the information is not available."""
    return _HANDLERS.get(intent, _no_information_reply)(user, hospital_id, user_message)
