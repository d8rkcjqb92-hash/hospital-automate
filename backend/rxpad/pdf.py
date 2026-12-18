"""
A dependency-free PDF writer for handwritten prescriptions.

Each page is the paper (hospital header, doctor and patient blocks, ruling,
signature line, footer) with the doctor's ink drawn on top as true vector
paths, so the file stays sharp at any zoom. Only the 14 standard PDF fonts are
used, which cover Latin text; characters outside Windows-1252 print as "?".
"""

import zlib
from dataclasses import dataclass, field
from datetime import datetime

from .strokes import PAGE_HEIGHT, PAGE_WIDTH, effective_width

PT_W, PT_H = 595.28, 841.89
SCALE = PT_W / PAGE_WIDTH
TEAL = (0.059, 0.463, 0.431)
INK_GREY = (0.35, 0.38, 0.42)
LINE_GREY = (0.82, 0.86, 0.88)
HEADER_BOTTOM = 215  # page units: below this the writing area starts
SIGNATURE_TOP = 1010
WIDTH_STEP = 0.15
STATUS_MARKS = {"Draft": "DRAFT", "Voided": "VOID"}


@dataclass(frozen=True)
class PdfContext:
    hospital_name: str
    hospital_lines: tuple = ()
    doctor_name: str = ""
    doctor_lines: tuple = ()
    patient_name: str = ""
    patient_lines: tuple = ()
    visit_lines: tuple = ()
    vitals_line: str = ""
    status: str = "Draft"
    reference: str = ""
    signed_line: str = ""
    generated_at: datetime = field(default_factory=datetime.now)


def _text(value):
    return str(value).encode("cp1252", "replace").decode("cp1252")


def _esc(value):
    return _text(value).replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")


def _num(value):
    return f"{value:.2f}".rstrip("0").rstrip(".") or "0"


def _rgb(color):
    return tuple(int(color[i:i + 2], 16) / 255 for i in (1, 3, 5))


class _Canvas:
    """Accumulates one page's content stream. y is measured from the top in page units."""

    def __init__(self):
        self.ops = []

    def raw(self, op):
        self.ops.append(op)

    def pt(self, x, y):
        return _num(x * SCALE), _num(PT_H - y * SCALE)

    def text(self, x, y, value, size=9, bold=False, color=(0, 0, 0), align="left"):
        font = "F2" if bold else "F1"
        width = _approx_width(value, size, bold)
        if align == "right":
            x -= width / SCALE
        elif align == "center":
            x -= width / SCALE / 2
        px, py = self.pt(x, y)
        r, g, b = color
        self.raw(f"BT /{font} {size} Tf {_num(r)} {_num(g)} {_num(b)} rg {px} {py} Td ({_esc(value)}) Tj ET")

    def line(self, x1, y1, x2, y2, color=LINE_GREY, width=0.5):
        r, g, b = color
        ax, ay = self.pt(x1, y1)
        bx, by = self.pt(x2, y2)
        self.raw(f"{_num(r)} {_num(g)} {_num(b)} RG {_num(width)} w {ax} {ay} m {bx} {by} l S")

    def watermark(self, label):
        self.raw("q /GSW gs 0.6 0.6 0.6 rg")
        self.raw(f"0.866 0.5 -0.5 0.866 {_num(PT_W * 0.17)} {_num(PT_H * 0.30)} cm")
        self.raw(f"BT /F2 96 Tf 0 0 Td ({_esc(label)}) Tj ET Q")


def _approx_width(value, size, bold):
    # Helvetica averages ~0.5 em (0.55 bold); good enough to right/centre align short strings.
    return len(_text(value)) * size * (0.55 if bold else 0.5)


