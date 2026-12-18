from django.urls import path

from . import views

app_name = "rxpad"

urlpatterns = [
    path("handwritten-prescriptions/", views.PrescriptionListCreateView.as_view(), name="list"),
    path("handwritten-prescriptions/<int:pk>/", views.PrescriptionDetailView.as_view(), name="detail"),
    path("handwritten-prescriptions/<int:pk>/pages/", views.PageCollectionView.as_view(), name="pages"),
    path("handwritten-prescriptions/<int:pk>/pages/<str:page_id>/", views.PageDetailView.as_view(), name="page"),
    path("handwritten-prescriptions/<int:pk>/finalize/", views.FinalizeView.as_view(), name="finalize"),
    path("handwritten-prescriptions/<int:pk>/sign/", views.SignView.as_view(), name="sign"),
    path("handwritten-prescriptions/<int:pk>/amend/", views.AmendView.as_view(), name="amend"),
    path("handwritten-prescriptions/<int:pk>/void/", views.VoidView.as_view(), name="void"),
    path("handwritten-prescriptions/<int:pk>/history/", views.HistoryView.as_view(), name="history"),
    path("handwritten-prescriptions/<int:pk>/pdf/", views.PdfView.as_view(), name="pdf"),
]
