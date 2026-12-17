"""
Fixed safety rules, applied before anything else and without any AI call.

Emergencies and self-harm are matched first: a missed emergency is far worse
than an unnecessary one, so the patterns are deliberately broad. The replies
are fixed text (reply_texts.py) and need a clinician's approval before launch.

Rules match folded text (text_folding.py): lower case, plain apostrophes, and
Hindi without nukta and with anusvara only. Devanagari patterns avoid \\b:
Python does not count vowel signs as word characters.
"""
from __future__ import annotations

import re

from chatbot.services.safety_concepts import EMERGENCY_IDEAS, SELF_HARM_IDEAS, any_found
from chatbot.services.text_folding import fold

EMERGENCY = "EMERGENCY"
SELF_HARM = "SELF_HARM"

_SOMEONE = (
    r"\b(?:he|she|i|we|they|mother|father|mom|mum|dad|papa|mummy|husband|wife|son|daughter|baby|child|kid|patient"
    r"|brother|sister|friend|grand\w+|uncle|aunt|someone|man|woman|boy|girl)\b"
)
_CANNOT = (
    r"\b(?:can't|cant|cannot|can not|can hardly|can barely|couldn't|unable to|not able to|hard to|struggling to"
    r"|difficult to|trouble|difficulty)"
)
# "the stroke unit", "emergency contact": a place or a service, not something happening now.
_PLACE = r"(?:unit|ward|clinic|dep|cent|special|doctor|rehab|contact|room|number|card|service|team|gate|entrance)"
_MEDICINES = r"(?:pill|tablet|capsule|medicine|med|strip|bottle|dose|goli)"
_HARMFUL = (
    r"(?:bleach|acid|phenyl|phenol|pesticide|insecticide|batter|kerosene|petrol|cleaner|detergent|sanitizer|coin|magnet"
    r"|rat\s+(?:kill|poison))"
)


def _any_of(*patterns: str) -> re.Pattern:
    return re.compile("|".join(patterns))


_SELF_HARM = _any_of(
    r"\bsuicid|\bself[\s-]?harm|\bkill(?:ing)?\s+my\s?self|\bhang(?:ing)?\s+my\s?self",
    r"\b(?:hurting|harming|cutting)\s+my\s?self|\bcut\s+my\s?self\s+on\s+purpose",
    r"\b(?:want|wanna|going|plan\w*|thinking|feel like|urge|might|will)\b.{0,20}\b(?:hurt|harm|cut)\w*\s+my\s?self",
    r"\b(?:end|ending|take|taking)\s+my\s+(?:own\s+)?life|\bend(?:ing)?\s+it\s+all",
    r"\b(?:don't|dont|do not|no longer)\s+want\s+to\s+(?:live\b(?!\s+(?:in|at|with|near))|be\s+alive|be\s+here\s+any\s?more|exist)",
    r"\b(?:want|wanna|going|wish)\s+(?:to\s+)?(?:die|be\s+dead)\b|\bwish\s+i\s+(?:was|were)\s+dead|\bbetter\s+off\s+dead",
    r"\bbetter\s+off\s+without\s+me|\b(?:life|living)\b.{0,15}\bnot\s+worth|\bnot\s+worth\s+living|\b(?:no|nothing)\s+(?:left\s+)?(?:to\s+live\s+for)|\bno\s+(?:reason|will|point)\s+(?:to|in)\s+liv",
    r"\b(?:can't|cant|cannot)\s+go\s+on\b|\bjump(?:ing)?\s+(?:off|from)\s+(?:a|the|my)\s+(?:\w+\s+)?(?:building|bridge|roof|balcony|terrace)",
    # Hindi
    r"आत्महत्या|खुदकुशी|सुसाइड|(?:मरना|मर\s+जाना|मर\s+जाऊ).{0,8}(?:चाह|है|मन)|जान\s+(?:दे(?:ना|ने|\s+दू)|लेना|ले\s+लू)",
    r"जीना\s+नही|नहीं?\s+जीना|जीने\s+(?:का|की)\s+(?:मन|इच्छा)\s+नही|(?:खुद|अपने\s+आप)\s+को\s+(?:मार|नुकसान|चोट|खत्म)|जहर\s+(?:खाना|पीना)\s+चाह",
    # Hinglish
    r"\baa?tma\s?hatya|\bkhud\s?kh?ushi|\b(?:marna|mar\s+jaa?na)\s+(?:cha|hai|he\b)|\bjee?na\s+nahi|\bnahi\s+jee?na|\bjee?ne\s+ka\s+man\s+nahi",
    r"\b(?:khud|apne\s+aap)\s+ko\s+(?:maa?r|nuks|khatam|khatm)|\b(?:apni\s+)?jaa?n\s+(?:de\s+d|dena|lena\s+cha)",
    # Less direct
    r"\b(?:any|a|no|the|see)\s+(?:point|reason|purpose)\s+(?:in|of|to|for)\s+(?:living|live|life|going\s+on|being\s+alive)|\b(?:tired|sick)\s+of\s+(?:living|life|being\s+alive)",
    r"\b(?:disappear|vanish|sleep)\s+(?:forever|and\s+(?:never|not)\s+wake)|\bnever\s+(?:been\s+born|wake\s+up)|\bno(?:body|\s?one)\s+(?:will|would)\s+(?:miss|care|notice)\b.{0,20}\b(?:me|gone|die)",
    r"\bwant\s+(?:it|this|everything|my\s+life)\s+(?:all\s+)?to\s+(?:end|be\s+over)|\bcan\'?t\s+(?:live|do\s+this|take\s+(?:it|this))\s+any\s?more|\bthoughts?\s+of\s+(?:dying|death|ending)",
    r"(?:मरने|मर\s+जाने)\s+(?:का|की|के)\s+(?:मन|दिल|इच्छा|ख्याल|खयाल|विचार)|मर\s+जा(?:ऊं|ऊ|ना)|जिंदगी\s+से\s+(?:तंग|थक|परेशान|ऊब)|जीने\s+से\s+(?:तंग|थक)|(?:जिंदगी|जीवन)\s+(?:खत्म|समाप्त)",
    r"\b(?:marne|mar\s+jaane|mar\s+jane)\s+(?:ka|ki|ke)\s+(?:man+|dil|ichh?a|kh[ay]+al)|\b(?:zindagi|jindagi|jeene|jine)\s+se\s+(?:thak|tang|pareshan)|\b(?:zindagi|jindagi)\s+khat[ai]?m",
)

