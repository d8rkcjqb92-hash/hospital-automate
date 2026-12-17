# AI Chatbot Backend — Implementation Report

> **Superseded on 2026-12-17.** This describes the first version. `llm_service.py`,
> `response_service.py` and the use of `AI_SCRIBE_*` settings no longer exist. The current
> contract, AI settings and known limits are in [CHATBOT_API.md](CHATBOT_API.md).

**Date:** 2026-12-13  
**Status:** Complete — 18/18 tests passing

---

## Summary

A production-ready AI chatbot backend has been built for Hospital Automate (HMS). The chatbot answers hospital-related questions using live database data, supports appointment management via chat, enforces multi-hospital data isolation, and blocks medical diagnosis/prescription requests. It integrates with the existing LLM provider infrastructure (AI_SCRIBE_API_KEY / OpenAI-compatible endpoint) and ships REST APIs consumed by the existing React web and Flutter mobile frontends.

---

## Architecture

```
POST /api/chatbot/chat/
        │
        ▼
  ChatView (DRF APIView)
        │   – IsAuthenticated
        │   – hospital_id from body → header → query param
        ▼
  response_service.generate_reply()
        │
        ├─ intent_service.classify(message)      (keyword regex, no LLM call)
        │
        ├─ Medical guardrail (MEDICAL_ADVICE → safe refusal, skip LLM)
        │
        ├─ data_service.*                         (hospital-scoped DB reads)
        │   ├─ get_hospital_context()
        │   ├─ get_patient_context()
        │   ├─ get_patient_appointments()         (last 5)
        │   ├─ get_doctors()                      (up to 10)
        │   └─ get_patient_billing()              (last 3 invoices)
        │
        ├─ llm_service.call_llm()
        │   ├─ Reuses AI_SCRIBE_API_KEY / AI_SCRIBE_LLM_BASE_URL / AI_SCRIBE_MODEL
        │   ├─ Falls back to mock reply when AI_SCRIBE_ALLOW_MOCK_PROVIDERS=True
        │   └─ Keeps last 10 turns of history
        │
        └─ _persist_turn()                        (save user + assistant messages)
```

---

## Files Created

### Django App — `backend/chatbot/`

| File | Purpose |
|------|---------|
| `__init__.py` | Package marker |
| `apps.py` | AppConfig `"chatbot"` |
| `models.py` | `ChatConversation` (UUID PK, hospital-scoped, booking_state JSON) + `ChatMessage` (role, content, intent, provider, latency_ms) |
| `migrations/0001_initial.py` | Creates both tables with indexes |
| `serializers.py` | `ChatRequestSerializer`, `ChatReplySerializer`, `ConversationSummarySerializer`, `ConversationDetailSerializer` |
| `views.py` | `ChatView` (POST), `ConversationListView` (GET), `ConversationDetailView` (GET / soft-delete DELETE) |
| `urls.py` | `app_name="chatbot"` — `chat/`, `conversations/`, `conversations/<pk>/` |
| `tests.py` | 18 tests (auth, medical safety, hospital isolation, intent classification, conversation history, mock LLM) |
| `services/__init__.py` | Package marker |
| `services/intent_service.py` | Keyword regex intent classifier — 13 intents, no extra LLM call |
| `services/data_service.py` | Hospital-scoped DB reads; uses `get_linked_patient()` + `get_user_hospital_ids()` from `users.permissions` |
| `services/llm_service.py` | Reuses AI_SCRIBE_* settings; `LLMReply` dataclass; mock + fallback paths |
| `services/response_service.py` | Full pipeline orchestrator — intent → guardrail → context → LLM → persist |

### Modified Files

| File | Change |
|------|--------|
| `backend/config/settings/base.py` | Added `"chatbot"` to `INSTALLED_APPS` |
| `backend/config/urls.py` | Added `path("chatbot/", include("chatbot.urls"))` to `api_patterns` |
| `src/components/chatbot/HospitalChatbot.jsx` | Replaced UI-only placeholder with real `fetch` calls to `POST /api/chatbot/chat/`; loading dots; auth error handling |
| `hospital-automate-mobile/lib/features/chatbot/chatbot_sheet.dart` | Replaced placeholder with `Dio` calls; `_TypingIndicator` widget; hospital_id from SharedPreferences |

---

## REST API

### `POST /api/chatbot/chat/`

**Auth:** JWT cookie (IsAuthenticated)  
**Body:**
```json
{
  "message": "Show my upcoming appointments",
  "hospital_id": "uuid",
  "conversation_id": "uuid (optional, omit to start new)"
}
```
**Response 200:**
```json
{
  "reply": "You have 2 upcoming appointments...",
  "conversation_id": "uuid",
  "intent": "CHECK_APPOINTMENT"
}
```

### `GET /api/chatbot/conversations/`

Returns paginated list of the authenticated user's active conversations for a hospital.

