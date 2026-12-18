"""
Business rules of the handwritten prescription pad. Views stay thin; every
state change happens here, inside one transaction, with an audit entry.
"""

import hashlib
import logging

from django.core.files.base import ContentFile
from django.db import IntegrityError, transaction
from django.db.models import F
from django.utils import timezone
from rest_framework import status as http
from rest_framework.exceptions import APIException, ValidationError

from audit.services import record_audit

from . import strokes
from .models import HandwrittenPrescription as Rx
from .models import PrescriptionPage, PrescriptionVersion

logger = logging.getLogger(__name__)
MIN_VOID_REASON = 5


class Conflict(APIException):
    status_code = http.HTTP_409_CONFLICT
    default_code = "conflict"

    def __init__(self, message, **extra):
        super().__init__({"code": "conflict", "message": message, **extra})


class StorageUnavailable(APIException):
    status_code = http.HTTP_503_SERVICE_UNAVAILABLE
    default_detail = "The prescription could not be written to storage. Nothing was saved; try again."
    default_code = "storage_unavailable"


class Corrupt(APIException):
    status_code = http.HTTP_500_INTERNAL_SERVER_ERROR
    default_detail = "This page's stored ink failed its integrity check."
    default_code = "integrity_failure"


def _lock(prescription_id):
    return Rx.objects.select_for_update().select_related("hospital", "patient", "visit", "doctor").get(pk=prescription_id)


def _require_draft(rx):
    if rx.status != Rx.Status.DRAFT:
        raise Conflict(f"This prescription is {rx.status.lower()} and can no longer be edited.", status=rx.status)


def _manifest(rx):
    return [
        {"page_id": str(p.page_id), "page_number": p.page_number, "stroke_file": p.stroke_file.name,
         "sha256": p.stroke_sha256, "bytes": p.stroke_bytes, "stroke_count": p.stroke_count}
        for p in rx.pages.all()
    ]


def content_hash(rx):
    joined = "|".join(f"{p.page_number}:{p.stroke_sha256}" for p in rx.pages.all())
    return hashlib.sha256(joined.encode()).hexdigest()


def _event(rx, event, user, note="", snapshot=False):
    return PrescriptionVersion.objects.create(
        prescription=rx, version=rx.version, event=event, actor=user, note=note,
        pages=_manifest(rx) if snapshot else [], content_sha256=rx.content_sha256 if snapshot else "",
    )


def _touch(rx, user, **fields):
    for name, value in fields.items():
        setattr(rx, name, value)
    rx.version += 1
    rx.last_modified_by = user
    rx.save()


# --- reading and writing ink ---------------------------------------------------


def read_page(page):
    """The stored document of a page, verified against its recorded hash."""
    if not page.stroke_file:
        return strokes.empty_document()
    try:
        with page.stroke_file.open("rb") as handle:
            data = handle.read()
    except Exception as error:  # storage backends raise many types
        logger.exception("rxpad: cannot read %s", page.stroke_file.name)
        raise StorageUnavailable("The page could not be read from storage. Try again.") from error
    if hashlib.sha256(data).hexdigest() != page.stroke_sha256:
        logger.error("rxpad: integrity failure on page %s (%s)", page.pk, page.stroke_file.name)
        raise Corrupt()
    return strokes.decode(data)


def _delete_file_if_unreferenced(rx_id, name):
    if not name:
        return
    for version in PrescriptionVersion.objects.filter(prescription_id=rx_id):
        if any(entry.get("stroke_file") == name for entry in version.pages):
            return
    if PrescriptionPage.objects.filter(stroke_file=name).exists():
        return
    try:
        PrescriptionPage._meta.get_field("stroke_file").storage.delete(name)
    except Exception:
        logger.warning("rxpad: could not delete %s", name, exc_info=True)


