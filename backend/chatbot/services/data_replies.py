"""
Replies written by Django from hospital records, never by an AI model.

Everything that names an appointment, an amount, a medicine, a test, a doctor
or a patient is answered here, so a model can neither invent one nor receive
one. It also answers general questions when no model is available.
"""
from __future__ import annotations

import logging
import re
from typing import Callable

from rest_framework.exceptions import PermissionDenied

from chatbot.services import data_service as data
from chatbot.services.data_service import RecordQuery
from chatbot.services.intent_service import Intent, extract_doctor_specialization
from chatbot.services.reply_texts import status_text, text

logger = logging.getLogger(__name__)

_PAID_STATUSES = frozenset({"paid", "settled", "closed", "cancelled", "refunded", "void"})

# The hospital facts on record; anything else asked about the hospital is not answered by them.
_HOSPITAL_FACTS = re.compile(
    r"depart|address|locat|where|direct|reach|\bmap\b|contact|phone"
    # "पता" (address) must not match inside "अस्पताल" (hospital).
    r"|विभाग|(?<!्)पता|कहा[ंँ]|फोन|फ़ोन|नंबर|\b(?:vibhag|kaha|pata)",
    re.I,
)
# "my bill" from a staff login means their own patient record, which a staff account does not have.
_OWN_RECORD = re.compile(r"\bmy\b|\bmer[aie]\b|मेर[ाीे]", re.I)
# A primary key no patient has.
_NO_PATIENT = 0
_DOCTOR_INTENTS = frozenset({Intent.BOOK_APPOINTMENT, Intent.FIND_DOCTOR, Intent.DOCTOR_AVAILABILITY})

Reply = Callable[[RecordQuery, str, str], str]


def _doctor(name: str, lang: str) -> str:
    """'Dr. X' whether or not the stored name already starts with 'Dr'."""
    return text(lang, "doctor", name=re.sub(r"^\s*dr\.?\s+", "", name, flags=re.I))


def _doctor_of(row, lang: str) -> str:
    return _doctor(row.doctor.name, lang) if row.doctor else text(lang, "not_recorded")


def _medicines(prescription, lang: str) -> str:
    return ", ".join(item.name for item in prescription.items.all()) or text(lang, "no_items")


def _listing(lang: str, heading: str, lines: list[str], *footer: str) -> str:
    more = [text(lang, "more_in_app", count=data.MAX_ROWS)] if len(lines) >= data.MAX_ROWS else []
    return "\n".join([text(lang, heading), *lines, *more, *footer])


# --- A patient's own records -------------------------------------------------

def _own_appointments(query: RecordQuery, _message: str, lang: str) -> str:
    rows = data.read_appointments(query)
    if not rows:
        return text(lang, "no_appointments")
    return _listing(lang, "appointments", [
        text(
            lang, "appointment_line", date=a.appointment_date, time=str(a.appointment_time)[:5],
            doctor=_doctor_of(a, lang) + (f" ({a.doctor.specialization})" if a.doctor and a.doctor.specialization else ""),
            status=status_text(lang, a.status),
        )
        for a in rows
    ])


def _own_appointment_change(query: RecordQuery, message: str, lang: str) -> str:
    return f"{_own_appointments(query, message, lang)}\n{text(lang, 'change_appointment')}"


def _own_invoices(query: RecordQuery, _message: str, lang: str) -> str:
    rows = data.read_invoices(query)
    if not rows:
        return text(lang, "no_invoices")
    unpaid = sum(1 for invoice in rows if invoice.status.lower() not in _PAID_STATUSES)
    summary = text(lang, "invoices_unpaid", count=unpaid) if unpaid else text(lang, "invoices_paid")
    return "\n".join([summary, *(
        text(lang, "invoice_line", number=i.invoice_number, total=i.total, status=status_text(lang, i.status))
        for i in rows
    )])