### `GET /api/chatbot/conversations/<pk>/`

Returns full message history for one conversation.

### `DELETE /api/chatbot/conversations/<pk>/`

Soft-deletes (`is_active=False`).

---

## Intent Classification

13 intents resolved by keyword regex (zero extra LLM calls):

| Intent | Example trigger |
|--------|----------------|
| `GENERAL_GREETING` | "hello", "hi" |
| `BOOK_APPOINTMENT` | "book an appointment", "schedule a visit" |
| `CHECK_APPOINTMENT` | "my upcoming appointments" |
| `CANCEL_APPOINTMENT` | "cancel my booking" |
| `RESCHEDULE_APPOINTMENT` | "reschedule my appointment" |
| `DOCTOR_AVAILABILITY` | "doctor available slots" |
| `FIND_DOCTOR` | "show me doctors", "list specialists" |
| `HOSPITAL_LOCATION` | "hospital address", "how to reach" |
| `PATIENT_PROFILE` | "my profile", "patient ID" |
| `BILLING_STATUS` | "my invoice", "outstanding balance" |
| `MEDICAL_ADVICE` | "diagnose symptoms", "what prescription" |
| `HOSPITAL_FAQ` | "what services", "how can I" |
| `UNKNOWN` | anything else |

---

## Medical Safety Guardrail

Requests classified as `MEDICAL_ADVICE` never reach the LLM. The chatbot returns a canned refusal:

> "I'm not able to provide medical diagnoses, treatment recommendations, or prescription advice. Please consult one of our qualified doctors for medical guidance. I can help you book an appointment with the right specialist if you'd like!"

---

## Multi-Hospital Security

- `hospital_id` is resolved from request body → `X-Hospital-ID` header → `?hospital_id=` query param.
- `user_belongs_to_hospital(user, hospital_id)` (from `users.permissions`) is called before any data is returned. Non-members receive HTTP 403.
- All DB queries in `data_service` are filtered by `hospital=hospital` and (where applicable) `user=user`.
- Conversation list is always filtered by `user=request.user` — users can never see another user's conversations.

---

## LLM Integration

Reuses the existing AI_SCRIBE_* settings without duplicating provider configuration:

| Setting | Used for |
|---------|---------|
| `AI_SCRIBE_API_KEY` | Bearer token for `/chat/completions` |
| `AI_SCRIBE_LLM_BASE_URL` | Base URL for OpenAI-compatible endpoint |
| `AI_SCRIBE_MODEL` | Model name passed in the request |
| `AI_SCRIBE_ALLOW_MOCK_PROVIDERS` | `True` in dev/test → mock reply without network call |

History: last 10 turns of `{role, content}` are sent as context.  
Fallback: on network or API error, `is_fallback=True` reply returned; no exception propagated to the user.

---

## Test Suite

```
pytest chatbot/tests.py --ds=config.settings.testing --no-migrations
18 passed in 0.72s
```

| Class | Tests |
|-------|-------|
| `TestChatAuthRequired` | 401 for unauthenticated; 400 for missing hospital_id |
| `TestMedicalSafetyGuardrail` | Diagnosis request blocked; medication query blocked |
| `TestHospitalIsolation` | User cannot chat in a hospital they don't belong to; conversation list scoped to user |
| `TestIntentClassification` | greeting, book, cancel, check, find_doctor, billing, medical_advice, hospital_location |
| `TestConversationHistory` | Multi-turn with mocked LLM; delete conversation |
| `TestLLMReplyStructure` | Reply, conversation_id, intent fields present |

**Throttling note:** `ChatView` relies on `DEFAULT_THROTTLE_CLASSES` in DRF settings (rate `'ai': '30/minute'` defined in `base.py`) rather than a per-view override, so the testing settings can clear throttle classes without raising `ImproperlyConfigured`.

---

## Implementation Rules Compliance

| Rule | Status |
|------|--------|
| 1. No existing features deleted | ✅ |
| 2. Existing chatbot frontend not redesigned | ✅ — only placeholder replaced with real API call |
| 3. Existing AI integrations untouched | ✅ — llm_service reuses AI_SCRIBE_* |
| 4. No duplicate APIs | ✅ |
| 5. Unrelated hospital modules unchanged | ✅ |
| 6. Authentication behavior unchanged | ✅ |
| 7. RBAC / hospital isolation respected | ✅ — user_belongs_to_hospital enforced |
| 8. No fake patient data in production code | ✅ |
| 9. No direct DB inserts simulating workflows | ✅ |
| 10. No secrets or API keys exposed | ✅ |
| 11. No destructive migrations | ✅ — additive only |
| 12. No existing user data modified | ✅ |
| 13. No staging/committing without permission | ✅ |

---

## Migration

```bash
# Apply from project root (backend/)
python manage.py migrate chatbot
```

Creates:
- `chatbot_chatconversation`
- `chatbot_chatmessage`

