"""Fills the PDF writer from a prescription and its paper context."""

from datetime import datetime

from . import pdf


def _age_gender(patient):
    parts = []
    if patient.get("age") is not None:
        parts.append(f"{patient['age']} yrs")
    if patient.get("gender"):
        parts.append(patient["gender"])
    return " / ".join(parts)


def render_prescription_pdf(rx, paper, documents, now: datetime):
    visit_date = datetime.fromisoformat(paper["visit"]["date"])
    patient = paper["patient"]
    signed_line = ""
    if rx.signed_at and rx.signed_by_id:
        signed_line = f"Signed electronically by {paper['doctor']['name']} on {rx.signed_at:%d %b %Y %H:%M}"
    elif rx.finalized_at:
        signed_line = f"Finalized {rx.finalized_at:%d %b %Y %H:%M}"
    amends = f" (amends HRX-{rx.amends_id})" if rx.amends_id else ""
    ctx = pdf.PdfContext(
        hospital_name=paper["hospital"]["name"],
        hospital_lines=tuple(paper["hospital"]["lines"]),
        doctor_name=paper["doctor"]["name"],
        doctor_lines=tuple(paper["doctor"]["lines"]),
        patient_name=patient["name"],
        patient_lines=tuple(line for line in (
            f"UHID: {patient['uhid']}" if patient.get("uhid") else "", _age_gender(patient)) if line),
        visit_lines=(f"Visit ID: {paper['visit']['id']}", f"Date: {visit_date:%d %b %Y %H:%M}"),
        vitals_line=paper["vitals"],
        status=rx.status,
        reference=f"HRX-{rx.pk}{amends}",
        signed_line=signed_line,
        generated_at=now,
    )
    return pdf.build_pdf(ctx, documents)
