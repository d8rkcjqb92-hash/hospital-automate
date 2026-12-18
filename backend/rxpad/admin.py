from django.contrib import admin

from .models import HandwrittenPrescription, PrescriptionPage, PrescriptionVersion


class ReadOnlyAdmin(admin.ModelAdmin):
    """Clinical records are corrected through amendments, never edited or deleted in the admin."""

    def has_add_permission(self, request):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False


@admin.register(HandwrittenPrescription)
class HandwrittenPrescriptionAdmin(ReadOnlyAdmin):
    list_display = ("id", "hospital", "patient", "visit", "doctor", "status", "version", "created_at")
    list_filter = ("status", "hospital")


@admin.register(PrescriptionPage)
class PrescriptionPageAdmin(ReadOnlyAdmin):
    list_display = ("id", "prescription", "page_number", "revision", "stroke_count")


@admin.register(PrescriptionVersion)
class PrescriptionVersionAdmin(ReadOnlyAdmin):
    list_display = ("id", "prescription", "version", "event", "actor", "created_at")
