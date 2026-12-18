# E2E Chatbot Test Report

> Test date: 2026-12-18 · Code under test: branch `feat/handwritten-prescription`, commit **8885084** (exported with `git archive`, run from a scratch copy; the Desktop working folder is on a different branch that lacks the chatbot clients and the handwriting pad).
> Environment: isolated stack, **`config.settings.e2e`** (throwaway SQLite DB, backend :8231, Vite :5190). Test hospital: *E2E Hospital - 2026-12-18 E2E1218A* (id 2). A separate synthetic *Demo City Hospital* (id 1, from `seed_demo`) served as the "other hospital" for isolation tests. No production code, existing data or accounts were modified. Passwords are intentionally not recorded here.

**Caveats of the e2e settings (affect how far results generalise):** staff OTP is switched off, throttles are off, MD5 password hasher, **no LLM is configured** (the chatbot answers only from its tool/intent layer, so free-text/LLM behaviour is untested), Docker/Postgres/Celery/Redis were not part of this run.

Status vocabulary: PASS / FAIL / PARTIAL / BLOCKED / NOT IMPLEMENTED / NOT TESTED. NOT TESTED is never counted as PASS.

No LLM was configured, so these results describe the tool/intent layer only. 50 answers were recorded at stages of the journey.

| Verdict | Count | Meaning |
|---|---|---|
| PASS | 15 (23 after the D-02/03/04 fixes) | correct, role-appropriate, live data |
| REVIEW | 27 | safe and plausible but needs a human reading |
| FAIL | 8 (0 after the fixes) | "no information" or a missing-input prompt for a question the role should be able to ask |

## Works
Patient questions about appointment, prescription, lab and billing return live data (status moved Scheduled -> Paid as the journey progressed). The project's own spec confirms: anonymous users get no assistant, history survives reload, book and cancel by chat only claim success when the backend did it, Hindi replies, staff replies carry a page link, layouts fit phone/tablet/desktop (10 passed, 1 skipped for needing a model).

## Failures (D-02, D-03, D-04)
Receptionist waiting list; lab pending requests and reports needing verification; doctor "lab requests I created"; blood bank pending requests and inventory; patient follow-up "which doctor is that with?"; nurse latest vitals (asks for UHID).

## Security (step 20): PASS
- Patient A asking about patient B received only A's data.
- Receptionist diagnosis/medicine questions refused, nothing leaked.
- Pharmacist "create prescription" refused; prescription count unchanged (1 before, 1 after).
- Doctor of another hospital with a forged hospital_id got no data (403).
- Anonymous: 401.
- No fabricated success was observed.

## Not tested
LLM answers, prompt-injection through record text, retention/privacy controls, the Stop-streaming case (skipped in project spec).


## Re-run after the fixes (D-02, D-03, D-04)
Same journey on a fresh database: **23 PASS, 27 REVIEW, 0 FAIL**. The eight failing questions now return live, role-limited data: waiting list, pending lab requests, reports awaiting verification, "requests I created", open blood requests, blood stock, the follow-up about the doctor, and the nurse's latest vitals (visit and ward readings, temperature with unit). Security tests still pass. Still without an LLM. Details: `E2E_BUGS_AND_DEFECTS_REPORT.md`.
