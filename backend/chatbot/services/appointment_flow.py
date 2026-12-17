"""
Booking, cancelling and moving an appointment, one confirmed step at a time.

This is a fixed script, not something the AI decides. The model never starts,
advances or confirms it: Django reads the patient's own message, keeps the
choices made so far in ``ChatConversation.booking_state`` and, only after a
separate "yes", asks the portal's own self-service actions (appointments/views.py)
to write. Those actions keep every booking rule (slot capacity, working days,
booking window, clashes, audit), so nothing is repeated here, and a reply names
a booking only when Django has returned it.

Patients only: staff book for other people through the front desk screens.
"""
from __future__ import annotations

import datetime
import re
import uuid
from urllib.parse import urlencode

from django.http import HttpRequest, QueryDict
from django.utils import timezone
from rest_framework.exceptions import APIException
from rest_framework.request import Request

from audit.services import record_audit
from chatbot.services import data_service as data
from chatbot.services.access import ChatActor
from chatbot.services.intent_service import Intent, extract_doctor_specialization
from chatbot.services.portal_reads import _ADDRESS_HEADERS
from chatbot.services.reply_texts import ENGLISH, HINDI

BOOK, CANCEL, RESCHEDULE = "book", "cancel", "reschedule"
START_INTENTS = {
    Intent.BOOK_APPOINTMENT: BOOK,
    Intent.CANCEL_APPOINTMENT: CANCEL,
    Intent.RESCHEDULE_APPOINTMENT: RESCHEDULE,
}
# A half-finished request is forgotten after this long, so an old "yes" cannot book.
FLOW_LIFETIME = datetime.timedelta(minutes=15)
MAX_SLOTS_SHOWN = 10
CHANGEABLE_STATUS = "Scheduled"
ASSISTANT_NOTE = "Through the AI assistant"

_YES = {
    "yes", "y", "yeah", "yep", "confirm", "confirmed", "ok", "okay", "sure", "haan", "han", "ha", "haa", "ji",
    "ji haan", "theek hai", "thik hai", "हाँ", "हां", "जी", "जी हाँ", "जी हां", "हाँ जी", "ठीक है", "कन्फर्म",
}
_STOP = {
    "no", "n", "nope", "nah", "stop", "cancel", "exit", "quit", "never mind", "nevermind", "nahi", "nahin", "na",
    "ruko", "नहीं", "नही", "रुको", "रहने दो", "छोड़ो", "बंद",
}
_PUNCTUATION = re.compile(r"[.,!?।]+")
_NUMBER = re.compile(r"^\s*(\d{1,2})\s*[.)]?\s*$")
_CLOCK = re.compile(r"^\s*(\d{1,2})\s*[:.]\s*(\d{2})\s*$")
_ISO_DATE = re.compile(r"\b(\d{4})-(\d{2})-(\d{2})\b")
_DAY_FIRST = re.compile(r"\b(\d{1,2})[/-](\d{1,2})[/-](\d{4})\b")
_RELATIVE_DAYS = {
    "today": 0, "aaj": 0, "आज": 0,
    "tomorrow": 1, "kal": 1, "कल": 1,
    "day after tomorrow": 2, "parso": 2, "parson": 2, "परसों": 2,
}

