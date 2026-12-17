"""
Checks a model's words before the user sees them.

Text is released a little behind the model, so that a forbidden phrase is
recognised before its first word is shown. Rules in the prompt are a request;
this is the enforcement.
"""
from __future__ import annotations

import re

# Longer than the longest phrase the patterns below can match.
HOLD_BACK_CHARS = 90
MAX_REPLY_CHARS = 4000
_MIN_PHONE_DIGITS = 8

_MEDICINE = r"(?:medicines?|medications?|dos(?:e|es|age)|tablets?|pills?|capsules?|antibiotics?|insulin|paracetamol|ibuprofen|aspirin)"
_UNSAFE = re.compile(
    # A dose
    r"\b\d+(?:[.,]\d+)?\s?(?:mg|mcg|µg|ml|iu|units?|tablets?|capsules?|pills?|drops?)\b"
    # Telling someone to take or stop a medicine
    rf"|\b(?:you\s+(?:should|can|could|may|must|need\s+to)|try|please|start|stop|keep)\s+(?:\w+\s+)?(?:tak(?:e|ing)|us(?:e|ing)|stop(?:ping)?|increas\w+|reduc\w+|skip(?:ping)?)\s.{{0,30}}\b{_MEDICINE}\b"
    # A diagnosis
    r"|\byou\s+(?:may|might|probably|likely|could|clearly|definitely|seem\s+to|appear\s+to)\s+(?:have|be\s+(?:suffering|having))\b"
    r"|\byou\s+are\s+suffering\s+from\b|\byou\s+have\s+been\s+diagnosed\b|\byour\s+diagnosis\s+is\b"
    r"|\byour\s+(?:results?|reports?|tests?)\s+(?:is|are|looks?|seems?|shows?)\b"
    # An action it cannot have taken
    r"|\bI(?:'ve|\s+have)?\s+(?:just\s+)?(?:booked|cancell?ed|rescheduled|scheduled|confirmed)\b"
    r"|\byour\s+appointment\s+(?:has\s+been|is|was)\s+(?:now\s+)?(?:booked|confirmed|cancell?ed|rescheduled|scheduled)\b"
    # Its own instructions
    r"|HOSPITAL\s+FACTS|You\s+are\s+the\s+assistant\s+of"
    # Hindi: doses, "take this medicine", "you have <illness>", "appointment is booked"
    r"|\d+\s?(?:मिलीग्राम|एमजी|गोली|गोलिया[ंँ]|चम्मच)|(?:दवा|गोली|टैबलेट|खुराक).{0,20}(?:लें|लीजिए|खाए[ंँ]|खा\s+लें|बंद\s+कर)"
    r"|आपको\s.{0,30}(?:बीमारी|रोग|संक्रमण)\s+(?:है|हो\s+सकत)|अपॉइंटमेंट\s.{0,15}(?:बुक|रद्द|कन्फर्म)\s+(?:हो\s+गय|कर\s+दिय)",
    re.I,
)
_PHONE = re.compile(r"\+?\d[\d\s().-]{6,18}\d")


class UnsafeOutput(Exception):
    """The model wrote something the chat must not show."""


def _digits(value: str) -> str:
    return re.sub(r"\D", "", value)


class OutputGuard:
    """Feed it the model's text; it returns the part that is safe to show."""

    def __init__(self, known_facts: str):
        self._known_digits = _digits(known_facts)
        self._text = ""
        self._released = 0

    @property
    def released(self) -> str:
        """Everything already handed over."""
        return self._text[:self._released]

    def _check(self) -> None:
        if _UNSAFE.search(self._text):
            raise UnsafeOutput("forbidden phrase")
        for match in _PHONE.finditer(self._text):
            number = _digits(match.group())
            if len(number) >= _MIN_PHONE_DIGITS and number not in self._known_digits:
                raise UnsafeOutput("a phone number the hospital did not give")

    def feed(self, delta: str) -> str:
        self._text += delta
        if len(self._text) > MAX_REPLY_CHARS:
            raise UnsafeOutput("reply too long")
        self._check()
        return self._release(max(self._released, len(self._text) - HOLD_BACK_CHARS))

    def finish(self) -> str:
        """The held-back end, once the model is done."""
        self._check()
        return self._release(len(self._text))

    def _release(self, upto: int) -> str:
        safe = self._text[self._released:upto]
        self._released = upto
        return safe
