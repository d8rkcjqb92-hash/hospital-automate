"""
Digital handwritten prescription pad.

A handwritten prescription is the doctor's own ink on paper-like pages, kept as
editable vector strokes. It is a clinical document only: it never creates a
pharmacy order, a dispense, a stock movement or a bill, and nothing converts
it into the structured ``clinical.Prescription`` (which stays the only record
the pharmacy acts on).
"""

import uuid

from django.conf import settings
from django.db import models
from django.db.models import Q

from .storage import page_file_name, rxpad_storage


class HandwrittenPrescription(models.Model):
    class Status(models.TextChoices):
        DRAFT = "Draft", "Draft"
        FINALIZED = "Finalized", "Finalized"
        SIGNED = "Signed", "Signed"
        VOIDED = "Voided", "Voided"

    EDITABLE = (Status.DRAFT,)
    LOCKED = (Status.FINALIZED, Status.SIGNED)

    hospital = models.ForeignKey("hospital.Hospital", on_delete=models.PROTECT, related_name="handwritten_prescriptions")
    patient = models.ForeignKey("patients.Patient", on_delete=models.PROTECT, related_name="handwritten_prescriptions")
    visit = models.ForeignKey("encounters.Visit", on_delete=models.PROTECT, related_name="handwritten_prescriptions")
    # The doctor profile the prescription is written as; the printed name,
    # qualification and registration come from it, never from the client.
    doctor = models.ForeignKey("doctors.Doctor", on_delete=models.PROTECT, related_name="handwritten_prescriptions")
    status = models.CharField(max_length=12, choices=Status.choices, default=Status.DRAFT, db_index=True)
    # Counts every change to the document (page saved, added, removed, state change).
    version = models.PositiveIntegerField(default=1)
    # A correction of a finalized prescription is a new document pointing here.
    amends = models.ForeignKey("self", on_delete=models.PROTECT, null=True, blank=True, related_name="amendments")
    # SHA-256 over the page hashes at finalization: later tampering shows.
    content_sha256 = models.CharField(max_length=64, blank=True, default="")

    created_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, related_name="+")
    last_modified_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, related_name="+")
    finalized_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name="+")
    signed_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name="+")
    voided_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name="+")
    void_reason = models.TextField(blank=True, default="")

    created_at = models.DateTimeField(auto_now_add=True, db_index=True)
    updated_at = models.DateTimeField(auto_now=True)
    finalized_at = models.DateTimeField(null=True, blank=True)
    signed_at = models.DateTimeField(null=True, blank=True)
    voided_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["hospital", "created_at"]),
            models.Index(fields=["patient", "created_at"]),
            models.Index(fields=["visit", "status"]),
        ]
        constraints = [
            # Each visit has one live prescription document of its own; a
            # correction (``amends`` set) or a voided one does not count.
            models.UniqueConstraint(
                fields=["visit"],
                condition=Q(amends__isnull=True) & ~Q(status="Voided"),
                name="rxpad_one_live_document_per_visit",
            ),
            # One open amendment per prescription at a time.
            models.UniqueConstraint(
                fields=["amends"],
                condition=Q(amends__isnull=False) & Q(status="Draft"),
                name="rxpad_one_open_amendment",
            ),
        ]

    def __str__(self):
        return f"HRX-{self.pk} ({self.status})"

    @property
    def is_editable(self):
        return self.status in self.EDITABLE


class PrescriptionPage(models.Model):
    """One page of ink. ``page_number`` is the order; ``page_id`` is the stable id clients use."""

    prescription = models.ForeignKey(HandwrittenPrescription, on_delete=models.CASCADE, related_name="pages")
    page_id = models.UUIDField(default=uuid.uuid4, editable=False, unique=True)
    page_number = models.PositiveIntegerField()
    stroke_file = models.FileField(
        upload_to=page_file_name, storage=rxpad_storage, max_length=255, blank=True, default="",
    )
    stroke_sha256 = models.CharField(max_length=64, blank=True, default="")
    stroke_bytes = models.PositiveIntegerField(default=0)
    stroke_count = models.PositiveIntegerField(default=0)
    page_width = models.PositiveIntegerField(default=794)
    page_height = models.PositiveIntegerField(default=1123)
    # Compare-and-set counter: a save names the revision it started from.
    revision = models.PositiveIntegerField(default=0)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["prescription_id", "page_number"]
        constraints = [
            models.UniqueConstraint(fields=["prescription", "page_number"], name="rxpad_unique_page_number"),
        ]

    def __str__(self):
        return f"HRX-{self.prescription_id} p{self.page_number}"


class PrescriptionVersion(models.Model):
    """
    An immutable record of a lifecycle event with the pages as they were, so a
    finalized prescription's earlier states stay retrievable.
    """

    class Event(models.TextChoices):
        CREATED = "created", "Created"
        FINALIZED = "finalized", "Finalized"
        SIGNED = "signed", "Signed"
        VOIDED = "voided", "Voided"
        AMENDMENT_STARTED = "amendment_started", "Amendment started"

    prescription = models.ForeignKey(HandwrittenPrescription, on_delete=models.CASCADE, related_name="versions")
    version = models.PositiveIntegerField()
    event = models.CharField(max_length=20, choices=Event.choices)
    actor = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, related_name="+")
    note = models.TextField(blank=True, default="")
    # [{page_id, page_number, stroke_file, sha256, bytes, stroke_count}, ...]
    pages = models.JSONField(default=list, blank=True)
    content_sha256 = models.CharField(max_length=64, blank=True, default="")
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        ordering = ["created_at", "pk"]
        indexes = [models.Index(fields=["prescription", "created_at"])]
