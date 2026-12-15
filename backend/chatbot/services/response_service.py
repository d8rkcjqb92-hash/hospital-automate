"""
Orchestrates the full chatbot response pipeline:
  1. Classify intent
  2. Fetch relevant DB context (hospital-scoped, patient-scoped)
  3. Build system prompt with context + safety guardrails
  4. Call LLM
  5. Persist messages
"""
from __future__ import annotations

import logging
from typing import Optional

from django.contrib.auth import get_user_model

from chatbot.models import ChatConversation, ChatMessage
from chatbot.services.data_service import (
    get_hospital_context,
    get_patient_appointments,
    get_patient_billing,
    get_patient_context,
    get_patient_prescriptions,
    get_patient_lab_reports,
    get_staff_context,
    get_doctors,
    user_belongs_to_hospital,
)
from chatbot.services.fallback_service import build_data_reply
from chatbot.services.intent_service import Intent, classify, extract_doctor_specialization
from chatbot.services.llm_service import call_llm
from chatbot.services.reply_texts import ENGLISH, HINDI, question_text, reply_language, text
from users.permissions import get_linked_patient

logger = logging.getLogger(__name__)
User = get_user_model()

# Added to the prompt when the app is in Hindi; otherwise the model mirrors the user's language.
_HINDI_INSTRUCTION = (
    "Reply only in Hindi (Devanagari script), even if the user writes in English. "
    "Keep names of people, medicines, tests and departments exactly as given above."
)

_SYSTEM_PROMPT_TEMPLATE = """\
You are a helpful AI assistant for {hospital_name}. You help patients and staff with:
- Appointment booking, tracking, cancellation, and rescheduling
- Finding available doctors and specialists
- Hospital location, contact details, and department information
- Patient profile, billing status, prescriptions, and lab reports
- General hospital FAQs

STRICT SAFETY RULES (you must follow these always):
1. Never provide medical diagnoses, treatment plans, prescriptions, or clinical advice.
2. Never reveal information about other patients.
3. Never bypass the hospital's data isolation — answer only about {hospital_name}.
4. When the user asks for medical advice, politely redirect them to book a doctor consultation.
5. Keep replies concise and friendly (2–4 sentences unless more detail is explicitly requested).

HOSPITAL CONTEXT:
Name: {hospital_name}
Address: {hospital_address}
Phone: {hospital_phone}
Departments: {departments}

{staff_section}{patient_section}

{appointments_section}

{doctors_section}

{billing_section}

{prescriptions_section}

{lab_section}

Respond in the same language the user writes in. Be warm, professional, and helpful.
"""


def _format_appointments(appointments: list) -> str:
    if not appointments:
        return ""
    lines = ["PATIENT APPOINTMENTS:"]
    for a in appointments:
        lines.append(f"  - {a.date} {a.time} | Dr. {a.doctor_name} ({a.specialization}) | Status: {a.status}")
    return "\n".join(lines)


def _format_doctors(doctors: list) -> str:
    if not doctors:
        return ""
    lines = ["AVAILABLE DOCTORS:"]
    for d in doctors:
        avail = f" | Availability: {d.availability}" if d.availability else ""
        lines.append(f"  - Dr. {d.name} ({d.specialization}) | Dept: {d.department}{avail}")
    return "\n".join(lines)


def _format_billing(invoices: list) -> str:
    if not invoices:
        return ""
    lines = ["RECENT INVOICES:"]
    for inv in invoices:
        lines.append(f"  - Invoice #{inv.invoice_number} | Total: {inv.total} | Status: {inv.status}")
    return "\n".join(lines)


def _format_prescriptions(prescriptions: list) -> str:
    if not prescriptions:
        return ""
    lines = ["RECENT PRESCRIPTIONS:"]
    for rx in prescriptions:
        doc_info = f" | Dr. {rx.doctor_name}" if rx.doctor_name else ""
        lines.append(f"  - {rx.date}{doc_info} | Status: {rx.status}")
        for item in rx.items:
            detail = f"{item.dosage}" if item.dosage else ""
            if item.frequency:
                detail = f"{detail}, {item.frequency}" if detail else item.frequency
            lines.append(f"      • {item.name}" + (f" ({detail})" if detail else ""))
    return "\n".join(lines)


def _format_lab_reports(reports: list) -> str:
    if not reports:
        return ""
    lines = ["RECENT LAB REPORTS:"]
    for rep in reports:
        result_info = f" | Result: {rep.result}" if rep.result else ""
        lines.append(f"  - {rep.test_name} | Date: {rep.test_date} | Status: {rep.status}{result_info}")
    return "\n".join(lines)


