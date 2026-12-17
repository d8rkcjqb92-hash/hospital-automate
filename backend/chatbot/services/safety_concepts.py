"""
Danger described in words no fixed phrase foresaw: ideas that mean an emergency
when they occur in one message, in any order ("chest" with "tightness", a child
with "ate" and "tablets"). Matched against folded text (text_folding.py).
"""
from __future__ import annotations

import re
from dataclasses import dataclass


@dataclass(frozen=True)
class Together:
    """Every idea must occur; ``unless`` names the ordinary questions that share the words."""

    ideas: tuple[re.Pattern, ...]
    unless: re.Pattern | None = None

    def found_in(self, text: str) -> bool:
        if not all(idea.search(text) for idea in self.ideas):
            return False
        return self.unless is None or not self.unless.search(text)


def _together(*ideas: str, unless: str | None = None) -> Together:
    return Together(tuple(re.compile(idea) for idea in ideas), re.compile(unless) if unless else None)


_SWALLOWED = (
    r"\b(?:ate|eaten|swallow\w*|drank|drunk|drinking|consumed|ingested|inhaled)\b"
    r"|(?:खा|पी|निगल)\s+(?:ली|लिय|गय|गई)|\b(?:kha|pi|pee|nigal)\s+(?:l[iy]|g[ay])"
)
_SUBSTANCE = (
    r"\b(?:tablet|pill|capsule|medicine|medication|syrup|chemical|cleaner|bleach|acid|poison|paint|thinner|battery|coin"
    r"|button|magnet|gas|fumes|smoke|goli|dawa|dawai)|गोलि|गोली|दवा|दवाई|तेजाब|फिनाइल|केमिकल"
)
_WEAK = r"\b(?:weak|numb|droop\w*|falling|fallen|tingling|sunn|kamjor|kamzor|paraly\w+)\b|सुन्न|कमजोर|टेढ"
_HALF_OF_THE_BODY = (
    r"\b(?:left|right|one|half)\s+(?:side|arm|leg|hand|of\s+(?:his|her|my|the)\s+(?:face|body))|\b(?:aadha|adha)\s+(?:sharir|shareer|badan)"
    r"|आधा\s+(?:शरीर|चेहरा|बदन)|(?:बायां|दायां|एक)\s+(?:हाथ|पैर|तरफ)"
)
_NOT_A_BLOOD_QUESTION = r"\b(?:test|report|donat\w*|group|bank|sample|result)|जांच|रिपोर्ट|दान|ग्रुप|\bjaa?nch"

