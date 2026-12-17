# Chatbot security and privacy report

> Six further security fixes, and how much the safety rules still miss, are in
> [CHATBOT_PART1_BACKEND_REPORT.md](CHATBOT_PART1_BACKEND_REPORT.md).

Scope: backend in `~/hms-chatbot-tools` (branch `feat/chatbot-tools`, uncommitted). Evidence is the automated tests listed in `CHATBOT_TESTING_REPORT.md`. This is **not** an external penetration test or a legal review.

## Controls and the test that covers each

| Control | Where | Test evidence |
|---|---|---|
| Login required on every endpoint | `ChatbotView`, `IsAuthenticated` | auth-required tests |
| Hospital from server-side membership; cross-hospital refused; suspended or deactivated membership refused | `services/access.py` | cross-hospital and membership tests |
| Conversation belongs to its user; others get 404 | `conversation_service.py` | ownership and `ForgeryTests` |
| Records come only through the portal's own viewsets (care scope, released-only) | `portal_reads.py`, `data_service.py` | role and care-scope tests; unassigned patients' tasks hidden |
| Model never receives records or other patients' data | `ai/prompt.py` | `test_the_model_never_receives_other_patients_records` |
| Prompt-injection text changes nothing Django decides | turn flow | `PromptInjectionTests` |
| Output guard: leaked instructions, doses, medicine names, diagnoses and claimed actions are withheld | `ai/output_guard.py` | guard tests, `test_a_model_that_leaks_its_instructions_is_withheld`, claimed-booking test |
| Writes only for the patient's own confirmed request; staff cannot write | `appointment_flow.py` | `UnauthorizedWriteTests`, someone else's "yes" books nothing |
| Forged ids in flow state rejected; state not writable via API | `_own_appointment`, serializer | `ForgeryTests` |
| Emergency and self-harm answered first with fixed text | `safety_service.py` | emergency tests |
| Local model only on private addresses; no proxy; cloud off by default, https, only questions made of public words | `ai/config.py`, `prompt.py` | config and routing tests |
| Bad input never 500s; 2000-character limit; SQL text in search is data | serializers | `MalformedInputTests` |
| Rate limit 30/min per user | settings | settings test (production values only read from files) |
| No provider key in any response | status view | `test_no_provider_key_is_ever_returned` |
| Audit entries hold ids and action, not message text; no names or messages in logs | `appointment_flow.py`, logging | privacy tests |

## Known gaps (not fixed, not hidden)

1. **Emergency and refusal wording has not been approved by a clinician.** It is fixed text, tested for behaviour only.
2. **No patient consent or notice flow** for storing chat history, or for any future cloud use. Cloud AI stays off. A privacy and legal decision is needed first.
3. **No real model was tested.** Guard behaviour is proven with stand-in models, not MedGemma.
4. **Retention** defaults to keeping history (`CHATBOT_RETENTION_DAYS=0`); the deleted-conversation purge is configured but the policy value is the owner's decision.
5. **Rate limiting and nginx** timeouts for streaming were read, not load-tested.
6. **No human hand-off, abuse monitoring dashboard or alerting.**
7. **No external security review.** Run one before production.
8. The AI Scribe test that fails in the full suite is environmental (see testing report) and unrelated.
