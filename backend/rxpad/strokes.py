"""
The stroke document: the vector ink of one page, validated and canonicalised.

Format (schema 1), in page units (1 unit = 1 CSS px of an A4 page, 794 x 1123):

    {"schema": 1, "width": 794, "height": 1123,
     "strokes": [{"id": "...", "tool": "pen|pencil|highlighter", "color": "#0b2a6f",
                  "width": 2.0, "opacity": 1.0, "pts": [x0, y0, p0, x1, y1, p1, ...]}]}

``p`` is pressure 0..1 (0.5 where the device reports none). Everything a
client sends is checked here; nothing is trusted because a client built it.
"""

import hashlib
import json
import math
import re

from rest_framework.exceptions import ValidationError

SCHEMA = 1
PAGE_WIDTH = 794
PAGE_HEIGHT = 1123
MAX_STROKES = 5000
MAX_POINTS = 300_000
MAX_BYTES = 8 * 1024 * 1024
MAX_PAGES = 30
OVERSHOOT = 40  # a pen may run a little past the paper edge
TOOLS = ("pen", "pencil", "highlighter")
MIN_WIDTH, MAX_WIDTH = 0.5, 60.0
COLOR_RE = re.compile(r"^#[0-9a-fA-F]{6}$")
ID_RE = re.compile(r"^[A-Za-z0-9_-]{1,64}$")


def effective_width(width, pressure, tool):
    """Line width at one point. Shared by the web, Flutter and PDF renderers."""
    if tool == "highlighter":
        return width
    return width * (0.5 + pressure)


def _number(value, label):
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value):
        raise ValidationError({"document": f"{label} must be a finite number."})
    return float(value)


def _clean_stroke(raw, index):
    if not isinstance(raw, dict):
        raise ValidationError({"document": f"Stroke {index} is not an object."})
    tool = raw.get("tool")
    if tool not in TOOLS:
        raise ValidationError({"document": f"Stroke {index}: tool must be one of {', '.join(TOOLS)}."})
    color = raw.get("color")
    if not isinstance(color, str) or not COLOR_RE.match(color):
        raise ValidationError({"document": f"Stroke {index}: color must look like #1a2b3c."})
    stroke_id = raw.get("id")
    if not isinstance(stroke_id, str) or not ID_RE.match(stroke_id):
        raise ValidationError({"document": f"Stroke {index}: id is missing or invalid."})
    width = _number(raw.get("width"), f"Stroke {index} width")
    if not MIN_WIDTH <= width <= MAX_WIDTH:
        raise ValidationError({"document": f"Stroke {index}: width must be {MIN_WIDTH}-{MAX_WIDTH}."})
    opacity = _number(raw.get("opacity", 1.0), f"Stroke {index} opacity")
    if not 0.05 <= opacity <= 1.0:
        raise ValidationError({"document": f"Stroke {index}: opacity must be 0.05-1."})
    pts = raw.get("pts")
    if not isinstance(pts, list) or not pts or len(pts) % 3:
        raise ValidationError({"document": f"Stroke {index}: pts must be x,y,pressure triples."})
    clean = []
    for position in range(0, len(pts), 3):
        x = _number(pts[position], f"Stroke {index} x")
        y = _number(pts[position + 1], f"Stroke {index} y")
        p = _number(pts[position + 2], f"Stroke {index} pressure")
        if not (-OVERSHOOT <= x <= PAGE_WIDTH + OVERSHOOT and -OVERSHOOT <= y <= PAGE_HEIGHT + OVERSHOOT):
            raise ValidationError({"document": f"Stroke {index}: a point lies outside the page."})
        if not 0.0 <= p <= 1.0:
            raise ValidationError({"document": f"Stroke {index}: pressure must be 0-1."})
        clean.extend((round(x, 2), round(y, 2), round(p, 3)))
    return {"id": stroke_id, "tool": tool, "color": color.lower(), "width": round(width, 2),
            "opacity": round(opacity, 2), "pts": clean}


def clean_document(raw):
    """Return a new, canonical document, or raise ValidationError."""
    if not isinstance(raw, dict):
        raise ValidationError({"document": "The page must be an object."})
    if raw.get("schema", SCHEMA) != SCHEMA:
        raise ValidationError({"document": f"Unsupported stroke schema {raw.get('schema')!r}."})
    if raw.get("width", PAGE_WIDTH) != PAGE_WIDTH or raw.get("height", PAGE_HEIGHT) != PAGE_HEIGHT:
        raise ValidationError({"document": f"Page size must be {PAGE_WIDTH}x{PAGE_HEIGHT}."})
    raw_strokes = raw.get("strokes", [])
    if not isinstance(raw_strokes, list):
        raise ValidationError({"document": "strokes must be a list."})
    if len(raw_strokes) > MAX_STROKES:
        raise ValidationError({"document": f"A page holds at most {MAX_STROKES} strokes."})
    strokes, total_points, seen = [], 0, set()
    for index, raw_stroke in enumerate(raw_strokes):
        stroke = _clean_stroke(raw_stroke, index)
        if stroke["id"] in seen:
            raise ValidationError({"document": f"Stroke id {stroke['id']} appears twice."})
        seen.add(stroke["id"])
        total_points += len(stroke["pts"]) // 3
        if total_points > MAX_POINTS:
            raise ValidationError({"document": f"A page holds at most {MAX_POINTS} points."})
        strokes.append(stroke)
    return {"schema": SCHEMA, "width": PAGE_WIDTH, "height": PAGE_HEIGHT, "strokes": strokes}


def encode(document):
    """Canonical bytes of a cleaned document and their SHA-256."""
    data = json.dumps(document, separators=(",", ":"), sort_keys=True).encode("utf-8")
    if len(data) > MAX_BYTES:
        raise ValidationError({"document": "This page holds too much ink to save; start a new page."})
    return data, hashlib.sha256(data).hexdigest()


def empty_document():
    return {"schema": SCHEMA, "width": PAGE_WIDTH, "height": PAGE_HEIGHT, "strokes": []}


def decode(data):
    return json.loads(data.decode("utf-8"))
