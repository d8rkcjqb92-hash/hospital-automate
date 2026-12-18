# E2E Platform Coverage Report

> Test date: 2026-12-18 · Code under test: branch `feat/handwritten-prescription`, commit **8885084** (exported with `git archive`, run from a scratch copy; the Desktop working folder is on a different branch that lacks the chatbot clients and the handwriting pad).
> Environment: isolated stack, **`config.settings.e2e`** (throwaway SQLite DB, backend :8231, Vite :5190). Test hospital: *E2E Hospital - 2026-12-18 E2E1218A* (id 2). A separate synthetic *Demo City Hospital* (id 1, from `seed_demo`) served as the "other hospital" for isolation tests. No production code, existing data or accounts were modified. Passwords are intentionally not recorded here.

**Caveats of the e2e settings (affect how far results generalise):** staff OTP is switched off, throttles are off, MD5 password hasher, **no LLM is configured** (the chatbot answers only from its tool/intent layer, so free-text/LLM behaviour is untested), Docker/Postgres/Celery/Redis were not part of this run.

Status vocabulary: PASS / FAIL / PARTIAL / BLOCKED / NOT IMPLEMENTED / NOT TESTED. NOT TESTED is never counted as PASS.

| Platform | Status | What was run |
|---|---|---|
| Web, desktop Chromium | PASS | 32-step journey; chat widget at 1440x900 |
| Web, phone/tablet viewports | PARTIAL | chat widget only (390x844, 844x390, 820x1180) |
| Web, Firefox/Safari | NOT TESTED | |
| Backend API | PASS | exercised throughout; 63 rxpad/isolation tests OK |
| Flutter code (rxpad) | PARTIAL | 37 widget/unit tests pass; simulated input |
| Android app live E2E | NOT TESTED | emulator not run (8 GB RAM limit); no claim made |
| iOS app live E2E | NOT TESTED | |
| **iPad + Apple Pencil handwritten prescription** | **BLOCKED** | no physical iPad or Pencil connected (`xctrace` lists only the Mac and simulators). Not tested in a browser, simulator or Android by rule. iPad model, iPadOS, app version and Pencil model: not recorded because not tested. |

Consistency note: web and mobile rely on the same backend; web patient portal and mobile gaps for the pad (D-05) were verified by code inspection only.

## Update after the D-02 to D-08 fixes
Web only: Page not found, locked department form, patient handwritten prescriptions and the new "My Health Records" page (vitals, consultations, blood requests) were verified in Chromium. The Flutter apps were not changed and the patient app does not have the new sections. Handwritten prescription on a physical iPad with Apple Pencil: BLOCKED (unchanged). Android and iOS live E2E: NOT TESTED (unchanged).
