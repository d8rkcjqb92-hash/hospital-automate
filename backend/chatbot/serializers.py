from rest_framework import serializers

from chatbot.models import ChatConversation, ChatMessage, HospitalFaq
from chatbot.services.reply_texts import ENGLISH, LANGUAGES

MAX_MESSAGE_LENGTH = 2000
PREVIEW_LENGTH = 100


class ChatRequestSerializer(serializers.Serializer):
    message = serializers.CharField(max_length=MAX_MESSAGE_LENGTH, trim_whitespace=True)
    conversation_id = serializers.UUIDField(required=False, allow_null=True, default=None)
    hospital_id = serializers.IntegerField(required=False, allow_null=True, default=None)
    # Language selected in the app's header; replies follow it.
    language = serializers.ChoiceField(choices=LANGUAGES, required=False, default=ENGLISH)
    # A UUID the client makes once per question and repeats when it retries.
    client_request_id = serializers.UUIDField(required=False, allow_null=True, default=None)


class ChatMessageSerializer(serializers.ModelSerializer):
    class Meta:
        model = ChatMessage
        fields = ["id", "role", "content", "intent", "status", "created_at"]
        read_only_fields = fields


class ConversationSummarySerializer(serializers.ModelSerializer):
    # Both annotated by the view, so a page of conversations costs one query.
    last_message = serializers.SerializerMethodField()
    message_count = serializers.IntegerField(read_only=True)

    class Meta:
        model = ChatConversation
        fields = ["id", "title", "hospital_id", "started_at", "updated_at", "last_message", "message_count"]
        read_only_fields = fields

    def get_last_message(self, conversation) -> str:
        return (conversation.last_content or "")[:PREVIEW_LENGTH]


class ConversationTitleSerializer(serializers.ModelSerializer):
    """The only thing a user may set on a conversation."""

    class Meta:
        model = ChatConversation
        fields = ["title"]


class ConversationListQuerySerializer(serializers.Serializer):
    search = serializers.CharField(required=False, allow_blank=True, default="", max_length=100)
    page = serializers.IntegerField(required=False, default=1, min_value=1)
    page_size = serializers.IntegerField(required=False, default=50, min_value=1, max_value=100)


class MessagePageQuerySerializer(serializers.Serializer):
    # Load older messages: those before this message id.
    before = serializers.IntegerField(required=False, allow_null=True, default=None, min_value=1)
    limit = serializers.IntegerField(required=False, default=100, min_value=1, max_value=200)


class HospitalFaqSerializer(serializers.ModelSerializer):
    class Meta:
        model = HospitalFaq
        fields = [
            "id", "hospital", "category", "question", "answer", "question_hi", "answer_hi", "keywords", "is_active",
            "updated_at",
        ]
        read_only_fields = ["id", "updated_at"]
