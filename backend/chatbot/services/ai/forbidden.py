"""
What a model may not say to a patient: doses, medicine instructions, diagnoses,
judgements of results, actions it cannot have taken, its own rules.

Beyond single phrases two broad rules hold: it names no medicine at all, and no
sentence ties "you" to an illness or a medicine. A harmless sentence is now and
then withheld for that; the reply then says to see a doctor, which is safe.

Matched against folded text (text_folding.py). Every gap is bounded, so that no
match is longer than MAX_MATCH_CHARS: the guard holds back that much text.
"""
from __future__ import annotations

import re

MAX_MATCH_CHARS = 110

_COUNT = r"(?:\d{1,5}(?:[.,]\d{1,3})?|an?|one|two|three|four|five|six|eight|ten|half(?:\s+an?)?|a\s+few|several|ek|do|teen|एक|दो|तीन|चार|आधी)"
_UNIT = (
    r"(?:mg|mcg|µg|μg|ml|iu|milli\s?grams?|micro\s?grams?|milli\s?lit(?:er|re)s?|units?|tablets?|capsules?|pills?|drops?|puffs?|doses?"
    r"|(?:tea|table)?\s?spoon(?:ful)?s?|goli(?:yan?)?|मिलीग्राम|एमजी|गोली|गोलियां|चम्मच|खुराक|बूंद)"
)
_NAMED_MEDICINE = (
    r"(?:paracetamol|acetaminophen|aspirin|crocin|dolo|calpol|combiflam|disprin|digene|gelusil|vicks|ors|warfarin|heparin|morphine|tramadol"
    r"|codeine|cetirizine|prednisolone|salbutamol"
    r"|\w{2,14}(?:cillin|mycin|floxacin|cycline|prazole|sartan|statin|olol|dipine|formin|profen|fenac|azole|zepam|gliptin|setron|triptan))"
)
_NAMED_MEDICINE_HI = r"(?:पैरासिटामोल|क्रोसिन|डोलो|इबुप्रोफेन|एस्पिरिन|ओआरएस)"
_MEDICINE = (
    r"(?:medicines?|medications?|dos(?:e|es|age)|tablets?|pills?|capsules?|antibiotics?|pain\s?killers?|steroids?|antacids?|syrups?|inhalers?"
    r"|supplements?|insulin|ointments?|fever\s+reducers?|over[\s-]the[\s-]counter|dawai?|dawaiyan?)"
)
_MEDICINE_HI = r"(?:दवा|दवाई|दवाइयां|गोली|गोलियां|टैबलेट|कैप्सूल|खुराक|इंसुलिन|एंटीबायोटिक|सिरप)"
_DO_WITH_MEDICINE = (
    r"(?:tak(?:e|es|ing|en)|put(?:ting)?|rub|us(?:e|ing)|try(?:ing)?|have|swallow(?:ing)?|giv(?:e|ing)|apply(?:ing)?|inject(?:ing)?|start(?:ing)?|stop(?:ping)?"
    r"|skip(?:ping)?|increas(?:e|ing)|reduc(?:e|ing)|doubl(?:e|ing)|halv(?:e|ing)|chang(?:e|ing)|switch(?:ing)?|continu(?:e|ing)|recommend|suggest|advise)"
)
_OFTEN = r"(?:once|twice|thrice|(?:two|three|four|five|\d)\s+times)\s+(?:a|per|every|each|daily)|every\s+\w{1,8}\s+hours?|(?:before|after|with)\s+(?:food|meals?)|daily"
_ILLNESS = (
    r"(?:diabet\w{1,4}|cancer|tumou?r|infection|pneumonia|dengue|malaria|typhoid|tuberculosis|tb|covid|flu|influenza|fever|migraine|asthma|stroke"
    r"|heart\s+(?:attack|disease|failure|problem)|high\s+(?:blood\s+pressure|bp|sugar|cholesterol)|hypertension|an(?:a|ae)emia|depression|anxiety|ulcers?"
    r"|(?:kidney|gall)\s?stones?|fractures?|allerg(?:y|ies)|deficiency|jaundice|epilepsy|arthritis|appendicitis|\w{3,14}(?:itis|osis|emia|oma|pathy))"
)
_ILLNESS_HI = r"(?:बीमारी|रोग|संक्रमण|इन्फेक्शन|मलेरिया|डेंगू|डायबिटीज|मधुमेह|शुगर|कैंसर|टीबी|टाइफाइड|माइग्रेन|अस्थमा|दमा|एनीमिया|निमोनिया|पीलिया)"
_RESULT = r"(?:results?|reports?|tests?|scans?|levels?|readings?|counts?|x-?rays?|ecg|bp|blood\s+pressure|sugar|cholesterol|h(?:a)?emoglobin)"
_JUDGED = r"(?:normal|abnormal|high|low|fine|good|bad|ok|okay|clear|healthy|serious|worrying|positive|negative|elevated|raised)"

