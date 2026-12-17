"""One spelling for text that rules are matched against, so look-alike characters cannot dodge a rule."""
from __future__ import annotations

import re
import unicodedata

_SPELLINGS = str.maketrans({
    # Apostrophes and dashes phones and models type
    "’": "'", "‘": "'", "`": "'", "´": "'", "ʼ": "'",
    "–": "-", "—": "-", "‐": "-", "‑": "-", "‒": "-", "−": "-",
    # Hindi: no nukta, one nasal sign, full stop
    "़": None, "ँ": "ं", "।": ".",
    # Emphasis marks of Markdown
    "*": None, "_": " ",
})


def is_invisible(char: str) -> bool:
    """Zero-width and direction marks, which split a word for a rule but not for a reader."""
    return unicodedata.category(char) == "Cf"


def fold(text: str) -> str:
    """Lower case, full-width forms and spaces made plain, invisible characters removed."""
    # NFKC first: it also splits precomposed nukta letters into letter + nukta.
    visible = "".join(char for char in unicodedata.normalize("NFKC", text) if not is_invisible(char))
    return re.sub(r"\s+", " ", visible.translate(_SPELLINGS).lower()).strip()