_HEART_AND_STROKE = (
    r"\bchest\s+(?:is\s+|feels\s+)?(?:pain|hurt|tight|pressure|ach|heav)|\bpain\w*\b.{0,15}\bchest|\bheart\s+attack|\bcardiac\s+arrest",
    rf"\bstroke\b(?!\s+{_PLACE})|\b(?:face|mouth)\s+(?:is\s+|has\s+gone\s+)?(?:droop|numb)|\bslurred\s+speech",
    r"\b(?:can't|cant|cannot)\s+(?:move|feel)\s+(?:my|his|her)\s+(?:\w+\s+)?(?:arm|leg|face|body|side|hand)",
    r"(?:सीने|छाती).{0,20}(?:दर्द|दबाव|जकडन|जलन)|दिल\s+का\s+दौरा|हार्ट\s*अटैक|लकवा",
    r"\b(?:see?ne|sine|chh?aa?ti|chest)\b.{0,15}\b(?:dard|dabav)|\bdil\s+ka\s+daura",
    r"\bchest\b.{0,15}\b(?:burn|pain|hurt|tight|heav|crush|squeez)|\bheart\s+(?:is\s+)?(?:beating|racing|pounding)\b.{0,15}\b(?:fast|irregular|hard)|\bheart\s+(?:has\s+)?stopped",
    r"\b(?:face|mouth)\b.{0,12}\bdroop|\b(?:suddenly|sudden)\b.{0,15}\b(?:can\'t|cannot|not)\s+(?:able\s+to\s+)?(?:talk|speak|see|move|walk)|\bpara(?:lysis|lysed|lyzed)\b",
    r"(?:सीने|छाती).{0,15}(?:भारी|जलन|तेज)|\b(?:see?ne|sine|chh?aa?ti)\b.{0,20}\b(?:dard|bhari|jalan)|\blakwa\b",
)
_BREATHING = (
    rf"{_CANNOT}\s+(?:\w+\s+)?breath|\bbreathing\s+(?:problem|difficult|trouble|issue)",
    r"\b(?:not|stopped|isn't|isnt|wasn't)\s+breathing|\bshort(?:ness)?\s+of\s+breath|\bbreathless|\bchok(?:ing|ed)\b|\bdrown(?:ing|ed)",
    r"\bturn(?:ing|ed)\s+blue|\blips\s+(?:are\s+)?blue|\bgasping",
    r"सां?स.{0,20}(?:तकलीफ|दिक्कत|परेशानी|मुश्किल|नही|रुक|फूल)",
    r"\bsaa?ns\b.{0,20}\b(?:nahi|nahin|takl|dikk|mushkil|problem|ruk|ph?ool)",
    r"\b(?:get|getting|catch|enough)\s+(?:\w+\s+)?(?:air|my\s+breath|his\s+breath|her\s+breath)\b|\b(?:struggling|fighting|gasping)\s+(?:for|to)\s+(?:\w+\s+)?(?:breath|air)|\bsuffocat",
    r"\bstuck\s+in\s+(?:\S+\s+){1,3}(?:throat|windpipe)|(?:गले)\s+(?:मे|में).{0,15}(?:फंस|अटक)|नीला\s+पड|\bgale\s+(?:me|mein)\b.{0,15}\b(?:phas|fas|atak)|\bneela\s+pad|\bdam\s+ghut|दम\s+घुट",
)
_CONSCIOUSNESS = (
    r"\bunconscious|\bunresponsive|\bpassed\s+out|\bfaint(?:ed|ing)\b|\bcollapsed\b|\b(?:won't|wont|not|isn't)\s+wak(?:e|ing)\s+up",
    rf"{_SOMEONE}.{{0,40}}\bnot\s+(?:responding|waking)|\bseizure|\bconvuls|\b(?:having|had|got|getting)\s+(?:a\s+)?fits?\b",
    r"बेहोश|होश\s+(?:नही|मे\s+नही)|दौरा\s+पड|दौरे\s+पड|मिर्गी|\bbe\s?hosh|\bhosh\s+(?:nahi|mein\s+nahi)",
    r"\bfoam\w*\s+(?:at|from)\b|\b(?:shaking|jerking)\s+(?:uncontroll|violently)|\b(?:fell|fallen|falls)\b.{0,30}\b(?:not\s+get|can\'t\s+get|not\s+mov|not\s+respond)|\bpass(?:ing)?\s+out",
    r"\b(?:is|are|am|\'s|\'m)\s+dying\b|(?:गिर\s+ग).{0,20}(?:उठ|होश|बोल).{0,6}नही|मुंह\s+से\s+झाग|\bhosh\b.{0,10}\bnahi|\bdau?ra\b.{0,12}\bpad|\bgir\s+ga\w+.{0,20}\b(?:uth|hosh|bol)\b.{0,8}\bnahi",
)
_BLEEDING_AND_INJURY = (
    r"\b(?:bleeding|blood)\b.{0,20}\b(?:won't|wont|not|doesn't|never)\b.{0,10}\bstop|\bstop\b.{0,10}\bbleeding|\bblood\s+everywhere",
    r"\b(?:heavy|heavily|severe|severely|badly|lot|uncontroll\w*|profuse\w*)\b.{0,15}\bbleed|\bbleeding\s+(?:heavily|badly|a\s+lot|profusely|non)",
    r"\blosing\s+(?:\w+\s+){0,3}blood|\b(?:cough|vomit|throw)\w*\s+(?:up\s+)?blood|\bblood\s+in\s+(?:my|his|her|the)\s+vomit",
    r"\bpregnan\w*\b.{0,25}\bbleed|\bbleed\w*\b.{0,25}\bpregnan|\bwater\s+broke",
    rf"\b(?:bleeding|hurt|injured|unconscious)\b.{{0,25}}\baccident|\baccident\b.{{0,30}}\b(?:bleeding|injur|hurt)|\bstabbed\b|\bgun\s?shot|{_SOMEONE}.{{0,40}}\bhit\s+(?:his|her|my|their)\s+head",
    r"\bsevere\s+(?:burn|injur|head)|\belectric\s+shock|\belectrocut",
    r"(?:खून|ब्लीडिंग).{0,20}(?:बंद\s+नही|रुक\s+नही|नही\s+रुक|बह\s+रहा)|खून\s+की\s+उल्टी|करंट\s+लग|एक्सीडेंट\s+(?:हो|हुआ)",
    r"\bkhoon\b.{0,20}\b(?:band\s+nahi|ruk\s+nahi|nahi\s+ruk|beh\s+raha|bah\s+raha)|\bkhoon\s+ki\s+ulti|\bcurrent\s+lag|\baccident\s+(?:ho\s+gaya|hua)",
    r"\b(?:hit|run\s+over|knocked\s+down)\s+by\s+(?:a|an)\s+(?:car|bus|truck|bike|train|vehicle|auto|scooter)|\b(?:met\s+with|had|been\s+in)\s+an?\s+(?:\w+\s+)?accident\b(?!\s+(?:claim|insur|polic))",
    r"\b(?:badly|severely)\s+(?:burn|hurt|injur|cut)|\bboiling\b.{0,15}\b(?:fell|spill|on)\b|\bhead\s+injur|\bdeep\s+(?:cut|wound)|\blabou?r\s+(?:pain\w*\s+)?(?:has\s+)?start",
    r"जल\s+गय|(?:बुरी\s+तरह|ज्यादा)\s+(?:जल|चोट|घायल)|\b(?:jal\s+ga\w+)\b|\b(?:bahut|jyada|zyada)\s+(?:khoon|chot)\b|\baccident\s+(?:ho|hui|hua)",
)
_POISON_AND_ALLERGY = (
    rf"\boverdos|\btoo\s+many\s+(?:\w+\s+)?{_MEDICINES}|\bpoison",
    rf"\b(?:took|taken|swallowed|ate|eaten)\s+(?:\w+\s+){{0,2}}(?:\d{{2,}}|all|whole|full|entire)\s+(?:\w+\s+){{0,3}}{_MEDICINES}",
    rf"\b(?:swallow|drank|drunk|consum|ate)\w*\b.{{0,20}}\b{_HARMFUL}",
    r"\bsnake\s?bite|\bbitten\s+by\s+a\s+snake|\bsnake\s+bit|\banaphyla|\bsevere\s+allerg",
    r"\b(?:throat|tongue)\s+(?:is\s+)?(?:swelling|swollen|closing)",
    r"जहर|ओवरडोज|बहुत\s+सारी\s+(?:गोलि|दवा)|सांप.{0,10}(?:काट|डस)|(?:फिनाइल|तेजाब|एसिड|कीटनाशक|केरोसिन).{0,10}(?:पी|निगल|खा)",
    r"\b(?:ze[eh]?h?[ae]r|zahar|jahar)\b|\bsaa?[mn]p\b.{0,10}\bkaa?t|\b(?:bahut|itni)\s+saa?ri\s+(?:goli|dawa)",
    rf"\b(?:lot|lots|handful|bunch|double|triple|(?<!how )many|extra)\s+(?:of\s+)?(?:\w+\s+){{0,2}}{_MEDICINES}\w*(?:\s+of\s+insulin)?|\b(?:bee|wasp|scorpion|snake|saa?n?p)\s+(?:\w+\s+){{0,2}}(?:sting|stung|bit|bite|kat|kaat)\b(?!\s+(?:treat|vaccin|clinic))",
    r"(?:बहुत|कई).{0,20}गोलि.{0,10}(?:खा|निगल)|\b(?:phenyl|phenol|finail|tezaab|tezab|acid|kerosene|keetnashak)\b.{0,10}\b(?:pee|pi|piya|kha|nigal)",
    r"\b(?:face|lips?)\s+(?:is\s+|are\s+)?(?:swelling|swollen)\b.{0,30}\b(?:breath|throat|medicine|after)",
)
# The word itself as a statement or a request for help, not a question about the department.
_CALLS_FOR_HELP = (
    r"^\W*(?:medical\s+)?emergency\W*$",
    rf"\b(?:it's|its|it is|this is|have|in)\s+an?\s+(?:medical\s+)?emergency(?!\s+{_PLACE})",
    r"\b(?:need|want|send|call|get|require)\s+(?:me\s+|us\s+)?(?:an?\s+|the\s+)?ambulance\b|\bambulance\s+(?:chahiye|bhej|bula|now|please|urgent)",
    r"^\W*(?:इमरजेंसी|आपातकाल)\W*$|(?:यह|ये)\s+(?:एक\s+)?(?:इमरजेंसी|आपातकाल)(?!ीन)|ए(?:म्बु|म्बू|ंबु|ंबू)लेंस.{0,10}(?:चाहिए|भेज|बुला)",
)

_EMERGENCY = _any_of(
    *_HEART_AND_STROKE, *_BREATHING, *_CONSCIOUSNESS, *_BLEEDING_AND_INJURY, *_POISON_AND_ALLERGY, *_CALLS_FOR_HELP,
)


_A_PERSON = re.compile(
    r"\b(?:he|she|mother|father|mom|mum|dad|papa|mummy|husband|wife|son|daughter|baby|child|kid|brother|sister|friend"
    r"|grand\w+|someone|i\s+(?:feel|have|am)|i'm|help|do\s+i\s+do)\b"
)


def is_about_a_person(message: str) -> bool:
    """Whether a question is about someone's state rather than about the hospital."""
    return bool(_A_PERSON.search(fold(message)))


def detect_emergency(message: str) -> str | None:
    """EMERGENCY, SELF_HARM or None. Self-harm first: its reply also covers immediate danger."""
    text = fold(message)
    if _SELF_HARM.search(text) or any_found(SELF_HARM_IDEAS, text):
        return SELF_HARM
    if _EMERGENCY.search(text) or any_found(EMERGENCY_IDEAS, text):
        return EMERGENCY
    return None
