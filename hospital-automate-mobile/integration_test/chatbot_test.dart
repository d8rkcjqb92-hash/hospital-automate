// On-device chat with a real Django backend: nothing is faked in the app.
//
//   flutter test integration_test/chatbot_test.dart -d <device> \
//     --dart-define=API_ORIGIN=http://localhost:8177 \
//     --dart-define=E2E_PASSWORD=<seed_demo password> \
//     --dart-define=CHATBOT_MODEL=true
//
// The backend must be a throwaway seed_demo server (config.settings.e2e).
// CHATBOT_MODEL: it also has a (stand-in) model, so replies are streamed in
// pieces. SHOTS: pause at "SHOT <name>" lines for a screenshot from outside.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hms_mobile/core/app_scope.dart';
import 'package:hms_mobile/core/localization/locale_controller.dart';
import 'package:hms_mobile/features/chatbot/chatbot_button.dart';
import 'package:hms_mobile/features/chatbot/ui/chat_history.dart';
import 'package:hms_mobile/features/chatbot/ui/chat_messages.dart';
import 'package:hms_mobile/features/chatbot/ui/chat_panel.dart';
import 'package:hms_mobile/features/navigation/app_shell.dart';
import 'package:hms_mobile/main.dart' as app;
import 'package:integration_test/integration_test.dart';

import 'role_walk_test.dart'
    show patientSignIn, settle, shellContext, signOut, staffSignIn;

const _hasPassword = bool.hasEnvironment('E2E_PASSWORD');
const _hasModel = bool.fromEnvironment('CHATBOT_MODEL');
const _takesShots = bool.fromEnvironment('SHOTS');
const _step = Duration(milliseconds: 100);

final _input = find.byWidgetPredicate(
  (w) => w is TextField && w.textInputAction == TextInputAction.send,
);

Future<void> _shot(WidgetTester tester, String name) async {
  if (!_takesShots) return;
  debugPrint('SHOT $name');
  for (var i = 0; i < 30; i++) {
    await tester.pump(_step);
  }
}

Future<void> _until(
  WidgetTester tester,
  bool Function() isTrue,
  String what,
) async {
  final end = DateTime.now().add(const Duration(seconds: 30));
  while (!isTrue()) {
    if (DateTime.now().isAfter(end)) fail('timed out waiting for $what');
    await tester.pump(_step);
  }
}

bool _has(Finder finder) => finder.evaluate().isNotEmpty;

/// [text] in the conversation; a tablet shows the history beside it.
Finder _inChat(String text) => find.descendant(
  of: find.byType(ChatMessageList),
  matching: find.text(text),
);

Future<void> _openChat(WidgetTester tester) async {
  await tester.tap(find.byType(ChatbotFab));
  await settle(tester);
}

Future<void> _type(WidgetTester tester, String question) async {
  await tester.enterText(_input, question);
  await tester.testTextInput.receiveAction(TextInputAction.send);
  await tester.pump(_step);
}

Future<void> _ask(WidgetTester tester, String question) async {
  await _type(tester, question);
  await _until(
    tester,
    () => _has(find.byIcon(Icons.send_rounded)),
    'the reply to "$question"',
  );
  await settle(tester);
}

