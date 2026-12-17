"""Create, list, search, open, rename, delete and erase conversations."""
import uuid
from datetime import timedelta

from django.test import TestCase, override_settings
from django.utils import timezone

from chatbot.models import ChatConversation, ChatGeneration, ChatMessage
from chatbot.tasks import purge_old_conversations
from chatbot.tests.helpers import CONVERSATIONS_URL, ask, client_for, conversation_url, generation_url, make_hospital, make_staff


class ConversationTests(TestCase):
    def setUp(self):
        self.hospital = make_hospital()
        self.user = make_staff(self.hospital)
        self.client = client_for(self.user)
        self.headers = {"X-Hospital-ID": str(self.hospital.pk)}

    def chat(self, title="", *contents):
        conversation = ChatConversation.objects.create(user=self.user, hospital=self.hospital, title=title, opened_as="staff:Admin")
        for content in contents:
            ChatMessage.objects.create(conversation=conversation, role="user", content=content)
        return conversation

    def listed(self, **params):
        response = self.client.get(CONVERSATIONS_URL, params)
        self.assertEqual(response.status_code, 200)
        return response.json()

    def test_create_then_ask_in_it(self):
        created = self.client.post(CONVERSATIONS_URL, {"title": "Visit"}, format="json", headers=self.headers)
        self.assertEqual(created.status_code, 201)
        self.assertEqual((created.json()["title"], created.json()["message_count"]), ("Visit", 0))
        reply = ask(self.user, self.hospital, "hello", conversation_id=created.json()["id"]).json()
        self.assertEqual(reply["conversation_id"], created.json()["id"])

    def test_creating_needs_a_hospital_the_user_belongs_to(self):
        self.assertEqual(self.client.post(CONVERSATIONS_URL, {}, format="json").status_code, 400)
        other = {"X-Hospital-ID": str(make_hospital().pk)}
        self.assertEqual(self.client.post(CONVERSATIONS_URL, {}, format="json", headers=other).status_code, 403)

    def test_the_first_question_becomes_the_title_and_a_chosen_title_stays(self):
        chat = ask(self.user, self.hospital, "Show unpaid\n invoices please").json()["conversation_id"]
        self.assertEqual(ChatConversation.objects.get(pk=chat).title, "Show unpaid invoices please")
        self.client.patch(conversation_url(chat), {"title": "Money"}, format="json")
        ask(self.user, self.hospital, "hello", conversation_id=chat)
        self.assertEqual(ChatConversation.objects.get(pk=chat).title, "Money")

    def test_rename_refuses_a_blank_title_and_ignores_other_fields(self):
        chat = self.chat("Old")
        self.assertEqual(self.client.patch(conversation_url(chat.pk), {"title": " "}, format="json").status_code, 400)
        other = make_hospital()
        self.client.patch(conversation_url(chat.pk), {"title": "New", "hospital": other.pk, "user": 1}, format="json",
                          headers=self.headers)
        chat.refresh_from_db()
        self.assertEqual((chat.hospital_id, chat.user_id), (self.hospital.pk, self.user.pk))

    def test_list_pages_and_searches_titles_and_messages(self):
        for n in range(3):
            self.chat(f"Chat {n}", f"first {n}", f"last {n}")
        page = self.listed(page_size=2)
        self.assertEqual((len(page["conversations"]), page["has_more"]), (2, True))
        self.assertEqual(page["conversations"][0]["last_message"], "last 2")
        self.assertEqual(page["conversations"][0]["message_count"], 2)
        self.assertFalse(self.listed(page_size=2, page=2)["has_more"])
        self.assertEqual([c["title"] for c in self.listed(search="FIRST 1")["conversations"]], ["Chat 1"])
        self.assertEqual([c["title"] for c in self.listed(search="chat 0")["conversations"]], ["Chat 0"])

    def test_listing_costs_the_same_however_many_conversations(self):
        from django.db import connection
        from django.test.utils import CaptureQueriesContext

        def cost():
            with CaptureQueriesContext(connection, ) as queries:
                self.listed()
            return len(queries)

        self.chat("One", "a")
        one = cost()
        for n in range(5):
            self.chat(f"More {n}", "a", "b")
        self.assertEqual(cost(), one)

    def test_messages_load_in_pages_oldest_first(self):
        chat = self.chat("Long", *[f"m{n}" for n in range(5)])
        latest = self.client.get(conversation_url(chat.pk), {"limit": 2}).json()
        self.assertEqual(([m["content"] for m in latest["messages"]], latest["has_more"]), (["m3", "m4"], True))
        older = self.client.get(conversation_url(chat.pk), {"limit": 5, "before": latest["messages"][0]["id"]}).json()
        self.assertEqual(([m["content"] for m in older["messages"]], older["has_more"]), (["m0", "m1", "m2"], False))

    def test_malformed_and_unknown_ids_are_a_json_404(self):
        for pk in ("not-a-uuid", uuid.uuid4()):
            for response in (
                self.client.get(conversation_url(pk)), self.client.patch(conversation_url(pk), {"title": "x"}, format="json"),
                self.client.delete(conversation_url(pk)), self.client.get(generation_url(pk)),
                self.client.post(generation_url(pk, "stop/")),
            ):
                self.assertEqual((response.status_code, response["Content-Type"]), (404, "application/json"))

    def test_a_deleted_conversation_is_gone_at_once(self):
        chat = self.chat("Gone", "secret words")
        self.assertEqual(self.client.delete(conversation_url(chat.pk)).status_code, 204)
        self.assertEqual(self.client.get(conversation_url(chat.pk)).status_code, 404)
        self.assertEqual(self.listed(search="secret")["conversations"], [])
        reply = ask(self.user, self.hospital, "hello", conversation_id=str(chat.pk)).json()
        self.assertNotEqual(reply["conversation_id"], str(chat.pk))


class RetentionTests(TestCase):
    def setUp(self):
        self.hospital = make_hospital()
        self.user = make_staff(self.hospital)

    def aged(self, days, **fields):
        chat = ask(self.user, self.hospital, "hello").json()["conversation_id"]
        then = timezone.now() - timedelta(days=days)
        ChatConversation.objects.filter(pk=chat).update(
            updated_at=then, **{key: then if value == "then" else value for key, value in fields.items()})
        return chat

    def left(self):
        return {str(pk) for pk in ChatConversation.objects.values_list("pk", flat=True)}

    @override_settings(CHATBOT_DELETED_RETENTION_DAYS=30, CHATBOT_RETENTION_DAYS=0)
    def test_deleted_chats_are_erased_after_the_grace_period_and_kept_chats_stay(self):
        old = self.aged(31, is_active=False, deleted_at="then")
        legacy = self.aged(31, is_active=False)
        recent, kept = self.aged(5, is_active=False, deleted_at="then"), self.aged(900)
        self.assertEqual(purge_old_conversations(), 2)
        self.assertEqual(self.left(), {recent, kept})
        self.assertFalse(ChatMessage.objects.filter(conversation_id__in=[old, legacy]).exists())
        self.assertFalse(ChatGeneration.objects.filter(conversation_id__in=[old, legacy]).exists())

    @override_settings(CHATBOT_RETENTION_DAYS=365)
    def test_unused_chats_are_erased_once_a_period_is_chosen(self):
        self.aged(366)
        kept = self.aged(300)
        self.assertEqual(purge_old_conversations(), 1)
        self.assertEqual(self.left(), {kept})
