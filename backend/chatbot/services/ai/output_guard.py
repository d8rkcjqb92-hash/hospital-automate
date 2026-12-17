"""
Checks a model's words before the user sees them.

Text is released a little behind the model, so that a forbidden phrase is
recognised before its first word is shown. Rules in the prompt are a request;
this is the enforcement. It knows phrases, not meaning: it narrows what a model
can say wrongly and does not replace a clinical evaluation of the model.
"""
from __future__ import annotations

import re
import unicodedata

from chatbot.services.ai.forbidden import FORBIDDEN, MAX_MATCH_CHARS, REFERRAL
from chatbot.services.text_folding import fold, is_invisible

# A little more than the longest phrase: folding can shorten what the user would see.
HOLD_BACK_CHARS = MAX_MATCH_CHARS + 20
# Shown text that is looked at again, so that a phrase is seen with the word before it.
_CONTEXT_CHARS = 40
MAX_REPLY_CHARS = 4000

_MIN_PHONE_DIGITS = 8
_SEPARATORS = r"[\s().\-/]{0,3}"
_PHONE = re.compile(rf"\+?\(?\d(?:{_SEPARATORS}\d){{{_MIN_PHONE_DIGITS - 1},17}}")
_SPELLED_NUMBER = re.compile(r"(?:\b(?:zero|oh|one|two|three|four|five|six|seven|eight|nine|double|triple)\b[\s,-]{0,3}){6}")
_SHORT_NUMBER = re.compile(r"\b(?:call|dial|phone|ring)\s+(?:on\s+|up\s+)?(\d{3,6})(?!\d)")
# Public numbers in India: emergency, ambulance, police, fire, health lines, Tele-MANAS.
_PUBLIC_NUMBERS = frozenset({"112", "108", "102", "100", "101", "104", "1075", "14416"})

_JOINERS = "‌‍"
_VIRAMA = "्"


class UnsafeOutput(Exception):
    """The model wrote something the chat must not show."""


def _digits(value: str) -> str:
    return "".join(str(unicodedata.digit(char)) for char in value if char.isdigit())


def _national(number: str) -> str:
    """A phone number without +91 or the leading 0, so that its spellings compare equal."""
    if len(number) >= 11 and number.startswith("91"):
        number = number[2:]
    return number.lstrip("0")


def _known_number(number: str) -> str:
    """A pattern for one known number in any spelling, as a whole number only."""
    return rf"(?<!\d)(?:\+?91{_SEPARATORS})?0?{_SEPARATORS}{_SEPARATORS.join(_national(number))}(?!\d)"


def _blank(match: re.Match) -> str:
    """Spaces of the same length, so that the distances in a sentence stay true."""
    return " " * len(match.group())


class OutputGuard:
    """Feed it the model's text; it returns the part that is safe to show."""

    def __init__(self, known_facts: str):
        known = {_digits(match.group()) for match in _PHONE.finditer(fold(known_facts))}
        self._known = re.compile("|".join(map(_known_number, sorted(known)))) if known else None
        self._text = ""
        self._released = 0

    def _append(self, delta: str) -> None:
        """Add text without what only serves to hide or stretch a phrase."""
        for char in delta:
            last = self._text[-1:]
            if is_invisible(char) and not (char in _JOINERS and last == _VIRAMA):
                continue
            if char.isspace():
                char = "\n" if char == "\n" else " "
                if (char == " " and last in (" ", "\n")) or (char == "\n" and self._text[-2:] == "\n\n"):
                    continue
            self._text += char

    def _window(self) -> str:
        """What was not shown yet, and the words just before it. Older text was checked already."""
        start = max(0, self._released - _CONTEXT_CHARS)
        if start:
            # Begin at a word, or "mistake" could look like "take".
            space = self._text.find(" ", start)
            start = space + 1 if 0 <= space <= self._released else start
        return self._text[start:]

    def _check(self, *, finished: bool) -> None:
        # The end of the reply also ends its last word and number.
        text = fold(self._window()) + (" ." if finished else "")
        if FORBIDDEN.search(REFERRAL.sub(_blank, text)) or _SPELLED_NUMBER.search(text):
            raise UnsafeOutput("forbidden phrase")
        if self._known is not None:
            text = self._known.sub(" ", text)
        for match in _PHONE.finditer(text):
            # A number still being written is judged once it is complete; until then it is held back.
            if match.end() < len(text):
                raise UnsafeOutput("a phone number the hospital did not give")
        for match in _SHORT_NUMBER.finditer(text):
            if match.end() < len(text) and _digits(match.group(1)) not in _PUBLIC_NUMBERS:
                raise UnsafeOutput("an emergency number that is not India's")

    def feed(self, delta: str) -> str:
        self._append(delta)
        if len(self._text) > MAX_REPLY_CHARS:
            raise UnsafeOutput("reply too long")
        self._check(finished=False)
        return self._release(max(self._released, len(self._text) - HOLD_BACK_CHARS))

    def finish(self) -> str:
        """The held-back end, once the model is done."""
        self._check(finished=True)
        return self._release(len(self._text))

    def _release(self, upto: int) -> str:
        safe = self._text[self._released:upto]
        self._released = upto
        return safe