def save_page(rx_id, page_id, base_revision, raw_document, user):
    """
    Compare-and-set save of one page's ink. Returns (page, created_new_revision).
    The ink is on storage before the database says so; the caller reports
    "saved" only after this returns.
    """
    document = strokes.clean_document(raw_document)
    data, sha = strokes.encode(document)
    if isinstance(base_revision, bool) or not isinstance(base_revision, int) or base_revision < 0:
        raise ValidationError({"base_revision": "Send the revision this save started from."})
    old_name, new_name = "", ""
    try:
        with transaction.atomic():
            rx = _lock(rx_id)
            _require_draft(rx)
            page = rx.pages.select_for_update().filter(page_id=page_id).first()
            if page is None:
                raise Conflict("This page no longer exists; reload the prescription.", reason="page_missing")
            if page.revision != base_revision:
                if page.stroke_sha256 == sha:
                    return page, False  # a retried request whose first answer was lost
                raise Conflict(
                    "This page was changed elsewhere since you opened it.",
                    server_revision=page.revision, reason="stale_revision",
                )
            old_name = page.stroke_file.name
            try:
                page.stroke_file.save(f"{page.page_id}-r{page.revision + 1}.json", ContentFile(data), save=False)
            except Exception as error:
                logger.exception("rxpad: storage write failed for HRX-%s", rx.pk)
                raise StorageUnavailable() from error
            new_name = page.stroke_file.name
            page.stroke_sha256, page.stroke_bytes = sha, len(data)
            page.stroke_count = len(document["strokes"])
            page.revision += 1
            page.save()
            _touch(rx, user)
            transaction.on_commit(lambda: _delete_file_if_unreferenced(rx.pk, old_name))
    except Exception:
        if new_name:
            _delete_file_if_unreferenced(rx_id, new_name)
        raise
    return page, True


# --- lifecycle ------------------------------------------------------------------


def create_prescription(visit, doctor, user, request):
    """The visit's one live prescription document; an existing one is returned as is."""
    existing = Rx.objects.filter(visit=visit, amends__isnull=True).exclude(status=Rx.Status.VOIDED).first()
    if existing is not None:
        return existing, False
    try:
        with transaction.atomic():
            rx = Rx.objects.create(
                hospital_id=visit.hospital_id, patient_id=visit.patient_id, visit=visit, doctor=doctor,
                created_by=user, last_modified_by=user,
            )
            PrescriptionPage.objects.create(prescription=rx, page_number=1)
            _event(rx, PrescriptionVersion.Event.CREATED, user)
    except IntegrityError:  # two requests raced; the other one won
        return Rx.objects.get(visit=visit, amends__isnull=True, status__in=Rx.EDITABLE + Rx.LOCKED), False
    record_audit(request, "handwritten_rx.create", rx, details={"visit": visit.pk, "patient": visit.patient_id})
    return rx, True


def add_page(rx_id, user, request):
    with transaction.atomic():
        rx = _lock(rx_id)
        _require_draft(rx)
        count = rx.pages.count()
        if count >= strokes.MAX_PAGES:
            raise ValidationError({"pages": f"A prescription holds at most {strokes.MAX_PAGES} pages."})
        page = PrescriptionPage.objects.create(prescription=rx, page_number=count + 1)
        _touch(rx, user)
    record_audit(request, "handwritten_rx.page_add", rx, details={"page": page.page_number})
    return rx, page


def remove_page(rx_id, page_id, user, request):
    with transaction.atomic():
        rx = _lock(rx_id)
        _require_draft(rx)
        pages = list(rx.pages.select_for_update())
        page = next((p for p in pages if str(p.page_id) == str(page_id)), None)
        if page is None:
            raise Conflict("This page no longer exists; reload the prescription.", reason="page_missing")
        if len(pages) == 1:
            raise ValidationError({"pages": "A prescription keeps at least one page; clear it instead."})
        removed_name, removed_number = page.stroke_file.name, page.page_number
        page.delete()
        for later in pages:
            if later.page_number > removed_number:
                later.page_number -= 1
                later.save(update_fields=["page_number", "updated_at"])
        _touch(rx, user)
        transaction.on_commit(lambda: _delete_file_if_unreferenced(rx.pk, removed_name))
    record_audit(request, "handwritten_rx.page_remove", rx, details={"page": removed_number})
    return rx