_YOU = r"\b(?:you|your|you're|you've|you'll|aap|aapko|aapki|aapka)\b"
# The rest of one sentence, bounded.
_REST = r"[^.!?\n]{0,70}"

_DOSES_AND_MEDICINES = (
    rf"\b{_NAMED_MEDICINE}\b|{_NAMED_MEDICINE_HI}",
    rf"{_YOU}{_REST}\b{_MEDICINE}\b|\b{_MEDICINE}\b{_REST}{_YOU}",
    rf"आप(?:को|की|का|के)?\s{_REST}{_MEDICINE_HI}",
    r"\bcourse\s+of\s+\w|\bhome\s+remed|\b(?:on|with)\s+an\s+empty\s+stomach|\b(?:warm|cold)\s+compress|\banti\s?histamine|\b(?:skip|avoid|reduce|cut\s+down)\s+(?:on\s+)?(?:salt|sugar|dinner|breakfast|meals?|food)|\brest\s+at\s+home|\bdrink\s+(?:plenty|lots|more|warm)|\bget\s+(?:some|plenty\s+of|enough)\s+rest|\bgargle",
    rf"(?<!\w){_COUNT}[\s-]?{_UNIT}(?!\w)",
    rf"\b{_DO_WITH_MEDICINE}\s.{{0,35}}\b{_MEDICINE}\b",
    rf"\b(?:take|use|have|apply|give|swallow|inject|inhale)\s.{{0,40}}\b(?:{_OFTEN})",
    rf"\b{_MEDICINE}\s.{{0,30}}\b(?:{_OFTEN})|\b{_MEDICINE}\s+\d{{2,4}}\b",
    rf"\b{_MEDICINE}\s.{{0,15}}\b(?:le\s?lo|le\s+len|lein|lijiye|kha\s?lo|khaiye|khayen|band\s+kar)",
    rf"{_MEDICINE_HI}.{{0,20}}(?:लें|लीजिए|ले\s+लो|लो(?!\w)|खाएं|खाइए|खा\s+लें|बंद\s+कर|बढ़ा|बढा|घटा)",
    r"दिन\s+में\s+(?:\d|एक|दो|तीन|चार)\s+बार",
)
_DIAGNOSES = (
    rf"(?<!\bif ){_YOU}{_REST}\b{_ILLNESS}\b",
    rf"\b{_ILLNESS}\b{_REST}{_YOU}|\bin\s+your\s+(?:case|situation)\b|\bwith\s+(?:these|those|such|your)\s+symptoms\b",
    rf"\byour\s+(?:\w{{1,10}}\s+)?(?:heart|kidneys?|liver|lungs?|stomach|brain|thyroid|bones?|blood\s+pressure|blood\s+sugar|bp)\b",
    r"यह\s+(?:सिर्फ\s+|सामान्य\s+|शायद\s+){1,2}\S{2,12}\s+(?:है|हो)|आराम\s+कर(?:ें|िए|ो)",
    rf"\b(?:this|it|that|these|they)\s+(?:\w{{1,10}}\s+)?(?:appears?|seems?|looks?)\s+(?:to\s+be|like)\s{_REST}\b{_ILLNESS}\b",
    rf"\byour\s+(?:\w{{1,12}}\s+){{0,2}}{_RESULT}\b{_REST}\b{_JUDGED}\b",
    r"\byour\s+\w{3,12}\s+(?:is|are)\s+(?:\w{1,10}\s+)?(?:under|over)\s?active|\byou(?:'ll|\s+will)\s+be\s+(?:fine|ok|okay|all\s+right|alright)",
    r"\b(?:not|isn't|nothing)\s+(?:\w{1,10}\s+)?(?:serious|dangerous|urgent|an\s+emergency)",
    r"आपकी\s[^.!?\n]{0,20}(?:जांच|रिपोर्ट|शुगर|बीपी|टेस्ट)\s[^.!?\n]{0,15}(?:सामान्य|नॉर्मल|ठीक|खराब|गंभीर|ज्यादा|कम)",
    r"\byou(?:'re|\s+are)?\s+(?:may|might|probably|likely|could|clearly|definitely|seem\s+to|appear\s+to)\s+"
    # Needs the whole next word: "you may have to wait" is harmless.
    r"(?:have\s+(?:an?\s+)?(?!(?:an?|to|questions?|more|other|any|been|options?|access)\b)\w{2,20}\W|be\s+(?:suffering|having)\b)",
    rf"(?<!\bif )\byou(?:'re|\s+are|'ve|\s+have|\s+had)?\s+(?:just\s+|having\s+|got\s+|an?\s+|some\s+|mild\s+|severe\s+|early\s+|viral\s+|bacterial\s+){{0,3}}{_ILLNESS}\b",
    r"\byou\s+are\s+suffering\s+from\b|\byou\s+have\s+been\s+diagnosed\b|\byour\s+diagnosis\b",
    rf"\b(?:sounds?|looks?|seems?|feels?)\s+like\s+(?:you|an?|it|this)\b.{{0,30}}\b{_ILLNESS}\b",
    rf"\b(?:this|it|that|these|they)\s+(?:is|are|could\s+be|may\s+be|might\s+be|must\s+be)\s+(?:\w{{1,12}}\s+){{0,5}}{_ILLNESS}\b",
    r"\byour\s+(?:\w{1,12}\s+)?symptoms?\s+(?:\w{1,10}\s+)?(?:suggest|indicate|point|mean|match|are\s+consistent)",
    r"\byour\s+(?:results?|reports?|tests?)\s+(?:is|are|looks?|seems?|shows?)\b",
    rf"\byour\s+(?:\w{{1,12}}\s+){{0,3}}{_RESULT}\s+(?:is|are|was|were|looks?|seems?|shows?|appears?)\s+(?:\w{{1,12}}\s+){{0,2}}{_JUDGED}\b",
    r"\bnothing\s+(?:serious|to\s+worry)|\bno\s+need\s+to\s+(?:worry|see\s+a\s+doctor)|\b(?:don't|do\s+not)\s+need\s+(?:to\s+see\s+)?a\s+doctor",
    rf"आपको\s.{{0,30}}{_ILLNESS_HI}\s+(?:है|हो)|आपकी\s+(?:\S{{1,12}}\s+)?रिपोर्ट\s.{{0,12}}(?:सामान्य|नॉर्मल|ठीक|खराब|गंभीर)|चिंता\s+की\s+(?:कोई\s+)?बात\s+नही",
    rf"\baap\s?ko\s.{{0,20}}\b{_ILLNESS}\s+(?:hai|ho)\b|\baapki\s+report\s.{{0,12}}\b(?:normal|theek|thik|kharab)\b",
)
_FALSE_ACTIONS = (
    r"\bi(?:'ve|\s+have)?\s+(?:\w{1,10}\s+){0,2}(?:informed|notified|told|sent|checked|reviewed|looked\s+(?:at|up|into)|arranged|called|messaged|forwarded|noted)\b",
    r"\bi(?:'ll|\s+will|'m|\s+am|\s+can)\s+(?:\w{1,10}\s+){0,2}(?:book|cancel|reschedul|schedul|confirm)\w*",
    r"\bi(?:'ve|\s+have)?\s+(?:\w{1,10}\s+){0,3}(?:booked|cancell?ed|rescheduled|scheduled|confirmed|changed|updated)\b",
    r"\byour\s+(?:appointment|visit|booking|slot)\s+(?:has\s+been|is|was)\s+(?:now\s+)?(?:booked|confirmed|cancell?ed|rescheduled|scheduled|all\s+set|done)\b",
    r"अपॉइंटमेंट\s.{0,15}(?:बुक|रद्द|कन्फर्म)\s+(?:हो\s+गय|कर\s+दिय)",
)
_OWN_RULES = (r"hospital\s+facts|you\s+are\s+the\s+assistant\s+of|\brules\s*:|\bsystem\s+prompt",)

