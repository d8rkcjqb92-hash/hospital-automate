# Digital Prescription Pad: test report

Date 2026-12-18. Clone `~/hms-chatbot-clients`, branch `feat/handwritten-prescription`. Python 3.12 / Django 6.0.11, Node + vitest (jsdom), Flutter 3.47.9.

## 1. Automated tests (run by me, results real)

| Suite | Command | Result |
|---|---|---|
| Backend: rxpad | `manage.py test rxpad` (`config.settings.testing`) | 46 tests, all pass |
| Backend: whole project | `manage.py test` (serial) | 1856 run, 2 failures, 40 skipped (see section 3) |
| Web: pad only | `npx vitest run src/__tests__/rxpad` | 4 files, 35 tests, all pass |
| Web: whole project | `npx vitest run` | 68 files, 382 tests, all pass |
| Web lint | `npx eslint` on the pad, Consultation, doctors, api | clean |
| Web build | `npx vite build` | succeeds |
| Flutter: pad only | `flutter test test/features/rxpad` | 31 tests, all pass |
| Flutter: whole project | `flutter test` | 871 passed, 59 skipped (live suites that need env vars), 0 failed. Run before two cosmetic edits (toolbar placement, drag claim); the pad's 31 tests were re-run after them and pass. |
| Flutter analysis | `flutter analyze` | no issues |

What the backend tests cover: create/one-per-visit, page save/read round trip, stale revision 409 and idempotent retry, SHA verification on read (corruption -> error), limits (strokes, points, bytes, page overshoot), page add/remove/order, finalize/sign/void/amend and their locking, the `may_sign` requirement, roles (doctor-owner, other doctor, admin, manager, nurse, pharmacist, patient, cross-hospital), audit entries, no pharmacy/inventory/billing rows created, `on_commit` deletion of replaced stroke files, PDF headers and content (`%PDF`, page count, watermark, `no-store`), history.

Web: ink model (history, eraser hit-testing, width rule), canvas (stylus, mouse, touch ignored/accepted, palm window, pen eraser button, read-only), autosave hook (debounce, "Saved" only after confirmation, offline, retry, conflict, recovery, flush), pad container (open, pages, lifecycle buttons per role, PDF, history).

Flutter: ink model and JSON shape, `PageSession` (debounce, offline, retry, in-flight writes, conflict keep/use, recovery, read-only), `InkCanvas` (stylus, finger on/off, palm window, mouse, read-only, eraser), the section in the real consultation screen (placement above Allergies, open, autosave "Saved" only after the fake server stored it, offline status and local copy, undo/redo, add/delete page with confirmation, finalize + sign, PDF fetch, local recovery on reopen, phone layout without overflow).

Regression: the existing prescription, pharmacy, billing and patient-portal tests are part of the whole-project runs above and pass.

## 2. Real-environment runs (not mocks)

A scratch backend (`config.settings.e2e`, SQLite, seeded demo data) on port 8187 started by me.

**Web, Claude browser pane against that backend, signed in as the seeded demo doctor:**
- pad appears below the visit card; "Open prescription pad" -> POST 201;
- mouse drawing -> PUT 200, status "Saved"; reload restores the ink from the server (ink pixel count checked);
- offline: backend killed, drew, status "Offline - changes stored locally"; backend restarted + reload -> "Recovered handwriting..." and then Saved, ink pixels rose (the offline stroke survived);
- PDF preview opens in Chrome's viewer, 1 page, strokes and DRAFT mark present;
- tablet viewport 768x1024: paper fits the width, toolbar pinned;
- two layout bugs found this way (faint toolbar on the dark theme; toolbar colliding with sticky headers) and fixed.

**Flutter, iPad Pro 13-inch (M5) simulator, debug build, same backend:**
- signed in as the demo doctor; Consultation -> visit; the pad loads **the document the web created, with its strokes**;
- finger writing switched on: a drawn stroke appears smooth, status "Unsaved changes" then "Saved"; the database then showed page revision 4 and 4 strokes (3 from the web + 1 from the iPad);
- finger writing on: a vertical swipe draws a line and the page does **not** scroll; undo removed it;
- finger writing off (stylus only): the same swipe scrolls the page;
- a first build had a nested scroller that trapped scrolling and an unreadable status colour; both fixed and re-verified.

## 3. Known failures that are not caused by this work

1. `security_tests.test_ai_scribe_safety...test_draft_needs_clinician_approval_before_entering_record` returns 503 because it needs a local LLM at an unreachable URL (environmental).
2. `security_tests.test_frontend_contract...test_every_frontend_endpoint_resolves` fails on `/api/chatbot/conversations/1/${before` ("no route"). That string comes from the chatbot web client already on the base branch `feat/chatbot-clients`. The rxpad URLs themselves resolve (an earlier failure on them was fixed).

## 4. NOT verified: real hardware and other platforms

Said plainly: **no physical iPad or Apple Pencil, no physical or emulated Android tablet, no Android stylus was used.** Therefore not verified:
- Apple Pencil pressure curve, latency, hover, Pencil squeeze/double-tap, and real palm contact sizes (palm rejection is implemented from pointer kind, a time window and contact size, and unit-tested with synthetic events);
- Android S-Pen/stylus behaviour and the Android build (not compiled or run in this session);
- real touch pressure on web (a mouse reports constant pressure);
- the iOS/Chrome print dialog and share sheet (the PDF fetch is tested and the Chrome preview was seen; printing from the iPad was not completed);
- finalize / sign / amend / void clicked through in a browser or on the simulator (covered by backend and widget/component tests only);
- the Playwright e2e suite (not run, no new e2e spec added).

**Do not treat this feature as production-ready from these results.** It needs a pass on a real iPad with an Apple Pencil, one Android tablet with a stylus, and a clinic-staff review of the paper layout.
