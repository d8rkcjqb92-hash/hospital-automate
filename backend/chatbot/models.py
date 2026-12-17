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
    # Shown in the history list; the first question unless the user renames it.
    title = models.CharField(max_length=120, blank=True, default="", db_default="")
    # Who the user was here when it began: "patient", or "staff:" and the roles held
    # (services/access.py). Someone who lost a role no longer opens what it showed them.
    opened_as = models.TextField(blank=True, default="", db_default="")
    # Transient booking state accumulated across turns before the user confirms.
    # Stored as JSON; never written to Appointment directly — only after confirm.
    booking_state = models.JSONField(default=dict, blank=True)
    is_active = models.BooleanField(default=True, db_index=True)
    # When the user deleted it; the purge task erases it later (chatbot/tasks.py).
    deleted_at = models.DateTimeField(null=True, blank=True)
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

    class Status(models.TextChoices):
        COMPLETE = "complete", "Complete"
        STOPPED = "stopped", "Stopped by the user"
        INTERRUPTED = "interrupted", "Connection or provider failed part-way"

    conversation = models.ForeignKey(
        ChatConversation,
        on_delete=models.CASCADE,
        related_name="messages",
        db_index=True,
    )
    role = models.CharField(max_length=12, choices=Role.choices)
    content = models.TextField()
    # An unfinished reply is kept for the user but never sent back to a model.
    status = models.CharField(
        max_length=12, choices=Status.choices, default=Status.COMPLETE, db_default=Status.COMPLETE
    )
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


class ChatGeneration(models.Model):
    """
    One question being answered. It makes retries safe (client_request_id),
    allows one answer at a time per conversation, and carries the stop request
    between web workers, which share nothing but the database.
    """

    class Status(models.TextChoices):
        RUNNING = "running", "Running"
        COMPLETED = "completed", "Completed"
        STOPPED = "stopped", "Stopped by the user"
        INTERRUPTED = "interrupted", "Interrupted"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    conversation = models.ForeignKey(ChatConversation, on_delete=models.CASCADE, related_name="generations")
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="chatbot_generations")
    # Chosen by the client and repeated on a retry; null when it sent none.
    client_request_id = models.UUIDField(null=True, blank=True)
    user_message = models.OneToOneField(ChatMessage, on_delete=models.CASCADE, related_name="generation")
    assistant_message = models.OneToOneField(
        ChatMessage, on_delete=models.SET_NULL, null=True, blank=True, related_name="answered_generation"
    )
    status = models.CharField(max_length=12, choices=Status.choices, default=Status.RUNNING)
    stop_requested = models.BooleanField(default=False)
    started_at = models.DateTimeField()
    finished_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ["-started_at"]
        indexes = [
            models.Index(fields=["status", "started_at"], name="chatbot_gen_status_started_idx"),
        ]
        constraints = [
            models.UniqueConstraint(
                fields=["user", "client_request_id"],
                condition=models.Q(client_request_id__isnull=False),
                name="chatbot_gen_unique_client_request",
            ),
            models.UniqueConstraint(
                fields=["conversation"],
                condition=models.Q(status="running"),
                name="chatbot_gen_one_running_per_conv",
            ),
        ]

    def __str__(self):
        return f"Generation {self.id} ({self.status})"


class ChatAiSlot(models.Model):
    """
    Permission to call a model now. There are as many numbers as simultaneous
    AI answers allowed, and a number has one holder, so the limit also holds
    when many web workers ask at once (services/ai_slots.py).
    """

    number = models.PositiveSmallIntegerField(primary_key=True)
    # The generation using it. Not a foreign key: deleting a chat must not free a running call.
    holder = models.UUIDField(null=True, blank=True)
    # A worker that died never gives its slot back; after this time it is free again.
    expires_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ["number"]

    def __str__(self):
        return f"AI slot {self.number}"


class HospitalFaq(models.Model):
    """
    One question a hospital answers for its own patients and staff (visiting
    hours, insurance, discharge...). The text is written by the hospital and
    shown as written; it is never mixed with another hospital's entries.
    """

    hospital = models.ForeignKey("hospital.Hospital", on_delete=models.CASCADE, related_name="chatbot_faqs")
    category = models.CharField(max_length=60, blank=True, default="")
    question = models.CharField(max_length=300)
    answer = models.TextField()
    # Optional Hindi wording; the English text is used when these are empty.
    question_hi = models.CharField(max_length=300, blank=True, default="")
    answer_hi = models.TextField(blank=True, default="")
    # Words that should find this entry, separated by commas.
    keywords = models.CharField(max_length=300, blank=True, default="")
    is_active = models.BooleanField(default=True, db_index=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["category", "question"]
        indexes = [models.Index(fields=["hospital", "is_active"], name="chatbot_faq_hosp_active_idx")]

    def __str__(self):
        return f"{self.hospital_id}: {self.question[:60]}"