def _build_system_prompt(
    hospital_id: int,
    user: User,
    intent: str,
) -> str:
    hosp = get_hospital_context(hospital_id)
    hospital_name = hosp.name if hosp else f"Hospital #{hospital_id}"
    hospital_address = f"{hosp.address}, {hosp.city}, {hosp.state}" if hosp and hosp.city else (hosp.address if hosp else "")
    hospital_phone = hosp.phone if hosp else ""
    departments = ", ".join(hosp.departments) if hosp and hosp.departments else "various departments"

    # Staff context (injected when user is a staff member, not a patient)
    staff_section = ""
    staff = get_staff_context(user, hospital_id)
    if staff:
        staff_section = f"STAFF MEMBER: {staff.name} | Role: {staff.role}\n\n"

    patient = get_patient_context(user, hospital_id)
    patient_section = ""
    if patient:
        patient_section = (
            f"PATIENT PROFILE:\n  Name: {patient.name}\n  UHID: {patient.uhid}"
        )

    appointments_section = ""
    billing_section = ""
    prescriptions_section = ""
    lab_section = ""

    if patient and intent in (
        Intent.CHECK_APPOINTMENT,
        Intent.CANCEL_APPOINTMENT,
        Intent.RESCHEDULE_APPOINTMENT,
        Intent.BOOK_APPOINTMENT,
        Intent.PATIENT_PROFILE,
    ):
        appointments = get_patient_appointments(user, hospital_id, upcoming_only=True)
        appointments_section = _format_appointments(appointments)

    if patient and intent == Intent.BILLING_STATUS:
        invoices = get_patient_billing(user, hospital_id)
        billing_section = _format_billing(invoices)

    if patient and intent in (Intent.PRESCRIPTION_HISTORY, Intent.PATIENT_PROFILE):
        prescriptions = get_patient_prescriptions(user, hospital_id)
        prescriptions_section = _format_prescriptions(prescriptions)

    if patient and intent in (Intent.LAB_RESULTS, Intent.PATIENT_PROFILE):
        lab_reports = get_patient_lab_reports(user, hospital_id)
        lab_section = _format_lab_reports(lab_reports)

    # doctors_section placeholder — populated later in generate_reply
    doctors_section = ""

    return _SYSTEM_PROMPT_TEMPLATE.format(
        hospital_name=hospital_name,
        hospital_address=hospital_address,
        hospital_phone=hospital_phone,
        departments=departments,
        staff_section=staff_section,
        patient_section=patient_section,
        appointments_section=appointments_section,
        doctors_section=doctors_section,
        billing_section=billing_section,
        prescriptions_section=prescriptions_section,
        lab_section=lab_section,
    ).strip()


def _get_or_create_conversation(
    user: User,
    hospital_id: int,
    conversation_id: Optional[str],
) -> ChatConversation:
    if conversation_id:
        try:
            return ChatConversation.objects.get(
                id=conversation_id,
                user=user,
                hospital_id=hospital_id,
                is_active=True,
            )
        except ChatConversation.DoesNotExist:
            pass
    return ChatConversation.objects.create(user=user, hospital_id=hospital_id)


def _load_history(conversation: ChatConversation) -> list[dict]:
    """Return the last 20 messages as OpenAI-style role/content dicts."""
    msgs = conversation.messages.order_by("-created_at")[:20]
    return [{"role": m.role, "content": m.content} for m in reversed(msgs)]


