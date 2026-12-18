# Digital Handwritten Prescription Pad: implementation report

Branch `feat/handwritten-prescription` (cut from `feat/chatbot-clients`), working copy in `~/hms-chatbot-clients`.
**Nothing is staged, committed or pushed.** Date of this report: 2026-12-18.

## What was built

A "Digital Prescription Pad" section inside the patient's **Visit** (web Consultation page, Flutter ConsultationScreen), placed directly under the visit information and above allergies, vitals, notes, diagnosis, prescriptions and lab orders. Each visit has its own independent handwritten document. The doctor writes by hand on A4 paper with real vector ink. There is no medicine search and no mandatory structured field.

The pad is a **handwritten record only**. It never creates a pharmacy order, never touches inventory or billing, and is never converted into a structured prescription (`is_structured_order: false` in every API answer; covered by tests).

## Architecture

| Layer | Choice |
|---|---|
| Backend | new Django app `rxpad` mounted at `/api/rxpad/` (and `/api/v1/rxpad/`) |
| Storage | stroke data is a JSON file per page, written through `rxpad.storage.rxpad_storage()`: the default storage, or the class named by the `HANDWRITTEN_RX_STORAGE` dotted path (so it can be pointed at GCS). Files are never public; they are streamed only through authenticated API calls and SHA-256-verified on read. |
| Stroke format (schema 1) | A4 page units 794 x 1123. `{"schema":1,"width":794,"height":1123,"strokes":[{"id","tool":"pen\|pencil\|highlighter","color":"#rrggbb","width","opacity","pts":[x,y,pressure,...]}]}`. Limits: 5000 strokes, 300k points, 8 MiB, 30 pages, 40 units of overshoot past the page edge. |
| Width rule (web, Flutter, PDF) | `width * (0.5 + pressure)` for pen and pencil; the highlighter stays constant. |
| PDF | built on the server by a dependency-free PDF writer (zlib, Helvetica, ExtGState alpha). Strokes are vectors. DRAFT / VOID watermark. |
| Web | React 19 + Vite, Pointer Events, two stacked canvases, IndexedDB recovery store. |
| Flutter | `Listener` raw pointer events, `CustomPainter`, file-based recovery store, `printing` for PDF. |

### Lifecycle

`Draft -> Finalized -> Signed`, and `Voided` from any state. A finalized or signed document is locked; an **amendment** is a new document (`amends` self-FK) with its own version trail. At most one live (non-voided, non-amendment) document per visit and one open amendment are enforced by DB constraints.

### Autosave (the critical part)

Per page, compare-and-set: the client sends `base_revision`; a stale revision is a 409 with `details = {code:"conflict", server_revision, reason}`; an identical retry (same SHA) answers 200.

Client state machine (web `usePageAutosave.js`, Flutter `PageSession`): `saved / unsaved / saving / offline / failed / conflict`.
- 1.5 s debounce after the last stroke, plus a 15 s periodic retry, plus a flush when leaving a page.
- The ink is written to a **local recovery copy first** (IndexedDB on web, a file under the app documents folder on Flutter).
- "Saved" is shown only after the server confirmed the write. A local copy is deleted only then.
- Offline: "Offline - changes stored locally", retried automatically and by a Retry button.
- After a crash/refresh/restart the local copy is restored ("Recovered handwriting...") and saved.
- Conflict: the doctor chooses "Keep mine" (saved over the server revision) or "Use saved". Nothing is overwritten silently.

### Permissions and isolation

- Only a **Doctor who owns the visit** can create a pad. Only the author edits, finalizes, signs or amends. Finalize/sign additionally require `Doctor.may_sign()`.
- Admin and Hospital Manager can read; Admin can void. The author can void their own document.
- Nurse and Pharmacist get 404. A cross-hospital request gets 404.
- A linked patient can read a *finalized or signed* document of their own and get its PDF, but not drafts, history, void or amend. (Backend only; there is no patient-portal screen yet.)
- Every state change is written to the audit log with action `handwritten_rx.*`. No document DELETE exists (405).

## Paper

Header: hospital name and address, doctor name, qualification, registration number, department. Patient block (name, UHID from `PatientHospital`, age, gender), visit number and time, vitals line, optional guide labels (Complaints / Diagnosis / Rx / Advice, toggle), signature line, date, page number and hospital footer. **All values come from the database; nothing is invented.** The hospital model has no logo field, so there is **no logo** (see limitations). Paper labels are English constants (the PDF is a document, not UI).

## API (all under `/api/rxpad/`)

