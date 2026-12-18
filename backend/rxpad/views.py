"""
Digital handwritten prescription API (mounted at /api/rxpad/).

Every view checks the hospital and the caller's role itself (listed under
"own-checks" in config/tenancy_exemptions.py). Documents are never served by
URL: ink and PDFs are streamed here, authenticated, with ``no-store``, and
every read is audited.
"""

import uuid

from django.http import HttpResponse
from django.shortcuts import get_object_or_404
from django.utils import timezone
from rest_framework import status
from rest_framework.exceptions import NotFound, PermissionDenied, ValidationError
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from audit.services import record_audit
from encounters.models import Visit
from users.models import StaffRole
from users.permissions import get_linked_patient, get_user_roles

from . import services
from .access import acting_hospital, access_to, doctor_profile, may_void
from .context import paper_context
from .models import HandwrittenPrescription as Rx
from .models import PrescriptionPage
from .pdfbuild import render_prescription_pdf
from .serializers import serialize_page_meta, serialize_prescription, serialize_summary, serialize_version

PDF_CONTENT_TYPE = "application/pdf"


def _page_uuid(value):
    try:
        return uuid.UUID(str(value))
    except ValueError as error:
        raise NotFound() from error


def _load(request, pk, *, write=False, void=False):
    """The prescription and the caller's access, or 404; 403 when the access is not enough."""
    rx = get_object_or_404(
        Rx.objects.select_related("hospital", "patient", "visit", "doctor", "doctor__department", "created_by"), pk=pk,
    )
    access = access_to(request, rx)
    if write and not access.can_write:
        raise PermissionDenied("Only the doctor who wrote this prescription can change it.")
    if void and not may_void(access, rx):
        raise PermissionDenied(
            "Only the doctor who wrote this prescription can cancel it, or the hospital Admin; "
            "a signed prescription can only be cancelled by the Admin."
        )
    return rx, access


def _signing_doctor(request, rx):
    """The author's doctor profile, if the hospital allows them to finalize or sign (verified registration)."""
    doctor = doctor_profile(request.user, rx.hospital_id)
    if doctor is None or doctor.id != rx.doctor_id:
        raise PermissionDenied("Only the doctor this prescription is written as can finalize or sign it.")
    if not doctor.may_sign():
        raise PermissionDenied(
            "This hospital requires a verified registration before you can sign. Ask the hospital Admin to verify it."
        )
    return doctor


class _RxView(APIView):
    permission_classes = [IsAuthenticated]
    throttle_scope = "rxpad"


def _own_patient(user):
    """The patient behind a portal login that holds no staff role at all, else None."""
    if get_user_roles(user):
        return None
    return get_linked_patient(user)


def _own_finished(request, patient):
    """
    A patient's own finished documents. Whatever ``?patient=`` or ``?visit=``
    says, only their own are looked at, and each still passes ``access_to``:
    asking for someone else's gives an empty list, never a refusal that would
    confirm they exist.
    """
    rows = Rx.objects.filter(
        patient=patient, status__in=(Rx.Status.FINALIZED, Rx.Status.SIGNED),
    ).select_related("doctor", "visit", "patient")
    asked = request.query_params.get("patient")
    if asked and str(asked) != str(patient.id):
        return []
    visible = []
    for rx in rows.order_by("-id")[:50]:
        try:
            access_to(request, rx)
        except NotFound:
            continue
        visible.append(serialize_summary(rx))
    return visible


class PrescriptionListCreateView(_RxView):
    """GET ?visit=<id> or ?patient=<id>; POST {visit} opens the visit's pad."""

    def get(self, request):
        patient = _own_patient(request.user)
        if patient is not None:
            return Response({"results": _own_finished(request, patient)})
        hospital_id = acting_hospital(request)
        visit_id, patient_id = request.query_params.get("visit"), request.query_params.get("patient")
        if not (visit_id or patient_id):
            raise ValidationError({"visit": "Give a visit or a patient."})
        rows = Rx.objects.filter(hospital_id=hospital_id).select_related("doctor", "visit", "patient")
        try:
            if visit_id:
                rows = rows.filter(visit_id=int(visit_id))
            if patient_id:
                rows = rows.filter(patient_id=int(patient_id))
        except ValueError as error:
            raise ValidationError({"visit": "Ids are numbers."}) from error
        visible = []
        for rx in rows.order_by("-id")[:50]:
            try:
                access_to(request, rx)
            except NotFound:
                continue
            visible.append(serialize_summary(rx))
        return Response({"results": visible})

    def post(self, request):
        hospital_id = acting_hospital(request)
        if StaffRole.DOCTOR not in get_user_roles(request.user, hospital_id):
            raise PermissionDenied("Only a doctor writes a prescription.")
        visit_id = request.data.get("visit")
        if isinstance(visit_id, bool) or not isinstance(visit_id, int):
            raise ValidationError({"visit": "Choose the visit."})
        visit = Visit.objects.select_related("patient", "hospital").filter(pk=visit_id, hospital_id=hospital_id).first()
        if visit is None:
            raise ValidationError({"visit": "This visit does not exist at this hospital."})
        doctor = doctor_profile(request.user, hospital_id)
        if doctor is None:
            raise PermissionDenied("Your account has no doctor profile at this hospital.")
        if visit.doctor_id != doctor.id:
            raise ValidationError({"visit": "This visit belongs to another doctor."})
        rx, created = services.create_prescription(visit, doctor, request.user, request)
        rx = Rx.objects.select_related("hospital", "patient", "visit", "doctor", "doctor__department").get(pk=rx.pk)
        _, access = _load(request, rx.pk)
        return Response(serialize_prescription(rx, access), status=status.HTTP_201_CREATED if created else status.HTTP_200_OK)


