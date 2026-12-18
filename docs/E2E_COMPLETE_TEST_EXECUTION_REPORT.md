# E2E Complete Test Execution Report

> Test date: 2026-12-18 · Code under test: branch `feat/handwritten-prescription`, commit **8885084** (exported with `git archive`, run from a scratch copy; the Desktop working folder is on a different branch that lacks the chatbot clients and the handwriting pad).
> Environment: isolated stack, **`config.settings.e2e`** (throwaway SQLite DB, backend :8231, Vite :5190). Test hospital: *E2E Hospital - 2026-12-18 E2E1218A* (id 2). A separate synthetic *Demo City Hospital* (id 1, from `seed_demo`) served as the "other hospital" for isolation tests. No production code, existing data or accounts were modified. Passwords are intentionally not recorded here.

**Caveats of the e2e settings (affect how far results generalise):** staff OTP is switched off, throttles are off, MD5 password hasher, **no LLM is configured** (the chatbot answers only from its tool/intent layer, so free-text/LLM behaviour is untested), Docker/Postgres/Celery/Redis were not part of this run.

Status vocabulary: PASS / FAIL / PARTIAL / BLOCKED / NOT IMPLEMENTED / NOT TESTED. NOT TESTED is never counted as PASS.

## 1. Result at a glance

| Suite | Result |
|---|---|
| Complete journey (Playwright, real browser UI + API checks, 32 steps) | **32 passed, 0 failed, 0 skipped** (7.3 min), fresh DB |
| Project chatbot spec `e2e/chatbot.spec.js` | 10 passed, 1 skipped (needs a model) |
| Backend `rxpad` + `security_tests.test_handwritten_views_isolation` (config.settings.testing) | 63 tests OK |
| Flutter `test/features/rxpad` | 37 passed (simulated input only; not Apple Pencil evidence) |
| Handwritten prescription on physical iPad + Apple Pencil | **BLOCKED** (no physical iPad/Pencil available) |
| Android / iOS app live E2E | **NOT TESTED** |

Passing steps do not mean the product is free of defects: the run records real findings (see `E2E_BUGS_AND_DEFECTS_REPORT.md`). Several steps pass because they assert the *current* behaviour and log gaps as facts.

**Re-run after the blood bank fix (fix branch, fresh DB):** 32 passed, 0 failed (7.8 min). Step 11b now verifies the safeguards and is **PASS**: unscreened receipt refused, request form blocked without indication, Issue disabled and API issue 400 before cross-match, doctor cross-match 403, Issue enabled only after a Compatible cross-match. The first run (below) was against commit 8885084 without the fix and recorded 11b as PARTIAL. Backend: 678 tests in `security_tests`, `bloodbank`, `chatbot`, 1 pre-existing unrelated failure (`test_ai_scribe_safety`).

## 2. Steps executed (all via the real UI unless marked API)

| # | Step | Result |
|---|---|---|
| 01 | Admin signs up with the admin invitation code | PASS |
| 02 | Admin creates hospital, all 8 departments (General Medicine, Laboratory, Blood Bank, Pharmacy, Emergency, IPD, Billing, Nursing), ward + beds | PASS |
| 03 | Billing price list (consultation, lab, X-ray, bed) | PASS |
| 04 | Admin invites 11 staff accounts (Doctor, Nurse, Receptionist, Lab Staff x2, Blood Bank, Pharmacist, Radiology, Billing, Hospital Manager, ...); each accepts invite and signs in | PASS |
| 04b | Each role lands on its own dashboard with its own navigation | PASS |
| 05 / 05b | RBAC matrix per role (incl. Blood Bank Staff, Hospital Manager), other-hospital refusal | PASS |
| 06 | Pharmacist stocks a medicine with batch/price | PASS |
| 07 | Patient self-registers, UHID issued, UHID stable after re-login; duplicate / unknown hospital / password mismatch rejected; another patient's record is 404 | PASS |
| 08 | Patient books appointment; same slot 409, Sunday has no slots and booking 400, foreign doctor 400, reschedule/cancel rules | PASS |
| 09 | Receptionist finds patient by UHID, issues queue token | PASS |
| 10 | Doctor calls patient, checks allergy status, records consultation | PASS |
| 11 | **Doctor** orders CBC; lab queue receives it; sample, result, second lab user verifies; self-verify 403; pharmacist 403; doctor and patient see result | PASS |
| 11b | **Doctor** raises blood request; Blood Bank stocks, receives and approves it. **Issue not executed** | PARTIAL on 8885084; **PASS after fix** (see re-run above) |
| 12 | X-ray ordered by doctor, performed by radiology, signed by doctor | PASS |
| 13 | Doctor prescribes; pharmacist dispenses once; stock 20->17; repeat dispense blocked; negative quantity 400 | PASS |
| 14 | Doctor completes consultation | PASS |
| 15 | Billing: partial then full payment, discount, refund, receipts, no duplicates; three invoices all Paid | PASS |
| 16 / 16b | Patient re-login sees UHID, visit, result, report, prescription, paid bills; every portal section audited; denied endpoints return 403 | PASS (portal is missing sections, see matrix) |
| 17 | Admission, nurse ward vitals (with units), **nursing note persists after reload (HTTP 201)** | PASS |
| 18 / 18b | Discharge after final bill; patient sees discharge | PASS |
| 19 | Storage, isolation, audit log | PASS |
| 20 | Chatbot security (patient A vs B, hospital vs hospital, role limits, forged hospital_id, anonymous) | PASS |
| 21 | Final cross-department audit of the one E2E patient: identity, doctor, nurse, reception, lab, blood bank, pharmacy, billing, patient, admin views agree (11/11 checks true) | PASS |
| 99 | Export facts to evidence folder | PASS |

Screenshots: 63 files in the scratch `evidence/` folder (not copied into the repo).

## 3. Not covered / limits
- Handwritten prescription on iPad: **BLOCKED**. The pad was deliberately not opened in a browser.
- Android and iOS apps: NOT TESTED live in this run.
- LLM-backed chatbot answers: NOT TESTED (no model configured).
- Postgres, Celery workers, Redis, real SMS/email/push, real payment gateways: NOT TESTED.
- Concurrency (double bed allocation, parallel payments): only single-user duplicate/idempotency checks were run; PARTIAL.
- Production readiness: **not claimed**.


## Re-run after the D-02 to D-08 fixes
Fresh database, all fixes applied: 32 of 33 steps passed in the full run (10.0 min); the new step 21b failed there because of the test harness and passed on the same database after the spec was corrected. Chatbot: 23 PASS / 27 REVIEW / 0 FAIL. Backend 988 tests OK, web 392 tests OK. Nothing committed.

Step 21c (patient health records) was added afterwards and passed on the same run-8 database; it is not part of a new unbroken full run.