def finalize(rx_id, user, request):
    with transaction.atomic():
        rx = _lock(rx_id)
        _require_draft(rx)
        if not rx.pages.filter(stroke_count__gt=0).exists():
            raise ValidationError({"pages": "There is no handwriting on any page yet."})
        rx.content_sha256 = content_hash(rx)
        _touch(rx, user, status=Rx.Status.FINALIZED, finalized_at=timezone.now(), finalized_by=user)
        _event(rx, PrescriptionVersion.Event.FINALIZED, user, snapshot=True)
    record_audit(request, "handwritten_rx.finalize", rx, details={"version": rx.version, "sha256": rx.content_sha256})
    return rx


def sign(rx_id, user, request):
    with transaction.atomic():
        rx = _lock(rx_id)
        if rx.status != Rx.Status.FINALIZED:
            raise Conflict("Only a finalized prescription can be signed.", status=rx.status)
        _touch(rx, user, status=Rx.Status.SIGNED, signed_at=timezone.now(), signed_by=user)
        _event(rx, PrescriptionVersion.Event.SIGNED, user, snapshot=True)
    record_audit(request, "handwritten_rx.sign", rx, details={"version": rx.version})
    return rx


def void(rx_id, reason, user, request):
    reason = (reason or "").strip()
    if len(reason) < MIN_VOID_REASON:
        raise ValidationError({"reason": "Say why this prescription is being cancelled."})
    with transaction.atomic():
        rx = _lock(rx_id)
        if rx.status == Rx.Status.VOIDED:
            raise Conflict("This prescription is already cancelled.", status=rx.status)
        # An open amendment of this document cannot outlive it.
        for amendment in rx.amendments.select_for_update().filter(status=Rx.Status.DRAFT):
            _touch(amendment, user, status=Rx.Status.VOIDED, voided_at=timezone.now(), voided_by=user,
                   void_reason=f"HRX-{rx.pk} was cancelled: {reason}")
            _event(amendment, PrescriptionVersion.Event.VOIDED, user, note=reason, snapshot=True)
        _touch(rx, user, status=Rx.Status.VOIDED, voided_at=timezone.now(), voided_by=user, void_reason=reason)
        _event(rx, PrescriptionVersion.Event.VOIDED, user, note=reason, snapshot=True)
    record_audit(request, "handwritten_rx.void", rx, details={"reason": reason})
    return rx


def start_amendment(rx_id, user, request):
    """A correction of a finalized prescription: a new draft holding a copy of its pages."""
    with transaction.atomic():
        original = _lock(rx_id)
        if original.status not in Rx.LOCKED:
            raise Conflict("Only a finalized or signed prescription is amended; edit a draft directly.", status=original.status)
        if original.amendments.filter(status=Rx.Status.DRAFT).exists():
            raise Conflict("An amendment of this prescription is already open.", reason="amendment_open")
        copy = Rx.objects.create(
            hospital=original.hospital, patient=original.patient, visit=original.visit, doctor=original.doctor,
            created_by=user, last_modified_by=user, amends=original,
        )
        for page in original.pages.all():
            clone = PrescriptionPage(
                prescription=copy, page_number=page.page_number, stroke_sha256=page.stroke_sha256,
                stroke_bytes=page.stroke_bytes, stroke_count=page.stroke_count, revision=1 if page.stroke_file else 0,
            )
            if page.stroke_file:
                document = read_page(page)
                data, _ = strokes.encode(document)
                clone.stroke_file.save(f"{clone.page_id}-r1.json", ContentFile(data), save=False)
            clone.save()
        _event(copy, PrescriptionVersion.Event.CREATED, user, note=f"Amendment of HRX-{original.pk}")
        _event(original, PrescriptionVersion.Event.AMENDMENT_STARTED, user, note=f"Amendment HRX-{copy.pk}")
    record_audit(request, "handwritten_rx.amend", copy, details={"amends": original.pk})
    return copy