def _paper(canvas, ctx, page_number, page_count):
    canvas.raw(f"{_num(TEAL[0])} {_num(TEAL[1])} {_num(TEAL[2])} rg")
    canvas.text(40, 52, ctx.hospital_name, 16, True, TEAL)
    y = 68
    for line in ctx.hospital_lines:
        canvas.text(40, y, line, 8, False, INK_GREY)
        y += 11
    canvas.text(PAGE_WIDTH - 40, 52, ctx.doctor_name, 11, True, (0, 0, 0), "right")
    y = 66
    for line in ctx.doctor_lines:
        canvas.text(PAGE_WIDTH - 40, y, line, 8, False, INK_GREY, "right")
        y += 11
    canvas.line(40, 106, PAGE_WIDTH - 40, 106, TEAL, 1.2)
    canvas.text(40, 124, "Patient", 7, True, INK_GREY)
    canvas.text(40, 137, ctx.patient_name, 10.5, True)
    y = 149
    for line in ctx.patient_lines:
        canvas.text(40, y, line, 8, False, (0, 0, 0))
        y += 11
    canvas.text(PAGE_WIDTH - 40, 124, "Visit", 7, True, INK_GREY, "right")
    y = 137
    for line in ctx.visit_lines:
        canvas.text(PAGE_WIDTH - 40, y, line, 8, False, (0, 0, 0), "right")
        y += 11
    if ctx.vitals_line:
        canvas.text(40, 196, ctx.vitals_line, 8, False, INK_GREY)
    canvas.line(40, HEADER_BOTTOM - 8, PAGE_WIDTH - 40, HEADER_BOTTOM - 8, LINE_GREY, 0.8)
    # Light ruling and a left margin line, like a prescription pad.
    rule = HEADER_BOTTOM + 28
    while rule < SIGNATURE_TOP - 10:
        canvas.line(40, rule, PAGE_WIDTH - 40, rule, (0.9, 0.93, 0.94), 0.4)
        rule += 34
    canvas.line(86, HEADER_BOTTOM, 86, SIGNATURE_TOP - 10, (0.95, 0.78, 0.78), 0.6)
    canvas.line(PAGE_WIDTH - 260, SIGNATURE_TOP + 40, PAGE_WIDTH - 40, SIGNATURE_TOP + 40, INK_GREY, 0.7)
    canvas.text(PAGE_WIDTH - 40, SIGNATURE_TOP + 53, "Doctor's signature", 7.5, False, INK_GREY, "right")
    if ctx.signed_line:
        canvas.text(40, SIGNATURE_TOP + 53, ctx.signed_line, 7.5, False, INK_GREY)
    canvas.line(40, 1080, PAGE_WIDTH - 40, 1080, LINE_GREY, 0.6)
    footer = " · ".join(part for part in (ctx.hospital_name, *ctx.hospital_lines[:1]) if part)
    canvas.text(40, 1095, footer, 7, False, INK_GREY)
    canvas.text(PAGE_WIDTH - 40, 1095, f"Page {page_number} of {page_count}", 7.5, True, INK_GREY, "right")
    stamp = ctx.generated_at.strftime("%d %b %Y %H:%M")
    canvas.text(40, 1106, f"{ctx.reference} · Handwritten prescription · {ctx.status} · printed {stamp}", 6.5, False, INK_GREY)


def _ink(canvas, document):
    for stroke in document["strokes"]:
        r, g, b = _rgb(stroke["color"])
        highlighter = stroke["tool"] == "highlighter"
        canvas.raw("q")
        canvas.raw("/GSH gs" if highlighter else ("/GSP gs" if stroke["tool"] == "pencil" else "/GS1 gs"))
        canvas.raw(f"{_num(r)} {_num(g)} {_num(b)} RG {'2' if highlighter else '1'} J 1 j")
        pts = stroke["pts"]
        points = [(pts[i], pts[i + 1], pts[i + 2]) for i in range(0, len(pts), 3)]
        _stroke_path(canvas, points, stroke)
        canvas.raw("Q")


