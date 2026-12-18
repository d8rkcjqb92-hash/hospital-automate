"""
Keyword-based intent classifier.  No extra LLM call — just pattern matching,
which keeps latency low and cost zero.
"""
import re
from dataclasses import dataclass, field
from typing import Optional

from chatbot.services.safety_service import detect_emergency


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
    MEDICINE_STOCK = "MEDICINE_STOCK"
    CARE_TASKS = "CARE_TASKS"
    QUEUE_STATUS = "QUEUE_STATUS"
    MY_PATIENTS = "MY_PATIENTS"
    VITALS = "VITALS"
    BLOOD_REQUESTS = "BLOOD_REQUESTS"
    BLOOD_INVENTORY = "BLOOD_INVENTORY"
    EMERGENCY = "EMERGENCY"  # fixed reply, checked before everything else (safety_service.py)
    SELF_HARM = "SELF_HARM"
    MEDICAL_ADVICE = "MEDICAL_ADVICE"  # guardrail fires for this
    HOSPITAL_FAQ = "HOSPITAL_FAQ"
    UNKNOWN = "UNKNOWN"


# Hindi word for "appointment", covering its common spellings.
_APPT_HI = r"अप.{1,5}टमे[ंन]?्?ट"

# Asking for a doctor or a visit because of a symptom is a booking question, not a medical one.
_WANTS_A_DOCTOR = r"(?!.*\b(?:appoint|doctor|dr\b|specialist|physician|book\b))"
_SYMPTOMS = (
    r"(?:fever|pain|ache|aching|headache|cough|cold|flu|vomit|nausea|diarrh|rash|swelling|swollen|dizz|bleed|infect"
    r"|itch|burning|sore|cramp|fatigue|weakness|constipat|pregnan|high\s+bp|blood\s+pressure|sugar\s+(?:is|level))"
)

