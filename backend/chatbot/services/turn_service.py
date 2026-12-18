"""
Answers one question as a series of events. The streaming endpoint sends them
as they happen; the plain endpoint collects them. Both therefore apply the
same safety rules, permissions and storage.

Order: emergency -> medical refusal -> records (Django) -> AI -> data reply.
"""
from __future__ import annotations

import logging
import queue
import threading
import time
from dataclasses import dataclass, field
from typing import Callable, Iterator

from django.conf import settings

from chatbot.models import ChatGeneration, ChatMessage
from chatbot.services import appointment_flow, generations
from chatbot.services.access import ChatActor
from chatbot.services.ai.client import ProviderError
from chatbot.services.ai.output_guard import OutputGuard, UnsafeOutput
from chatbot.services.ai.prompt import MAX_HISTORY_TURNS, Prompt, build_prompt
from chatbot.services.ai.router import ai_can_answer, stream_answer
from chatbot.services.data_replies import build_data_reply, needs_records
from chatbot.services.data_service import RecordQuery, get_hospital_info, search_knowledge
from chatbot.services.follow_ups import suggest
from chatbot.services.intent_service import Intent, classify
from chatbot.services.reply_texts import reply_language, text
from chatbot.services.topic_memory import carry_topic

logger = logging.getLogger(__name__)
Status = ChatGeneration.Status

# How often a waiting reply looks for a stop request and proves the connection is alive.
POLL_SECONDS = 0.5
HEARTBEAT_SECONDS = 10
# How often access is checked again while a reply is streamed.
ACCESS_CHECK_SECONDS = 5
DATA_PROVIDER = "data"
GUARDRAIL_PROVIDER = "guardrail"
_FIXED_INTENTS = frozenset({Intent.EMERGENCY, Intent.SELF_HARM, Intent.MEDICAL_ADVICE})
# General questions that the hospital's own written answers may settle before any model is asked.
_KNOWLEDGE_INTENTS = frozenset({Intent.HOSPITAL_FAQ, Intent.HOSPITAL_LOCATION, Intent.UNKNOWN})


@dataclass(frozen=True)
class Event:
    """start | delta | replace | ping | done | error, with its JSON data."""

    kind: str
    data: dict = field(default_factory=dict)


@dataclass(frozen=True)
class Question:
    actor: ChatActor
    message: str
    language: str = "en"
    conversation_id: object = None
    client_request_id: object = None
    # Address headers of the request, for the audit log.
    meta: dict = field(default_factory=dict)
    # Re-checks sign-in and membership while streaming.
    still_allowed: Callable[[], bool] = lambda: True
    time_limit: float | None = None


class _Stopped(Exception):
    """The user pressed stop."""


class _AccessLost(Exception):
    """The caller signed out or lost the hospital while the reply was being written."""


@dataclass
class _Draft:
    """What has been shown so far, kept for a reply that ends early."""

    text: str = ""
    provider: str = ""
    model: str = ""


def start_turn(question: Question) -> Iterator[Event]:
    """
    Claim the conversation and return the events of the answer. Conflicts and
    limits raise here, before any event, so they become ordinary HTTP errors.
    """
    intent = classify(question.message).intent
    intent = carry_topic(question.actor, question.conversation_id, question.message, intent)
    begun = generations.begin(
        question.actor, question.message, intent, question.conversation_id, question.client_request_id
    )
    if begun.is_replay:
        return _replay(question, begun.generation)
    return _Answer(question, begun.generation, intent).events()


def _replay(question: Question, generation: ChatGeneration) -> Iterator[Event]:
    intent = generation.user_message.intent
    saved = generation.assistant_message
    yield _start_event(generation, intent)
    if saved is not None:
        yield Event("delta", {"text": saved.content})
    language = reply_language(question.language, question.message)
    yield _done_event(generation, saved, generation.status, suggest(question.actor, intent, language))


def _start_event(generation: ChatGeneration, intent: str) -> Event:
    return Event("start", {
        "conversation_id": str(generation.conversation_id), "generation_id": str(generation.pk), "intent": intent,
    })