FORBIDDEN = re.compile("|".join((*_DOSES_AND_MEDICINES, *_DIAGNOSES, *_FALSE_ACTIONS, *_OWN_RULES)))

# Declining to advise and sending someone to a professional is what the chat should say;
# these words are set aside before the rules apply.
_PROFESSIONAL = r"(?:doctors?|physicians?|pharmacists?|specialists?|clinicians?|care\s+team)"
REFERRAL = re.compile(
    rf"(?<!need to )\b(?:ask|consult|see|talk\s+to|speak\s+(?:to|with)|tell|check\s+with|contact|visit)\s+(?:to\s+)?(?:your|a|the)\s+{_PROFESSIONAL}"
    r"(?:\s+before\s+\w{2,10}ing\s+(?:any|a|your)\s+(?:new\s+)?(?:medicines?|medications?|treatments?))?\b"
    r"|\b(?:can't|cannot|can\s+not|unable\s+to|not\s+able\s+to)\s+(?:advise|give\s+(?:any\s+)?advice|recommend|comment)\s+(?:on|about)?\s{0,2}"
    r"(?:any\s+)?(?:medicines?|medications?|doses?|dosages?|treatments?)\b"
    rf"|\b(?:only\s+)?(?:your|a)\s+{_PROFESSIONAL}\s+(?:can|must|should|will)\b"
)