def _own_prescriptions(query: RecordQuery, _message: str, lang: str) -> str:
    rows = data.read_prescriptions(query)
    if not rows:
        return text(lang, "no_prescriptions")

    def line(rx) -> str:
        values = {"date": rx.created_at.date(), "medicines": _medicines(rx, lang)}
        if rx.doctor is None:
            return text(lang, "prescription_line", **values)
        return text(lang, "prescription_line_doctor", doctor=_doctor(rx.doctor.name, lang), **values)

    return _listing(lang, "prescriptions", [line(rx) for rx in rows])


def _own_lab_reports(query: RecordQuery, _message: str, lang: str) -> str:
    rows = data.read_lab_tests(query)
    if not rows:
        return text(lang, "no_lab_tests")
    lines = [f"- {test.name} ({test.test_date}): {status_text(lang, test.status)}" for test in rows]
    return _listing(lang, "lab_tests", lines, text(lang, "discuss_results"))


def _own_profile(query: RecordQuery, _message: str, lang: str) -> str:
    patient = query.actor.patient
    uhid = data.uhid_at(patient, query.actor.hospital_id)
    if uhid:
        return text(lang, "profile_uhid", name=patient.name, uhid=uhid)
    return text(lang, "profile", name=patient.name)


# --- Staff worklists, limited by role and care scope --------------------------

def _nothing(query: RecordQuery, lang: str, key: str) -> str:
    """Nothing to show. Says the same for an unknown UHID and for a patient this caller may not open."""
    return text(lang, "patient_not_found" if query.patient_id is not None else key)


def _staff_appointments(query: RecordQuery, _message: str, lang: str) -> str:
    rows = data.read_appointments(query)
    if not rows:
        return _nothing(query, lang, "staff_no_appointments")
    return _listing(lang, "staff_appointments", [
        text(lang, "staff_appointment_line", date=a.appointment_date, time=str(a.appointment_time)[:5],
             patient=a.patient.name, doctor=_doctor_of(a, lang), status=status_text(lang, a.status))
        for a in rows
    ])


def _staff_invoices(query: RecordQuery, _message: str, lang: str) -> str:
    rows = data.read_invoices(query)
    if not rows:
        return _nothing(query, lang, "staff_no_invoices")
    return _listing(lang, "staff_invoices", [
        text(lang, "staff_invoice_line", number=i.invoice_number, patient=i.patient.name, total=i.total,
             status=status_text(lang, i.status))
        for i in rows
    ])


def _staff_prescriptions(query: RecordQuery, _message: str, lang: str) -> str:
    rows = data.read_prescriptions(query)
    if not rows:
        return _nothing(query, lang, "staff_no_prescriptions")
    return _listing(lang, "staff_prescriptions", [
        text(lang, "staff_prescription_line", date=rx.created_at.date(), patient=rx.patient.name,
             medicines=_medicines(rx, lang), status=status_text(lang, rx.status))
        for rx in rows
    ])


# "requests I created", "completed", "finalized": the finished tests count too.
_LAB_HISTORY = re.compile(
    r"\b(?:created|ordered|requested|completed|finali[sz]ed|released|verified|all|history|done)\b", re.I)


def _staff_lab_tests(query: RecordQuery, message: str, lang: str) -> str:
    rows = data.read_lab_tests(query, include_closed=bool(_LAB_HISTORY.search(message)))
    if not rows:
        return _nothing(query, lang, "staff_no_lab_tests")
    return _listing(lang, "staff_lab_tests", [
        text(lang, "staff_lab_line", date=t.test_date, patient=t.patient.name, test=t.name,
             status=status_text(lang, t.status))
        for t in rows
    ], text(lang, "staff_lab_footer"))


def _staff_patient(query: RecordQuery, _message: str, lang: str) -> str:
    if query.patient_id is None:
        return text(lang, "ask_for_uhid")
    patient = data.read_patient(query)
    if patient is None:
        return text(lang, "patient_not_found")
    missing = text(lang, "not_recorded")
    return text(
        lang, "staff_patient", name=patient.name, uhid=data.uhid_at(patient, query.actor.hospital_id) or missing,
        age=missing if patient.age is None else patient.age, gender=patient.gender or missing,
    )


