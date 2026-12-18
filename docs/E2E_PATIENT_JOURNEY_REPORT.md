# E2E Patient Journey Report

> Test date: 2026-12-18 · Code under test: branch `feat/handwritten-prescription`, commit **8885084** (exported with `git archive`, run from a scratch copy; the Desktop working folder is on a different branch that lacks the chatbot clients and the handwriting pad).
> Environment: isolated stack, **`config.settings.e2e`** (throwaway SQLite DB, backend :8231, Vite :5190). Test hospital: *E2E Hospital - 2026-12-18 E2E1218A* (id 2). A separate synthetic *Demo City Hospital* (id 1, from `seed_demo`) served as the "other hospital" for isolation tests. No production code, existing data or accounts were modified. Passwords are intentionally not recorded here.

**Caveats of the e2e settings (affect how far results generalise):** staff OTP is switched off, throttles are off, MD5 password hasher, **no LLM is configured** (the chatbot answers only from its tool/intent layer, so free-text/LLM behaviour is untested), Docker/Postgres/Celery/Redis were not part of this run.

Status vocabulary: PASS / FAIL / PARTIAL / BLOCKED / NOT IMPLEMENTED / NOT TESTED. NOT TESTED is never counted as PASS.

One synthetic patient ("E2E Patient - 2026-12-18 E2E1218A", UHID prefix SF218A) followed through every department.

| Stage | Outcome |
|---|---|
| Registration + UHID (SF218A-2026-000001) | PASS; stable after re-login |
| Appointment booked (Scheduled) | PASS; later second booking cancelled correctly |
| Reception check-in and queue token | PASS |
| Doctor consultation, diagnosis, prescription | PASS |
| CBC ordered by the **doctor**; lab received, processed, verified by a second user, released | PASS |
| Blood request raised by the **doctor**; Blood Bank saw it and approved; Issue not executed | PARTIAL on 8885084 (D-01); PASS after fix: indication, screening and cross-match enforced |
| X-ray ordered by doctor, performed and signed | PASS |
| Pharmacy dispensed once; stock and ledger moved | PASS |
| Nurse vitals (with units) and nursing note | PASS |
| Admission, bed, discharge after final bill | PASS |
| Billing: 3 invoices, 1300.00 / 8.40 / 1200.00, all Paid, payments reconcile | PASS |
| Patient portal after re-login: appointments, queue, records, prescriptions, lab, bills, consent | PASS |
| Portal views of consultation notes, vitals, blood, handwritten Rx | NOT IMPLEMENTED |
| Final cross-department audit (11 checks, same patient across roles) | PASS |
| Handwritten prescription on iPad | BLOCKED |

Overall journey: **PARTIAL** (all implemented steps worked end to end; the blood-bank gap is fixed on the fix branch and re-verified, but the missing patient-portal sections (D-05), the chatbot gaps and the blocked iPad test still prevent PASS).


## Update after fixes
In the re-run the assistant answered every staff question of the journey from live data, and the patient portal gained a handwritten-prescriptions section (empty in this journey).

Step 21c: the patient's "My Health Records" page showed the vitals taken during the journey (122/78, pulse 84, 37.8 °C) and the blood request (O+ Whole Blood, 1 unit, Approved); consultation summaries were empty because the doctor's note was never signed in this journey.
