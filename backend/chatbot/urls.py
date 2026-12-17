from django.urls import include, path
from rest_framework.routers import DefaultRouter

from chatbot import views

app_name = "chatbot"

router = DefaultRouter()
router.register("knowledge", views.HospitalFaqViewSet, basename="knowledge")

# Ids are plain strings here: a malformed one gets the API's JSON 404 from the view.
urlpatterns = [
    path("status/", views.ChatbotStatusView.as_view(), name="status"),
    path("chat/", views.ChatView.as_view(), name="chat"),
    path("chat/stream/", views.ChatStreamView.as_view(), name="chat-stream"),
    path("generations/<str:pk>/", views.GenerationView.as_view(), name="generation-detail"),
    path("generations/<str:pk>/stop/", views.GenerationStopView.as_view(), name="generation-stop"),
    path("conversations/", views.ConversationListView.as_view(), name="conversation-list"),
    path("conversations/<str:pk>/", views.ConversationDetailView.as_view(), name="conversation-detail"),
    path("", include(router.urls)),
]