def _staff_low_stock(query: RecordQuery, _message: str, lang: str) -> str:
    rows = data.read_low_stock(query)
    if not rows:
        return text(lang, "no_low_stock")
    return _listing(lang, "low_stock", [
        text(lang, "low_stock_line", name=m.name, quantity=m.quantity, reorder=m.reorder_level) for m in rows
    ])


def _when(moment) -> str:
    from django.utils import timezone

    return timezone.localtime(moment).strftime("%d %b %H:%M")


def _staff_care_tasks(query: RecordQuery, _message: str, lang: str) -> str:
    rows = data.read_care_tasks(query)
    if not rows:
        return _nothing(query, lang, "staff_no_care_tasks")
    return _listing(lang, "staff_care_tasks", [
        text(lang, "staff_care_task_line", when=_when(t.scheduled_at), patient=t.patient.name, task=t.task_type,
             priority=status_text(lang, t.priority), status=status_text(lang, t.status))
        for t in rows
    ])


def _staff_queue(query: RecordQuery, _message: str, lang: str) -> str:
    rows = data.read_queue(query)
    if not rows:
        return _nothing(query, lang, "staff_no_queue")
    return _listing(lang, "staff_queue", [
        text(lang, "staff_queue_line", token=t.token_number, patient=t.patient.name, doctor=_doctor_of(t, lang),
             status=status_text(lang, t.status))
        for t in rows
    ])


def _staff_my_patients(query: RecordQuery, _message: str, lang: str) -> str:
    rows = data.read_assignments(query)
    if not rows:
        return _nothing(query, lang, "staff_no_my_patients")
    return _listing(lang, "staff_my_patients", [
        text(lang, "staff_my_patient_line", patient=a.patient.name, shift=a.shift) for a in rows
    ])


def _readings(vital, lang: str) -> str:
    parts = []
    if vital.systolic_bp and vital.diastolic_bp:
        parts.append(text(lang, "vital_bp", value=f"{vital.systolic_bp}/{vital.diastolic_bp}"))
    for field, key in (("heart_rate", "vital_pulse"), ("temperature", "vital_temp"), ("spo2", "vital_spo2"),
                       ("respiratory_rate", "vital_rr"), ("blood_sugar", "vital_sugar")):
        value = getattr(vital, field)
        if value is not None:
            parts.append(text(lang, key, value=value))
    return ", ".join(parts) or text(lang, "not_recorded")


def _ward_readings(vitals: dict, lang: str) -> str:
    """Ward readings as the nurse entered them; a temperature always carries its unit."""
    parts = []
    if vitals.get("bp"):
        parts.append(text(lang, "vital_bp", value=vitals["bp"]))
    if vitals.get("pulse"):
        parts.append(text(lang, "vital_pulse", value=vitals["pulse"]))
    if vitals.get("temperature"):
        unit = vitals.get("temperature_unit") or "C"
        parts.append(text(lang, "vital_temp_unit", value=vitals["temperature"], unit=unit))
    if vitals.get("spo2"):
        parts.append(text(lang, "vital_spo2", value=vitals["spo2"]))
    if vitals.get("respiratory_rate"):
        parts.append(text(lang, "vital_rr", value=vitals["respiratory_rate"]))
    return ", ".join(parts) or text(lang, "not_recorded")


def _vitals_entries(query: RecordQuery, lang: str) -> list[tuple]:
    """(moment, patient name, readings) from visit readings and ward readings, newest first."""
    entries = [(v.recorded_at, v.visit.patient.name, _readings(v, lang)) for v in data.read_vitals(query)]
    try:
        entries += [(a.assessed_at, a.patient.name, _ward_readings(a.vitals, lang)) for a in data.read_ward_vitals(query)]
    except PermissionDenied:
        # A role that may read visit readings but not the nursing record (a doctor sees both).
        pass
    return sorted(entries, key=lambda entry: entry[0], reverse=True)[:data.MAX_ROWS]