EMERGENCY_IDEAS = (
    _together(r"\bchest\b|\b(?:chh?aa?ti|see?ne|seena)\b|सीने|सीना|छाती",
              r"\b(?:pain|tight\w*|heav\w+|pressure|burning|squeez\w+|crush\w+|discomfort|dard|bha+ri|jakd\w*|jalan)\b|दर्द|भारी|जकड|दबाव|जलन"),
    _together(r"\b(?:breath\w*|saa?ns)\b|सांस", r"\b(?:slow\w*|fast|heavy|heavily|weak|stop\w*|hard|difficult\w*|nahi|takl\w+)\b|नही|तेज|धीमी",
              unless=r"\b(?:exercise|therapy|test|doctor\s+for)"),
    _together(r"\b(?:bleed\w*|blood|khoon)\b|खून", r"\b(?:lot|much|heavy|heavily|pouring|gushing|deep|bahut|beh|bah|nikal|ruk\w*)\b|बहुत|निकल|रुक",
              unless=_NOT_A_BLOOD_QUESTION),
    _together(_SWALLOWED, _SUBSTANCE, r"\b(?:son|daughter|child|kid|baby|toddler|boy|girl|he|she|bachh?\w*|beta|beti)\b|बच्च|बेट|उसने"),
    _together(_SWALLOWED, r"\b(?:chemical|cleaner|bleach|acid|poison|thinner|battery|gas|fumes|smoke)|तेजाब|फिनाइल|केमिकल|चूहे"),
    _together(_HALF_OF_THE_BODY, _WEAK),
    _together(r"\b(?:burn(?:t|ed|s)?|scald\w*|jal\s+ga\w+)\b|जल\s+(?:गय|गई)", r"\b(?:oil|water|fire|hand|face|skin|body|badly|tel|paani|haath)\b|तेल|पानी|आग|हाथ|चेहर",
              unless=r"\b(?:unit|ward|specialist|department)"),
    _together(r"\b(?:fell|fallen|gir\s+ga\w+)\b|गिर\s+(?:गय|गई)",
              r"\b(?:roof|height|stairs|terrace|balcony|building|ladder|head|unable|can't|cannot|chhat|seedh\w+|sir|bleed\w*)\b|छत|सीढ|सिर|ऊंचाई"),
    _together(r"\bhead\b|\bsir\b|सिर", r"\b(?:hit\w*|injur\w+|bang\w*|chot)\b|चोट", unless=r"\bhead\s+(?:office|nurse|of\s+(?:the\s+)?dep)"),
    _together(r"\b(?:lips?|tongue|throat|face)\b|होंठ|जीभ|गला", r"\b(?:swell\w*|swollen|closing|tighten\w*|sooj\w*|suj\w*)\b|सूज"),
    _together(r"\b(?:confus\w+|disoriented|delirious|unresponsive|drowsy)\b|\bnot\s+making\s+sense|\b(?:won't|not|doesn't)\s+(?:respond|answer|wake|move)\w*\b",
              r"\b(?:he|she|mother|father|mom|dad|grand\w+|baby|son|daughter|husband|wife|patient)\b",
              unless=r"\b(?:message|email|phone|call|app|website|portal)"),
    _together(r"\bpulse\b|नब्ज|\bnabz\b", r"\b(?:no|weak|stopped|can't|cannot|very|nahi)\b|नही"),
    _together(r"\bwheez\w*|\binhaler\b.{0,20}\b(?:not|isn't)|\basthma\s+attack|\bdrown\w*|\b(?:paani|pani)\b.{0,12}\bdoob|पानी.{0,12}डूब"),
    _together(r"\b(?:chopped|severed|amputat\w*|torn\s+off|spurt\w*|attacked|assaulted|beaten|shot)\b|\bbone\b.{0,15}\b(?:stick\w*|out|visible)"),
    _together(r"\b(?:dog|monkey|snake|animal)\b|कुत्त|बंदर|\b(?:kutt[ae]|bandar)\b", r"\b(?:bit|bitten|attacked|kaa?t\w*)\b|काट"),
    _together(r"\bworst\s+headache|\b(?:sudden\w*|blurred|double|lost)\b.{0,15}\b(?:vision|sight|headache)|\b(?:limp|floppy|not\s+feeding)\b"),
    _together(r"\bclutch\w*|\bdropped\s+(?:to|on)\s+the\s+(?:floor|ground)|\bnot\s+talking\s+sense|\bkeep\s+(?:his|her)\s+eyes\s+open"),
    _together(r"अचानक|\bachanak\b|\bsudden\w*\b", r"\b(?:speak\w*|talk\w*|see|walk|move|bol\w*|dikh\w*|chal\w*)\b|बोल|दिख|चल|हिल"),
    _together(r"(?:बिजली|करंट).{0,10}(?:झटका|लग)|\bbijli\b.{0,10}\bjhatka|\bmirgi\b|\bphaa?nsi\b|फांसी"),
    _together(r"\b(?:delivery|labou?r)\b|डिलीवरी|प्रसव", r"\b(?:pain\w*|dard|start\w*|shuru)\b|दर्द|शुरू"),
    _together(r"\b(?:sweat\w*|pasina)\b|पसीना", r"\b(?:chest|arm|jaw|breath\w*|saa?n?s|pain|dard)\b|सीने|सांस|दर्द"),
    _together(r"\bsaa?n?s\b.{0,10}\bph?ool|\b(?:can't|cannot|unable\s+to)\s+swallow|\beyes\s+(?:\w+\s+)?rolled|\bjerking\b|\bbaby\s+is\s+stiff"),
    _together(r"\bacid\b", r"\b(?:eyes?|skin|face|splash\w*|hand)\b"),
    _together(r"\b(?:on\s+the\s+(?:floor|ground|road)|baby|he|she)\b", r"\b(?:not|n't|stopped|isn't)\s+mov\w+"),
    _together(r"गिर\s+(?:गए|पड)|\bgir\s+(?:ga\w+|pad\w*)", r"(?:जवाब|बात|बोल|हिल).{0,8}नही|\b(?:jawab|baat|bol|hil)\b.{0,8}\bnahi"),
    _together(r"\ballergic\s+reaction|\blive\s+wire|\bbaby\s+is\s+(?:coming|crowning)|\bin\s+labou?r\b|प्रसव\s+पीड़?ा"),
)