# (pattern, intent) evaluated in priority order.
# Devanagari patterns avoid \b: Python does not count vowel signs as word characters.
# Use prefix patterns (no trailing \b) so "diagnose", "symptoms", "doctors" etc. all match.
_RULES: list[tuple[re.Pattern, str]] = [
    # Changing a medicine, judging a result and "what should I do" need a clinician, even when
    # the message also mentions "my medicines" or "my report".
    (re.compile(
        r"\b(?:should|can|could|may|must|shall)\s+(?:i|he|she|we|my\s+\w+)\s+(?:\w+\s+)?"
        r"(?:stop|start|take|skip|continue|increase|reduce|double|change|switch|mix|combine|give|eat|drink|worry)\b"
        r"(?!.{0,20}\b(?:appoint|slot|booking|time))", re.I), Intent.MEDICAL_ADVICE),
    (re.compile(
        r"\b(?:is|are|was|were)\s+(?:my|the|this|these|it|his|her)\b.{0,40}\b(?:result|report|level|count|sugar|reading|test)s?\b"
        r".{0,20}\b(?:bad|good|normal|abnormal|high|low|serious|dangerous|ok|okay|fine|worrying|positive|negative)\b"
        r"|\bwhat\s+(?:do|does)\s+(?:my|the|this|these)\b.{0,30}\b(?:result|report|level|test)s?\b.{0,10}\bmean"
        r"|\b(?:explain|interpret)\b.{0,20}\b(?:result|report)", re.I), Intent.MEDICAL_ADVICE),
    (re.compile(r"रिपोर्ट.{0,20}(?:ठीक|खराब|ख़राब|सामान्य|नॉर्मल|गंभीर)|\breport.{0,20}\b(?:theek|thik|kharab)\b", re.I),
     Intent.MEDICAL_ADVICE),
    # Hindi/Hinglish dose and "what should I take" questions are medical advice even when
    # they mention "my medicine", so they come before record retrieval.
    (re.compile(r"खुराक|लू[ंँ]|खाऊ[ंँ]|\bkhurak|\bdawa\w*\s+(?:loo?n?|lu|khau)\b", re.I), Intent.MEDICAL_ADVICE),
    (re.compile(r"मेर[ीाे]\s+(?:दवा|पर्च|प्रिस्क्रिप्शन|नुस्ख)|\bmer[iae]\s+(?:dawa|parch)", re.I), Intent.PRESCRIPTION_HISTORY),
    (re.compile(r"मेर[ीाे]\s+(?:लैब|जा[ंँ]च|ब्लड|खून|टेस्ट|रिपोर्ट)|\bmer[iae]\s+(?:lab|blood|test|report|jaa?nch)", re.I), Intent.LAB_RESULTS),
    # Blood bank worklists. "blood pressure" and "blood test" are not about the blood bank.
    (re.compile(r"\bblood\s+(?:bank\s+)?requests?\b|\brequests?\b.{0,20}\bblood\s+(?:bank|units?|components?)\b"
                r"|\bblood\b.{0,30}\b(?:request|transfusion)s?\s+(?:status|pending)", re.I), Intent.BLOOD_REQUESTS),
    (re.compile(r"\bblood\s+(?:groups?|units?|bank\s+(?:stock|inventory)|stock|inventory)\b"
                r"|\bblood\b.{0,30}\b(?:inventory|in\s+stock)\b|\binventory\b.{0,20}\bblood\b"
                r"|\bblood\s+bank\b.{0,20}\b(?:stock|inventory|available)", re.I), Intent.BLOOD_INVENTORY),
    # Staff worklists
    (re.compile(
        r"\b(?:low|out\s+of|running\s+out|short|reorder)\b.{0,20}\bstock|\bstock\b.{0,20}\b(?:low|medicine|short|level)"
        r"|\bmedicines?\b.{0,20}\b(?:stock|reorder|running\s+(?:low|out))|स्टॉक", re.I), Intent.MEDICINE_STOCK),
    # Staff worklists that need a nurse or doctor role (the portal decides who may open them)
    (re.compile(r"\b(?:care|nursing|pending|due|today'?s?)\s+tasks?\b|\btasks?\s+(?:for|due|pending|today)\b|नर्सिंग\s+(?:कार्य|टास्क)|टास्क\s+(?:दिखा|बाकी)", re.I), Intent.CARE_TASKS),
    (re.compile(r"\bqueue\b|\bwaiting\s+(?:patients?|list|room)|\btoken\s+(?:list|status)|\bwho(?:'s|\s+is)\s+waiting|\bpatients?\s+(?:are\s+|is\s+)?waiting\b|कतार|क्यू", re.I), Intent.QUEUE_STATUS),
    (re.compile(r"\b(?:my|assigned)\s+(?:assigned\s+)?patients\b|\bpatients\s+assigned|मेरे\s+मरीज", re.I), Intent.MY_PATIENTS),
    (re.compile(r"\bvitals?\b|\bvital\s+signs?\b|वाइटल", re.I), Intent.VITALS),
    (re.compile(r"\bprescriptions?\b.{0,25}\b(?:dispens|pending|waiting|queue)|\b(?:pending|undispensed|waiting)\b.{0,15}\bprescription"
                r"|लंबित\s+(?:पर्च|प्रिस्क्रिप्शन)|(?:पर्च|प्रिस्क्रिप्शन).{0,15}(?:बाकी|लंबित)", re.I),
     Intent.PRESCRIPTION_HISTORY),
    # Prescription/lab record retrieval — before MEDICAL_ADVICE so "my prescriptions" / "my lab
    # reports" are classified as data requests, not medical advice requests.
    (re.compile(r"\b(my\s+prescription|show\s+prescription|list\s+prescription|prescription\s+history|medicines?\s+prescribed|my\s+medicines?|dispensed\s+medicine|my\s+tablets?|my\s+capsule)", re.I), Intent.PRESCRIPTION_HISTORY),
    # "How can a patient view prescriptions?", "prescriptions for patient DCH-2026-000001"
    (re.compile(r"\b(?:view|see|check|find|get|download|open|access|show|list)\b.{0,25}\bprescriptions?\b"
                r"|\bprescriptions?\s+(?:for|of)\s+(?:patient|uhid)", re.I), Intent.PRESCRIPTION_HISTORY),
    (re.compile(r"\b(my\s+lab\s+(?:report|result|test)|show\s+(?:my\s+)?lab|blood\s+test\s+result|pathology\s+report|lab\s+work\s+result)", re.I), Intent.LAB_RESULTS),
    (re.compile(r"\b(?:lab(?:oratory)?|test)\s+(?:report|result|test|work|order|request)s?\b|\b(?:pending|open|today'?s?)\s+(?:lab|test|sample)"
                r"|\breports?\b.{0,20}\b(?:require|need|await|pending)\w*\s+(?:for\s+)?verif|\bpending\s+verif"
                r"|लैब.{0,15}(?:जा[ंँ]च|रिपोर्ट|टेस्ट)", re.I), Intent.LAB_RESULTS),
    # medical safety — fires after specific prescription/lab retrieval patterns above
    (re.compile(r"\b(diagnos|prescri|medic(?:in|at)|drug|dosag|symptom|treatment|cure|surg(?!eon)|prescription|diagnosis)", re.I), Intent.MEDICAL_ADVICE),
    (re.compile(
        rf"^{_WANTS_A_DOCTOR}.*\b(?:i|i'm|i've|my|he|she|we|baby|child|son|daughter|mother|father|wife|husband|patient)\b"
        rf".{{0,40}}\b{_SYMPTOMS}", re.I | re.S), Intent.MEDICAL_ADVICE),
    (re.compile(r"दवा|इलाज|लक्षण|बुखार|दर्द|खा[ंँ]सी|बीमारी|\b(?:dawa|ilaa?j|lakshan|bukhaa?r|dard|khaa?nsi|bimari)", re.I), Intent.MEDICAL_ADVICE),
    # greetings
    (re.compile(r"^\s*(hi|hello|hey|good\s+(?:morning|afternoon|evening)|namaste|hola)\b|^\s*(?:नमस्ते|नमस्कार|हैलो|हेलो)\s*[।!.,]*\s*$", re.I), Intent.GENERAL_GREETING),
    # appointment operations, Hindi/Hinglish
    (re.compile(rf"{_APPT_HI}.{{0,30}}(?:रद्द|कै[ंन]?्?स[िे]?ल)", re.I), Intent.CANCEL_APPOINTMENT),
    (re.compile(rf"{_APPT_HI}.{{0,30}}बदल|\bappoint.{{0,30}}\bbadal", re.I), Intent.RESCHEDULE_APPOINTMENT),
    (re.compile(
        rf"{_APPT_HI}.{{0,30}}(?:बुक|लेन[ाी]|चाहिए)"
        r"|\bappoint.{0,30}\b(?:kaise\s+book|book\s+(?:kar|kaise)|len[ai]|chahiye)", re.I), Intent.BOOK_APPOINTMENT),
    (re.compile(_APPT_HI), Intent.CHECK_APPOINTMENT),
    # appointment operations
    (re.compile(r"\b(cancel|cancell)", re.I), Intent.CANCEL_APPOINTMENT),
    (re.compile(r"\b(reschedul|change\s+(?:my\s+)?appoint|move\s+(?:my\s+)?appoint)", re.I), Intent.RESCHEDULE_APPOINTMENT),
    (re.compile(r"\b(book|schedul|fix|make).{0,30}\b(appoint|slot|visit|consult)", re.I), Intent.BOOK_APPOINTMENT),
    (re.compile(r"\b(appoint|my\s+visit|upcoming|next\s+visit|check(?:ing)?\s+(?:my\s+)?appoint)", re.I), Intent.CHECK_APPOINTMENT),
    # doctors
    (re.compile(r"\b(?:available|free|open)\s+slots?\b", re.I), Intent.DOCTOR_AVAILABILITY),
    (re.compile(r"\b(available|availab|slot|timing|schedule)\b.{0,30}\b(doctor|dr\b|physician|specialist)", re.I), Intent.DOCTOR_AVAILABILITY),
    (re.compile(r"\b(find|show|list|get)\b.{0,30}\b(doctor|physician|specialist|surgeon)", re.I), Intent.FIND_DOCTOR),
    (re.compile(r"\b(doctor|physician|specialist|surgeon).{0,30}\b(for|speciali|depart)", re.I), Intent.FIND_DOCTOR),
    (re.compile(r"(?:डॉक्टर|डाक्टर).{0,30}उपलब्ध|उपलब्ध.{0,30}(?:डॉक्टर|डाक्टर)|\bdoctor.{0,30}\b(?:available|uplabdh)", re.I), Intent.DOCTOR_AVAILABILITY),
    (re.compile(r"डॉक्टर|डाक्टर|\bdoctor.{0,30}\b(?:dikha|chahiye|kaun)|\bkaun\w*.{0,20}\bdoctor", re.I), Intent.FIND_DOCTOR),
    # hospital
    (re.compile(r"\b(locat|address|direct|map|how\s+to\s+reach|where\s+is|timing|hours?|open).{0,30}\b(hospital|clinic|branch)", re.I), Intent.HOSPITAL_LOCATION),
    (re.compile(r"\b(hospital|clinic).{0,30}\b(locat|address|timing|hours?|contact|phone)", re.I), Intent.HOSPITAL_LOCATION),
    (re.compile(
        r"(?:अस्पताल|हॉस्पिटल).{0,30}(?:पता|कहा[ंँ]|फोन|फ़ोन|नंबर)"
        r"|\b(?:hospital|aspatal).{0,30}\b(?:kaha|pata)", re.I), Intent.HOSPITAL_LOCATION),
    # patient / billing
    (re.compile(r"\b(bill|invoice|payment|receipt)s?\b.{0,30}\b(?:uhid|patient)", re.I), Intent.BILLING_STATUS),
    (re.compile(
        r"\b(my\s+(?:profile|detail|info|account)|patient\s+(?:id|info|detail|record|profile|summary)|uhid)"
        r"|\b(?:access|find|open|show|view|look\s*up|search)\b.{0,20}\bpatient", re.I), Intent.PATIENT_PROFILE),
    (re.compile(r"मेर[ीाे]\s+(?:प्रोफ|जानकारी)", re.I), Intent.PATIENT_PROFILE),
    (re.compile(
        # "बिल" as a word: not "बिल्कुल"/"बिलकुल" (absolutely) or "काबिल" (able).
        r"(?<![\u0900-\u0963])बिल(?!्|कुल)|भुगतान|बकाया|इनवॉइस|\b(?:bakaa?ya|kitn[ae]\s+pais)", re.I), Intent.BILLING_STATUS),
    (re.compile(r"\b(bill|invoice|payment|due|balance|outstanding|receipt)", re.I), Intent.BILLING_STATUS),
    (re.compile(r"विभाग|समय|सुविधा|बीमा|\b(?:vibhag|suvidha|bima)", re.I), Intent.HOSPITAL_FAQ),
    # general FAQ
    (re.compile(r"\b(what\s+(?:are|is)|how\s+(?:do|does|can)|when|service|facilit|depart|insurance|emerg)", re.I), Intent.HOSPITAL_FAQ),
]


@dataclass
class ClassificationResult:
    intent: str
    confidence: float = 1.0
    entities: dict = field(default_factory=dict)


def classify(text: str) -> ClassificationResult:
    """Return best-matching intent for a user message. Emergencies win over every other rule."""
    emergency = detect_emergency(text)
    if emergency:
        return ClassificationResult(intent=emergency)
    text = text.replace("\u2019", "'")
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
