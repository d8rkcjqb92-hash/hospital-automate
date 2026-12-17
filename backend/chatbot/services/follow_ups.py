"""Suggested next questions. Staff are only offered what their role can open."""
from __future__ import annotations

from chatbot.services.access import ChatActor
from chatbot.services.intent_service import Intent
from chatbot.services.reply_texts import question_text

MAX_SUGGESTIONS = 4

_APPOINTMENTS = "What are my upcoming appointments?"
_DEFAULT = ["Book an appointment", "Show available doctors"]

PATIENT_FOLLOW_UPS: dict[str, list[str]] = {
    # No distraction from calling for help.
    Intent.EMERGENCY: [],
    Intent.SELF_HARM: [],
    Intent.MEDICAL_ADVICE: ["Book an appointment with a doctor", "Show me available doctors", _APPOINTMENTS],
    Intent.GENERAL_GREETING: [
        "Book an appointment", "Show my upcoming appointments", "Show available doctors", "What is my latest bill?",
    ],
    Intent.BOOK_APPOINTMENT: ["Show available slots", _APPOINTMENTS, "Show doctors by specialization"],
    Intent.CHECK_APPOINTMENT: ["Cancel an appointment", "Reschedule my appointment", "Book a new appointment"],
    Intent.CANCEL_APPOINTMENT: ["Book a new appointment", "Show upcoming appointments"],
    Intent.RESCHEDULE_APPOINTMENT: ["Show available slots", _APPOINTMENTS],
    Intent.FIND_DOCTOR: [
        "Book an appointment with this doctor", "Show available slots", "Find a doctor by specialization",
    ],
    Intent.DOCTOR_AVAILABILITY: ["Book an appointment", "Show all available doctors"],
    Intent.BILLING_STATUS: ["Show my prescriptions", "Show my lab reports", _APPOINTMENTS],
    Intent.PRESCRIPTION_HISTORY: ["Show my lab reports", _APPOINTMENTS, "What is my outstanding bill?"],
    Intent.LAB_RESULTS: ["Show my prescriptions", _APPOINTMENTS, "What is my outstanding bill?"],
    Intent.PATIENT_PROFILE: [
        "Show my upcoming appointments", "Show my bills", "Show my prescriptions", "Show my lab reports",
    ],
    Intent.HOSPITAL_LOCATION: [
        "What departments does the hospital have?", "Show available doctors", "Book an appointment",
    ],
}

# (permission from users/role_permissions.py, question)
STAFF_QUESTIONS = (
    ("Appointments.View", "Show today's appointments"),
    ("Laboratory.View", "Show pending lab tests"),
    ("Billing.View", "Show unpaid invoices"),
    ("Prescriptions.View", "Show prescriptions waiting to be dispensed"),
    ("Pharmacy.View", "Show medicines low in stock"),
)


def suggest(actor: ChatActor, intent: str, language: str) -> list[str]:
    if actor.is_staff:
        if intent in (Intent.EMERGENCY, Intent.SELF_HARM):
            return []
        questions = [question for permission, question in STAFF_QUESTIONS if actor.may(permission)]
        questions = (questions or ["Show available doctors"])[:MAX_SUGGESTIONS]
    else:
        questions = PATIENT_FOLLOW_UPS.get(intent, _DEFAULT)
    return [question_text(language, question) for question in questions]