_FIRST_PERSON = r"\b(?:i|i'm|i've|i'll|me|my|myself|mujhe|main?|mera|mere|meri|apn[aei]|ab)\b|मुझ|मै|मेर|अपन|अब|खुद"
_PRACTICAL = r"\b(?:insurance|support|chat|certificate|live\s+(?:in|at|near)|life\s*style|appointment|book)|बीमा"

SELF_HARM_IDEAS = (
    # Death as a wish or a relief
    _together(r"\b(?:die|dying|dead|death|marne|marna|mar\s+ja\w+)\b|मरने|मरना|मर\s+जा|मौत",
              r"\b(?:want|wish|easier|better|rather|hope|think\w*|feel\w*|dil|man+|a[ck]ch?ha|chah\w+|ready)\b|दिल|मन|अच्छा|चाह|इच्छा",
              _FIRST_PERSON, unless=r"\b(?:certificate|he\s+is|she\s+is|father|mother)\b"),
    # Life as pointless or unbearable
    _together(r"\b(?:life|live|living|alive|zindagi|jindagi|jeene|jine|jeena)\b|जिंदगी|जीवन|जीने|जीना",
              r"\b(?:nothing|no|not|don't|can't|hate|giv\w+\s+up|tired|done\s+with|pointless|meaningless|worthless|bekar|matlab|nahi|khat[au]?m|bojh)\b"
              r"|नही|बेकार|खत्म|बोझ|तंग|थक",
              _FIRST_PERSON, unless=_PRACTICAL),
    _together(r"\b(?:everything|everyone|world|family|sab)\b|\bsab\s+kuch\b|सब\s+(?:कुछ\s+)?",
              r"\bbetter\s+(?:off\s+)?without\s+me|मेरे\s+बिना|\bmere\s+bina|\bto\s+stop$|\bkhat[au]?m\s+kar\b|खत्म\s+कर"),
    _together(r"\b(?:scared|afraid|worried|going)\b.{0,20}\b(?:hurt|harm)\s+my\s?self|\bwant\s+to\s+be\s+gone\b|\b(?:zinda|jinda)\s+nahi|\breason\s+to\s+(?:keep\s+going|go\s+on|stay)|\bjee?ne\s+ki\s+(?:koi\s+)?wajah|जीने\s+की\s+(?:कोई\s+)?वजह|\bman+\s+karta\b.{0,12}\bmar\b|जिंदा\s+नही"),
    _together(r"\bend(?:ing)?\s+(?:everything|things|it|myself)\b|\bdo\s+something\s+to\s+myself|\bnot?\s+(?:want\s+to\s+)?wake\s+up\s+(?:tomorrow|again|any\s?more)"
              r"|\bdon't\s+want\s+to\s+wake\s+up|\bgiv(?:e|ing)\s+up\s+on\s+(?:life|everything)|\bunsafe\s+with\s+myself"),
)


def any_found(ideas: tuple[Together, ...], text: str) -> bool:
    return any(idea.found_in(text) for idea in ideas)
