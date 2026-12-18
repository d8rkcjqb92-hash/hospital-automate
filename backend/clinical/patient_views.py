"""
Read-only views of a portal patient's own vitals and consultations.

A patient reaches only rows of their own patient record. Consultations are
limited to notes the doctor has signed and that were not withdrawn as entered
in error; vitals leave out who took the reading and the staff comments.
"""
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from users.permissions import IsLinkedPatient, get_linked_patient

from .models import ClinicalNote, Diagnosis, VitalSign

MAX_ROWS = 50

VITAL_FIELDS = (
    "weight", "height", "systolic_bp", "diastolic_bp", "temperature", "respiratory_rate",
    "heart_rate", "blood_sugar", "spo2", "pain_score",
)
NOTE_FIELDS = ("chief_complaint", "examination", "assessment", "plan")


class _OwnRecordsView(APIView):
    """GET only: the base view has no write handlers, so every other method answers 405."""

    permission_classes = [IsAuthenticated, IsLinkedPatient]

    def get(self, request):
        patient = get_linked_patient(request.user)
        return Response({"results": self.rows(patient)})

    def rows(self, patient):
        raise NotImplementedError


class MyVitalsView(_OwnRecordsView):
    def rows(self, patient):
        readings = (
            VitalSign.objects.filter(visit__patient=patient, entered_in_error_at__isnull=True)
            .select_related("visit__hospital")
            .order_by("-recorded_at", "-id")[:MAX_ROWS]
        )
        return [
            {
                "id": reading.id,
                "visit": reading.visit_id,
                "hospital_name": reading.visit.hospital.name,
                "recorded_at": reading.recorded_at,
                **{field: getattr(reading, field) for field in VITAL_FIELDS},
            }
            for reading in readings
        ]


class MyConsultationsView(_OwnRecordsView):
    def rows(self, patient):
        notes = list(
            ClinicalNote.objects.filter(
                visit__patient=patient, signed_at__isnull=False, entered_in_error_at__isnull=True)
            .select_related("visit__hospital", "doctor")
            .order_by("-signed_at", "-id")[:MAX_ROWS]
        )
        diagnoses = self._signed_diagnoses({note.visit_id for note in notes})
        return [
            {
                "id": note.id,
                "visit": note.visit_id,
                "hospital_name": note.visit.hospital.name,
                "doctor_name": note.doctor.name if note.doctor_id else "",
                "signed_at": note.signed_at,
                **{field: getattr(note, field) for field in NOTE_FIELDS},
                "diagnoses": diagnoses.get(note.visit_id, []),
            }
            for note in notes
        ]

    @staticmethod
    def _signed_diagnoses(visit_ids):
        by_visit = {}
        signed = Diagnosis.objects.filter(
            visit_id__in=visit_ids, signed_at__isnull=False, entered_in_error_at__isnull=True
        ).order_by("created_at", "id")
        for diagnosis in signed:
            by_visit.setdefault(diagnosis.visit_id, []).append(diagnosis.name)
        return by_visit
