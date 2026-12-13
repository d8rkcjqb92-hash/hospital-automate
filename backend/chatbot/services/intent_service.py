"""
Keyword-based intent classifier.  No extra LLM call — just pattern matching,
which keeps latency low and cost zero.
"""
import re
from dataclasses import dataclass, field
from typing import Optional


class Intent:
    GENERAL_GREETING = "GENERAL_GREETING"
    BOOK_APPOINTMENT = "BOOK_APPOINTMENT"
    CHECK_APPOINTMENT = "CHECK_APPOINTMENT"
    CANCEL_APPOINTMENT = "CANCEL_APPOINTMENT"
    RESCHEDULE_APPOINTMENT = "RESCHEDULE_APPOINTMENT"
    DOCTOR_AVAILABILITY = "DOCTOR_AVAILABILITY"
    FIND_DOCTOR = "FIND_DOCTOR"
    HOSPITAL_LOCATION = "HOSPITAL_LOCATION"
    PATIENT_PROFILE = "PATIENT_PROFILE"
    BILLING_STATUS = "BILLING_STATUS"
    PRESCRIPTION_HISTORY = "PRESCRIPTION_HISTORY"
    LAB_RESULTS = "LAB_RESULTS"
    MEDICAL_ADVICE = "MEDICAL_ADVICE"  # guardrail fires for this
    HOSPITAL_FAQ = "HOSPITAL_FAQ"
    UNKNOWN = "UNKNOWN"


# (pattern, intent) evaluated in priority order.
# Use prefix patterns (no trailing \b) so "diagnose", "symptoms", "doctors" etc. all match.
_RULES: list[tuple[re.Pattern, str]] = [
    # Prescription/lab record retrieval — before MEDICAL_ADVICE so "my prescriptions" / "my lab
    # reports" are classified as data requests, not medical advice requests.
    (re.compile(r"\b(my\s+prescription|show\s+prescription|list\s+prescription|prescription\s+history|medicines?\s+prescribed|my\s+medicines?|dispensed\s+medicine|my\s+tablets?|my\s+capsule)", re.I), Intent.PRESCRIPTION_HISTORY),
    (re.compile(r"\b(my\s+lab\s+(?:report|result|test)|show\s+(?:my\s+)?lab|blood\s+test\s+result|pathology\s+report|lab\s+work\s+result)", re.I), Intent.LAB_RESULTS),
    # medical safety — fires after specific prescription/lab retrieval patterns above
    (re.compile(r"\b(diagnos|prescri|medic(?:in|at)|drug|dosag|symptom|treatment|cure|surg|prescription|diagnosis)", re.I), Intent.MEDICAL_ADVICE),
    # greetings
    (re.compile(r"^\s*(hi|hello|hey|good\s+(?:morning|afternoon|evening)|namaste|hola)\b", re.I), Intent.GENERAL_GREETING),
    # appointment operations
    (re.compile(r"\b(cancel|cancell)", re.I), Intent.CANCEL_APPOINTMENT),
    (re.compile(r"\b(reschedul|change\s+(?:my\s+)?appoint|move\s+(?:my\s+)?appoint)", re.I), Intent.RESCHEDULE_APPOINTMENT),
    (re.compile(r"\b(book|schedul|fix|make).{0,30}\b(appoint|slot|visit|consult)", re.I), Intent.BOOK_APPOINTMENT),
    (re.compile(r"\b(appoint|my\s+visit|upcoming|next\s+visit|check(?:ing)?\s+(?:my\s+)?appoint)", re.I), Intent.CHECK_APPOINTMENT),
    # doctors
    (re.compile(r"\b(available|availab|slot|timing|schedule)\b.{0,30}\b(doctor|dr\b|physician|specialist)", re.I), Intent.DOCTOR_AVAILABILITY),
    (re.compile(r"\b(find|show|list|get)\b.{0,30}\b(doctor|physician|specialist|surgeon)", re.I), Intent.FIND_DOCTOR),
    (re.compile(r"\b(doctor|physician|specialist|surgeon).{0,30}\b(for|speciali|depart)", re.I), Intent.FIND_DOCTOR),
    # hospital
    (re.compile(r"\b(locat|address|direct|map|how\s+to\s+reach|where\s+is|timing|hours?|open).{0,30}\b(hospital|clinic|branch)", re.I), Intent.HOSPITAL_LOCATION),
    (re.compile(r"\b(hospital|clinic).{0,30}\b(locat|address|timing|hours?|contact|phone)", re.I), Intent.HOSPITAL_LOCATION),
    # patient / billing
    (re.compile(r"\b(my\s+(?:profile|detail|info|account)|patient\s+id|uhid)", re.I), Intent.PATIENT_PROFILE),
    (re.compile(r"\b(bill|invoice|payment|due|balance|outstanding|receipt)", re.I), Intent.BILLING_STATUS),
    # general FAQ
    (re.compile(r"\b(what\s+(?:are|is)|how\s+(?:do|does|can)|when|service|facilit|depart|insurance|emerg)", re.I), Intent.HOSPITAL_FAQ),
]


@dataclass
class ClassificationResult:
    intent: str
    confidence: float = 1.0
    entities: dict = field(default_factory=dict)


def classify(text: str) -> ClassificationResult:
    """Return best-matching intent for a user message."""
    for pattern, intent in _RULES:
        if pattern.search(text):
            return ClassificationResult(intent=intent)
    return ClassificationResult(intent=Intent.UNKNOWN, confidence=0.5)


def extract_doctor_specialization(text: str) -> Optional[str]:
    """Pull a specialization keyword from the message, if present."""
    specializations = [
        "cardiologist", "cardiology", "dermatologist", "dermatology",
        "neurologist", "neurology", "orthopedic", "orthopaedic",
        "pediatrician", "pediatrics", "psychiatrist", "psychiatry",
        "ophthalmologist", "ophthalmology", "gynecologist", "gynecology",
        "urologist", "urology", "oncologist", "oncology",
        "endocrinologist", "endocrinology", "gastroenterologist", "gastroenterology",
        "general", "surgeon", "physician", "dentist", "dental",
    ]
    lower = text.lower()
    for spec in specializations:
        if spec in lower:
            return spec.capitalize()
    return None
