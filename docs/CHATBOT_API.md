# Chatbot API

Backend contract for the web and mobile chat. Code: `backend/chatbot/`.

All paths start with `/api/chatbot/` and need a signed-in user (401 otherwise).
Send the hospital in the `X-Hospital-ID` header. It only says which hospital is
meant: membership and role are read from the database on every request.

| Method and path | Purpose |
|---|---|
| `GET status/` | `enabled`, `ai_available`, `streaming`, `disclaimer` (`?language=en\|hi`) |
| `POST chat/` | Ask; the whole reply in one JSON answer |
| `POST chat/stream/` | Ask; the reply as Server-Sent Events |
| `GET generations/{id}/` | The state of one reply, after a lost connection |
| `POST generations/{id}/stop/` | Stop a reply |
| `GET conversations/` | Own conversations: `search`, `page`, `page_size` (max 100) |
| `POST conversations/` | Start an empty conversation, optional `title` |
| `GET conversations/{id}/` | Messages: `before` (message id), `limit` (max 200) |
| `PATCH conversations/{id}/` | Rename: `title` |
| `DELETE conversations/{id}/` | Delete (204) |
| `knowledge/` and `knowledge/{id}/` | The hospital's own answers: list, create, change, delete. Admin and Hospital Manager only |

## Asking

Body of `chat/` and `chat/stream/`:

| Field | |
|---|---|
| `message` | Required, up to 2,000 characters |
| `hospital_id` | Optional when the header is sent; the two must agree |
| `conversation_id` | Continue a conversation. One the caller may not open starts a new one |
| `language` | `en` (default) or `hi` |
| `client_request_id` | A UUID made once per question and **repeated on every retry** |

`chat/` answers with `conversation_id`, `generation_id`, `message_id`, `intent`,
`status`, `reply` and `suggested_questions`. Always use the returned
`conversation_id` for the next question, unless it is null.

### Retrying

Repeating a `client_request_id` never asks twice. A finished reply is sent
again; an interrupted one is written anew in place of the partial one; one still
being written gives 409.

### Errors

| Status | Meaning |
|---|---|
| 400 | Invalid body, or no hospital selected |
| 403 | No active access to this hospital |
| 404 | Not the caller's conversation, or begun in a role they no longer hold |
| 409 | This conversation is already being answered, or a request id was reused |
| 429 | More than 30 questions a minute, or two replies already running |
| 503 | The chatbot is switched off |

**Emergencies are the exception.** When the message is recognised as an
emergency or self-harm, the fixed help reply is sent with status 200 in all of
these cases. Nothing is saved then, so `conversation_id`, `generation_id` and
`message_id` are null.

## The event stream

`text/event-stream`. Errors before the first event are ordinary JSON errors with
the status codes above. `EventSource` cannot send a POST or an
`Authorization` header; read the response body of a normal request instead.

| Event | Data | What to do |
|---|---|---|
| `start` | `conversation_id`, `generation_id`, `intent` | Keep both ids |
| `delta` | `text` | Append |
| `replace` | `text` | Discard what is shown and show this instead |
| `done` | `status`, `reply`, `message_id`, `generation_id`, `suggested_questions` | Finished. `reply` is the final text |
| `error` | `code` (`access_lost`, `failed`), `message` | Finished without a reply |

Lines that start with `:` are heartbeats; ignore them.

`replace` arrives when the model failed part-way or wrote something it may not
say. A client that ignores it would leave a half or withheld answer on screen.

`status` is `completed`, `stopped` or `interrupted`. If the stream ends without
`done` or `error`, the connection broke: read `generations/{id}/`, or repeat the
question with the same `client_request_id`.

Replies that Django writes (records, doctors, emergencies) come as one `delta`.
Only a model's reply is streamed in pieces, as the model writes it.

## Who writes the reply

1. Emergency or self-harm: fixed text.
2. Medical advice, dose or diagnosis: a fixed refusal that says to see a doctor.
3. Booking, cancelling or moving an appointment: the script below.
4. A question the hospital has answered itself (`knowledge/`): that answer.
5. Appointments, bills, prescriptions, lab reports, patients, stock, doctors, care tasks,
   queue, vitals: Django, through the portal's own views, so the same role rules apply. These
   questions and replies never reach a model.
6. Anything else: the local model if there is one, then a cloud one if enabled,
   then a reply from hospital data.

When a message is not understood, also in the middle of a booking, Django adds the
emergency and helpline numbers under the reply.

### Booking by chat

Patients only; staff cannot book, cancel, prescribe or change anything by chat.
The steps are doctor, date, time, then a separate "yes". Nothing is written before
it. The choices are kept for 15 minutes in the conversation and cannot be set by a
client. An emergency, a medical question, "stop" or "no" ends the booking. The
portal's own booking actions do the writing, so all their rules apply.

### The hospital's own answers

Fields: `hospital`, `category`, `question`, `answer`, `question_hi`, `answer_hi`,
`keywords` (separated by commas), `is_active`. Only the acting hospital's active
entries are searched.

## AI settings

All are `CHATBOT_*` (see `.env.example`); the AI Scribe's `AI_SCRIBE_*` are not used.
AI is off by default. Check a configuration with `manage.py check_providers`.

- **Local** (`CHATBOT_LOCAL_*`): an OpenAI-compatible server such as Ollama or
  vLLM. The address must be private, and the address it really connects to is
  checked before anything is sent.
- **Cloud** (`CHATBOT_CLOUD_*`): off unless switched on, HTTPS only. It receives
  only questions made entirely of a fixed list of public words, such as "what is
  an MRI scan" (`services/ai/public_question.py`). English only.
- `CHATBOT_MAX_ACTIVE_AI_REPLIES`: simultaneous model calls across all workers.
  Keep it below `GUNICORN_WORKERS` × `GUNICORN_THREADS`.

## Storage

Deleted chats are erased after `CHATBOT_DELETED_RETENTION_DAYS` (30). Unused ones
are kept until the hospital sets `CHATBOT_RETENTION_DAYS`.

A conversation remembers the role it was begun in. Staff who lose that role no
longer see it, and see it again if they get the role back. Staff conversations
from before this was recorded stay hidden.

## Known limits

- **Emergency detection is a keyword list.** On messages it had not been tuned
  to, it recognised about half or fewer. The numbers added under unclear replies
  are the safety net; they do not cover a message mistaken for an ordinary
  question. Add every real miss to `tests/phrases.py`.
- **The output guard knows phrases and sentence shapes, not meaning.** On first
  trial it missed over half of new unsafe sentences; those are now rules and
  tests. Do not switch a model on for patients before a clinical evaluation.
- The emergency, self-harm and refusal texts need a clinician's approval.
- Tested with a stand-in model server, not with MedGemma 2.