TEXTS = {
    ENGLISH: {
        "no_doctors": "I couldn't find a doctor taking bookings here for that. Please ask the front desk.",
        "pick_doctor": "Which doctor would you like to see? Reply with a number:\n{lines}\n(Say \"stop\" any time to leave this.)",
        "ask_date": "On which date would you like to see {doctor}? Say \"tomorrow\" or write a date like 2026-12-20.",
        "bad_choice": "Please reply with one of the numbers shown, or say \"stop\" to leave this.",
        "bad_date": "I couldn't read that date. Please say \"tomorrow\" or write it like 2026-12-20.",
        "past_date": "That date has already passed. Please choose today or a later date.",
        "no_slots": "{doctor} has no free time on {date}.{reason} Please choose another date.",
        "pick_slot": "Free times with {doctor} on {date}. Reply with a number or a time like 09:30:\n{lines}",
        "bad_slot": "Please choose one of the times shown, by number or like 09:30.",
        "confirm_book": (
            "Please check your booking:\nDoctor: {doctor}\nDate: {date}\nTime: {time}\n"
            "Reply YES to confirm this booking, or NO to leave it."
        ),
        "booked": "Your appointment is booked. Appointment ID: #{id}\nDoctor: {doctor}\nDate: {date}\nTime: {time}\nStatus: {status}",
        "slot_taken": "That time was just taken by someone else, so nothing was booked.",
        "pick_other_slot": "Please pick another time:\n{lines}",
        "failed": "I could not do that: {reason} Nothing was changed.",
        "failed_generic": "I could not do that right now. Nothing was changed. Please try again or ask the front desk.",
        "stopped": "Okay, I've stopped. Nothing was changed.",
        "expired": "That request timed out, so nothing was changed. Please start again.",
        "remind_yes": "Please reply YES to confirm, or NO to leave it.",
        "no_own": "You have no upcoming appointment that can be changed here. Please contact the hospital.",
        "pick_cancel": "Which appointment would you like to cancel? Reply with a number:\n{lines}",
        "pick_move": "Which appointment would you like to move? Reply with a number:\n{lines}",
        "confirm_cancel": "Cancel this appointment?\n{details}\nReply YES to cancel it, or NO to keep it.",
        "cancelled": "Done. Appointment #{id} on {date} at {time} with {doctor} is cancelled.",
        "ask_new_date": "On which date would you like to move it? Say \"tomorrow\" or write a date like 2026-12-20.",
        "confirm_move": (
            "Please check the change to appointment #{id} with {doctor}:\nFrom: {old}\nTo: {new}\n"
            "Reply YES to move it, or NO to keep the old time."
        ),
        "moved": "Done. Appointment #{id} with {doctor} is now on {date} at {time}.",
        "appointment_line": "{n}. {date} at {time} with {doctor}",
        "appointment_detail": "Appointment #{id}: {date} at {time} with {doctor}",
    },
    HINDI: {
        "no_doctors": "इसके लिए यहाँ बुकिंग लेने वाला कोई डॉक्टर नहीं मिला। कृपया फ्रंट डेस्क से पूछें।",
        "pick_doctor": "आप किस डॉक्टर को दिखाना चाहते हैं? नंबर भेजें:\n{lines}\n(बीच में रुकने के लिए \"रुको\" लिखें।)",
        "ask_date": "{doctor} को किस तारीख़ को दिखाना है? \"कल\" लिखें या तारीख़ जैसे 2026-12-20 लिखें।",
        "bad_choice": "कृपया दिखाए गए नंबरों में से एक भेजें, या रुकने के लिए \"रुको\" लिखें।",
        "bad_date": "मैं वह तारीख़ समझ नहीं पाया। कृपया \"कल\" लिखें या 2026-12-20 जैसी तारीख़ लिखें।",
        "past_date": "वह तारीख़ बीत चुकी है। कृपया आज या आगे की तारीख़ चुनें।",
        "no_slots": "{date} को {doctor} का कोई खाली समय नहीं है।{reason} कृपया दूसरी तारीख़ चुनें।",
        "pick_slot": "{date} को {doctor} के खाली समय। नंबर या 09:30 जैसा समय भेजें:\n{lines}",
        "bad_slot": "कृपया दिखाए गए समय में से एक चुनें, नंबर से या 09:30 की तरह।",
        "confirm_book": (
            "कृपया अपनी बुकिंग जाँच लें:\nडॉक्टर: {doctor}\nतारीख़: {date}\nसमय: {time}\n"
            "बुकिंग पक्की करने के लिए हाँ लिखें, छोड़ने के लिए नहीं।"
        ),
        "booked": "आपकी अपॉइंटमेंट बुक हो गई। अपॉइंटमेंट आईडी: #{id}\nडॉक्टर: {doctor}\nतारीख़: {date}\nसमय: {time}\nस्थिति: {status}",
        "slot_taken": "वह समय अभी किसी और ने ले लिया, इसलिए कुछ बुक नहीं हुआ।",
        "pick_other_slot": "कृपया दूसरा समय चुनें:\n{lines}",
        "failed": "मैं यह नहीं कर पाया: {reason} कुछ नहीं बदला।",
        "failed_generic": "अभी यह नहीं हो पाया। कुछ नहीं बदला। कृपया दोबारा कोशिश करें या फ्रंट डेस्क से पूछें।",
        "stopped": "ठीक है, मैंने रोक दिया। कुछ नहीं बदला।",
        "expired": "यह अनुरोध पुराना हो गया, इसलिए कुछ नहीं बदला। कृपया फिर से शुरू करें।",
        "remind_yes": "कृपया पक्का करने के लिए हाँ लिखें, या छोड़ने के लिए नहीं।",
        "no_own": "आपकी कोई आने वाली अपॉइंटमेंट नहीं है जिसे यहाँ बदला जा सके। कृपया अस्पताल से संपर्क करें।",
        "pick_cancel": "कौन-सी अपॉइंटमेंट रद्द करनी है? नंबर भेजें:\n{lines}",
        "pick_move": "कौन-सी अपॉइंटमेंट बदलनी है? नंबर भेजें:\n{lines}",
        "confirm_cancel": "क्या यह अपॉइंटमेंट रद्द करें?\n{details}\nरद्द करने के लिए हाँ लिखें, रखने के लिए नहीं।",
        "cancelled": "हो गया। {doctor} के साथ {date} को {time} बजे की अपॉइंटमेंट #{id} रद्द हो गई।",
        "ask_new_date": "इसे किस तारीख़ पर बदलना है? \"कल\" लिखें या 2026-12-20 जैसी तारीख़ लिखें।",
        "confirm_move": (
            "कृपया {doctor} के साथ अपॉइंटमेंट #{id} का बदलाव जाँच लें:\nपहले: {old}\nअब: {new}\n"
            "बदलने के लिए हाँ लिखें, पुराना समय रखने के लिए नहीं।"
        ),
        "moved": "हो गया। {doctor} के साथ अपॉइंटमेंट #{id} अब {date} को {time} बजे है।",
        "appointment_line": "{n}. {date} को {time} बजे, {doctor} के साथ",
        "appointment_detail": "अपॉइंटमेंट #{id}: {date} को {time} बजे, {doctor} के साथ",
    },
}


