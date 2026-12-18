# E2E Bugs and Defects Report

> Test date: 2026-12-18 · Code under test: branch `feat/handwritten-prescription`, commit **8885084** (exported with `git archive`, run from a scratch copy; the Desktop working folder is on a different branch that lacks the chatbot clients and the handwriting pad).
> Environment: isolated stack, **`config.settings.e2e`** (throwaway SQLite DB, backend :8231, Vite :5190). Test hospital: *E2E Hospital - 2026-12-18 E2E1218A* (id 2). A separate synthetic *Demo City Hospital* (id 1, from `seed_demo`) served as the "other hospital" for isolation tests. No production code, existing data or accounts were modified. Passwords are intentionally not recorded here.

**Caveats of the e2e settings (affect how far results generalise):** staff OTP is switched off, throttles are off, MD5 password hasher, **no LLM is configured** (the chatbot answers only from its tool/intent layer, so free-text/LLM behaviour is untested), Docker/Postgres/Celery/Redis were not part of this run.

Status vocabulary: PASS / FAIL / PARTIAL / BLOCKED / NOT IMPLEMENTED / NOT TESTED. NOT TESTED is never counted as PASS.

Findings only; **nothing was fixed** (per the brief). Severity: Critical / High / Medium / Low.

| ID | Sev | Area | Finding | Evidence |
|---|---|---|---|---|
| D-01 | **High** (clinical safety) | Blood bank | **FIXED 2026-12-18 (branch `fix/bloodbank-safety`, uncommitted, see section below).** Original finding: | A blood request can be approved with no indication, no screening/testing status on received units and **no compatibility/cross-match step**; approval is group + stock only, and "Issue" is offered right after approval. The project rule says group matching alone is never sufficient. The Issue action was intentionally not executed. | step 11b: request fields = Patient, Blood group, Units, Component; receive fields = Group, Units, Component, Expiry, Remarks |
| D-02 | Medium | Chatbot | Operational questions return "I don't have information on that" although the fallback text promises role records: receptionist "Which patients are waiting?", lab "Which test requests are pending?" and "Which reports require verification?", doctor "Which laboratory requests have I created?", blood bank "Which blood requests are pending?" and "Which blood groups have available inventory?". **Status: **FIXED** (uncommitted).** | 7 recorded FAIL answers, intent UNKNOWN |
| D-03 | Medium | Chatbot | Follow-up in the same conversation loses context: after asking about the appointment, "And which doctor is that with?" returns UNKNOWN. **Status: **FIXED** (uncommitted).** | chat fact, stage 08 |
| D-04 | Low | Chatbot | Nurse "What are the latest recorded vitals?" only asks for a UHID, even though the nurse is on an admitted patient. **Status: **FIXED** (uncommitted).** | stage 17 |
| D-05 | Medium | Patient portal | No sections for consultations, vitals/nursing, blood bank or handwritten prescriptions (backend supports a patient access kind for the pad; no web/mobile patient UI uses it). **Status: **FIXED on the web** (uncommitted): handwritten prescriptions, vitals, signed consultation summaries and own blood-request status. Blood-bank stock and cross-match are deliberately not patient-visible. Mobile app not changed.** | portalSections audit |
| D-06 | Low | Routing | Unknown URL (e.g. `/bloodbank`) renders a blank page, no 404 (`<Route path="*" element={null}/>`). **Status: **FIXED** (uncommitted).** | probe |
| D-07 | Low | Department form | Typing the next department name while a save is in flight is wiped by the post-save reset. **Status: **FIXED** (uncommitted).** | run 0 observation |
| D-08 | Low | Roles | No separate Lab Manager / Lab Technician role. **Status: **NOT CHANGED** by decision of the owner (2026-12-18): no new role for now.** | role list |
| D-09 | Info | Handwritten Rx | Pad is not sent to pharmacy or billing by design; a structured Rx is still required for dispensing. | code + UI text |
| D-10 | Info | Nursing | Nurse page shows Patients 0 until a patient is admitted (IPD dependency). | step 17 |

## Fix applied for D-01 (authorised by the owner after the first report)

Branch `fix/bloodbank-safety` in `~/hms-chatbot-clients`, based on 8885084. **Not committed, not pushed, not merged.**

| Gap | Fix |
|---|---|
| No indication | `indication` required on every new request (API 400 otherwise; web field "Clinical indication"). Approval of an older request without one is refused. |
| No screening status | Receive requires `screening_status = Passed`; Pending, Failed or missing is refused with 400 and adds no stock. Status and notes are stored on the Receive transaction. Web form has "Infection screening" and "Screening notes". |
| No compatibility step | New action `POST /api/bloodbank/requests/{id}/crossmatch/` (Blood Bank Staff only; others get 403) records recipient group, result, notes, who and when. **Issue is refused (400) unless the cross-match is Compatible.** A clearly ABO/Rh-incompatible red-cell or plasma pairing cannot be recorded as Compatible. This is only a safety net; the lab cross-match remains the human decision. |
| Web | Cross-match column and dialog (Blood Bank Staff only); Issue button disabled until Compatible. |
| Database | Migration `0005_transfusion_safety` adds fields only (no data removed). |

Files: `backend/bloodbank/{models,serializers,views,compatibility}.py`, migration 0005, `src/pages/BloodBank.jsx`, `src/services/api.js`, tests in `backend/security_tests/test_bloodbank_flow.py` and `backend/bloodbank/tests.py`.

