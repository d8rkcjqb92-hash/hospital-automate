# Digital Prescription Pad: feature completion matrix

Legend: **Done** = implemented and covered by automated tests. **Done + live** = also driven in a real browser or the iOS simulator. **Not verified on hardware** = implemented, but no physical device was available. **Not built** = out of what was delivered.
"Live" below means the Claude browser pane (Chrome engine, mouse input) or the iPad Pro 13-inch simulator (synthetic touch). **No physical iPad, Apple Pencil, Android tablet or stylus was used.**

| Feature | Backend | Web | Flutter |
|---|---|---|---|
| Section in the Visit, below visit info | n/a | Done + live | Done + live (iPad sim) |
| One independent document per visit | Done | Done + live | Done + live |
| Freehand vector ink | n/a | Done + live | Done + live |
| Pressure-sensitive width | Done (PDF) | Done (mouse = fixed pressure; real pressure not verified) | Done (not verified with Pencil) |
| Pen / pencil / highlighter | Done (PDF) | Done | Done |
| Eraser (whole-stroke) | n/a | Done | Done |
| Thickness, colour | n/a | Done | Done |
| Undo / redo (100 steps) | n/a | Done | Done + live (undo) |
| Clear page with confirmation | n/a | Done | Done |
| Multiple pages: add / navigate / delete (confirm), order kept | Done | Done | Done |
| Zoom + scroll | n/a | Done + live (tablet viewport) | Done (zoom buttons and pinch; not tried live) |
| Floating compact toolbar | n/a | Done + live | Done + live (sits above the paper, scrolls with the page) |
| Stylus-only by default, finger setting | n/a | Done (touch-action) | Done + live (finger off: touch scrolls; finger on: touch writes, page does not scroll) |
| Palm rejection | n/a | Done (800 ms window, contact size) | Done (800 ms window, contact size) |
| No page scroll while drawing | n/a | Done | Done + live |
| Paper header / patient / vitals / signature / footer from DB | Done | Done + live | Done + live |
| Hospital logo | **Not built** (no logo field exists) | - | - |
| Guide labels (toggle) | n/a | Done | Done |
| PDF preview / download / print / share | Done + live (rasterised and checked) | Done + live (preview) ; print dialog not exercised | Button wired to system print/share sheet; **not exercised on device** |
| Autosave: debounce, periodic, offline, retry | n/a | Done + live | Done + live (save), offline by test |
| Visible save status, "Saved" only after server confirms | n/a | Done + live | Done + live |
| Local recovery after refresh / restart | n/a | Done + live (backend killed, ink recovered) | Done (tests; not tried by killing the app) |
| Conflict detection (409, keep mine / use saved) | Done | Done | Done |
| Lifecycle Draft / Finalized / Signed / Voided | Done | Done (component + backend tests; not clicked through in a browser) | Done (widget tests) |
| Amendment as a new version | Done | Done | Done |
| Hospital isolation, audit log, no public URLs | Done | - | - |
| Never creates pharmacy / inventory / billing | Done (tests) | - | - |
| Role rules (doctor-owner only; nurse/pharmacist 404; patient finalized read) | Done | doctor-only open button | read-only when the server says so |
| Patient portal screen | API only | **Not built** | **Not built** |
| Cross-platform ink round trip | - | web wrote the ink | the iPad displayed it, wrote one more stroke, server got revision 4 / 4 strokes |
| Hindi UI strings | - | not translated (web has no i18n for this) | Done (en + hi ARB) |
| Apple Pencil latency / pressure / hover | - | **Not verified on hardware** | **Not verified on hardware** |
| Android stylus + tablet | - | - | **Not run**: no Android emulator or tablet session was started (8 GB RAM / 5 GB free disk) |
