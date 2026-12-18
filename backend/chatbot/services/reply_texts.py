"""
English and Hindi wording of the replies the assistant writes itself.

Names, medicines, test names and departments are shown exactly as they were
entered; only the assistant's own words and record statuses are translated.
Status wording matches the web app's Hindi pages (src/assets/i18n/hiPages.js).
"""
from __future__ import annotations

import re

ENGLISH = "en"
HINDI = "hi"
LANGUAGES = (ENGLISH, HINDI)

_DEVANAGARI = re.compile(r"[ऀ-ॿ]")

TEXTS: dict[str, dict[str, str]] = {
    ENGLISH: {
        "emergency": (
            "This may be a medical emergency. Call 112 or an ambulance (108) now, or go to the nearest "
            "emergency department. Do not wait for a reply here. If someone is with you, ask them for help."
        ),
        "emergency_phone": "This hospital's phone number: {phone}.",
        "self_harm": (
            "I'm really sorry you're going through this. You don't have to face it alone, and help is available now. "
            "Please call Tele-MANAS on 14416 (free, 24 hours). If you are in immediate danger, call 112 "
            "or go to the nearest emergency department. If you can, stay with someone you trust."
        ),
        "disclaimer": (
            "This assistant is automated and can make mistakes. It does not give medical advice. "
            "In an emergency call 112."
        ),
        "data_error": "I couldn't load that information right now. Please try again, or ask the front desk.",
        "not_permitted": "Your role at this hospital doesn't include that information.",
        "patient_not_found": "I found nothing for that UHID among the records you can open here. Please check the UHID.",
        "ask_for_uhid": "Please include the patient's UHID, for example: patient DCH-2026-000001.",
        "staff_can_help_with": (
            "I can show the records your role can open here, such as today's appointments, pending lab tests or "
            "unpaid invoices, and look up a patient by UHID."
        ),
        "staff_no_appointments": "There are no active appointments to show.",
        "staff_appointments": "Active appointments:",
        "staff_appointment_line": "- {date} {time}: {patient} with {doctor} — {status}",
        "staff_care_tasks": "Open nursing tasks:",
        "staff_care_task_line": "- {when}: {patient}, {task} ({priority}) — {status}",
        "staff_no_care_tasks": "There are no open nursing tasks.",
        "staff_queue": "Patients in the queue:",
        "staff_queue_line": "- Token {token}: {patient} with {doctor} — {status}",
        "staff_no_queue": "No one is waiting in the queue.",
        "staff_my_patients": "Patients assigned today:",
        "staff_my_patient_line": "- {patient} ({shift} shift)",
        "staff_no_my_patients": "No patients are assigned today.",
        "staff_vitals": "Latest vitals:",
        "staff_vitals_line": "- {when}: {readings}",
        "staff_no_vitals": "No vitals are recorded for this patient.",
        "staff_vitals_recent": "Latest recorded vitals:",
        "staff_vitals_recent_line": "- {patient}, {when}: {readings}",
        "staff_no_vitals_scope": "No vitals are recorded for your patients.",
        "blood_requests": "Open blood requests:",
        "blood_request_line": "- {patient}: {units} unit(s) {group} {component} ({status})",
        "no_blood_requests": "There are no open blood requests.",
        "blood_inventory": "Blood in stock:",
        "blood_inventory_line": "- {group} {component}: {units} unit(s)",
        "no_blood_stock": "No blood units are in stock.",
        "vital_bp": "BP {value}",
        "vital_pulse": "pulse {value}/min",
        "vital_temp": "temperature {value}°C",
        "vital_temp_unit": "temperature {value} °{unit}",
        "vital_spo2": "SpO2 {value}%",
        "vital_rr": "breathing {value}/min",
        "vital_sugar": "blood sugar {value}",
        "staff_no_invoices": "There are no invoices to show.",
        "staff_invoices": "Invoices, latest first:",
        "staff_invoice_line": "- Invoice #{number}: {patient}, ₹{total} ({status})",
        "staff_no_prescriptions": "There are no prescriptions to show.",
        "staff_prescriptions": "Prescriptions:",
        "staff_prescription_line": "- {date}: {patient} — {medicines} ({status})",
        "staff_no_lab_tests": "There are no lab tests to show.",
        "staff_lab_tests": "Lab tests, latest first:",
        "staff_lab_line": "- {date}: {patient} — {test} ({status})",
        "staff_lab_footer": "Open the Laboratory page for results.",
        "staff_patient": "Patient: {name}, UHID {uhid}. Age: {age}. Gender: {gender}.",
        "not_recorded": "not recorded",
        "no_low_stock": "No medicine is at or below its reorder level.",
        "low_stock": "Medicines at or below their reorder level:",
        "low_stock_line": "- {name}: {quantity} left (reorder at {reorder})",
        "more_in_app": "Showing up to {count}. Open the page for the full list.",
        "no_access": "I'm sorry, I couldn't verify your hospital access. Please contact support.",
        "medical_guardrail": (
            "I'm not able to provide medical diagnoses, treatment recommendations, or prescription advice. "
            "Please consult one of our qualified doctors for medical guidance. "
            "I can help you book an appointment with the right specialist if you'd like!"
        ),
        "no_patient_record": (
            "I couldn't find a patient record linked to your account at this hospital, "
            "so I can't show personal details. Please contact the front desk."
        ),
        "can_help_with": (
            "I can show your appointments, bills, prescriptions and lab tests, "
            "list available doctors, or share the hospital's departments and contact details."
        ),
        "the_hospital": "the hospital",
        "doctor": "Dr. {name}",
        "no_invoices": "You have no invoices at this hospital yet, so nothing is due.",
        "invoices_unpaid": "You have {count} invoice(s) not yet fully paid. Your recent invoices:",
        "invoices_paid": "All your recent invoices are paid. Your recent invoices:",
        "invoice_line": "- Invoice #{number}: ₹{total} ({status})",
        "no_appointments": (
            "You have no upcoming appointments. You can book one from the "
            "Appointments page or ask me to show available doctors."
        ),
        "appointments": "Your upcoming appointments:",
        "appointment_line": "- {date} at {time} with {doctor} — {status}",
        "change_appointment": "To cancel or reschedule, open the Appointments page and choose the appointment.",
        "no_doctors": "I couldn't find an available doctor right now. Please check with the front desk.",
        "no_doctors_for": (
            "I couldn't find an available doctor for {specialization} right now. Please check with the front desk."
        ),
        "doctors": "Doctors you can see:",
        "how_to_book": "To book, open the Appointments page and pick a doctor and a free slot.",
        "no_prescriptions": "You have no prescriptions on record at this hospital.",
        "prescriptions": "Your recent prescriptions:",
        "prescription_line": "- {date}: {medicines}",
        "prescription_line_doctor": "- {date} by {doctor}: {medicines}",
        "no_items": "no items listed",
        "no_lab_tests": "You have no released lab reports at this hospital. A report appears here after the laboratory releases it.",
        "lab_tests": "Your released lab reports:",
        "discuss_results": "Please discuss results with your doctor.",
        "profile": "Your profile: {name}.",
        "profile_uhid": "Your profile: {name}, UHID {uhid}.",
        "no_hospital_details": (
            "I couldn't load this hospital's details right now. Please contact the front desk."
        ),
        "address": "Address: {address}",
        "phone": "Phone: {phone}",
        "departments": "Departments: {departments}",
        "no_information": "I don't have information on that. Please ask the front desk.",
        "no_information_phone": "I don't have information on that. Please ask the front desk on {phone}.",
        "greeting": "Hello! Welcome to {hospital}.",
    },
    HINDI: {
        "emergency": (
            "यह मेडिकल इमरजेंसी हो सकती है। अभी 112 या एम्बुलेंस (108) पर कॉल करें, या नज़दीकी इमरजेंसी विभाग जाएँ। "
            "यहाँ जवाब का इंतज़ार न करें। आपके साथ कोई है तो उनसे मदद माँगें।"
        ),
        "emergency_phone": "इस अस्पताल का फ़ोन नंबर: {phone}।",
        "self_harm": (
            "मुझे दुख है कि आप इस मुश्किल से गुज़र रहे हैं। आप अकेले नहीं हैं और मदद अभी उपलब्ध है। "
            "कृपया टेली-मानस 14416 पर कॉल करें (मुफ़्त, 24 घंटे)। अगर आप तुरंत ख़तरे में हैं तो 112 पर कॉल करें "
            "या नज़दीकी इमरजेंसी विभाग जाएँ। हो सके तो किसी भरोसेमंद व्यक्ति के साथ रहें।"
        ),
        "disclaimer": (
            "यह सहायक स्वचालित है और ग़लती कर सकता है। यह चिकित्सा सलाह नहीं देता। इमरजेंसी में 112 पर कॉल करें।"
        ),
        "data_error": "अभी यह जानकारी नहीं खुल सकी। कृपया दोबारा कोशिश करें या रिसेप्शन से पूछें।",
        "not_permitted": "इस अस्पताल में आपकी भूमिका में यह जानकारी शामिल नहीं है।",
        "patient_not_found": "आप यहाँ जो रिकॉर्ड खोल सकते हैं, उनमें इस UHID के लिए कुछ नहीं मिला। कृपया UHID जाँचें।",
        "ask_for_uhid": "कृपया मरीज़ का UHID लिखें, जैसे: patient DCH-2026-000001।",
        "staff_can_help_with": (
            "मैं वे रिकॉर्ड दिखा सकता हूँ जो आपकी भूमिका यहाँ खोल सकती है, जैसे आज के अपॉइंटमेंट, लंबित लैब जाँच "
            "या बकाया बिल, और UHID से मरीज़ खोज सकता हूँ।"
        ),
        "staff_no_appointments": "दिखाने के लिए कोई सक्रिय अपॉइंटमेंट नहीं है।",
        "staff_appointments": "सक्रिय अपॉइंटमेंट:",
        "staff_appointment_line": "- {date} {time}: {patient}, {doctor} के साथ — {status}",
        "staff_care_tasks": "खुले नर्सिंग कार्य:",
        "staff_care_task_line": "- {when}: {patient}, {task} ({priority}) — {status}",
        "staff_no_care_tasks": "कोई खुला नर्सिंग कार्य नहीं है।",
        "staff_queue": "कतार में मरीज़:",
        "staff_queue_line": "- टोकन {token}: {patient}, {doctor} के साथ — {status}",
        "staff_no_queue": "कतार में कोई इंतज़ार नहीं कर रहा।",
        "staff_my_patients": "आज सौंपे गए मरीज़:",
        "staff_my_patient_line": "- {patient} ({shift} शिफ्ट)",
        "staff_no_my_patients": "आज कोई मरीज़ सौंपा नहीं गया।",
        "staff_vitals": "ताज़ा वाइटल्स:",
        "staff_vitals_line": "- {when}: {readings}",
        "staff_no_vitals": "इस मरीज़ के कोई वाइटल्स दर्ज नहीं हैं।",
        "staff_vitals_recent": "हाल में दर्ज वाइटल्स:",
        "staff_vitals_recent_line": "- {patient}, {when}: {readings}",
        "staff_no_vitals_scope": "आपके मरीज़ों के कोई वाइटल्स दर्ज नहीं हैं।",
        "blood_requests": "खुले ब्लड अनुरोध:",
        "blood_request_line": "- {patient}: {units} यूनिट {group} {component} ({status})",
        "no_blood_requests": "कोई ब्लड अनुरोध खुला नहीं है।",
        "blood_inventory": "स्टॉक में रक्त:",
        "blood_inventory_line": "- {group} {component}: {units} यूनिट",
        "no_blood_stock": "स्टॉक में कोई रक्त यूनिट नहीं है।",
        "vital_bp": "बीपी {value}",
        "vital_pulse": "नाड़ी {value}/मिनट",
        "vital_temp": "तापमान {value}°C",
        "vital_temp_unit": "तापमान {value} °{unit}",
        "vital_spo2": "SpO2 {value}%",
        "vital_rr": "साँस {value}/मिनट",
        "vital_sugar": "ब्लड शुगर {value}",
        "staff_no_invoices": "दिखाने के लिए कोई बिल नहीं है।",
        "staff_invoices": "बिल, सबसे नए पहले:",
        "staff_invoice_line": "- बिल #{number}: {patient}, ₹{total} ({status})",
        "staff_no_prescriptions": "दिखाने के लिए कोई पर्चा नहीं है।",
        "staff_prescriptions": "पर्चे:",
        "staff_prescription_line": "- {date}: {patient} — {medicines} ({status})",
        "staff_no_lab_tests": "दिखाने के लिए कोई लैब जाँच नहीं है।",
        "staff_lab_tests": "लैब जाँच, सबसे नई पहले:",
        "staff_lab_line": "- {date}: {patient} — {test} ({status})",
        "staff_lab_footer": "परिणाम के लिए लैबोरेटरी पेज खोलें।",
        "staff_patient": "मरीज़: {name}, UHID {uhid}। उम्र: {age}। लिंग: {gender}।",
        "not_recorded": "दर्ज नहीं",
        "no_low_stock": "कोई दवा रीऑर्डर स्तर पर या उससे नीचे नहीं है।",
        "low_stock": "रीऑर्डर स्तर पर या उससे नीचे की दवाएँ:",
        "low_stock_line": "- {name}: {quantity} बची हैं (रीऑर्डर स्तर {reorder})",
        "more_in_app": "अधिकतम {count} दिखाए गए हैं। पूरी सूची के लिए पेज खोलें।",
        "no_access": "माफ़ कीजिए, इस अस्पताल के लिए आपकी पहुँच सत्यापित नहीं हो सकी। कृपया सहायता टीम से संपर्क करें।",
        "medical_guardrail": (
            "मैं बीमारी की पहचान, इलाज या दवा की सलाह नहीं दे सकता। "
            "कृपया हमारे किसी डॉक्टर से सलाह लें। "
            "आप चाहें तो मैं सही डॉक्टर के साथ अपॉइंटमेंट बुक करने में मदद कर सकता हूँ।"
        ),
        "no_patient_record": (
            "इस अस्पताल में आपके खाते से जुड़ा कोई मरीज़ रिकॉर्ड नहीं मिला, "
            "इसलिए मैं निजी जानकारी नहीं दिखा सकता। कृपया रिसेप्शन से संपर्क करें।"
        ),
        "can_help_with": (
            "मैं आपके अपॉइंटमेंट, बिल, पर्चे और लैब जाँच दिखा सकता हूँ, "
            "उपलब्ध डॉक्टरों की सूची दे सकता हूँ, या अस्पताल के विभाग और संपर्क की जानकारी बता सकता हूँ।"
        ),
        "the_hospital": "अस्पताल",
        "doctor": "डॉ. {name}",
        "no_invoices": "इस अस्पताल में आपका अभी कोई बिल नहीं है, इसलिए कुछ बकाया नहीं है।",
        "invoices_unpaid": "आपके {count} बिल का पूरा भुगतान बाकी है। आपके हाल के बिल:",
        "invoices_paid": "आपके हाल के सभी बिलों का भुगतान हो चुका है। आपके हाल के बिल:",
        "invoice_line": "- बिल #{number}: ₹{total} ({status})",
        "no_appointments": (
            "आपका कोई आने वाला अपॉइंटमेंट नहीं है। आप अपॉइंटमेंट पेज से बुक कर सकते हैं "
            "या मुझसे उपलब्ध डॉक्टर पूछ सकते हैं।"
        ),
        "appointments": "आपके आने वाले अपॉइंटमेंट:",
        "appointment_line": "- {date} को {time} बजे, {doctor} के साथ — {status}",
        "change_appointment": "रद्द करने या समय बदलने के लिए अपॉइंटमेंट पेज खोलें और अपना अपॉइंटमेंट चुनें।",
        "no_doctors": "अभी कोई उपलब्ध डॉक्टर नहीं मिला। कृपया रिसेप्शन से पूछें।",
        "no_doctors_for": "{specialization} के लिए अभी कोई उपलब्ध डॉक्टर नहीं मिला। कृपया रिसेप्शन से पूछें।",
        "doctors": "आप इन डॉक्टरों से मिल सकते हैं:",
        "how_to_book": "बुक करने के लिए अपॉइंटमेंट पेज खोलें, फिर डॉक्टर और खाली समय चुनें।",
        "no_prescriptions": "इस अस्पताल में आपका कोई पर्चा दर्ज नहीं है।",
        "prescriptions": "आपके हाल के पर्चे:",
        "prescription_line": "- {date}: {medicines}",
        "prescription_line_doctor": "- {date}, {doctor}: {medicines}",
        "no_items": "कोई दवा दर्ज नहीं",
        "no_lab_tests": "इस अस्पताल में आपकी कोई जारी की गई लैब रिपोर्ट नहीं है। लैब के जारी करने के बाद रिपोर्ट यहाँ दिखेगी।",
        "lab_tests": "आपकी जारी की गई लैब रिपोर्ट:",
        "discuss_results": "कृपया रिपोर्ट के बारे में अपने डॉक्टर से बात करें।",
        "profile": "आपकी प्रोफ़ाइल: {name}।",
        "profile_uhid": "आपकी प्रोफ़ाइल: {name}, UHID {uhid}।",
        "no_hospital_details": "अभी इस अस्पताल की जानकारी नहीं खुल सकी। कृपया रिसेप्शन से संपर्क करें।",
        "address": "पता: {address}",
        "phone": "फ़ोन: {phone}",
        "departments": "विभाग: {departments}",
        "no_information": "मेरे पास इसकी जानकारी नहीं है। कृपया रिसेप्शन से पूछें।",
        "no_information_phone": "मेरे पास इसकी जानकारी नहीं है। कृपया रिसेप्शन से {phone} पर पूछें।",
        "greeting": "नमस्ते! {hospital} में आपका स्वागत है।",
    },
}