def _staff_vitals(query: RecordQuery, _message: str, lang: str) -> str:
    entries = _vitals_entries(query, lang)
    if query.patient_id is None:
        # No patient named: the latest readings among the patients this caller may open.
        if not entries:
            return text(lang, "staff_no_vitals_scope")
        return _listing(lang, "staff_vitals_recent", [
            text(lang, "staff_vitals_recent_line", patient=patient, when=_when(moment), readings=readings)
            for moment, patient, readings in entries
        ])
    if not entries:
        return _nothing(query, lang, "staff_no_vitals")
    return _listing(lang, "staff_vitals", [
        text(lang, "staff_vitals_line", when=_when(moment), readings=readings) for moment, _patient, readings in entries
    ])


def _staff_blood_requests(query: RecordQuery, _message: str, lang: str) -> str:
    rows = data.read_blood_requests(query)
    if not rows:
        return text(lang, "no_blood_requests")
    return _listing(lang, "blood_requests", [
        text(lang, "blood_request_line", patient=r.patient.name, units=r.units, group=r.blood_group,
             component=r.component, status=status_text(lang, r.status))
        for r in rows
    ])


def _staff_blood_inventory(query: RecordQuery, _message: str, lang: str) -> str:
    rows = data.read_blood_inventory(query)
    if not rows:
        return text(lang, "no_blood_stock")
    return _listing(lang, "blood_inventory", [
        text(lang, "blood_inventory_line", group=i.blood_group, component=i.component, units=i.units) for i in rows
    ])


# --- Public hospital information ----------------------------------------------

def _doctors(intent: str, query: RecordQuery, message: str, lang: str) -> str:
    specialization = extract_doctor_specialization(message)
    doctors = data.get_doctors(
        query.actor.hospital_id, specialization=specialization,
        available_only=intent == Intent.DOCTOR_AVAILABILITY,
    )
    if not doctors:
        if specialization:
            return text(lang, "no_doctors_for", specialization=specialization)
        return text(lang, "no_doctors")
    lines = []
    for doctor in doctors:
        department = doctor.department.name if doctor.department else ""
        suffix = f", {department}" if department and department != doctor.specialization else ""
        lines.append(f"- {_doctor(doctor.name, lang)} ({doctor.specialization}){suffix}")
    footer = [text(lang, "how_to_book")] if intent == Intent.BOOK_APPOINTMENT else []
    return "\n".join([text(lang, "doctors"), *lines, *footer])


def _can_help_with(query: RecordQuery, lang: str) -> str:
    return text(lang, "staff_can_help_with" if query.actor.is_staff else "can_help_with")


def _hospital(query: RecordQuery, message: str, lang: str) -> str:
    """Hospital details when they answer the question; otherwise say so (e.g. visiting hours)."""
    if not _HOSPITAL_FACTS.search(message):
        return _no_information(query, message, lang)
    info = data.get_hospital_info(query.actor.hospital_id)
    if info is None:
        return text(lang, "no_hospital_details")
    return "\n".join([
        info.name,
        *([text(lang, "address", address=info.address)] if info.address else []),
        *([text(lang, "phone", phone=info.phone)] if info.phone else []),
        *([text(lang, "departments", departments=", ".join(info.departments))] if info.departments else []),
    ])


def _no_information(query: RecordQuery, _message: str, lang: str) -> str:
    info = data.get_hospital_info(query.actor.hospital_id)
    if info and info.phone:
        answer = text(lang, "no_information_phone", phone=info.phone)
    else:
        answer = text(lang, "no_information")
    return f"{answer} {_can_help_with(query, lang)}"


def _greeting(query: RecordQuery, _message: str, lang: str) -> str:
    info = data.get_hospital_info(query.actor.hospital_id)
    hospital = info.name if info else text(lang, "the_hospital")
    return f"{text(lang, 'greeting', hospital=hospital)} {_can_help_with(query, lang)}"


