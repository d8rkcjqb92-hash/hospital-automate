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
from chatbot.services.reply_texts import ENGLISH, status_text, text

_PAID_STATUSES = frozenset({"paid", "settled", "closed", "cancelled", "refunded", "void"})

# "पता" (address) must not match inside "अस्पताल" (hospital).
# The hospital facts on record; anything else asked about the hospital is not answered by them.
_HOSPITAL_FACTS = re.compile(
    r"depart|service|facilit|address|locat|where|direct|reach|\bmap\b|contact|phone|emerg"
    r"|विभाग|सुविधा|(?<!्)पता|कहा[ंँ]|फोन|फ़ोन|नंबर|\b(?:vibhag|suvidha|kaha|pata)",
    re.I,
)

Reply = Callable[[object, int, str, str], str]


def _doctor(name: str, lang: str) -> str:
    """'Dr. X' whether or not the stored name already starts with 'Dr'."""
    bare = re.sub(r"^\s*dr\.?\s+", "", name, flags=re.I)
    return text(lang, "doctor", name=bare)


def _billing_reply(user, hospital_id: int, _message: str, lang: str) -> str:
    if get_patient_context(user, hospital_id) is None:
        return text(lang, "no_patient_record")
    invoices = get_patient_billing(user, hospital_id)
    if not invoices:
        return text(lang, "no_invoices")
    unpaid = [inv for inv in invoices if inv.status.lower() not in _PAID_STATUSES]
    summary = text(lang, "invoices_unpaid", count=len(unpaid)) if unpaid else text(lang, "invoices_paid")
    lines = [
        text(lang, "invoice_line", number=inv.invoice_number, total=inv.total, status=status_text(lang, inv.status))
        for inv in invoices
    ]
    return "\n".join([summary, *lines])


def _appointments_reply(user, hospital_id: int, _message: str, lang: str) -> str:
    if get_patient_context(user, hospital_id) is None:
        return text(lang, "no_patient_record")
    appointments = get_patient_appointments(user, hospital_id, upcoming_only=True)
    if not appointments:
        return text(lang, "no_appointments")
    lines = [
        text(
            lang,
            "appointment_line",
            date=a.date,
            time=a.time[:5],
            doctor=_doctor(a.doctor_name, lang) + (f" ({a.specialization})" if a.specialization else ""),
            status=status_text(lang, a.status),
        )
        for a in appointments
    ]
    return "\n".join([text(lang, "appointments"), *lines])


def _doctors_reply(intent: str) -> Reply:
    def reply(_user, hospital_id: int, message: str, lang: str) -> str:
        spec = extract_doctor_specialization(message)
        doctors = get_doctors(
            hospital_id,
            specialization_filter=spec,
            available_only=(intent == Intent.DOCTOR_AVAILABILITY),
        )
        if not doctors:
            return text(lang, "no_doctors_for", specialization=spec) if spec else text(lang, "no_doctors")
        lines = [
            f"- {_doctor(d.name, lang)} ({d.specialization})"
            + (f", {d.department}" if d.department and d.department != d.specialization else "")
            for d in doctors
        ]
        footer = [text(lang, "how_to_book")] if intent == Intent.BOOK_APPOINTMENT else []
        return "\n".join([text(lang, "doctors"), *lines, *footer])
    return reply


def _prescription_line(rx, lang: str) -> str:
    medicines = ", ".join(item.name for item in rx.items) or text(lang, "no_items")
    if not rx.doctor_name:
        return text(lang, "prescription_line", date=rx.date, medicines=medicines)
    return text(
        lang, "prescription_line_doctor", date=rx.date, doctor=_doctor(rx.doctor_name, lang), medicines=medicines
    )


def _prescriptions_reply(user, hospital_id: int, _message: str, lang: str) -> str:
    if get_patient_context(user, hospital_id) is None:
        return text(lang, "no_patient_record")
    prescriptions = get_patient_prescriptions(user, hospital_id)
    if not prescriptions:
        return text(lang, "no_prescriptions")
    return "\n".join([text(lang, "prescriptions"), *(_prescription_line(rx, lang) for rx in prescriptions)])


def _lab_reply(user, hospital_id: int, _message: str, lang: str) -> str:
    if get_patient_context(user, hospital_id) is None:
        return text(lang, "no_patient_record")
    reports = get_patient_lab_reports(user, hospital_id)
    if not reports:
        return text(lang, "no_lab_tests")
    lines = [f"- {r.test_name} ({r.test_date}): {status_text(lang, r.status)}" for r in reports]
    return "\n".join([text(lang, "lab_tests"), *lines, text(lang, "discuss_results")])


def _profile_reply(user, hospital_id: int, _message: str, lang: str) -> str:
    patient = get_patient_context(user, hospital_id)
    if patient is None:
        return text(lang, "no_patient_record")
    if patient.uhid:
        return text(lang, "profile_uhid", name=patient.name, uhid=patient.uhid)
    return text(lang, "profile", name=patient.name)


def _hospital_reply(_user, hospital_id: int, _message: str, lang: str) -> str:
    hosp = get_hospital_context(hospital_id)
    if hosp is None:
        return text(lang, "no_hospital_details")
    parts = [hosp.name]
    address = ", ".join(p for p in (hosp.address, hosp.city, hosp.state) if p)
    if address:
        parts.append(text(lang, "address", address=address))
    if hosp.phone:
        parts.append(text(lang, "phone", phone=hosp.phone))
    if hosp.departments:
        parts.append(text(lang, "departments", departments=", ".join(hosp.departments)))
    return "\n".join(parts)


def _no_information_reply(_user, hospital_id: int, _message: str, lang: str) -> str:
    hosp = get_hospital_context(hospital_id)
    if hosp and hosp.phone:
        answer = text(lang, "no_information_phone", phone=hosp.phone)
    else:
        answer = text(lang, "no_information")
    return f"{answer} {text(lang, 'can_help_with')}"


def _hospital_question_reply(user, hospital_id: int, message: str, lang: str) -> str:
    """Hospital details when they answer the question; otherwise say so (e.g. visiting hours)."""
    if _HOSPITAL_FACTS.search(message):
        return _hospital_reply(user, hospital_id, message, lang)
    return _no_information_reply(user, hospital_id, message, lang)


def _cancel_or_reschedule_reply(user, hospital_id: int, message: str, lang: str) -> str:
    listing = _appointments_reply(user, hospital_id, message, lang)
    return f"{listing}\n{text(lang, 'change_appointment')}"


def _greeting_reply(_user, hospital_id: int, _message: str, lang: str) -> str:
    hosp = get_hospital_context(hospital_id)
    hospital = hosp.name if hosp else text(lang, "the_hospital")
    return f"{text(lang, 'greeting', hospital=hospital)} {text(lang, 'can_help_with')}"


_HANDLERS: dict[str, Reply] = {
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


def build_data_reply(intent: str, user, hospital_id: int, user_message: str, language: str = ENGLISH) -> str:
    """Answer from the caller's records, or say plainly that the information is not available."""
    return _HANDLERS.get(intent, _no_information_reply)(user, hospital_id, user_message, language)
