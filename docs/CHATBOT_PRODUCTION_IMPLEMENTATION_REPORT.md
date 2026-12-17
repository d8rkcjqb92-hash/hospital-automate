# Chatbot production implementation report

Date: 2026-12-17. Worktree `~/hms-chatbot-tools`, branch `feat/chatbot-tools` (from `8d4b0f6`). **Nothing is committed or pushed.** Related docs: [API](CHATBOT_API_DOCUMENTATION.md), [security](CHATBOT_SECURITY_AND_PRIVACY_REPORT.md), [testing](CHATBOT_TESTING_REPORT.md), [MedGemma guide](MEDGEMMA_LOCAL_DEPLOYMENT_GUIDE.md).

## Where the work lives (read this first)

The chatbot is being built in three places that do not yet agree:

1. `~/hms-chatbot-backend` (`feat/chatbot-backend-hardening`): the hardening session's backend, **all uncommitted**.
2. `~/hms-chatbot-clients` (`feat/chatbot-clients`): web and Flutter chat UI, **all uncommitted**, owned by another session.
3. `~/hms-chatbot-tools` (this work): started from a copy of (1)'s uncommitted backend, plus the pieces below.

PR #23 (`fix/mobile-chatbot`) is superseded: its content is already inside the clients tree (the old `chatbot_sheet.dart` was replaced by the new `ui/` and `data/` code). Merging it alone would reintroduce the old sheet.

## Added in this worktree

| Piece | Files |
|---|---|
| Patient book, cancel, reschedule with confirmation (EN/HI), through the portal's own appointment actions | `services/appointment_flow.py`, `services/turn_service.py` |
| Hospital knowledge base (`HospitalFaq`), manager CRUD, hospital-scoped matching | `models.py`, `migrations/0003_hospital_faq.py`, `views.py`, `serializers.py`, `urls.py`, `data_service.py` |
| Staff worklists: care tasks, queue, my patients, vitals (EN/HI) | `intent_service.py`, `data_service.py`, `data_replies.py`, `reply_texts.py` |
| Security tests | `tests/test_security.py` |
| Model check before switching AI on | `services/ai/evaluation.py`, `scripts/chatbot_model_eval.py` |
| MedGemma server config and guide | `deploy/medgemma/`, `docs/MEDGEMMA_LOCAL_DEPLOYMENT_GUIDE.md` |

Design rule kept throughout: **Django decides and writes; the model only talks.** The model gets public hospital facts and the question, never records, and cannot book or change anything.

## Merge risks

- **Migration number clash.** `0003_hospital_faq` depends on `0002_conversation_management_and_generations` (copied from the backend session). If that session adds its own `0003`, renumber or re-generate this one.
- This tree includes a snapshot of the backend session's uncommitted files; they must be reconciled with that session's final version, not applied twice.
- `turn_service.py` order is now: emergency, medical refusal, appointment flow, knowledge base, records, model, fallback.

## Status against the original brief (honest)

| Area | State |
|---|---|
| Backend safety (emergency, refusal, guard, isolation, audit) | done and tested |
| Patient tools: appointments, prescriptions, labs, bills, book/cancel/reschedule | done, tested |
| Staff tools: tasks, queue, patients, vitals, labs, stock | done, tested; no staff writes by design |
| Knowledge base | done, tested; no admin UI in web or app |
| MedGemma integration | code path and config ready; **no real model run** |
| Web, Android, iOS, iPad clients | UI exists in another session's uncommitted tree; widget tests pass; **no device or emulator run** |
| Consent and privacy notice | **not built** |
| Clinician approval of emergency and refusal text | **not done** |
| Human hand-off, monitoring, load test, external security review | **not done** |
| Model-driven tool calling (named `get_my_*` tools) | **not built**; flows and reads are deterministic |

No completion percentage is given on purpose: the open items above are mostly decisions and real-device or real-model checks, which a percentage would hide.

## Decisions needed from the owner

1. Which model (E4B or 26B-A4B) and which GPU host; acceptance of the HAI-DEF licence.
2. Clinician sign-off on emergency and refusal wording.
3. Consent and retention policy for chat history.
4. Merge order of the three branches, and who commits. Nothing was committed here without permission.
