"""
Where handwritten stroke files live.

Stroke data is too large for a database column, so each page's vector ink is
one JSON file in a storage backend. ``HANDWRITTEN_RX_STORAGE`` (a dotted path
to a Storage class, e.g. a private Google Cloud Storage bucket from
django-storages) selects it; unset, the project's default storage is used.
Files are never exposed by URL: every read goes through an authenticated,
audited API view.
"""

from django.conf import settings
from django.core.files.storage import default_storage
from django.utils.module_loading import import_string


def rxpad_storage():
    path = getattr(settings, "HANDWRITTEN_RX_STORAGE", "")
    if not path:
        return default_storage
    return import_string(path)()


def page_file_name(instance, filename):
    prescription = instance.prescription
    return f"rxpad/h{prescription.hospital_id}/rx{prescription.pk}/{filename}"
