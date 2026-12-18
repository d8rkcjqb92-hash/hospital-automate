# Chatbot Part 2: Web, Android, iOS and iPad

**Date:** 2026-12-17
**State:** working on web, Android and iPhone. iPad is verified on the 13-inch model; smaller iPads are covered by automated layout tests only. Nothing is committed, pushed or merged.
**Where:** `~/hms-chatbot-clients`, branch `feat/chatbot-clients`, updated to `master` at `918dbf9`, with the changes from PR #23 included.

## 1. Scores

| Platform | Previous Score | Final Verified Score | Remaining Issues |
|---|---|---|---|
| Web | 73% | **100%** (11 of 11) | Chat button can cover page controls; four small review findings |
| Android | 0% | **100%** (11 of 11) | Emulator only; cards cannot cancel or reschedule |
| iPhone | 0% | **95%** (10.5 of 11) | On-screen keyboard not proven; simulator only; same card limit |
| iPad | 0% | **95%** (10.5 of 11) | Only the 13-inch iPad has run live; simulator only; same card limit |

**What the score means.** It is the audit's own checklist: 11 equal items, each 1, 0.5 or 0. It counts features that work. **It is not launch readiness.** No real AI model and no physical device has been tested.

| Item | Web | Android | iPhone | iPad |
|---|---|---|---|---|
| UI visible | 1 | 1 | 1 | 1 |
| Open and close | 1 | 1 | 1 | 1 |
| Input and reply display | 1 | 1 | 1 | 1 |
| API integration | 1 | 1 | 1 | 1 |
| Authentication handling | 1 | 1 | 1 | 1 |
| View past conversations | 1 | 1 | 1 | 1 |
| Loading indicator | 1 | 1 | 1 | 1 |
| Error states | 1 | 1 | 1 | 1 |
| Responsive layout | 1 | 1 | 0.5 | 0.5 |
| Chat survives close or restart | 1 | 1 | 1 | 1 |
| Backend connectivity confirmed | 1 | 1 | 1 | 1 |
| **Total** | **11** | **11** | **10.5** | **10.5** |

- **iPhone layout, 0.5:** the simulator would not show its on-screen keyboard, so only automated layout tests cover it.
- **iPad layout, 0.5:** the 13-inch iPad passed live in portrait and landscape. Smaller iPads pass automated layout tests but have not run on a simulator.
- **Web restart, 1:** a reload reopens the chat by itself. After closing the tab, the chat is found under Chat history.
- **Error states:** proven by automated tests with simulated failures, not by cutting the network on a device.

## 2. What was checked against a real backend

Each platform signed in, sent real messages and got replies from Django. The data was synthetic. General questions went to a **stand-in model that sends fixed text**, so this proves streaming, not answer quality.

| Check | Web | Android (Pixel 7, API 36) | iPhone 17 (iOS 26.5) | iPad Pro 13" (iOS 26.5), portrait and landscape |
|---|---|---|---|---|
| Backend used | `master` at `918dbf9` | `master` at `918dbf9` | `master` at `918dbf9` | `master` at `918dbf9` |
| Records reply | Pass | Pass | Pass | Pass |
| Streaming in pieces, and Stop | Pass | Pass | Pass | Pass |
| Book, then cancel, by chat | Pass | Pass | Pass | Pass |
| History | Pass | Pass | Pass | Pass |
| Restore after reload or restart | Pass | Pass | Pass | Pass |
| Hindi | Pass | Pass | Pass | Pass |
| Staff replies | Pass | Pass | Pass | Pass |
| On-screen keyboard | Not applicable | Pass | Not shown | Pass |

An earlier iPad run stopped at the staff step because of a wrong check in the test. With that check fixed, the full run passes: once in portrait and twice in landscape.

## 3. Test results

| Suite | Result |
|---|---|
| Web unit tests | 347 passed |
| Web lint and build | No lint errors in `src` or `e2e`; build passed. Linting the whole folder also flags one generated Flutter build file that git ignores |
| Web chat in a real browser (`e2e/chatbot.spec.js`) | 11 of 11 passed |
| Flutter tests | 840 passed, 59 skipped (they need a live server) |
| Flutter analyze | No issues |
| Chatbot backend tests | 212 run, all OK (2 skipped); no missing migrations |
| Full browser regression suite | 88 passed, 1 failed, 1 skipped (below) |

**Regression detail.** The full browser suite, including the chat tests, ran on the updated branch: 88 passed, 1 failed and 1 was skipped. The skipped chat streaming test needs a model, so it was run separately with the stand-in model and passed. Tests used a 120-second limit because this 8 GB Mac is slow; with the default 30 seconds some page loads time out.

**The remaining failure:** `procurement.spec.js`, "requisition is approved, ordered...". The floating chat button covers the **Order** button in the last table row. It fails the same way on an unmodified copy of `8d4b0f6`, so this work did not cause it. It is a real problem for users.

All suites above were run after updating the branch to `master` at `918dbf9`. The Android, iPhone and iPad live runs came just before the update, against the same `918dbf9` backend. The update changed no mobile file.

## 4. What was built

**Web**
- Minimize, close and reload without losing the conversation.
- New chat, plus history with search, rename and delete.
- Streamed replies with Stop, retry and follow-up questions.
- Cards for appointments (with cancel and reschedule), patient details and hospital contact.
- Staff links that follow the person's role.
- Hindi and English, with phone, tablet and desktop layouts.

