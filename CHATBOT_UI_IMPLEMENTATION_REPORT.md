# Chatbot UI Implementation Report

**Date:** 2026-12-13  
**Phase:** UI-only (no backend integration)  
**Status:** Complete — 0 build errors, 0 lint errors

---

## 1. Overview

A floating AI chatbot launcher and full chat panel have been added to the Hospital Automate application across all three platforms: React Web, Flutter Android, and Flutter iOS. All existing AI scripts, services, and backend integrations remain completely unchanged.

---

## 2. Components Created

### React Web (`src/components/chatbot/`)

| File | Purpose |
|------|---------|
| `HospitalChatbot.jsx` | Composite root — launcher button, minimized pill, and chat window |

Internal sub-components (all in `HospitalChatbot.jsx`):

| Component | Description |
|-----------|-------------|
| `RobotAvatar` | Inline SVG robot head — antenna, visor, eyes, mouth, side ears |
| `ChatWindow` | Full chat panel with header, message list, suggestions, and input |
| `ChatMessage` | Single message bubble (user or assistant style) |
| `SuggestionChips` | Row of quick-question chip buttons |

### Flutter Mobile (`lib/features/chatbot/`)

| File | Purpose |
|------|---------|
| `chatbot_avatar.dart` | `ChatbotRobotIcon` — shared `CustomPainter` robot avatar |
| `chatbot_button.dart` | `ChatbotFab` — floating action button with online indicator dot |
| `chatbot_sheet.dart` | `ChatbotSheet` — full modal bottom-sheet chat panel |

Internal sub-widgets (private to `chatbot_sheet.dart`):

| Widget | Description |
|--------|-------------|
| `_WelcomeBubble` | Opening greeting bubble from the assistant |
| `_MessageBubble` | Per-message bubble (user/assistant styles) |
| `_SmallAvatar` | 28 dp robot avatar for message bubbles |
| `_SuggestionChip` | Tappable suggestion chip |
| `_SendButton` | Circular gradient send button with haptic feedback |

---

## 3. Web Implementation Details

**Integration points:**
- `src/layouts/layout.jsx` — `<HospitalChatbot />` added (staff layout: Admin, Hospital Manager, Doctor, Nurse, Receptionist, Compounder)
- `src/layouts/PatientLayout.jsx` — `<HospitalChatbot />` added (patient portal)

**Launcher:** `fixed bottom-6 right-6 z-50` — 24 px from each edge, above sidebar (z-30), below sign-in dialog (z-80)

**Chat window:** `fixed bottom-24 right-6 z-50`, max-width `calc(100vw-2rem)` on narrow viewports

**Design tokens:**
- Launcher gradient: brand-500 → brand-700 (`#258893 → #155964`)
- Window background: brand-800 → brand-950 gradient
- User bubble: brand-500 → brand-600 gradient
- Assistant bubble: `rgba(255,255,255,0.10)` with brand-200/12% border
- Online dot: `#2F9A5C` (green-500)

**Responsive:** Capped at 380 px on desktop; full-width on mobile browsers. Message area scrollable up to 340 px. Minimized pill appears at same position when user clicks minimize.

---

## 4. Android & iOS Implementation Details

**Integration point:** `lib/features/navigation/app_shell.dart`  
`floatingActionButton: const ChatbotFab()` on the existing Scaffold.

**Android:** Scaffold positions FAB above system navigation bar automatically. `showModalBottomSheet` with `useRootNavigator: true`. `TextInputAction.send` on soft keyboard. `HapticFeedback.lightImpact()` on send.

**iOS:** `SafeArea(top: false)` on the sheet respects home indicator. Scaffold handles status bar and Dynamic Island for FAB placement automatically.

**Keyboard-aware:** Input row padding includes `MediaQuery.viewInsets.bottom` — input slides above soft keyboard.

**Screen sizes:** Sheet height = `min(72% × screen height, 640 dp)` — works from iPhone SE to 12.9" iPad Pro.

---

## 5. Existing AI Scripts Inspected and Preserved

**React Web (unchanged):**
- `src/pages/AIScribe.jsx` — medical scribe page

**Django Backend (unchanged):**
- `backend/ai_scribe/` — audio validation, language services, pipeline, Celery tasks
- `backend/ai_advanced/` — discharge summary generation, views, URLs

**Flutter Mobile (unchanged):**
- `lib/features/ai/ui/ai_dashboard_screen.dart`
- `lib/features/ai/ui/scribe_screen.dart`
- `lib/features/ai/ui/ai_ui.dart`
- `lib/features/ai/data/ai_repository.dart`
- `lib/features/ai/data/ai_models.dart`
- `lib/features/ai/data/scribe_recorder.dart`

---

## 6. Files Modified

| File | Change |
|------|--------|
| `src/layouts/layout.jsx` | +1 import, +1 JSX element |
| `src/layouts/PatientLayout.jsx` | +1 import, +1 JSX element |
| `hospital-automate-mobile/lib/features/navigation/app_shell.dart` | +1 import, +1 `floatingActionButton` prop |

---

## 7. Files Created

| File | Lines |
|------|-------|
| `src/components/chatbot/HospitalChatbot.jsx` | ~270 |
| `hospital-automate-mobile/lib/features/chatbot/chatbot_avatar.dart` | ~75 |
| `hospital-automate-mobile/lib/features/chatbot/chatbot_button.dart` | ~55 |
| `hospital-automate-mobile/lib/features/chatbot/chatbot_sheet.dart` | ~350 |

---

## 8. Tests Executed

| Check | Result |
|-------|--------|
| `vite build --mode development` | ✅ Built in 413 ms, 0 errors |
| `flutter analyze lib/features/chatbot/` | ✅ No issues found |
| `flutter analyze lib/features/navigation/app_shell.dart` | ✅ No issues found |

Widget-level tests for the chatbot components were not added in this UI-only phase. Recommended next step: add `flutter test test/features/chatbot/` and a Playwright smoke test verifying the launcher opens and closes.

---

## 9. Remaining Limitations

- **No real AI responses.** All bot replies show a static placeholder. Backend wiring is deferred to a future phase.
- **No conversation persistence.** History lives in component/widget state and is lost on page refresh or sheet close.
- **No role-gating.** The launcher appears for all roles. Per-role visibility can be added via `useAuth` (React) or `AppScope.session` (Flutter) without touching the chatbot components.
- **No Flutter widget tests.** Out of scope for this UI-only phase.