def _t(language: str, key: str, **values: object) -> str:
    return TEXTS[HINDI if language == HINDI else ENGLISH][key].format(**values)


# --- State -------------------------------------------------------------------

def _save(conversation, state: dict) -> None:
    conversation.booking_state = state
    conversation.save(update_fields=["booking_state", "updated_at"])


def abort(conversation) -> None:
    """Forget a half-finished request. An emergency or a medical question ends it."""
    if conversation.booking_state:
        _save(conversation, {})


def _fresh(flow: str, **fields) -> dict:
    return {
        "flow": flow, "key": uuid.uuid4().hex, "expires": (timezone.now() + FLOW_LIFETIME).isoformat(), **fields,
    }


def _is_expired(state: dict) -> bool:
    try:
        return datetime.datetime.fromisoformat(state["expires"]) < timezone.now()
    except (KeyError, TypeError, ValueError):
        return True


# --- Reading the patient's message ---------------------------------------------

def _normal(message: str) -> str:
    return " ".join(_PUNCTUATION.sub(" ", message).lower().split())


def _wants_yes(message: str) -> bool:
    return _normal(message) in _YES


def _wants_stop(message: str) -> bool:
    return _normal(message) in _STOP


def _number(message: str, count: int) -> int | None:
    """The 0-based position the patient picked, or None."""
    found = _NUMBER.match(message)
    if found and 1 <= int(found.group(1)) <= count:
        return int(found.group(1)) - 1
    return None


def _clock(message: str) -> str | None:
    found = _CLOCK.match(message)
    if not found or int(found.group(1)) > 23 or int(found.group(2)) > 59:
        return None
    return f"{int(found.group(1)):02d}:{found.group(2)}"


def _date_of(message: str, today: datetime.date) -> datetime.date | None:
    word = _normal(message)
    if word in _RELATIVE_DAYS:
        return today + datetime.timedelta(days=_RELATIVE_DAYS[word])
    try:
        iso = _ISO_DATE.search(message)
        if iso:
            return datetime.date(*(int(part) for part in iso.groups()))
        day_first = _DAY_FIRST.search(message)
        if day_first:
            day, month, year = (int(part) for part in day_first.groups())
            return datetime.date(year, month, day)
    except ValueError:
        return None
    return None


# --- Django's own booking actions ------------------------------------------------