_HINDI_STATUSES = {
    # Appointments
    "scheduled": "निर्धारित",
    "checked in": "चेक-इन हुआ",
    "in consultation": "परामर्श में",
    # Invoices
    "unpaid": "अदत्त",
    "partially paid": "आंशिक भुगतान",
    "paid": "भुगतान हो गया",
    "cancelled": "रद्द",
    # Lab tests
    "ordered": "ऑर्डर किया गया",
    "sample pending": "नमूना लंबित",
    "collected": "एकत्र किया गया",
    "dispatched": "भेजा गया",
    "received": "प्राप्त",
    "processing": "प्रक्रिया में",
    "result entered": "परिणाम दर्ज",
    "verified": "सत्यापित",
    "released": "जारी किया गया",
    # Prescriptions
    "confirmed": "पुष्टि हुई",
    "partially dispensed": "आंशिक रूप से दी गई",
    "dispensed": "दवा दी गई",
}

# Suggested follow-up questions; each must still be understood by intent_service when sent back.
HINDI_QUESTIONS = {
    "Book an appointment": "अपॉइंटमेंट बुक करें",
    "Book a new appointment": "नया अपॉइंटमेंट बुक करें",
    "Book an appointment with a doctor": "डॉक्टर के साथ अपॉइंटमेंट बुक करें",
    "Book an appointment with this doctor": "इस डॉक्टर के साथ अपॉइंटमेंट बुक करें",
    "Cancel an appointment": "अपॉइंटमेंट रद्द करें",
    "Reschedule my appointment": "मेरे अपॉइंटमेंट का समय बदलें",
    "Show my upcoming appointments": "मेरे आने वाले अपॉइंटमेंट दिखाएँ",
    "Show upcoming appointments": "आने वाले अपॉइंटमेंट दिखाएँ",
    "What are my upcoming appointments?": "मेरे आने वाले अपॉइंटमेंट कौन से हैं?",
    "Show available doctors": "उपलब्ध डॉक्टर दिखाएँ",
    "Show me available doctors": "मुझे उपलब्ध डॉक्टर दिखाएँ",
    "Show all available doctors": "सभी उपलब्ध डॉक्टर दिखाएँ",
    "Show available slots": "डॉक्टर के उपलब्ध समय दिखाएँ",
    "Show doctors by specialization": "विशेषज्ञता के अनुसार डॉक्टर दिखाएँ",
    "Find a doctor by specialization": "विशेषज्ञता के अनुसार डॉक्टर खोजें",
    "What is my latest bill?": "मेरा सबसे नया बिल क्या है?",
    "What is my outstanding bill?": "मेरा बकाया बिल कितना है?",
    "Show my bills": "मेरे बिल दिखाएँ",
    "Show my prescriptions": "मेरे पर्चे दिखाएँ",
    "Show my lab reports": "मेरी लैब रिपोर्ट दिखाएँ",
    "What departments does the hospital have?": "अस्पताल में कौन से विभाग हैं?",
    # Staff
    "Show today's appointments": "आज के अपॉइंटमेंट दिखाएँ",
    "Show pending lab tests": "लंबित लैब जाँच दिखाएँ",
    "Show unpaid invoices": "बकाया बिल दिखाएँ",
    "Show prescriptions waiting to be dispensed": "लंबित पर्चे दिखाएँ, जिनकी दवा देनी बाकी है",
    "Show medicines low in stock": "कम स्टॉक वाली दवाएँ दिखाएँ",
}


def reply_language(selected: str, user_message: str) -> str:
    """Hindi when the app is in Hindi, or when the question itself is in Hindi script."""
    if selected == HINDI or _DEVANAGARI.search(user_message):
        return HINDI
    return ENGLISH


def text(language: str, key: str, **values: object) -> str:
    return TEXTS[language][key].format(**values)


def status_text(language: str, status: str) -> str:
    """Record status in the reply language; a status without a translation is shown as stored."""
    if language != HINDI:
        return status
    return _HINDI_STATUSES.get(status.strip().lower(), status)


def question_text(language: str, question: str) -> str:
    return HINDI_QUESTIONS.get(question, question) if language == HINDI else question
