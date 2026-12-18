# E2E Database Integrity Report

> Test date: 2026-12-18 · Code under test: branch `feat/handwritten-prescription`, commit **8885084** (exported with `git archive`, run from a scratch copy; the Desktop working folder is on a different branch that lacks the chatbot clients and the handwriting pad).
> Environment: isolated stack, **`config.settings.e2e`** (throwaway SQLite DB, backend :8231, Vite :5190). Test hospital: *E2E Hospital - 2026-12-18 E2E1218A* (id 2). A separate synthetic *Demo City Hospital* (id 1, from `seed_demo`) served as the "other hospital" for isolation tests. No production code, existing data or accounts were modified. Passwords are intentionally not recorded here.

**Caveats of the e2e settings (affect how far results generalise):** staff OTP is switched off, throttles are off, MD5 password hasher, **no LLM is configured** (the chatbot answers only from its tool/intent layer, so free-text/LLM behaviour is untested), Docker/Postgres/Celery/Redis were not part of this run.

Status vocabulary: PASS / FAIL / PARTIAL / BLOCKED / NOT IMPLEMENTED / NOT TESTED. NOT TESTED is never counted as PASS.

Read-only ORM audit of the final E2E database after the 32-step run.

| Check | Result |
|---|---|
| Foreign key violations | 0 |
| Hospitals named E2E | 1 |
| Rows whose patient is not a member of the row's hospital | none |
| Rows pointing at another hospital's record | none |
| Duplicate UHIDs / patient memberships | none |
| Double-booked doctor slots | none |
| Duplicate invoice per visit/prescription | none |
| Duplicate patient phones | none |
| Invoices | INV/26-27/000001 1300.00 paid 1300.00 Paid; 000002 8.40 / 8.40 Paid; 000003 1200.00 / 1200.00 Paid |

Row counts in the E2E hospital: 2 appointments, 1 visit, 1 queue token, 1 prescription, 1 lab test, 1 imaging study, 1 blood request + 1 transaction, 1 admission, 1 nursing assessment, 1 nursing note, 1 pharmacy sale, 3 invoices, 12 staff memberships, 8 departments, 1 ward, 340 audit rows, 4 notifications / 10 deliveries.

Limits: SQLite (e2e settings), not Postgres; concurrency/locking not exercised; backup/restore not tested. Result: **PASS** for what was checked.

Blood bank fix: migration `0005_transfusion_safety` only adds columns (indication, recipient group, cross-match result/notes/verifier/time on requests; screening status/notes on transactions). `makemigrations --check` is clean. The integrity audit above was run on the pre-fix run; it was not repeated on the post-fix database.


## Update: audit repeated on the post-fix database
The same integrity audit on the database of the final re-run: 0 foreign-key violations, no row pointing at another hospital's record, no duplicate UHID, membership, slot or invoice, and the three invoices (1300.00, 8.40, 1200.00) all Paid and reconciled.