def _call(actor: ChatActor, meta: dict, action: str, *, method: str, data_in=None, query=None, pk=None, key=""):
    """
    Run one self-service action of the appointments viewset as this patient. The
    viewset's permission check runs first; the action then applies its own rules.
    """
    from appointments.views import AppointmentViewSet
    from users.permissions import IsLinkedPatient

    http_request = HttpRequest()
    http_request.method = method
    http_request.META = {name: meta[name] for name in _ADDRESS_HEADERS if name in meta}
    if key:
        http_request.META["HTTP_IDEMPOTENCY_KEY"] = key
    http_request.GET = QueryDict(urlencode(query or {}))
    request = Request(http_request)
    request.user = actor.user
    request._hms_hospital_id = actor.hospital_id
    request._full_data = dict(data_in or {})
    view = AppointmentViewSet()
    view.action, view.args, view.kwargs, view.format_kwarg = action, (), ({"pk": pk} if pk else {}), None
    view.request = request
    view.permission_classes = [IsLinkedPatient]
    view.check_permissions(request)
    handler = getattr(view, action)
    return handler(request, pk=pk) if pk else handler(request)


def _reason(error: APIException) -> str:
    parts: list[str] = []

    def walk(item) -> None:
        if isinstance(item, dict):
            for value in item.values():
                walk(value)
        elif isinstance(item, (list, tuple)):
            for value in item:
                walk(value)
        else:
            parts.append(str(item))

    walk(error.detail)
    return " ".join(parts)


def _body_reason(response) -> str:
    body = response.data if isinstance(response.data, dict) else {}
    return str(body.get("error") or body.get("detail") or "")


def _free_times(actor: ChatActor, meta: dict, doctor_id: int, day: datetime.date) -> tuple[list[str], str]:
    """(free times, why there are none) of one doctor on one day, from the booking page's own rules."""
    response = _call(
        actor, meta, "booking_options", method="GET",
        query={"hospital": actor.hospital_id, "doctor": doctor_id, "date": day.isoformat()},
    )
    payload = response.data
    times = [slot["time"] for slot in payload.get("slots", []) if slot.get("available")]
    return times[:MAX_SLOTS_SHOWN], str(payload.get("unavailable_reason") or "")


# --- Entry point ------------------------------------------------------------------

def handle(actor: ChatActor, conversation, message: str, intent: str, language: str, meta: dict) -> str | None:
    """
    The reply of the booking script, or None when the message is not part of
    one. Only a patient with a login takes part.
    """
    if actor.is_staff or actor.patient is None:
        return None
    state = conversation.booking_state or {}
    if state and _is_expired(state):
        _save(conversation, {})
        return _t(language, "expired")
    if state and _wants_stop(message):
        _save(conversation, {})
        return _t(language, "stopped")
    if intent in START_INTENTS:
        return _Script(actor, conversation, language, meta).start(START_INTENTS[intent], message)
    if state and state.get("flow") in (BOOK, CANCEL, RESCHEDULE):
        return _Script(actor, conversation, language, meta).advance(state, message)
    return None


