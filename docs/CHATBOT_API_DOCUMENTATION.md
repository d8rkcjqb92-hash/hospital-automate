# Chatbot API

Base path `/api/chatbot/`. Every endpoint needs a logged-in user (JWT). The hospital comes from the user's membership, checked on the server; a `hospital_id` the user does not belong to is refused. Ids are strings; a malformed id gives the API's JSON 404, never a 500.

| Method and path | Purpose |
|---|---|
| `GET status/` | `enabled`, `ai_available`, `streaming`, `disclaimer` (`?language=en\|hi`). Never names a provider, model, address or key. |
| `POST chat/` | One question, whole reply as JSON. |
| `POST chat/stream/` | Same question, reply as server-sent events. |
| `GET generations/<id>/` | What became of a reply (for a client whose connection dropped). |
| `POST generations/<id>/stop/` | Stop a reply being written. |
| `GET conversations/` | Own conversations. `search` (max 100 chars), `page`, `page_size` (max 100). Returns `{conversations, page, has_more}`. |
| `POST conversations/` | Start an empty conversation. |
| `GET conversations/<id>/` | Messages. `before`, `limit` (max 200). |
| `PATCH conversations/<id>/` | Rename (`title` only; nothing else is writable, the booking state is never accepted from a client). |
| `DELETE conversations/<id>/` | Remove own conversation (kept for `CHATBOT_DELETED_RETENTION_DAYS`, then purged). |
| `/knowledge/` (CRUD) | Hospital FAQ entries. **Admin and Hospital Manager only**, scoped to their hospital. |

## Question body

```json
{"message": "...", "conversation_id": "uuid|null", "hospital_id": 1, "language": "en|hi", "client_request_id": "uuid"}
```

`message` is 1 to 2000 characters. `client_request_id` makes a retry return the same reply instead of asking twice. Throttle: scope `chatbot`, 30 per minute per user (base and production settings; the test settings switch throttling off).

## Reply

`POST chat/` returns the `done` data plus `conversation_id` and `intent`. Streaming events: `start`, text pieces, `ping`, `done`, `error` (`{code, message}`, a fixed safe message). A reply is one of: emergency text, medical-advice refusal, an appointment-flow step, a hospital FAQ answer, a records answer built by Django, a model answer (only for general questions), or a fixed fallback.

## What the chat can do, by role

- **Everyone:** hospital info, FAQ answers, emergency and self-harm replies, medical-advice refusal.
- **Patient:** own appointments, prescriptions, lab reports, bills and wallet as the portal itself allows them (released results only); **book, cancel and reschedule own appointments** with a confirmation step.
- **Doctor, nurse, lab, receptionist, pharmacy, admin:** worklists through the same portal permissions: care tasks, queue, my patients, vitals (by UHID), lab orders, stock and so on, limited to the user's care scope. A nurse sees only patients in their care today.
- **Staff cannot book, cancel, prescribe or change anything through the chat.**

## Appointment flow

Triggered by "book / cancel / reschedule" in English or Hindi. Steps: doctor, date, slot, then "Reply yes to confirm". Only a clear yes writes. State lives in `ChatConversation.booking_state`, expires after 15 minutes and is cleared by an emergency, medical advice, "stop" or "cancel". The write calls the portal's own `book`, `self_cancel` and `self_reschedule` actions, so booking window (60 days), the three-upcoming limit, slot conflicts (409 re-lists slots) and idempotency apply exactly as in the app. The reply names the appointment id only after Django returns it. Audit actions: `chatbot.appointment_booked`, `.cancelled`, `.rescheduled`.

## Knowledge base

`HospitalFaq`: `category, question, answer, question_hi, answer_hi, keywords, is_active`. Matching is by keyword and question terms inside the user's own hospital and active entries only. Admin and Hospital Manager manage entries at `/api/chatbot/knowledge/`.

## Errors

JSON `{detail|message}` with 400 (bad input), 401, 403, 404, 429 (throttle). No stack trace, prompt, key or record content appears in an error.