def generate_reply(
    user: User,
    hospital_id: int,
    user_message: str,
    conversation_id: Optional[str] = None,
    language: str = ENGLISH,
) -> dict:
    """
    Full pipeline: classify → fetch context → prompt → LLM → persist → return.
    Returns a dict with keys: reply, conversation_id, intent.
    `language` is the one selected in the app ("en" or "hi").
    """
    lang = reply_language(language, user_message)

    # Verify hospital access
    if not user_belongs_to_hospital(user, hospital_id):
        return {
            "reply": text(lang, "no_access"),
            "conversation_id": None,
            "intent": Intent.UNKNOWN,
            "suggested_questions": [],
        }

    classification = classify(user_message)
    intent = classification.intent

    # Medical safety guardrail — no LLM call needed
    if intent == Intent.MEDICAL_ADVICE:
        conversation = _get_or_create_conversation(user, hospital_id, conversation_id)
        guardrail = text(lang, "medical_guardrail")
        _persist_turn(conversation, user_message, guardrail, intent, provider="guardrail")
        return {
            "reply": guardrail,
            "conversation_id": str(conversation.id),
            "intent": intent,
            "suggested_questions": _suggest_follow_ups(intent, lang),
        }

    conversation = _get_or_create_conversation(user, hospital_id, conversation_id)
    history = _load_history(conversation)

    # Build system prompt, potentially enriching doctors section now
    system_prompt = _build_system_prompt(hospital_id, user, intent)

    # Inject doctor listing into system prompt if relevant
    if intent in (Intent.FIND_DOCTOR, Intent.DOCTOR_AVAILABILITY, Intent.BOOK_APPOINTMENT):
        spec = extract_doctor_specialization(user_message)
        doctors = get_doctors(hospital_id, specialization_filter=spec, available_only=(intent == Intent.DOCTOR_AVAILABILITY))
        doctors_section = _format_doctors(doctors)
        if doctors_section:
            system_prompt = system_prompt + "\n\n" + doctors_section

    if lang == HINDI:
        system_prompt = f"{system_prompt}\n\n{_HINDI_INSTRUCTION}"

    llm_reply = call_llm(system_prompt, history, user_message)
    reply_text, provider = llm_reply.text, llm_reply.provider
    if llm_reply.is_fallback:
        # No model answered: reply from the caller's own records instead of an error.
        reply_text = build_data_reply(intent, user, hospital_id, user_message, lang)
        provider = "data"
    _persist_turn(
        conversation,
        user_message,
        reply_text,
        intent,
        provider=provider,
        model=llm_reply.model,
        latency_ms=llm_reply.latency_ms,
    )

    return {
        "reply": reply_text,
        "conversation_id": str(conversation.id),
        "intent": intent,
        "suggested_questions": _suggest_follow_ups(intent, lang),
    }


_FOLLOW_UP_MAP: dict[str, list[str]] = {
    Intent.MEDICAL_ADVICE: [
        "Book an appointment with a doctor",
        "Show me available doctors",
        "What are my upcoming appointments?",
    ],
    Intent.GENERAL_GREETING: [
        "Book an appointment",
        "Show my upcoming appointments",
        "Show available doctors",
        "What is my latest bill?",
    ],
    Intent.BOOK_APPOINTMENT: [
        "Show available slots",
        "What are my upcoming appointments?",
        "Show doctors by specialization",
    ],
    Intent.CHECK_APPOINTMENT: [
        "Cancel an appointment",
        "Reschedule my appointment",
        "Book a new appointment",
    ],
    Intent.CANCEL_APPOINTMENT: [
        "Book a new appointment",
        "Show upcoming appointments",
    ],
    Intent.RESCHEDULE_APPOINTMENT: [
        "Show available slots",
        "What are my upcoming appointments?",
    ],
    Intent.FIND_DOCTOR: [
        "Book an appointment with this doctor",
        "Show available slots",
        "Find a doctor by specialization",
    ],
    Intent.DOCTOR_AVAILABILITY: [
        "Book an appointment",
        "Show all available doctors",
    ],
    Intent.BILLING_STATUS: [
        "Show my prescriptions",
        "Show my lab reports",
        "What are my upcoming appointments?",
    ],
    Intent.PRESCRIPTION_HISTORY: [
        "Show my lab reports",
        "What are my upcoming appointments?",
        "What is my outstanding bill?",
    ],
    Intent.LAB_RESULTS: [
        "Show my prescriptions",
        "What are my upcoming appointments?",
        "What is my outstanding bill?",
    ],
    Intent.PATIENT_PROFILE: [
        "Show my upcoming appointments",
        "Show my bills",
        "Show my prescriptions",
        "Show my lab reports",
    ],
    Intent.HOSPITAL_LOCATION: [
        "What departments does the hospital have?",
        "Show available doctors",
        "Book an appointment",
    ],
}


def _suggest_follow_ups(intent: str, language: str = ENGLISH) -> list[str]:
    questions = _FOLLOW_UP_MAP.get(intent, ["Book an appointment", "Show available doctors"])
    return [question_text(language, question) for question in questions]


def _persist_turn(
    conversation: ChatConversation,
    user_message: str,
    assistant_reply: str,
    intent: str,
    provider: str = "",
    model: str = "",
    latency_ms: int = 0,
) -> None:
    ChatMessage.objects.create(
        conversation=conversation,
        role=ChatMessage.Role.USER,
        content=user_message,
        intent=intent,
    )
    ChatMessage.objects.create(
        conversation=conversation,
        role=ChatMessage.Role.ASSISTANT,
        content=assistant_reply,
        provider=provider,
        provider_model=model,
        latency_ms=latency_ms or None,
    )
    # Keep updated_at current so conversations sort by recent activity.
    conversation.save(update_fields=["updated_at"])