| Method + path | Purpose |
|---|---|
| `GET handwritten-prescriptions/?visit=ID` | documents of a visit |
| `POST handwritten-prescriptions/` `{visit}` | open the visit's pad (returns the live one if it exists) |
| `GET handwritten-prescriptions/{id}/` | document with `paper`, `pages`, `can`, `is_editable` |
| `POST .../{id}/pages/` | add a page |
| `GET/PUT .../{id}/pages/{page_id}/` | read ink / save ink (`base_revision`, `document`) |
| `DELETE .../{id}/pages/{page_id}/` | delete a page (draft only, never the last) |
| `POST .../{id}/finalize/`, `sign/`, `amend/` | lifecycle |
| `POST .../{id}/void/` `{reason}` | void |
| `GET .../{id}/history/` | version trail |
| `GET .../{id}/pdf/` (`?inline=1`) | PDF, `Cache-Control: private, no-store` |

Throttle scopes `rxpad` (240/min) and `rxpad_pdf` (30/min).

## Database changes

New tables (migration `rxpad/0001_initial.py`):
- `HandwrittenPrescription`: hospital, patient, visit, doctor (all PROTECT), status, version, `amends`, `content_sha256`, created/modified/finalized/signed/voided by and at, `void_reason`.
- `PrescriptionPage`: `page_id` (uuid), `page_number`, `stroke_file`, `stroke_sha256`, `stroke_bytes`, `stroke_count`, page size, `revision`; unique (prescription, page_number).
- `PrescriptionVersion`: event, actor, note, pages manifest, content hash.

Changed: `doctors.Doctor.qualification` (CharField 150, blank, `db_default=""`), migration `doctors/0011_doctor_qualification.py`. The doctors API and the web Doctors form now carry it. **Both migrations are additive.**

Deviation from the brief: there is no stored rendered preview. The PDF is rendered on demand from the vectors, so a preview can never disagree with the strokes.

## Files created

Backend `backend/rxpad/`: `apps.py, models.py, strokes.py, storage.py, access.py, context.py, services.py, serializers.py, views.py, urls.py, pdf.py, pdfbuild.py, admin.py, migrations/0001_initial.py, tests/{base,test_lifecycle,test_access_and_pdf}.py`; `backend/doctors/migrations/0011_doctor_qualification.py`.

Web `src/components/prescriptionPad/`: `inkModel.js, localStore.js, usePageAutosave.js, InkCanvas.jsx, PaperPage.jsx, PadToolbar.jsx, SaveStatus.jsx, pdfActions.js, PageEditor.jsx, PrescriptionPad.jsx`; tests `src/__tests__/rxpad{InkModel,InkCanvas,Autosave,Pad}.test.*`.

Flutter `hospital-automate-mobile/lib/features/rxpad/`: `data/{ink,rxpad_models,rxpad_repository,page_session,pending_store}.dart`, `ui/{ink_canvas,paper,pad_toolbar,pad_editor,prescription_pad_section}.dart`; tests `test/features/rxpad/*` and `test/support/fake_rxpad_repository.dart`.

## Files modified

`backend/config/settings/base.py` (app + throttle rates), `backend/config/urls.py`, `backend/config/tenancy_exemptions.py` (10 views, OWN_CHECKS), `backend/doctors/{models,serializers}.py`, `src/services/api.js` (`api.rxpad`), `src/pages/Consultation.jsx`, `src/pages/doctors.jsx`, Flutter `core/app_scope.dart`, `core/network/api_client.dart` (new `put`), `core/network/api_exception.dart` (new `details`), `features/doctor/ui/consultation_screen.dart`, `l10n/app_{en,hi}.arb` (+ regenerated `l10n/generated/*`), `test/support/test_app.dart`.

Untracked noise from Flutter tooling: `hospital-automate-mobile/ios/**/xcshareddata/swiftpm/` (created by the iOS build; not part of this feature, do not commit).

## Known limitations

- No hospital logo (the Hospital model has no logo field; adding one is a separate decision).
- PDF text is Latin-1/cp1252 only (Helvetica): non-Latin names (for example Devanagari) print as `?` in the PDF header. The handwriting itself is unaffected.
- Eraser removes whole strokes (no pixel erase). Highlighter uses constant width.
- Stroke data lives in the configured storage; a GCS-backed class must be supplied via `HANDWRITTEN_RX_STORAGE` (the default storage is used otherwise). GCS itself was not exercised.
- No patient-portal screen yet (backend read access exists).
- Nurses and pharmacists cannot see the pad (404 by design).
- Web toolbar sits pinned at the bottom beside the existing chatbot button; the Flutter toolbar sits above the paper and scrolls with the page.
- No real Apple Pencil / Android stylus verification (see the test report).
- A void is possible for the author doctor and for Admin; there is no "undo void".

## Remaining work

1. Real-device pass: iPad + Apple Pencil, one Android tablet with stylus, one desktop browser with a pen display.
2. Build and run the Android app against the backend (`API_ORIGIN=http://10.0.2.2:<port>`).
3. Print/share from the iPad; finalize/sign/amend/void click-through on both clients.
4. Patient-portal view of finalized prescriptions.
5. Decide on a hospital logo field and a Unicode-capable PDF font.
6. Add a Playwright e2e spec for the pad.
7. Review and commit (nothing is committed). Two unrelated pre-existing test failures are listed in the test report.
