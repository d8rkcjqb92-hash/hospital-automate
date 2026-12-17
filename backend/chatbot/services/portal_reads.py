"""
Reads hospital records through the portal's own viewsets.

The chat must never show more than the matching page would, so it does not
repeat the rules: it asks the viewset for its permission check, the hospital's
module restrictions and its queryset (hospital scope, doctor/nurse care scope,
"released only" for patients). A rule changed in the portal changes here too.
"""
from __future__ import annotations

from django.http import HttpRequest
from rest_framework.exceptions import PermissionDenied
from rest_framework.request import Request

from audit.read_audit import audit_patient_read
from audit.services import record_audit
from chatbot.services.access import ChatActor
from hospital.models import RoleModuleRestriction
from users.module_access import APP_MODULES, check_module_access
from users.role_permissions import restricted_modules

# Request headers the audit log needs to record where a read came from.
_ADDRESS_HEADERS = ("REMOTE_ADDR", "HTTP_X_FORWARDED_FOR")


def _list_request(actor: ChatActor, meta: dict) -> Request:
    """A GET of the viewset's list by this caller, in the hospital already checked for them."""
    http_request = HttpRequest()
    http_request.method = "GET"
    http_request.META = {key: meta[key] for key in _ADDRESS_HEADERS if key in meta}
    request = Request(http_request)
    request.user = actor.user
    # Where get_request_hospital_id keeps the acting hospital.
    request._hms_hospital_id = actor.hospital_id
    return request


class PortalRead:
    """One viewset, as this caller would see its list page."""

    def __init__(self, viewset_class, actor: ChatActor, meta: dict | None = None):
        self._actor = actor
        self._view = viewset_class()
        self._view.action = "list"
        self._view.args, self._view.kwargs, self._view.format_kwarg = (), {}, None
        self._view.request = _list_request(actor, meta or {})

    def queryset(self):
        """The rows this caller may list. Raises PermissionDenied when the page is closed to them."""
        self._view.check_permissions(self._view.request)
        check_module_access(self._view, self._view.request, [self._actor.hospital_id])
        queryset = self._view.get_queryset()
        self._refuse_switched_off_module(queryset.model)
        return queryset

    def _refuse_switched_off_module(self, model) -> None:
        """
        check_module_access cannot tell the module of a viewset that declares no
        ``queryset`` (billing), so the restriction is also checked by model here.
        """
        module = getattr(self._view, "access_module", None) or APP_MODULES.get(model._meta.app_label)
        restrictions = restricted_modules(self._actor.user, self._actor.hospital_id)
        if restrictions.get(module) == RoleModuleRestriction.NONE:
            raise PermissionDenied(f"{module} is turned off for your role at this hospital.")

    def audit(self, rows: list) -> None:
        """Record that these rows were shown in the chat. Never raises."""
        if not rows:
            return
        if self._actor.is_staff:
            # The same entry the portal's list page writes, break-glass included.
            audit_patient_read(self._view, "list", [row.pk for row in rows])
            return
        record_audit(
            self._view.request, "chatbot.own_records_read", hospital=self._actor.hospital_id,
            details={"model": rows[0]._meta.label, "patient_ids": [self._actor.patient.pk], "count": len(rows)},
        )