class PrescriptionDetailView(_RxView):
    def get(self, request, pk):
        rx, access = _load(request, pk)
        # Opening a document is audited once; its page reads follow from it.
        record_audit(request, "handwritten_rx.read", rx, details={"pages": rx.pages.count()})
        return Response(serialize_prescription(rx, access))


class PageCollectionView(_RxView):
    def post(self, request, pk):
        _load(request, pk, write=True)
        rx, page = services.add_page(pk, request.user, request)
        rx = Rx.objects.select_related("hospital", "patient", "visit", "doctor", "doctor__department").get(pk=pk)
        _, access = _load(request, pk)
        return Response(serialize_prescription(rx, access), status=status.HTTP_201_CREATED)


class PageDetailView(_RxView):
    def get(self, request, pk, page_id):
        rx, _ = _load(request, pk)
        page = get_object_or_404(PrescriptionPage, prescription=rx, page_id=_page_uuid(page_id))
        document = services.read_page(page)
        response = Response({**serialize_page_meta(page), "document": document})
        response["Cache-Control"] = "private, no-store"
        return response

    def put(self, request, pk, page_id):
        _load(request, pk, write=True)
        page, changed = services.save_page(
            pk, _page_uuid(page_id), request.data.get("base_revision"), request.data.get("document"), request.user,
        )
        return Response({**serialize_page_meta(page), "saved_at": page.updated_at, "changed": changed})

    def delete(self, request, pk, page_id):
        _load(request, pk, write=True)
        services.remove_page(pk, _page_uuid(page_id), request.user, request)
        rx = Rx.objects.select_related("hospital", "patient", "visit", "doctor", "doctor__department").get(pk=pk)
        _, access = _load(request, pk)
        return Response(serialize_prescription(rx, access))


class _TransitionView(_RxView):
    needs_signing_doctor = False
    needs_void = False

    def perform(self, request, rx):
        raise NotImplementedError

    def post(self, request, pk):
        rx, _ = _load(request, pk, write=not self.needs_void, void=self.needs_void)
        if self.needs_signing_doctor:
            _signing_doctor(request, rx)
        result = self.perform(request, rx)
        fresh = Rx.objects.select_related("hospital", "patient", "visit", "doctor", "doctor__department").get(pk=result.pk)
        _, access = _load(request, fresh.pk)
        return Response(serialize_prescription(fresh, access))


class FinalizeView(_TransitionView):
    needs_signing_doctor = True

    def perform(self, request, rx):
        return services.finalize(rx.pk, request.user, request)


class SignView(_TransitionView):
    needs_signing_doctor = True

    def perform(self, request, rx):
        return services.sign(rx.pk, request.user, request)


class VoidView(_TransitionView):
    needs_void = True

    def perform(self, request, rx):
        return services.void(rx.pk, request.data.get("reason"), request.user, request)


class AmendView(_TransitionView):
    needs_signing_doctor = True

    def perform(self, request, rx):
        return services.start_amendment(rx.pk, request.user, request)


class HistoryView(_RxView):
    def get(self, request, pk):
        rx, access = _load(request, pk)
        if access.kind == "patient":
            raise PermissionDenied("Version history is for the hospital's staff.")
        versions = rx.versions.select_related("actor")
        return Response({"results": [serialize_version(v) for v in versions]})


class PdfView(_RxView):
    throttle_scope = "rxpad_pdf"

    def get(self, request, pk):
        rx, access = _load(request, pk)
        pages = list(rx.pages.all())
        documents = [services.read_page(page) for page in pages]
        body = render_prescription_pdf(rx, paper_context(rx), documents, timezone.localtime())
        record_audit(request, "handwritten_rx.pdf", rx, details={"pages": len(pages), "status": rx.status})
        disposition = "inline" if request.query_params.get("inline") in ("1", "true") else "attachment"
        response = HttpResponse(body, content_type=PDF_CONTENT_TYPE)
        response["Content-Disposition"] = f'{disposition}; filename="prescription-HRX-{rx.pk}.pdf"'
        response["Cache-Control"] = "private, no-store"
        response["X-Content-Type-Options"] = "nosniff"
        return response
