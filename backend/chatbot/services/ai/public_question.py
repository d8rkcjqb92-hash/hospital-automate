"""
What may leave the hospital's network. People type names, illnesses and phone
numbers of themselves and others, and no mask finds them all. So nothing is
masked: a question goes to a cloud provider only when every word of it is in
this list, which holds no name, no number and no word for a person.
"""
from __future__ import annotations

import re

from chatbot.services.text_folding import fold

MAX_WORDS = 15

_PUBLIC_WORDS = frozenset("""
a about an and are at be between can could describe did difference do does done explain few for from give have how in
information into is it long mean meaning means more much of on or please purpose some take tell than that the there these
they this to understand used uses using what what's when where which who why will with words work works would simple short
general hello hi hey good morning afternoon evening thanks thank you
anaesthesia anesthesia angiogram angiography biopsy blood body bone breast camera cardiology check checkup clinic
colonoscopy common count ct department departments dermatology dialysis doctor doctors donation ecg echo
echocardiogram eeg emergency endoscopy ent eye eyes general gynaecology gynecology health healthy heart hospital hospitals
icu immunisation immunization insurance intensive care joint kidney kidneys lab laboratory liver lung lungs machine
mammogram medical mri neurology nurse nurses oncology opd operation operations ophthalmology organ orthopaedic
orthopaedics orthopedic orthopedics outpatient inpatient paediatrics pediatrics pathology pathologist pharmacy
physiotherapy picture pictures pressure prepare procedure pulmonology pulse radiation radiology radiologist scan scans
screening service services skin specialist spine stomach surgeon surgery teeth test tests theatre thyroid treatment
ultrasound urine urology vaccine vaccines vaccination vein visit visiting ward x-ray x-rays xray
""".split())


def public_form(question: str) -> str | None:
    """The question rebuilt from public words only, or None when it must stay inside."""
    words = re.sub(r"[?!.,;:()\"]+", " ", fold(question)).split()
    if not words or len(words) > MAX_WORDS or any(word not in _PUBLIC_WORDS for word in words):
        return None
    return " ".join(words) + "?"