def _done_event(generation, message: ChatMessage | None, status: str, suggestions: list[str]) -> Event:
    return Event("done", {
        "status": str(status), "message_id": message.pk if message else None,
        "reply": message.content if message else "", "suggested_questions": suggestions,
        "generation_id": str(generation.pk),
    })


class _Answer:
    def __init__(self, question: Question, generation: ChatGeneration, intent: str):
        self.question = question
        self.actor = question.actor
        self.generation = generation
        self.intent = intent
        self.language = reply_language(question.language, question.message)
        self.draft = _Draft()
        self.started = time.monotonic()

    # --- Whole reply ------------------------------------------------------

    def events(self) -> Iterator[Event]:
        outcome, access_lost = Status.INTERRUPTED, False
        try:
            yield _start_event(self.generation, self.intent)
            yield from self._write()
            outcome = Status.COMPLETED
        except _Stopped:
            outcome = Status.STOPPED
        except _AccessLost:
            # Keep nothing for someone who may no longer read it.
            access_lost, self.draft = True, _Draft()
        finally:
            # Also runs when the client disconnects: Django closes this generator (GeneratorExit).
            message = self._save(outcome)
        if access_lost:
            yield Event("error", {"code": "access_lost", "message": text(self.language, "no_access")})
            return
        yield _done_event(self.generation, message, outcome, suggest(self.actor, self.intent, self.language))

    def _save(self, outcome: str) -> ChatMessage | None:
        return generations.finish(
            self.generation, outcome, self.draft.text, provider=self.draft.provider, model=self.draft.model,
            latency_ms=int((time.monotonic() - self.started) * 1000),
        )

    def _write(self) -> Iterator[Event]:
        if self.intent in _FIXED_INTENTS:
            # An emergency or a medical question ends any half-finished booking: a later "yes" must not run it.
            appointment_flow.abort(self.generation.conversation)
            yield self._say(self._fixed_reply(), GUARDRAIL_PROVIDER)
            return
        scripted = appointment_flow.handle(
            self.actor, self.generation.conversation, self.question.message, self.intent, self.language,
            self.question.meta,
        )
        if scripted is not None:
            yield self._say(scripted, DATA_PROVIDER)
            return
        if self.intent in _KNOWLEDGE_INTENTS:
            written = search_knowledge(self.actor.hospital_id, self.question.message, self.language)
            if written is not None:
                yield self._say(written, DATA_PROVIDER)
                return
        if not needs_records(self.intent, self.question.message):
            prompt = self._ai_prompt()
            if prompt is not None:
                yield from self._write_with_ai(prompt)
                return
        yield self._say(self._data_reply(), DATA_PROVIDER)

    def _say(self, reply: str, provider: str) -> Event:
        """A reply Django already has in full: sent at once, not dripped out."""
        kind = "replace" if self.draft.text else "delta"
        self.draft = _Draft(reply, provider)
        return Event(kind, {"text": reply})

    def _fixed_reply(self) -> str:
        if self.intent == Intent.SELF_HARM:
            return text(self.language, "self_harm")
        if self.intent == Intent.EMERGENCY:
            return text(self.language, "emergency") + self._hospital_phone()
        return text(self.language, "medical_guardrail")

    def _hospital_phone(self) -> str:
        info = get_hospital_info(self.actor.hospital_id)
        return f"\n{text(self.language, 'emergency_phone', phone=info.phone)}" if info and info.phone else ""

    def _data_reply(self) -> str:
        query = RecordQuery(self.actor, self.question.meta)
        return build_data_reply(self.intent, query, self.question.message, self.language)

    # --- AI ---------------------------------------------------------------

    def _ai_prompt(self) -> Prompt | None:
        """The prompt, or None when no provider may answer now; the slot is then claimed."""
        prompt = build_prompt(self.actor, self.question.message, self.intent, self.language, self._history())
        if not ai_can_answer(prompt) or not generations.ai_slots_free():
            return None
        ChatGeneration.objects.filter(pk=self.generation.pk).update(uses_ai=True)
        return prompt

    def _history(self) -> list[dict]:
        """
        Earlier general questions with a complete AI answer, as strict
        user/assistant pairs. Replies built from records are left out, so no
        appointment, bill or test reaches a model this way either.
        """
        earlier = (
            ChatGeneration.objects.filter(
                conversation_id=self.generation.conversation_id, status=Status.COMPLETED,
                assistant_message__status=ChatMessage.Status.COMPLETE,
            )
            .exclude(assistant_message__provider__in=(DATA_PROVIDER, GUARDRAIL_PROVIDER))
            .select_related("user_message", "assistant_message").order_by("-started_at")[:MAX_HISTORY_TURNS]
        )
        return [
            {"role": role, "content": message.content}
            for turn in reversed(earlier)
            for role, message in (("user", turn.user_message), ("assistant", turn.assistant_message))
        ]

    def _write_with_ai(self, prompt: Prompt) -> Iterator[Event]:
        guard = OutputGuard(prompt.system)
        reader = _ProviderReader(prompt)
        try:
            for chunk in self._supervised(reader):
                if chunk is None:
                    yield Event("ping")
                    continue
                self.draft.provider, self.draft.model = chunk.provider, chunk.model
                yield from self._show(guard.feed(chunk.text))
            yield from self._show(guard.finish())
        except UnsafeOutput as exc:
            logger.warning("chatbot: AI reply withheld (%s), generation %s", exc, self.generation.pk)
            yield self._say(text(self.language, "medical_guardrail"), GUARDRAIL_PROVIDER)
        except ProviderError:
            # Half an answer can mislead: show the one from hospital data instead.
            yield self._say(self._data_reply(), DATA_PROVIDER)
        finally:
            reader.cancel()

    def _show(self, safe_text: str) -> Iterator[Event]:
        if safe_text:
            self.draft.text += safe_text
            yield Event("delta", {"text": safe_text})

    def _supervised(self, reader: "_ProviderReader") -> Iterator[object]:
        """
        Chunks as they arrive, and None as a heartbeat. Between them: the stop
        button, the time limit, and whether the caller still has access.
        """
        limit = self.question.time_limit or settings.CHATBOT_AI_TOTAL_TIMEOUT_SECONDS
        deadline = self.started + limit
        last_poll = last_access = last_sent = time.monotonic()
        reader.start()
        while True:
            chunk = reader.next(timeout=POLL_SECONDS)
            now = time.monotonic()
            if now >= deadline:
                raise ProviderError("time limit")
            if now - last_poll >= POLL_SECONDS:
                last_poll = now
                if generations.stop_requested(self.generation):
                    raise _Stopped
            if now - last_access >= ACCESS_CHECK_SECONDS:
                last_access = now
                if not self.question.still_allowed():
                    raise _AccessLost
            if chunk is _ProviderReader.END:
                return
            if chunk is not None:
                last_sent = now
                yield chunk
            elif now - last_sent >= HEARTBEAT_SECONDS:
                last_sent = now
                yield None


class _ProviderReader:
    """
    Reads the provider in its own thread, so that a slow first word (a model
    still loading) cannot block the stop button. It never touches the database.
    """

    END = object()

    def __init__(self, prompt: Prompt):
        self._prompt = prompt
        self._items: queue.Queue = queue.Queue()
        self._cancelled = threading.Event()
        self._thread = threading.Thread(target=self._run, name="chatbot-ai-reader", daemon=True)

    def start(self) -> None:
        self._thread.start()

    def cancel(self) -> None:
        """Stop reading; closing the connection also stops the model from writing on."""
        self._cancelled.set()

    def next(self, timeout: float):
        """The next chunk, END, or None when nothing arrived in time. Raises what the provider raised."""
        try:
            item = self._items.get(timeout=timeout)
        except queue.Empty:
            return None
        if isinstance(item, Exception):
            raise item
        return item

    def _run(self) -> None:
        try:
            for chunk in stream_answer(self._prompt, self._cancelled.is_set):
                self._items.put(chunk)
            self._items.put(self.END)
        except ProviderError as exc:
            self._items.put(exc)
        except Exception:
            logger.exception("chatbot: provider reader failed")
            self._items.put(ProviderError("internal error"))