def _stroke_path(canvas, points, stroke):
    """Draw consecutive segments of the same quantised width as one polyline."""
    width = stroke["width"]
    tool = stroke["tool"]

    def seg_width(a, b):
        return max(0.2, round(effective_width(width, (a[2] + b[2]) / 2, tool) * SCALE / WIDTH_STEP) * WIDTH_STEP)

    if len(points) == 1:
        x, y, p = points[0]
        ax, ay = canvas.pt(x, y)
        canvas.raw(f"{_num(max(0.2, effective_width(width, p, tool) * SCALE))} w {ax} {ay} m {ax} {ay} l S")
        return
    run, run_width = [points[0]], None
    for a, b in zip(points, points[1:]):
        current = seg_width(a, b)
        if run_width is not None and current != run_width:
            _flush(canvas, run, run_width)
            run = [a]
        run_width = current
        run.append(b)
    _flush(canvas, run, run_width)


def _flush(canvas, run, width):
    first = canvas.pt(run[0][0], run[0][1])
    ops = [f"{_num(width)} w {first[0]} {first[1]} m"]
    ops.extend("{} {} l".format(*canvas.pt(x, y)) for x, y, _ in run[1:])
    canvas.raw(" ".join(ops) + " S")


def build_pdf(ctx, documents):
    """``documents`` is one cleaned stroke document per page, in order. Returns PDF bytes."""
    count = max(1, len(documents))
    documents = list(documents) or [{"strokes": []}]
    objects = []  # index i holds object i+1

    def add(body):
        objects.append(body)
        return len(objects)

    catalog = add(None)
    pages_obj = add(None)
    f1 = add(b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>")
    f2 = add(b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>")
    gs = add(
        b"<< /GS1 << /Type /ExtGState /CA 1 /ca 1 >> /GSP << /Type /ExtGState /CA 0.8 /ca 0.8 >> "
        b"/GSH << /Type /ExtGState /CA 0.35 /ca 0.35 >> /GSW << /Type /ExtGState /CA 0.08 /ca 0.08 >> >>"
    )
    info = add(
        f"<< /Title ({_esc('Handwritten prescription ' + ctx.reference)}) /Producer (Hospital Automate) "
        f"/Creator (Hospital Automate digital prescription pad) >>".encode("latin-1")
    )
    page_ids = []
    for number, document in enumerate(documents, start=1):
        canvas = _Canvas()
        mark = STATUS_MARKS.get(ctx.status)
        if mark:
            canvas.watermark(mark)
        _paper(canvas, ctx, number, count)
        _ink(canvas, document)
        stream = zlib.compress("\n".join(canvas.ops).encode("latin-1", "replace"))
        content = add(b"<< /Filter /FlateDecode /Length %d >>\nstream\n" % len(stream) + stream + b"\nendstream")
        page_ids.append(add(
            f"<< /Type /Page /Parent {pages_obj} 0 R /MediaBox [0 0 {PT_W} {PT_H}] "
            f"/Resources << /Font << /F1 {f1} 0 R /F2 {f2} 0 R >> /ExtGState {gs} 0 R >> "
            f"/Contents {content} 0 R >>".encode("latin-1")
        ))
    objects[catalog - 1] = f"<< /Type /Catalog /Pages {pages_obj} 0 R >>".encode("latin-1")
    kids = " ".join(f"{i} 0 R" for i in page_ids)
    objects[pages_obj - 1] = f"<< /Type /Pages /Kids [{kids}] /Count {len(page_ids)} >>".encode("latin-1")

    out = bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n")
    offsets = []
    for number, body in enumerate(objects, start=1):
        offsets.append(len(out))
        out += f"{number} 0 obj\n".encode() + body + b"\nendobj\n"
    xref = len(out)
    out += f"xref\n0 {len(objects) + 1}\n0000000000 65535 f \n".encode()
    for offset in offsets:
        out += f"{offset:010d} 00000 n \n".encode()
    out += f"trailer\n<< /Size {len(objects) + 1} /Root {catalog} 0 R /Info {info} 0 R >>\nstartxref\n{xref}\n%%EOF\n".encode()
    return bytes(out)
