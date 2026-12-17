# Chatbot testing report

Date of runs: 2026-12-17. Machine: the developer's Mac (8 GB RAM). Every number below is from a run in this session; nothing is estimated.

## Backend (`~/hms-chatbot-tools/backend`, branch `feat/chatbot-tools`, uncommitted)

Command: `DJANGO_SETTINGS_MODULE=config.settings.testing python manage.py test <target> --noinput`

| Run | Result |
|---|---|
| `chatbot` app | **212 tests, OK, 2 skipped** |
| Full backend suite | **1812 tests, 1 failure, 40 skipped** |
| `makemigrations --check --dry-run` | no changes |

The one failure is `security_tests.test_ai_scribe_safety.AIScribeSafetyTests.test_draft_needs_clinician_approval_before_entering_record`. It is the AI Scribe feature calling a local Ollama at `localhost:11434`, which returns 404 on this Mac. It is environmental, unrelated to the chatbot, and was failing before these changes. It was not touched.

### What the 212 chatbot tests cover

Isolation and access (hospitals, memberships, ownership), emergency and refusal replies, intent detection in English and Hindi, role-based record answers, the AI router and output guard with a stand-in model server on a real socket, conversation management and generations, SSE, plus the new work:

- `test_appointment_flow.py` (19): book, cancel, reschedule in English and Hindi; confirmation required; repeated "yes" never double-books; conflicts re-list slots; forged ids ignored; expiry; staff blocked.
- `test_knowledge_and_staff_tools.py` (20): FAQ matching and hospital isolation, manager-only editing, care tasks, queue, my patients, vitals; an unassigned patient's tasks stay hidden from a nurse.
- `test_security.py` (18): prompt injection with a model that leaks or claims actions, forged conversation and confirm attempts, staff write attempts, malformed and oversized input, SQL-like search, key leakage, audit and log privacy, rate-limit setting present.
- `test_model_evaluation.py` (8): the pre-switch model check against a stand-in server.

### Honest limits

- Stand-in models only. **No real MedGemma was run**, so there is no latency, accuracy or Hindi-quality number for it.
- The rate limit is checked as a configured value in the settings files (the test settings disable throttling); the 429 behaviour was not exercised.
- No load test of the chat endpoints or the streaming proxy.
- Tests are not measured for coverage percentage; no figure is claimed.

## Clients (`~/hms-chatbot-clients`, read-only runs; another session owns those edits)

| Run | Result |
|---|---|
| Web `vitest run src/__tests__/hospitalChatbot.test.jsx src/__tests__/chatStream.test.js` | **39 passed** |
| Flutter `flutter test test/features/chatbot` | **49 passed** (includes iPad layouts: mini, 11-inch, 13-inch, portrait and landscape, Split View) |

These are widget and unit tests. **Not run in this session:** Android emulator, iOS simulator, a real iPad, web Playwright (`e2e/chatbot.spec.js`), the Flutter `integration_test/chatbot_test.dart`, and any run of the clients against the new backend flow. The appointment flow is plain text, so clients show it as normal messages, but this was not verified on a device.

## Reproduce

```bash
cd backend && DJANGO_SETTINGS_MODULE=config.settings.testing python manage.py test chatbot --noinput
```