class _Script:
    def __init__(self, actor: ChatActor, conversation, language: str, meta: dict):
        self.actor, self.conversation, self.language, self.meta = actor, conversation, language, meta
        self.today = _today()

    def _say(self, key: str, **values) -> str:
        return _t(self.language, key, **values)

    def _keep(self, state: dict) -> None:
        _save(self.conversation, state)

    def _finish(self, reply: str) -> str:
        _save(self.conversation, {})
        return reply

    # --- Beginning ---

    def start(self, flow: str, message: str) -> str:
        if flow == BOOK:
            return self._start_booking(message)
        return self._start_change(flow)

    def _start_booking(self, message: str) -> str:
        doctors = data.get_doctors(self.actor.hospital_id, specialization=extract_doctor_specialization(message))
        if not doctors:
            return self._finish(self._say("no_doctors"))
        self._keep(_fresh(BOOK, step="doctor", options=[doctor.pk for doctor in doctors]))
        lines = "\n".join(f"{n}. {_doctor_label(doctor)}" for n, doctor in enumerate(doctors, 1))
        return self._say("pick_doctor", lines=lines)

    def _start_change(self, flow: str) -> str:
        rows = [
            a for a in data.read_appointments(data.RecordQuery(self.actor, self.meta)) if a.status == CHANGEABLE_STATUS
        ]
        if not rows:
            return self._finish(self._say("no_own"))
        self._keep(_fresh(flow, step="pick", options=[row.pk for row in rows]))
        lines = "\n".join(
            self._say("appointment_line", n=n, date=a.appointment_date, time=str(a.appointment_time)[:5],
                      doctor=a.doctor.name if a.doctor else "")
            for n, a in enumerate(rows, 1)
        )
        return self._say("pick_cancel" if flow == CANCEL else "pick_move", lines=lines)

    # --- Going on ---

    def advance(self, state: dict, message: str) -> str:
        step = state.get("step")
        if step == "confirm":
            return self._confirm(state, message)
        handlers = {"doctor": self._chose_doctor, "pick": self._chose_appointment,
                    "date": self._chose_date, "slot": self._chose_slot}
        handler = handlers.get(step)
        if handler is None:
            return self._finish(self._say("failed_generic"))
        return handler(state, message)

    def _chose_doctor(self, state: dict, message: str) -> str:
        options = state.get("options", [])
        picked = _number(message, len(options))
        if picked is None:
            picked = self._doctor_by_name(options, message)
        if picked is None:
            return self._say("bad_choice")
        doctor = self._doctor(options[picked])
        if doctor is None:
            return self._finish(self._say("failed_generic"))
        self._keep({**state, "step": "date", "doctor_id": doctor.pk, "doctor": doctor.name})
        return self._say("ask_date", doctor=doctor.name)

    def _doctor_by_name(self, options: list, message: str) -> int | None:
        wanted = _normal(message)
        if len(wanted) < 3:
            return None
        from doctors.models import Doctor

        names = dict(Doctor.objects.filter(pk__in=options).values_list("pk", "name"))
        matches = [i for i, pk in enumerate(options) if wanted in _normal(names.get(pk, ""))]
        return matches[0] if len(matches) == 1 else None

    def _doctor(self, doctor_id):
        """A doctor of this hospital who takes bookings; a doctor from another hospital is never returned."""
        from appointments.views import UNBOOKABLE_DOCTOR_STATUSES
        from doctors.models import Doctor

        return (
            Doctor.objects.filter(pk=doctor_id, hospital_id=self.actor.hospital_id)
            .exclude(status__in=UNBOOKABLE_DOCTOR_STATUSES).first()
        )

    def _chose_appointment(self, state: dict, message: str) -> str:
        offered = state.get("options", [])
        picked = _number(message, len(offered))
        if picked is None:
            return self._say("bad_choice")
        appointment = self._own_appointment(offered[picked], offered)
        if appointment is None:
            return self._finish(self._say("failed_generic"))
        chosen = {**state, "offered": offered, "appointment_id": appointment.pk, "doctor_id": appointment.doctor_id,
                  "doctor": appointment.doctor.name if appointment.doctor else ""}
        if state["flow"] == CANCEL:
            self._keep({**chosen, "step": "confirm"})
            return self._say("confirm_cancel", details=self._detail(appointment))
        self._keep({**chosen, "step": "date"})
        return self._say("ask_new_date")

    def _own_appointment(self, appointment_id, offered: list):
        """The patient's own changeable appointment here, and only one that was shown to them."""
        from appointments.models import Appointment

        if appointment_id not in offered:
            return None
        return (
            Appointment.objects.select_related("doctor")
            .filter(pk=appointment_id, patient=self.actor.patient, hospital_id=self.actor.hospital_id,
                    status=CHANGEABLE_STATUS).first()
        )

    def _detail(self, appointment) -> str:
        return self._say("appointment_detail", id=appointment.pk, date=appointment.appointment_date,
                         time=str(appointment.appointment_time)[:5],
                         doctor=appointment.doctor.name if appointment.doctor else "")

    def _chose_date(self, state: dict, message: str) -> str:
        day = _date_of(message, self.today)
        if day is None:
            return self._say("bad_date")
        if day < self.today:
            return self._say("past_date")
        try:
            times, why = _free_times(self.actor, self.meta, state["doctor_id"], day)
        except APIException as error:
            return self._say("failed", reason=_reason(error))
        if not times:
            return self._say("no_slots", doctor=state["doctor"], date=day, reason=f" {why}" if why else "")
        self._keep({**state, "step": "slot", "date": day.isoformat(), "options": times})
        return self._say("pick_slot", doctor=state["doctor"], date=day, lines=_numbered(times))

    def _chose_slot(self, state: dict, message: str) -> str:
        options = state.get("options", [])
        picked = _number(message, len(options))
        time = options[picked] if picked is not None else _clock(message)
        if time not in options:
            return self._say("bad_slot")
        self._keep({**state, "step": "confirm", "time": time})
        if state["flow"] == BOOK:
            return self._say("confirm_book", doctor=state["doctor"], date=state["date"], time=time)
        return self._say("confirm_move", id=state["appointment_id"], doctor=state["doctor"],
                         old=self._old_time(state), new=f"{state['date']} {time}")

    def _old_time(self, state: dict) -> str:
        appointment = self._own_appointment(state.get("appointment_id"), state.get("offered", []))
        if appointment is None:
            return ""
        return f"{appointment.appointment_date} {str(appointment.appointment_time)[:5]}"

    # --- Writing ---

    def _confirm(self, state: dict, message: str) -> str:
        if not _wants_yes(message):
            return self._say("remind_yes")
        # The state is cleared first: a repeated "yes" can never run it twice.
        self._keep({})
        try:
            if state["flow"] == BOOK:
                return self._book(state)
            return self._change(state)
        except APIException as error:
            return self._say("failed", reason=_reason(error))

    def _book(self, state: dict) -> str:
        doctor = self._doctor(state.get("doctor_id"))
        if doctor is None:
            return self._say("failed_generic")
        response = _call(
            self.actor, self.meta, "book", method="POST", key=state["key"],
            data_in={"doctor": doctor.pk, "appointment_date": state["date"], "appointment_time": state["time"],
                     "reason": ASSISTANT_NOTE},
        )
        if response.status_code == 409:
            return self._after_conflict(state, doctor)
        if response.status_code not in (200, 201):
            return self._say("failed", reason=_body_reason(response))
        booked = response.data
        self._audit("chatbot.appointment_booked", booked["id"])
        return self._say("booked", id=booked["id"], doctor=doctor.name, date=booked["appointment_date"],
                         time=str(booked["appointment_time"])[:5], status=booked["status"])

    def _after_conflict(self, state: dict, doctor) -> str:
        """The place went to someone else: nothing was booked; offer what is still free."""
        taken = self._say("slot_taken")
        try:
            times, _ = _free_times(self.actor, self.meta, doctor.pk, datetime.date.fromisoformat(state["date"]))
        except (APIException, ValueError):
            return taken
        if not times:
            return taken
        carried = {name: state[name] for name in ("doctor_id", "doctor", "date")}
        self._keep({**_fresh(BOOK, **carried), "step": "slot", "options": times})
        return f"{taken}\n{self._say('pick_other_slot', lines=_numbered(times))}"

    def _change(self, state: dict) -> str:
        appointment = self._own_appointment(state.get("appointment_id"), state.get("offered", []))
        if appointment is None:
            return self._say("failed_generic")
        if state["flow"] == CANCEL:
            return self._cancel(appointment)
        return self._move(appointment, state)

    def _cancel(self, appointment) -> str:
        response = _call(self.actor, self.meta, "self_cancel", method="POST", pk=appointment.pk,
                         data_in={"reason": ASSISTANT_NOTE})
        if response.status_code != 200:
            return self._say("failed", reason=_body_reason(response))
        self._audit("chatbot.appointment_cancelled", appointment.pk)
        return self._say("cancelled", id=appointment.pk, date=appointment.appointment_date,
                         time=str(appointment.appointment_time)[:5],
                         doctor=appointment.doctor.name if appointment.doctor else "")

    def _move(self, appointment, state: dict) -> str:
        response = _call(self.actor, self.meta, "self_reschedule", method="POST", pk=appointment.pk,
                         data_in={"appointment_date": state["date"], "appointment_time": state["time"]})
        if response.status_code == 409:
            return self._say("slot_taken")
        if response.status_code != 200:
            return self._say("failed", reason=_body_reason(response))
        moved = response.data
        self._audit("chatbot.appointment_rescheduled", appointment.pk)
        return self._say("moved", id=appointment.pk, doctor=appointment.doctor.name if appointment.doctor else "",
                         date=moved["appointment_date"], time=str(moved["appointment_time"])[:5])

    def _audit(self, action: str, appointment_id) -> None:
        request = HttpRequest()
        request.META = {name: self.meta[name] for name in _ADDRESS_HEADERS if name in self.meta}
        request.user = self.actor.user
        record_audit(request, action, hospital=self.actor.hospital_id,
                     details={"appointment_id": appointment_id, "patient_id": self.actor.patient.pk})


def _today() -> datetime.date:
    from config.hospital_time import hospital_today

    return hospital_today()


def _numbered(items: list) -> str:
    return "\n".join(f"{n}. {item}" for n, item in enumerate(items, 1))


def _doctor_label(doctor) -> str:
    return f"{doctor.name} ({doctor.specialization})" if doctor.specialization else doctor.name
