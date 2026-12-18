# E2E Feature Completion Matrix

> Test date: 2026-12-18 · Code under test: branch `feat/handwritten-prescription`, commit **8885084** (exported with `git archive`, run from a scratch copy; the Desktop working folder is on a different branch that lacks the chatbot clients and the handwriting pad).
> Environment: isolated stack, **`config.settings.e2e`** (throwaway SQLite DB, backend :8231, Vite :5190). Test hospital: *E2E Hospital - 2026-12-18 E2E1218A* (id 2). A separate synthetic *Demo City Hospital* (id 1, from `seed_demo`) served as the "other hospital" for isolation tests. No production code, existing data or accounts were modified. Passwords are intentionally not recorded here.

**Caveats of the e2e settings (affect how far results generalise):** staff OTP is switched off, throttles are off, MD5 password hasher, **no LLM is configured** (the chatbot answers only from its tool/intent layer, so free-text/LLM behaviour is untested), Docker/Postgres/Celery/Redis were not part of this run.

Status vocabulary: PASS / FAIL / PARTIAL / BLOCKED / NOT IMPLEMENTED / NOT TESTED. NOT TESTED is never counted as PASS.

| Area | Status | Evidence / note |
|---|---|---|
| Admin signup, hospital, departments, wards, price list | PASS | steps 01-03 |
| Staff invitation and acceptance (11 roles) | PASS | step 04 |
| Separate Lab Manager vs Lab Technician roles | NOT IMPLEMENTED | single "Lab Staff" role; two lab users used for maker/checker |
| Role dashboards and navigation | PASS | 04b |
| Backend RBAC and cross-hospital isolation | PASS | 05, 05b, 19 |
| Patient registration, UHID, duplicate prevention | PASS | 07 |
| Patient login / re-login | PASS | 07, 16 |
| Appointment booking, slot/day rules, reschedule, cancel | PASS | 08 |
| Reception search and queue token | PASS | 09 |
| Doctor consultation, history, diagnosis | PASS | 10 |
| Doctor-created lab order -> lab queue -> result -> verification | PASS | 11 |
| Doctor-created imaging (X-ray) workflow | PASS | 12 |
| Doctor-created blood request -> Blood Bank receives | PASS | 11b |
| Blood request indication/reason field | PASS after fix | was NOT IMPLEMENTED; required on new requests (fix branch, uncommitted) |
| Blood unit screening/testing status on receipt | PASS after fix | was NOT IMPLEMENTED; only `Passed` units enter stock (per receipt, not per bag) |
| Blood compatibility / cross-match step before issue | PASS after fix | was NOT IMPLEMENTED; Blood Bank Staff record cross-match, issue blocked unless Compatible. Issue itself still not executed in E2E |
| Pharmacy dispensing, stock, repeat-dispense block | PASS | 13 |
| Billing, payments, refunds, discounts, receipts | PASS | 15 |
| Nursing vitals, notes (persist, attributed) | PASS | 17 |
| IPD admission, bed, discharge | PASS | 17, 18 |
| Patient portal: appointments, queue, records, prescriptions, lab, bills, consent | PASS | 16b |
| Patient portal: consultations, vitals/nursing, blood bank, handwritten Rx sections | NOT IMPLEMENTED | none of these appear in portal navigation |
| Handwritten prescription - backend, web component, Flutter pad (code + unit tests) | PARTIAL | 63 backend + 37 Flutter tests pass; device behaviour unverified |
| Handwritten prescription on iPad with Apple Pencil | **BLOCKED** | no physical iPad / Pencil |
| Handwritten Rx reaching pharmacy/billing | NOT IMPLEMENTED (by design) | pad is "handwritten only"; pharmacy needs a separate structured Rx |
| Chatbot - patient own data (appointment, Rx, lab, bills) | PASS | live data returned |
| Chatbot - staff operational questions | PARTIAL | 8 of 50 recorded answers FAIL, 27 need human review (see chatbot report) |
| Chatbot - security and anti-fabrication | PASS | step 20 |
| Chatbot with an LLM | NOT TESTED | none configured |
| Android app live E2E | NOT TESTED | |
| iOS app live E2E | NOT TESTED | |
| Notifications delivery (real channels) | NOT TESTED | in-app rows exist (4 notifications, 10 deliveries) |
| Monitoring / Celery / Redis | NOT TESTED | |


## Update after the D-02 to D-08 fixes (uncommitted)
Chatbot operational and follow-up questions: PASS after fix (0 FAIL of 50 answers). Unknown address page: PASS after fix. Department form while saving: PASS after fix. Patient handwritten-prescription section: PARTIAL (empty state verified in browser; a listed document covered by backend and component tests; real iPad/Pencil BLOCKED). Patient portal sections for vitals, signed consultation summaries and own blood-request status: PASS on web after fix (step 21c; the consultation list showed its empty state because the journey leaves the doctor's note unsigned, the signed case is covered by backend and component tests); Flutter patient app: NOT IMPLEMENTED (not requested); blood-bank stock for patients: intentionally not offered. Separate Lab Manager role: NOT IMPLEMENTED by decision.
