"""
A portal patient's own blood requests, status only.

The clinical indication, cross-match result, compatibility notes and the
recipient's group stay with the clinical team; so do stock levels.
"""
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from users.permissions import IsLinkedPatient, get_linked_patient

from .models import BloodRequest

MAX_ROWS = 50


class MyBloodRequestsView(APIView):
    """GET only; any other method answers 405."""

    permission_classes = [IsAuthenticated, IsLinkedPatient]

    def get(self, request):
        patient = get_linked_patient(request.user)
        requests = (
            BloodRequest.objects.filter(patient=patient)
            .select_related("hospital")
            .order_by("-created_at", "-id")[:MAX_ROWS]
        )
        return Response({"results": [
            {
                "id": row.id,
                "hospital_name": row.hospital.name,
                "blood_group": row.blood_group,
                "component": row.component,
                "units": row.units,
                "status": row.status,
                "created_at": row.created_at,
                "updated_at": row.updated_at,
            }
            for row in requests
        ]})
