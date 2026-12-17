"""
Who is asking, and in which hospital.

Every chat request (and every few seconds of a streamed reply) resolves the
caller here, from the database. A hospital id from a client or a model only
says which hospital is meant; it never grants anything.
"""
from __future__ import annotations

from dataclasses import dataclass

from django.contrib.auth import get_user_model

from users.permissions import get_linked_patient, get_user_hospital_ids, get_user_roles, is_active_staff
from users.role_permissions import permissions_for

PATIENT = "patient"
STAFF = "staff"


@dataclass(frozen=True)
class ChatActor:
    """A caller whose active membership of ``hospital_id`` has just been checked."""

    user: object
    hospital_id: int
    kind: str
    roles: tuple[str, ...] = ()
    patient: object | None = None

    @property
    def is_staff(self) -> bool:
        return self.kind == STAFF

    @property
    def opened_as(self) -> str:
        """What a conversation begun by this caller remembers about them."""
        return f"{STAFF}:{','.join(sorted(self.roles))}" if self.is_staff else PATIENT

    def may_open(self, opened_as: str) -> bool:
        """
        Whether a conversation begun as ``opened_as`` may still be read: a
        patient's by that patient, a staff member's while they hold at least
        the roles they had then.
        """
        if not opened_as:
            # From before this was recorded. Only someone who was never staff surely asked as a patient.
            return not self.is_staff and not hasattr(self.user, "staff_profile")
        kind, _, roles = opened_as.partition(":")
        if kind != self.kind:
            return False
        return not self.is_staff or set(filter(None, roles.split(","))) <= set(self.roles)

    def may(self, permission: str) -> bool:
        """Whether a staff member holds e.g. ``"Laboratory.View"`` here (users/role_permissions.py)."""
        return self.is_staff and permission in permissions_for(self.user, self.hospital_id)


def patient_hospital_ids(patient) -> set[int]:
    """
    Active hospitals where the patient is registered. A membership row decides
    when there is one, so a deactivated membership is refused even for the
    hospital that first registered the patient.
    """
    from hospital.models import Hospital

    memberships = dict(patient.hospital_memberships.values_list("hospital_id", "is_active"))
    ids = {hospital_id for hospital_id, is_active in memberships.items() if is_active}
    if patient.hospital_id and patient.hospital_id not in memberships:
        ids.add(patient.hospital_id)
    return set(Hospital.objects.filter(pk__in=ids, is_active=True).values_list("pk", flat=True))


def accessible_hospital_ids(user) -> set[int]:
    """Hospitals whose chat this user may use now. Active staff act as staff, as in the portal."""
    if is_active_staff(user):
        return set(get_user_hospital_ids(user))
    patient = get_linked_patient(user)
    return patient_hospital_ids(patient) if patient is not None else set()


def resolve_actor(user, hospital_id: int) -> ChatActor | None:
    """The caller acting in ``hospital_id``, or None when they have no active access to it."""
    if hospital_id not in accessible_hospital_ids(user):
        return None
    if is_active_staff(user):
        roles = tuple(get_user_roles(user, hospital_id))
        return ChatActor(user, hospital_id, STAFF, roles=roles) if roles else None
    return ChatActor(user, hospital_id, PATIENT, patient=get_linked_patient(user))


def still_allowed(user_id: int, hospital_id: int, session_id=None, opened_as: str | None = None) -> bool:
    """
    Re-check a caller while a reply is being streamed: the account, the device
    session, the hospital membership and the role, all read again from the database.
    """
    from users.tokens import is_session_revoked

    user = get_user_model().objects.filter(pk=user_id, is_active=True).first()
    if user is None or (session_id is not None and is_session_revoked(session_id)):
        return False
    actor = resolve_actor(user, hospital_id)
    return actor is not None and (opened_as is None or actor.may_open(opened_as))