**Android, iPhone and iPad (one Flutter codebase)**
- The same conversation, streaming, history, follow-up and language features, through the app's existing API client, sign-in and hospital selection.
- Reopens the last conversation after the app restarts. Only its id is stored on the device, and sign-out clears it.
- On iPad, history is on the left and the chat on the right. It folds to one column when the window is narrow.

Booking, cancelling and rescheduling by typed answers is done by Django. No chatbot rules were copied into the clients.

### Two mobile bugs fixed on 2026-12-17

| Bug | Fix |
|---|---|
| If the connection dropped just after Stop, "Try again" appeared but could only return the same stopped reply | The app remembers that Stop was pressed and marks the reply as stopped |
| When two replies failed, both showed the newer error | Each failed reply keeps its own error |

Each has a regression test that failed before the fix and passes now.

## 5. PR #23

PR #23 is open, has no conflicts with `master`, and has **not** been merged.

- **Reused:** the chat button, the shared API client, hiding the button behind dialogs, Hindi text and keyboard handling.
- **Added here:** streaming, history, saved conversations, follow-ups, cards and the iPad layout.
- **Replaced:** `chatbot_sheet.dart`. Merging PR #23 after this work would conflict with it, so this branch can take its place.

## 6. Remaining issues

**Should be fixed**
1. **The chat button can cover page controls** on the web (section 3).
2. **A smaller iPad needs a live run**, such as the iPad mini.

**Small web findings from review**
1. "Load more" in history can mix in results from an earlier search.
2. If Stop is pressed just as a reply finishes, or the stream closes early, the reply can get the wrong label.
3. After closing or minimizing, keyboard focus does not return to the chat button.
4. A screen reader may announce old replies when a chat is reopened.

**Both web and mobile:** leaving two replies running in the background can make a third question fail with "too many requests". The message could be clearer.

**Limits by choice**
- Mobile appointment cards only show and open appointments. Patients can still cancel or reschedule by typing in the chat.
- The mobile app shows the hospital's phone number, which can be copied but not tapped to call.
- During a booking, the backend still suggests unrelated follow-up questions.

**Not tested:** physical devices, a real AI model, VoiceOver, TalkBack, or the production server.

## 7. Blockers and integration

- **iPad mini access:** the request to use its simulator was not answered, so it was not run. It can be allowed in the app's simulator panel.
- **Local edits in the project folder** touch files this work also changes: `app_shell.dart`, `app_spacing.dart`, `app_hi.arb`, `app_localizations_hi.dart` and `app_shell_test.dart`. They need combining by hand.
- **CI:** not run yet, because nothing has been pushed. The procurement test may fail there too.

## 8. Files

**Web, changed:** `src/components/chatbot/HospitalChatbot.jsx`, `src/layouts/PatientLayout.jsx`, `src/services/api.js`, `src/assets/i18n/hiPages.js`, `src/__tests__/hospitalChatbot.test.jsx`

**Web, new:** `src/components/chatbot/` (`ChatWindow.jsx`, `ChatMessages.jsx`, `ChatHistory.jsx`, `ChatCards.jsx`, `RobotAvatar.jsx`, `chatSession.js`, `useChat.js`), `src/services/eventStream.js`, `src/__tests__/chatStream.test.js`, `e2e/chatbot.spec.js`

**Mobile, changed** (under `hospital-automate-mobile/`): `lib/core/app_scope.dart`, `lib/core/network/api_client.dart`, `lib/core/routing/app_router.dart`, `lib/core/theme/app_spacing.dart`, `lib/features/chatbot/chatbot_button.dart`, `lib/features/navigation/app_shell.dart`, `lib/l10n/` (English, Hindi and generated files), `test/features/navigation/app_shell_test.dart`, `test/support/test_app.dart`

**Mobile, new:** `lib/features/chatbot/chat_controller.dart`, `lib/features/chatbot/data/` (`chat_models`, `chat_repository`, `chat_memory`, `event_stream`), `lib/features/chatbot/ui/` (`chat_panel`, `chat_messages`, `chat_history`, `chat_cards`, `chat_style`), `lib/features/navigation/modal_tracker.dart`, `test/features/chatbot/` (`chatbot_test`, `chat_repository_test`), `test/support/fake_chat_repository.dart`, `integration_test/chatbot_test.dart`

**Mobile, removed:** `lib/features/chatbot/chatbot_sheet.dart`

**Docs, new:** this report and `docs/images/chatbot-part2/`

## 9. Screenshots

All data shown is synthetic.

| Web: booking by chat | Web: phone size |
|---|---|
| ![Web booking](images/chatbot-part2/web-desktop-booked.jpg) | ![Web on a phone](images/chatbot-part2/web-phone-390x844.jpg) |

| Android: streaming | iPhone: streaming | iPad: history and chat |
|---|---|---|
| ![Android streaming](images/chatbot-part2/pixel7-streaming.jpg) | ![iPhone streaming](images/chatbot-part2/iphone17-streaming.jpg) | ![iPad split view](images/chatbot-part2/ipad13-streaming.jpg) |

| iPad: landscape with keyboard |
|---|
| ![iPad landscape](images/chatbot-part2/ipad13-landscape-keyboard.jpg) |

More are in `docs/images/chatbot-part2/`: history, Hindi, keyboard and tablet views.
