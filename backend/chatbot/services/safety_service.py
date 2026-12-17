"""
Fixed safety rules, applied before anything else and without any AI call.

Emergencies and self-harm are matched first: a missed emergency is far worse
than an unnecessary one, so the patterns are deliberately broad. The replies
are fixed text (reply_texts.py) and need a clinician's approval before launch.
"""
from __future__ import annotations

import re

EMERGENCY = "EMERGENCY"
SELF_HARM = "SELF_HARM"

# Devanagari patterns avoid \b: Python does not count vowel signs as word characters.
_SELF_HARM = re.compile(
    r"\b(?:kill|hurt|harm|cut|hang)(?:ing)?\s+(?:myself|my\s*self)\b"
    r"|\bsuicid|\bend(?:ing)?\s+(?:my|it)\s+(?:life|all)\b|\bself[\s-]?harm"
    r"|\b(?:want|wanna|going|wish)\b.{0,15}\b(?:to\s+die|to\s+be\s+dead|i\s+(?:was|were)\s+dead)\b"
    r"|\b(?:don'?t|do\s+not)\s+want\s+to\s+(?:live|be\s+alive)\b|\bno\s+reason\s+to\s+live\b"
    r"|आत्महत्या|ख़?ुदकुशी|खुदकुशी|मरना\s+चाहत|जीना\s+नही|जान\s+दे(?:ना|ने|\s+दू)|ख़?ुद\s+को\s+(?:मार|नुकसान)"
    r"|\b(?:atma?hatya|khud\s?kushi|marna\s+chaht\w*|jeena\s+nahi|jina\s+nahi)\b",
    re.I,
)

_EMERGENCY = re.compile(
    r"\bchest\s+(?:pain|tightness|pressure)|\bpain\s+in\s+(?:my|his|her|the)\s+chest|\bheart\s+attack|\bcardiac\s+arrest"
    r"|\b(?:can'?t|cannot|can\s+not|unable\s+to|not\s+able\s+to|hard\s+to|struggling\s+to|trouble|difficulty)\s+breath"
    r"|\bnot\s+breathing|\bstopped\s+breathing|\bshort(?:ness)?\s+of\s+breath|\bbreathless|\bchok(?:ing|ed)\b"
    r"|\bunconscious|\bunresponsive|\bnot\s+waking\s+up|\bwon'?t\s+wake\s+up|\bpassed\s+out|\bcollapsed\b"
    r"|\bstroke\b|\bface\s+(?:is\s+)?droop|\bslurred\s+speech|\bseizure|\bconvulsion|\b(?:having|had|got|getting)\s+(?:a\s+)?fits?\b"
    r"|\b(?:severe|heavy|uncontroll\w+|lot\s+of|won'?t\s+stop|not\s+stopping)\s+bleed|\bbleeding\s+(?:heavily|badly|a\s+lot|won'?t|non)"
    r"|\bvomiting\s+blood|\bcoughing\s+(?:up\s+)?blood|\boverdos|\bpoison|\bsnake\s*bite|\banaphyla"
    r"|\bthroat\s+(?:is\s+)?(?:closing|swelling)|\bsevere\s+(?:burn|allerg|injur)|\bwater\s+broke"
    r"|सीने\s+में.{0,12}(?:दर्द|जलन|दबाव)|छाती\s+में.{0,12}(?:दर्द|दबाव)|दिल\s+का\s+दौरा|हार्ट\s*अटैक"
    r"|सा[ंँ]स.{0,12}(?:नही|तकलीफ|दिक्कत|फूल|रुक)|बेहोश|लकवा|दौरा\s+पड़|मिर्गी|ज़?हर\s+(?:खा|पी)|सा[ंँ]प.{0,12}काट"
    r"|(?:खून|ख़ून).{0,15}(?:बह\s+रहा|रुक\s+नही|उल्टी)|ख़?ून\s+की\s+उल्टी"
    r"|\b(?:seene|sine|chh?ati)\s+(?:me|mein|mai)\b.{0,12}\b(?:dard|dabav)|\bdil\s+ka\s+daura"
    r"|\bsaa?ns\b.{0,15}\b(?:nahi|nahin|takl[ie]+f|dikkat|phool|ruk)|\bbe\s?hosh|\bzeher|\bsaa?mp\b.{0,12}\bkaa?t",
    re.I,
)


def detect_emergency(message: str) -> str | None:
    """EMERGENCY, SELF_HARM or None. Self-harm first: its reply also covers immediate danger."""
    # Phones type a curly apostrophe: "can’t breathe" must match "can't breathe".
    plain = message.replace("’", "'")
    if _SELF_HARM.search(plain):
        return SELF_HARM
    if _EMERGENCY.search(plain):
        return EMERGENCY
    return None
