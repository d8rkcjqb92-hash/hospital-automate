# E2E Role Permission Test Report

> Test date: 2026-12-18 · Code under test: branch `feat/handwritten-prescription`, commit **8885084** (exported with `git archive`, run from a scratch copy; the Desktop working folder is on a different branch that lacks the chatbot clients and the handwriting pad).
> Environment: isolated stack, **`config.settings.e2e`** (throwaway SQLite DB, backend :8231, Vite :5190). Test hospital: *E2E Hospital - 2026-12-18 E2E1218A* (id 2). A separate synthetic *Demo City Hospital* (id 1, from `seed_demo`) served as the "other hospital" for isolation tests. No production code, existing data or accounts were modified. Passwords are intentionally not recorded here.

**Caveats of the e2e settings (affect how far results generalise):** staff OTP is switched off, throttles are off, MD5 password hasher, **no LLM is configured** (the chatbot answers only from its tool/intent layer, so free-text/LLM behaviour is untested), Docker/Postgres/Celery/Redis were not part of this run.

Status vocabulary: PASS / FAIL / PARTIAL / BLOCKED / NOT IMPLEMENTED / NOT TESTED. NOT TESTED is never counted as PASS.

Checked against the backend with real sessions for each role (HTTP status).

| Role | Allowed (200) | Denied (403) |
|---|---|---|
| Blood Bank Staff | own module, patients | lab, billing, pharmacy sales, vitals, nurses, users |
| Hospital Manager | most operational read endpoints, users list | `/api/nurses/assessments/` |
| Lab Staff | lab queue; second user may verify | self-verification of own result |
| Pharmacist | stock, dispense | lab verification; creating doctor prescriptions (chat or API) |
| Receptionist | patients, appointments, queue | clinical diagnosis/medicine content |
| Patient | own data only | blood bank requests/inventory, `/api/pharmacy/`, `/api/users/`, price list, audit logs; another patient's record returns 404 |
| Doctor of hospital 1 | own hospital | hospital 2 blood requests, patients (403/404) |
| Anonymous | none | all (401) |

Other results: foreign doctor booking 400; unknown hospital registration 400. Hospital Manager reading `/api/users/` (200) is within the manager's own hospital and noted as an access to confirm with the owner. Result: **PASS** with the note above. Not tested: every endpoint for every role (matrix is a representative sample).

After the blood bank fix: `crossmatch` is Blood Bank Staff only. A doctor calling it gets 403 (verified in the UI journey and in `test_crossmatch_is_blood_bank_staff_only_and_recorded`).


## Update: patient list of handwritten prescriptions
A portal patient (no staff role) can now list only their own finalized or signed pad prescriptions. Drafts, other patients and `?patient=<other id>` return an empty list; history, void and amend stay refused (403). Chatbot blood data: Blood Bank, Admin, Manager, Doctor and Nurse roles only through the portal's rules; receptionist and patient get none. Backend tests cover each case.

## Update: patient reads of own vitals, consultations, blood requests
`/api/clinical/my/vitals/`, `/api/clinical/my/consultations/`, `/api/bloodbank/my-requests/`: a linked patient sees only their own rows; another patient's rows never appear; unsigned or entered-in-error consultation notes are hidden; blood requests carry no indication, cross-match or compatibility notes; staff accounts get 403, anonymous 401/403, POST 405; the patient still gets 403 on `/api/bloodbank/requests/` and `/api/bloodbank/inventory/`. 10 backend tests in `security_tests/test_patient_own_records.py`.
