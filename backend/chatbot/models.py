import uuid
from django.conf import settings
from django.db import models


class ChatConversation(models.Model):
    """One conversation session per authenticated user, scoped to a hospital."""

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="chatbot_conversations",
        db_index=True,
    )
    hospital = models.ForeignKey(
        "hospital.Hospital",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="chatbot_conversations",
        db_index=True,
    )
    # Transient booking state accumulated across turns before the user confirms.
    # Stored as JSON; never written to Appointment directly — only after confirm.
    booking_state = models.JSONField(default=dict, blank=True)
    is_active = models.BooleanField(default=True, db_index=True)
    started_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-updated_at"]
        indexes = [
            models.Index(fields=["user", "is_active"], name="chatbot_conv_user_active_idx"),
            models.Index(fields=["hospital", "updated_at"], name="chatbot_conv_hosp_updated_idx"),
        ]

    def __str__(self):
        return f"Conversation {self.id} — user {self.user_id}"


class ChatMessage(models.Model):
    """One turn in a ChatConversation."""

    class Role(models.TextChoices):
        USER = "user", "User"
        ASSISTANT = "assistant", "Assistant"

    conversation = models.ForeignKey(
        ChatConversation,
        on_delete=models.CASCADE,
        related_name="messages",
        db_index=True,
    )
    role = models.CharField(max_length=12, choices=Role.choices)
    content = models.TextField()
    # Intent detected for this user turn (empty for assistant messages).
    intent = models.CharField(max_length=50, blank=True, default="")
    # Provider and model that generated this assistant message (empty for user messages).
    provider = models.CharField(max_length=50, blank=True, default="")
    provider_model = models.CharField(max_length=100, blank=True, default="")
    # Latency of the LLM call that produced this message (ms).
    latency_ms = models.PositiveIntegerField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        ordering = ["created_at"]
        indexes = [
            models.Index(fields=["conversation", "created_at"], name="chatbot_msg_conv_created_idx"),
        ]

    def __str__(self):
        return f"[{self.role}] {self.content[:60]}"