_PATIENT_HANDLERS: dict[str, Reply] = {
    Intent.BILLING_STATUS: _own_invoices,
    Intent.CHECK_APPOINTMENT: _own_appointments,
    Intent.CANCEL_APPOINTMENT: _own_appointment_change,
    Intent.RESCHEDULE_APPOINTMENT: _own_appointment_change,
    Intent.PRESCRIPTION_HISTORY: _own_prescriptions,
    Intent.LAB_RESULTS: _own_lab_reports,
    Intent.PATIENT_PROFILE: _own_profile,
}
_STAFF_HANDLERS: dict[str, Reply] = {
    Intent.BILLING_STATUS: _staff_invoices,
    Intent.CHECK_APPOINTMENT: _staff_appointments,
    Intent.CANCEL_APPOINTMENT: _staff_appointments,
    Intent.RESCHEDULE_APPOINTMENT: _staff_appointments,
    Intent.PRESCRIPTION_HISTORY: _staff_prescriptions,
    Intent.LAB_RESULTS: _staff_lab_tests,
    Intent.PATIENT_PROFILE: _staff_patient,
    Intent.MEDICINE_STOCK: _staff_low_stock,
    Intent.CARE_TASKS: _staff_care_tasks,
    Intent.QUEUE_STATUS: _staff_queue,
    Intent.MY_PATIENTS: _staff_my_patients,
    Intent.VITALS: _staff_vitals,
    Intent.BLOOD_REQUESTS: _staff_blood_requests,
    Intent.BLOOD_INVENTORY: _staff_blood_inventory,
}
_GENERAL_HANDLERS: dict[str, Reply] = {
    Intent.HOSPITAL_LOCATION: _hospital,
    Intent.HOSPITAL_FAQ: _hospital,
    Intent.GENERAL_GREETING: _greeting,
}
RECORD_INTENTS = frozenset(_PATIENT_HANDLERS) | frozenset(_STAFF_HANDLERS)
# Own-record questions: "my bill", not "my appointments today" (a doctor's own list).
_PERSONAL_INTENTS = frozenset({
    Intent.BILLING_STATUS, Intent.PRESCRIPTION_HISTORY, Intent.LAB_RESULTS, Intent.PATIENT_PROFILE,
})


def needs_records(intent: str, message: str) -> bool:
    """Whether Django must write the reply itself, so no model is called."""
    if intent in RECORD_INTENTS or intent in _DOCTOR_INTENTS or intent == Intent.HOSPITAL_LOCATION:
        return True
    # A patient named in any other question still makes it a question about records.
    return bool(data.uhids_in(message)) or (
        intent == Intent.HOSPITAL_FAQ and bool(_HOSPITAL_FACTS.search(message))
    )


def _staff_record_reply(intent: str, query: RecordQuery, message: str, lang: str) -> str:
    if data.uhids_in(message):
        # An unknown UHID still goes through the same permission check and query, so the
        # reply never reveals whether a patient the caller may not open exists.
        patient_id = data.patient_id_for_uhid(query.actor.hospital_id, message) or _NO_PATIENT
        query = RecordQuery(query.actor, query.meta, patient_id)
    elif intent in _PERSONAL_INTENTS and _OWN_RECORD.search(message):
        return text(lang, "no_patient_record")
    if intent == Intent.MEDICINE_STOCK:
        query = RecordQuery(query.actor, query.meta)
    return _STAFF_HANDLERS[intent](query, message, lang)


def build_data_reply(intent: str, query: RecordQuery, message: str, lang: str) -> str:
    """The reply from hospital data. Never raises: a refusal or a failure is said plainly."""
    try:
        if intent in _DOCTOR_INTENTS:
            return _doctors(intent, query, message, lang)
        if query.actor.is_staff and intent in _STAFF_HANDLERS:
            return _staff_record_reply(intent, query, message, lang)
        if not query.actor.is_staff and intent in _PATIENT_HANDLERS:
            return _PATIENT_HANDLERS[intent](query, message, lang)
        return _GENERAL_HANDLERS.get(intent, _no_information)(query, message, lang)
    except PermissionDenied:
        return text(lang, "not_permitted")
    except Exception:
        logger.exception("chatbot: data reply failed (intent %s, hospital %s)", intent, query.actor.hospital_id)
        return text(lang, "data_error")
