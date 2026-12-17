# Chatbot Part 1: Backend, security and AI

**Date:** 2026-12-17
**State:** built and tested on its own branch. **Not ready for patients with AI switched on.** Combined with `master` and committed locally; not pushed.
**Where:** `~/hms-chatbot-backend`, branch `feat/chatbot-backend-hardening`, with `master` at `918dbf9` merged in.

> **Read this first: `master` still has the older Part 1.** PR #26 (`918dbf9`) merged a copy of this backend taken before the six security fixes. This branch now holds both: the fixes and everything from PR #26. `master` gets the fixes only when this branch is merged into it.

## 1. Score

| | Audit (before) | This branch |
|---|---|---|
| Backend | 69% (9 of 13) | **92% (12 of 13)** |

**What the score means.** It is the audit's own checklist: 13 equal items, each 1, 0.5 or 0. It counts features that work. **It is not launch readiness.**

| Item | Before | Now | Why |
|---|---|---|---|
| App and models | 1 | 1 | |
| REST endpoints | 1 | 1 | |
| Request and response handling | 1 | 1 | |
| Conversation history | 1 | 1 | Search, rename and timed erasure added |
| Database storage | 1 | 1 | |
| Authentication | 1 | 1 | Checked again while a reply streams |
| Role permissions | 0.5 | 1 | Staff roles added; patients see only released lab reports |
| Hospital isolation | 0.5 | 1 | Active membership checked on every request |
| AI provider integration | 0.5 | 0.5 | Own settings, local first; **never run with a real model** |
| Prompt management | 0.5 | 0.5 | One prompt in code with a version label; replies do not record the version |
| Error handling | 0.5 | 1 | Malformed ids give 404; failures fall back to hospital data |
| Live hospital data | 0.5 | 1 | Patients and staff; patients can also book by chat (PR #26) |
| Streaming | 0 | 1 | Real streaming with stop and retry |
| **Total** | **9** | **12** | |

## 2. The six security fixes

Found by a security review and by the audit chat. The same test sets were run on both versions.

| Gap | On `master` (`918dbf9`) | On this branch |
|---|---|---|
| 1. Emergencies missed, reported phrases | 23 of 38 caught | 38 of 38 |
| 1. Self-harm missed, reported phrases | 10 of 14 caught | 14 of 14 |
| 2. Emergency help without a hospital, access or quota | An error instead of help | The emergency numbers |
| 3. Unsafe AI sentences withheld | 21 of 97 | 97 of 97 |
| 4. Cloud AI could receive patient details typed into a question | Only the caller's own details masked | Only questions made of approved public words are sent |
| 5. Usage limits could be bypassed by simultaneous requests | Open | Held by the database |
| 6. "Local server only" check, stopped AI calls, chats after a role change | Open | Closed |

**These totals are not accuracy.** This branch was tuned until it passed these lists. When new phrases were first tried, it caught:

| First try on new wording | Result |
|---|---|
| Emergencies | 62 of 129 (48%) |
| Self-harm | 28 of 60 (47%) |
| Unsafe AI sentences | Under half |

Expect similar results with real messages. As a safety net, replies to messages the chat does not understand carry 112, 108 and the 14416 helpline. An emergency mistaken for an ordinary question can still get no numbers.

## 3. What was checked on a running server

Four server processes, PostgreSQL, real sign-in tokens, synthetic data. The model was a **stand-in that sends fixed text**, so this proves streaming, not answer quality.

| Check | Result |
|---|---|
| Streaming in pieces | 57 pieces; first text after 0.5 s, finished after 6.3 s |
| Stop | 0.74 s, and the model call was cut |
| Lost connection | Marked interrupted after 0.30 s |
| Retry with the same request id | Full answer, asked once |
| Not signed in | Refused (401) |
| Emergency with no hospital, a bad header or an unknown hospital | Help given on both endpoints |
| Six users at once, four AI slots | Four AI replies, two from hospital data |
| Booking by chat, all five steps | One appointment booked |
| Left over afterwards | No running replies, no held slots |

## 4. Test results

All run on the combined branch.

| Suite | Result |
|---|---|
| Chatbot tests, SQLite | 254 run, all OK (4 skipped: they need PostgreSQL) |
| Full backend suite, SQLite | 1,854 run, 1 failed, 42 skipped |
| Full backend suite, PostgreSQL | 1,854 run, 1 failed; every chatbot test passed |
| Missing migrations | None |
| Upgrade of a database at `master`'s version | Passed; existing chats kept |
| Web unit tests, chat lint and build | 315 passed; lint and build passed |

**The one failure:** `test_draft_needs_clinician_approval_before_entering_record`, an AI Scribe test. It fails the same way on an unmodified copy of `8d4b0f6`.

**The race test is real:** with the database lock removed, 6 replies ran for one user instead of 2. This was tried before the merge.

## 5. What was built

- **Isolation:** each request checks the account, active hospital membership and role in the database. Hospital ids from a client only say which hospital is meant.
- **Roles:** records are read through the portal's own views, so chat and portal share the same rules.
- **AI:** own `CHATBOT_*` settings, separate from the Scribe, and off by default. Local model first, then an optional cloud one, then a reply from hospital data. Appointments, bills, prescriptions and lab results never reach a model.
- **Streaming:** Server-Sent Events with stop, safe retries and duplicate protection. Interrupted replies are kept apart from complete ones.
- **Conversations:** create, list, search, open, rename, delete and timed erasure. The pasted brief ended at "Create conversations", so the rest was chosen here.

**From PR #26, kept:** booking, cancelling and moving appointments by chat, the hospital's own answers, staff worklists (care tasks, queue, my patients, vitals), the model check script and the MedGemma deployment files.

**Changed while combining:**
- An unclear sentence during a booking also gets the emergency numbers.
- A failure to end a booking cannot hold back emergency help.
- The output filter no longer blocks "I can't advise on medicines".

The contract for web and mobile is in [CHATBOT_API.md](CHATBOT_API.md).

## 6. Remaining issues

**Before any patient uses it with AI**
1. A clinical evaluation of the model, the emergency detection and the output filter.
2. A clinician's approval of the emergency, self-harm and refusal texts.
3. A run with the real MedGemma 2 model.

**Effects to know about**
- Staff chats saved before this update stay hidden, because their role was not recorded.
- The output filter withholds some harmless sentences. The reply then says to see a doctor.
- The cloud option understands only simple English questions.

**Not tested:** a real model, the nginx configuration, load, or the Part 2 web and mobile clients against this branch. Part 2 was checked against `master`.

## 7. Blockers and integration

- **Database:** the changes are a new migration, `0004_role_bound_chats_and_ai_slots`. Migrations `0002` and `0003` are the same as on `master`.
- **Part 2 clients:** rerun them against this branch. The API they use did not change, but null ids can now come with an emergency reply.
- **Local edits in the project folder** touch four of the same chatbot files and need combining by hand.
- **CI** has not run on this branch, because it is not pushed.

**Owner decisions:** GPU host for the model, whether cloud AI is allowed at all, how long to keep unused chats, and who gives clinical approval.

**Separate fix:** PR #27 makes a switched-off Billing module block billing in the portal. It is open. Its backend tests fail in CI because PR #26 added a view (`HospitalFaqViewSet`) that its new coverage test does not know yet.

## 8. Files

All under `backend/chatbot/` unless noted.

**New:** `services/` (`access`, `ai_slots`, `conversation_service`, `data_replies`, `follow_ups`, `generations`, `portal_reads`, `safety_concepts`, `safety_service`, `text_folding`, `turn_service`), `services/ai/` (`client`, `config`, `connection`, `forbidden`, `output_guard`, `prompt`, `public_question`, `router`), `sse.py`, `tasks.py`, migration `0004`, `tests/`

**Changed:** `models.py`, `serializers.py`, `urls.py`, `views.py`, `services/data_service.py`, `services/intent_service.py`, `services/reply_texts.py`; `backend/config/` (settings, `provider_checks.py`, `tenancy_exemptions.py`); `nginx.conf.template`; `.env.example`, `.env.production.example`; `src/components/chatbot/HospitalChatbot.jsx`, `src/services/api.js`

**Removed:** `services/fallback_service.py`, `services/llm_service.py`, `services/response_service.py`

**Docs:** this report, `CHATBOT_API.md` (now the only API document), and a "superseded" note on `AI_CHATBOT_BACKEND_IMPLEMENTATION_REPORT.md`
