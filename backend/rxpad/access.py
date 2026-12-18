"""Who may do what with a handwritten prescription."""

from dataclasses import dataclass

from rest_framework.exceptions import NotFound, PermissionDenied, ValidationError

from doctors.models import Doctor
from users.care_scope import may_use_patient
from users.models import StaffRole
from users.permissions import get_linked_patient, get_request_hospital_id, get_user_hospital_ids, get_user_roles

READ_STAFF = (StaffRole.ADMIN, StaffRole.HOSPITAL_MANAGER)


@dataclass(frozen=True)
class Access:
    kind: str  # "doctor", "admin", "patient"
    can_read: bool
    can_write: bool  # edit a draft, finalize, sign, amend: the author only
    can_void: bool


def acting_hospital(request):
    """The hospital the request acts in; it must be one the user belongs to."""
    hospital_id = get_request_hospital_id(request)
    if hospital_id is None:
        raise ValidationError({"hospital": "Say which hospital you are acting in (X-Hospital-ID)."})
    if hospital_id not in get_user_hospital_ids(request.user):
        raise PermissionDenied("You are not a member of that hospital.")
    return hospital_id


def doctor_profile(user, hospital_id):
    return Doctor.objects.select_related("hospital", "department").filter(user=user, hospital_id=hospital_id).first()


def may_void(access, prescription):
    """Anyone allowed to void may do so, except that only an Admin cancels a signed document."""
    if not access.can_void:
        return False
    return prescription.status != prescription.Status.SIGNED or access.kind == "admin"


def access_to(request, prescription):
    """
    Access of the signed-in user to ``prescription``. Anything not allowed is
    a 404, so another hospital's document is indistinguishable from none.
    """
    user = request.user
    roles = get_user_roles(user, prescription.hospital_id)
    header = get_request_hospital_id(request)
    if roles and header is not None and header != prescription.hospital_id:
        raise NotFound()
    if StaffRole.DOCTOR in roles:
        author = prescription.created_by_id == user.id
        if not author:
            # Another doctor of the patient sees the finished document, never
            # the author's unfinished draft.
            finished = prescription.status != prescription.Status.DRAFT
            if not finished or not may_use_patient(user, prescription.patient_id, [prescription.hospital_id]):
                raise NotFound()
        return Access("doctor", True, author, author)
    if StaffRole.ADMIN in roles or StaffRole.HOSPITAL_MANAGER in roles:
        return Access("admin", True, False, StaffRole.ADMIN in roles)
    if not roles:
        patient = get_linked_patient(user)
        if patient is not None and patient.id == prescription.patient_id and prescription.status in (
            prescription.Status.FINALIZED, prescription.Status.SIGNED,
        ):
            return Access("patient", True, False, False)
    raise NotFound()