Verification: 13 new tests written first and seen failing, now passing; `security_tests + bloodbank + chatbot` = 678 tests, 1 failure (`test_ai_scribe_safety`) which fails identically without the change (pre-existing, unrelated); `makemigrations --check` clean; eslint and `vite build` clean; full 32-step UI journey rerun on a fresh DB: **32 passed**, including: unscreened receipt refused in the UI, form blocked without an indication, Issue disabled and API issue 400 before cross-match, doctor cross-match 403, Issue enabled after a Compatible cross-match.

Residual limits of the fix: screening and cross-match are recorded per request/receipt, not per individual blood bag (inventory is aggregated per group and component); no unit-level traceability. Issue itself was still not executed in the E2E run. Existing blood bank open requests lack an indication until edited. The mobile app has no blood request screens, so nothing to update there. A clinician must still validate the workflow before clinical use.

**Reviewed and not a defect:** an earlier run suggested the nursing note did not persist; the final run and a targeted probe show HTTP 201 and the note listed after reload (NursingNote row count 1). The earlier miss was a test-selector problem.

**Not found:** no cross-hospital leak, no permission bypass, no duplicate invoice/UHID/slot, no orphaned row, no fabricated chatbot success.


## Fixes applied for D-02 to D-08 (authorised by the owner: "d2 02 to d08 start karon")
Nothing is committed or pushed. Code: `~/hms-chatbot-clients`, branch `fix/bloodbank-safety`, together with the blood-bank fix. Tests were written first and seen failing before each fix.

| Defect | What changed | Evidence |
|---|---|---|
| D-02 | Staff questions in everyday words reach their worklist: "patients are waiting" (queue), "test requests / reports require verification / laboratory requests" (lab), new intents BLOOD_REQUESTS and BLOOD_INVENTORY (open requests; units in stock). "requests I created / completed / finalized" also lists finished lab tests. All still read through the portal's own viewsets (role, hospital and care scope); a receptionist and a patient get no blood data. | 26 new backend tests (`chatbot/tests/test_operational_questions.py`) |
| D-03 | `chatbot/services/topic_memory.py`: a short follow-up that classifies as UNKNOWN keeps the topic of the previous read-only question of the same user's own conversation. Never carried: booking, cancelling, medical advice, a new conversation, someone else's conversation. The answer is read again with the caller's permissions. | 4 tests |
| D-04 | "Latest vitals" with no UHID lists the latest readings among the patients the caller may open, merging visit readings and nursing ward readings (temperature always with its unit). An existing test that asserted "vitals need a UHID" (the old behaviour) was changed to the new behaviour. | tests; nurse of unassigned patient and receptionist see nothing |
| D-05 | Patient portal, Prescriptions page: read-only "Handwritten prescriptions" section with PDF view. Found by the E2E run: a patient could open a finished pad prescription by id but the list endpoint was staff-only, so the new section showed an error. `rxpad/views.py` now lets a portal patient list their own finalized/signed documents only (drafts, other patients and ?patient=<someone else> give an empty list). Owner decision (2026-12-18): the patient also sees own vitals, signed consultation summaries and the status of own blood requests. New read-only endpoints `/api/clinical/my/vitals/`, `/api/clinical/my/consultations/`, `/api/bloodbank/my-requests/` and the page "My Health Records" (`/patient/records`). Rules: own patient record only; consultations only when the doctor has signed them and not withdrawn as entered in error (drafts never); vitals without who took them or staff comments; blood requests show group, component, units, status and date only, never the clinical indication, cross-match result, compatibility notes or stock. Staff and anonymous users are refused; writes answer 405. **Not done:** the same sections in the Flutter patient app; blood-bank inventory for patients (not wanted). | 3 + 10 backend tests (`rxpad`, `security_tests/test_patient_own_records.py`), 4 + 4 web tests; E2E step 21c shows the real journey data (vitals 122/78, blood request O+ Approved, consultations empty because the journey leaves the note unsigned) |
| D-06 | `NotFound` page and a catch-all route; the address is not echoed into the page. | 4 web tests, E2E step 21b |
| D-07 | Department form fields are disabled while saving, so typed text is no longer lost; after a failed save the text is kept. | 2 web tests (one fails on the old code), E2E 21b |
| D-08 | No change. The owner chose not to add a Lab Manager role now; existing maker-checker (a second Lab Staff user verifies, Admin sets the policy) stays. | decision |

### Verification
- Backend (`config.settings.testing`): chatbot, security_tests, bloodbank, rxpad, nurses, laboratory, clinical: **988 tests OK** (26 skipped). Web: **392 tests OK** (71 files), eslint clean on changed files, `vite build` OK.
- Complete E2E re-run on a fresh database: **32 of 33 steps passed in the full run (10.0 min)**. The 33rd, my new step 21b, failed in that run because of my own test harness (OTP sign-in wait, then an `isVisible()` that does not wait); after correcting the spec it **passed on the same database**. The 33 steps therefore did not all pass in one unbroken run: this is stated, not hidden.
- Chatbot answers recorded in the re-run: **23 PASS, 27 REVIEW, 0 FAIL** (before: 15 / 27 / 8).
- Limits: still no LLM (tool/intent layer only); step 21b only shows the empty state of the handwritten section, because a pad document needs a real iPad with Apple Pencil (BLOCKED, unchanged), so a listed document is covered by backend and component tests only.

### Update: D-05 completed (own vitals, consultations, blood requests)
Tests first (10 backend tests red with 404, then green), then the endpoints and page. The project's tenancy guard test caught that the three new views were not listed; they are now listed in `config/tenancy_exemptions.py` with the reason (patient-own-record scope). Regression after this change: backend 998 tests OK (26 skipped), web 396 tests OK, eslint clean, `vite build` OK. E2E step 21c passed on the run-8 database (not a new full run). The privacy rules above are the owner's decision of 2026-12-18; no audit-log entry is written when a patient reads their own records (same as the existing patient endpoints).
