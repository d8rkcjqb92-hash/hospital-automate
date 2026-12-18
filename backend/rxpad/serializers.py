"""Plain-dict serializers: the shapes are small and fixed, and the ink is never in a list."""

from .access import may_void
from .context import paper_context


def _user(user):
    return {"id": user.id, "name": user.get_full_name() or user.get_username()} if user else None


def serialize_page_meta(page):
    return {
        "page_id": str(page.page_id), "page_number": page.page_number, "revision": page.revision,
        "sha256": page.stroke_sha256, "stroke_count": page.stroke_count, "stroke_bytes": page.stroke_bytes,
        "width": page.page_width, "height": page.page_height,
    }


def serialize_summary(rx):
    return {
        "id": rx.id, "visit": rx.visit_id, "patient": rx.patient_id, "doctor": rx.doctor.name,
        "status": rx.status, "version": rx.version, "amends": rx.amends_id,
        "created_at": rx.created_at, "updated_at": rx.updated_at, "finalized_at": rx.finalized_at,
    }


def serialize_prescription(rx, access):
    pages = [serialize_page_meta(page) for page in rx.pages.all()]
    return {
        **serialize_summary(rx),
        "hospital": rx.hospital_id,
        "doctor_id": rx.doctor_id,
        "created_by": _user(rx.created_by),
        "content_sha256": rx.content_sha256,
        "signed_at": rx.signed_at, "voided_at": rx.voided_at, "void_reason": rx.void_reason,
        "is_editable": rx.is_editable and access.can_write,
        "can": {"write": access.can_write, "void": may_void(access, rx), "amend": access.can_write and rx.status in rx.LOCKED},
        "pages": pages,
        "amendments": [{"id": a.id, "status": a.status} for a in rx.amendments.all()],
        "paper": paper_context(rx),
        # A handwritten prescription is never an order: it does not reach pharmacy, stock or billing.
        "is_structured_order": False,
    }


def serialize_version(version):
    return {
        "id": version.id, "version": version.version, "event": version.event, "note": version.note,
        "actor": _user(version.actor), "created_at": version.created_at,
        "content_sha256": version.content_sha256,
        "pages": [{"page_number": p["page_number"], "sha256": p["sha256"], "stroke_count": p["stroke_count"]}
                  for p in version.pages],
    }