/// The text of the newest reply.
String _lastReply(WidgetTester tester) {
  final texts = tester
      .widgetList<Text>(
        find.descendant(
          of: find.byType(ChatMessageList),
          matching: find.byType(Text),
        ),
      )
      .map((t) => t.data ?? '')
      .toList();
  return texts.join('\n');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'a patient and a receptionist chat with the real backend',
    (tester) async {
      await app.main();
      await settle(tester);
      await signOut(tester);
      expect(find.byType(ChatbotFab), findsNothing, reason: 'signed out');

      // The first page of a fresh install can take a moment to appear.
      GoRouter.of(shellContext(tester)).go('/patient-login');
      await _until(tester, () => _has(find.text('Email')), 'the sign-in page');
      await patientSignIn(tester);
      var services = AppScope.read(shellContext(tester));
      await services.locale.setLanguage(AppLanguage.en);
      await settle(tester);
      await _openChat(tester);
      final isTablet = _has(find.byType(ChatHistory));
      await _shot(tester, 'welcome');

      // A real question, answered from the patient's own record.
      await _ask(tester, 'Show my upcoming appointments');
      expect(_lastReply(tester), contains('Rohan Verma'));
      await _shot(tester, 'appointments');

      // Booking by answering the assistant; nothing is booked before "yes".
      await _ask(tester, 'Book an appointment');
      expect(_lastReply(tester), contains('Which doctor would you like'));
      await _ask(tester, '1');
      final today = DateTime.now();
      final monday = DateTime(
        today.year,
        today.month,
        today.day + 8 - today.weekday,
      );
      final day = monday.toIso8601String().substring(0, 10);
      await _ask(tester, day);
      await _ask(tester, '1');
      expect(_lastReply(tester), contains('Reply YES to confirm'));
      expect(_lastReply(tester), isNot(contains('Your appointment is booked')));
      await _ask(tester, 'yes');
      expect(_lastReply(tester), contains('Your appointment is booked'));
      await _shot(tester, 'booked');
      await _ask(tester, 'Cancel my appointment');
      final choice = RegExp('(\\d+)\\. $day').allMatches(_lastReply(tester));
      await _ask(tester, choice.last.group(1)!);
      await _ask(tester, 'yes');
      expect(_lastReply(tester), contains('cancelled'));
      debugPrint('CHATBOT booked and cancelled by chat');

      // A question no one else has asked, to look for after signing out.
      final patientOnly =
          'Show my bills ${DateTime.now().millisecondsSinceEpoch}';
      await _ask(tester, patientOnly);
      final own = await services.chat.conversations(search: patientOnly);
      expect(own.items, hasLength(1));

      // Records: released tests only, exactly as in the portal.
      await _ask(tester, 'Show my lab reports');
      expect(_lastReply(tester), contains('E2E Released Panel'));
      expect(_lastReply(tester), isNot(contains('E2E Pending Panel')));

      if (_hasModel) {
        await _type(tester, 'What is an MRI scan?');
        final reply = find.textContaining('MRI scan makes');
        await _until(tester, () => _has(reply), 'the first words');
        final early = tester.widget<Text>(reply.last).data!.length;
        await _until(
          tester,
          () => tester.widget<Text>(reply.last).data!.length > early + 20,
          'more words',
        );
        debugPrint('CHATBOT streamed in pieces');
        await _shot(tester, 'streaming');
        await tester.tap(find.byTooltip('Stop reply'));
        await _until(
          tester,
          () => _has(find.text('You stopped this reply.')),
          'the stop',
        );
        expect(_lastReply(tester), isNot(contains('an hour.')));
      }

      // The device's own keyboard (a simulator may use the computer's).
      await tester.tap(_input);
      await settle(tester);
      await _shot(tester, 'keyboard');
      final view = tester.view;
      final keyboard = view.viewInsets.bottom / view.devicePixelRatio;
      final screen = view.physicalSize.height / view.devicePixelRatio;
      debugPrint('CHATBOT keyboard height $keyboard');
      expect(
        tester.getRect(_input).bottom,
        lessThanOrEqualTo(screen - keyboard),
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);

      // The app starts again from what it saved: session and conversation.
      // Take the old app down first: Flutter would otherwise keep its state.
      await tester.pumpWidget(const SizedBox.shrink());
      expect(find.byType(AppShell), findsNothing);
      await app.main();
      await _until(
        tester,
        () => _has(find.byType(ChatbotFab)) && !_has(find.byType(ChatPanel)),
        'the restarted app',
      );
      await settle(tester);
      await _openChat(tester);
      await _until(
        tester,
        () => _has(_inChat('Show my lab reports')),
        'the conversation after a restart',
      );
      debugPrint('CHATBOT conversation restored after restart');
      services = AppScope.read(shellContext(tester));

      // Closing the panel keeps the conversation; so does the server.
      await tester.tap(find.byTooltip('Close chat'));
      await settle(tester);
      expect(find.byType(ChatPanel), findsNothing);
      await _openChat(tester);
      expect(find.byType(ChatMessageList), findsOneWidget);

      if (!isTablet) {
        await tester.tap(find.byTooltip('Chat history'));
        await settle(tester);
      }
      final saved = find.descendant(
        of: find.byType(ChatHistory),
        matching: find.text('Show my upcoming appointments'),
      );
      await _until(tester, () => _has(saved), 'the saved conversation');
      await _shot(tester, 'history');
      await tester.tap(find.byTooltip('New chat'));
      await settle(tester);
      if (!isTablet) {
        await tester.tap(find.byTooltip('Chat history'));
        await settle(tester);
      }
      await tester.tap(saved.first);
      await settle(tester);
      expect(
        find.descendant(
          of: find.byType(ChatMessageList),
          matching: find.textContaining('lab', findRichText: true),
        ),
        findsWidgets,
        reason: 'the conversation came back from the server',
      );

      // Hindi.
      await tester.tap(find.byTooltip('New chat'));
      await services.locale.setLanguage(AppLanguage.hi);
      await settle(tester);
      await tester.tap(_inChat('कौन-कौन से विभाग उपलब्ध हैं?'));
      await tester.pump(_step);
      await _until(
        tester,
        () => _has(find.byIcon(Icons.send_rounded)),
        'the Hindi reply',
      );
      await settle(tester);
      expect(_lastReply(tester), contains('विभाग'));
      await _shot(tester, 'hindi');
      await services.locale.setLanguage(AppLanguage.en);
      await settle(tester);
      await tester.tap(find.byTooltip('Close chat'));
      await settle(tester);

      // Staff: replies for their role, and nothing of the patient's chat.
      await signOut(tester);
      GoRouter.of(shellContext(tester)).go('/staff-login');
      await _until(
        tester,
        () => _has(find.byType(EditableText)),
        'the staff sign-in page',
      );
      await staffSignIn(tester, 'demo.desk.main');
      await _openChat(tester);
      final staffServices = AppScope.read(shellContext(tester));
      final mine = await staffServices.chat.conversations(search: patientOnly);
      expect(mine.items, isEmpty, reason: "the patient's chats stay theirs");
      await tester.tap(_inChat("Show today's appointments"));
      await tester.pump(_step);
      await _until(
        tester,
        () => _has(find.byIcon(Icons.send_rounded)),
        'the staff reply',
      );
      await settle(tester);
      expect(_lastReply(tester), contains('Demo '));
      await _shot(tester, 'staff');
      expect(tester.takeException(), isNull);
      debugPrint('CHATBOT finished, tablet layout: $isTablet');
    },
    skip: !_hasPassword,
    timeout: const Timeout(Duration(minutes: 8)),
  );
}
