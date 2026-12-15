from rest_framework import serializers

from chatbot.models import ChatConversation, ChatMessage
from chatbot.services.reply_texts import ENGLISH, LANGUAGES


class ChatRequestSerializer(serializers.Serializer):
    message = serializers.CharField(max_length=2000, trim_whitespace=True)
    conversation_id = serializers.UUIDField(required=False, allow_null=True, default=None)
    hospital_id = serializers.IntegerField(required=False, allow_null=True, default=None)
    # Language selected in the app's header; replies follow it.
    language = serializers.ChoiceField(choices=LANGUAGES, required=False, default=ENGLISH)


class ChatReplySerializer(serializers.Serializer):
    reply = serializers.CharField()
    conversation_id = serializers.CharField(allow_null=True)
    intent = serializers.CharField()
    suggested_questions = serializers.ListField(
        child=serializers.CharField(), required=False, default=list
    )


class ChatMessageSerializer(serializers.ModelSerializer):
    class Meta:
        model = ChatMessage
        fields = ["id", "role", "content", "intent", "created_at"]
        read_only_fields = fields


class ConversationSummarySerializer(serializers.ModelSerializer):
    last_message = serializers.SerializerMethodField()
    message_count = serializers.SerializerMethodField()

    class Meta:
        model = ChatConversation
        fields = ["id", "hospital_id", "started_at", "updated_at", "last_message", "message_count"]
        read_only_fields = fields

    def get_last_message(self, obj: ChatConversation) -> str:
        last = obj.messages.order_by("-created_at").first()
        if last:
            return last.content[:100]
        return ""

    def get_message_count(self, obj: ChatConversation) -> int:
        return obj.messages.count()


class ConversationDetailSerializer(serializers.ModelSerializer):
    messages = ChatMessageSerializer(many=True, read_only=True)

    class Meta:
        model = ChatConversation
        fields = ["id", "hospital_id", "started_at", "updated_at", "messages"]
        read_only_fields = fields
