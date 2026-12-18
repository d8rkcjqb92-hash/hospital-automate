import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/app_scope.dart';
import 'package:hms_mobile/core/localization/locale_controller.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/core/security/session_controller.dart';
import 'package:hms_mobile/features/chatbot/chatbot_button.dart';
import 'package:hms_mobile/features/chatbot/data/chat_memory.dart';
import 'package:hms_mobile/features/chatbot/data/chat_models.dart';
import 'package:hms_mobile/features/chatbot/ui/chat_history.dart';
import 'package:hms_mobile/features/chatbot/ui/chat_messages.dart';
import 'package:hms_mobile/features/chatbot/ui/chat_panel.dart';
import 'package:hms_mobile/features/dashboard/dashboard_screen.dart';
import 'package:hms_mobile/features/patient/data/appointment_models.dart';
import 'package:hms_mobile/shared/widgets/hms_dialog.dart';

import '../../support/test_app.dart';

// Synthetic data only.
const _question = 'Find an available doctor.';

void main() {
  late AppServices services;

  Future<void> tapAssistant(WidgetTester tester) async {
    await tester.tap(find.byType(ChatbotFab));
    await tester.pumpAndSettle();
  }

  Future<FakeChatRepository> open(
    WidgetTester tester, {
    FakeChatRepository? chat,
    SessionState? session,
    AppLanguage language = AppLanguage.en,
    Size size = phoneSize,
    ChatMemory? memory,
    FakePatientRepository? patient,
  }) async {
    final fake = chat ?? FakeChatRepository();
    services = testServices(
      session: session ?? patientSession(),
      language: language,
      chat: fake,
      chatMemory: memory,
      patient: patient,
    );
    await pumpApp(tester, services, size: size);
    await tapAssistant(tester);
    return fake;
  }

  final input = find.descendant(
    of: find.byType(ChatPanel),
    matching: find.byWidgetPredicate(
      (w) => w is TextField && w.textInputAction == TextInputAction.send,
    ),
  );

  Future<void> ask(WidgetTester tester, String text) async {
    await tester.enterText(input, text);
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
  }

  group('the button', () {
    testWidgets('every signed-in role sees it', (tester) async {
      for (final role in ['Admin', 'Doctor', 'Nurse', 'Receptionist']) {
        await pumpApp(tester, testServices(session: staffSession(role: role)));
        expect(find.byType(ChatbotFab), findsOneWidget, reason: role);
      }
      await pumpApp(tester, testServices(session: patientSession()));
      expect(find.byType(ChatbotFab), findsOneWidget);
    });

    testWidgets('signed out or view-only: none', (tester) async {
      await pumpApp(tester, testServices());
      expect(find.byType(ChatbotFab), findsNothing);
      await pumpApp(
        tester,
        testServices(session: patientSession(accountType: AccountType.proxy)),
      );
      expect(find.byType(ChatbotFab), findsNothing);
    });

    testWidgets('steps aside while a form or dialog is open', (tester) async {
      await pumpApp(tester, testServices(session: patientSession()));
      final page = tester.element(find.byType(DashboardScreen));
      showHmsModal<void>(page, title: 'A form', body: const Text('Fields'));
      await tester.pumpAndSettle();
      expect(find.byType(ChatbotFab), findsNothing);

      Navigator.of(page).pop();
      await tester.pumpAndSettle();
      expect(find.byType(ChatbotFab), findsOneWidget);
    });
  });

  group('asking', () {
    testWidgets('shows the reply and continues the same conversation', (
      tester,
    ) async {
      final chat = await open(tester);
      await tester.tap(find.text(_question));
      await tester.pumpAndSettle();
      expect(find.text('Reply 1'), findsOneWidget);

      await ask(tester, 'Show my bill');
      expect(find.text('Reply 2'), findsOneWidget);
      expect(
        [for (final q in chat.asked) (q.message, q.conversationId)],
        [(_question, null), ('Show my bill', 'c1')],
      );
      expect(chat.asked[0].requestId, isNot(chat.asked[1].requestId));
    });

    testWidgets('the reply grows while it is written', (tester) async {
      final chat = await open(tester, chat: FakeChatRepository(isManual: true));
      await tester.tap(find.text(_question));
      await tester.pump();
      expect(find.bySemanticsLabel('AI is typing'), findsOneWidget);

      final reply = chat.replies.single
        ..add(const ChatStarted(conversationId: 'c1', generationId: 'g1'))
        ..add(const ChatDelta('An MRI '));
      await tester.pump();
      await tester.pump();
      expect(find.text('An MRI '), findsOneWidget);

      reply
        ..add(const ChatDelta('scan.'))
        ..add(const ChatFinished(reply: 'An MRI scan.'));
      await tester.pumpAndSettle();
      expect(find.text('An MRI scan.'), findsOneWidget);
      expect(find.byTooltip('Send message'), findsOneWidget);
    });

    testWidgets("offers the server's follow-up questions", (tester) async {
      final chat = await open(
        tester,
        chat: FakeChatRepository(suggestions: ['Show my lab reports']),
      );
      await ask(tester, 'Hello');
      await tester.tap(find.text('Show my lab reports'));
      await tester.pumpAndSettle();
      expect(chat.asked.last.message, 'Show my lab reports');
    });

    testWidgets('in Hindi mode, text and replies are Hindi', (tester) async {
      final chat = await open(tester, language: AppLanguage.hi);
      expect(find.text('आपका अस्पताल सहायक'), findsOneWidget);
      expect(find.byTooltip('पुरानी चैट'), findsOneWidget);
      await tester.tap(find.text('मेरे बिल की स्थिति क्या है?'));
      await tester.pumpAndSettle();
      expect(chat.asked.single.language, AppLanguage.hi);
    });

    testWidgets('staff get staff questions', (tester) async {
      await open(tester, session: staffSession(role: 'Receptionist'));
      expect(find.text("Show today's appointments"), findsOneWidget);
      expect(find.text('What is my current billing status?'), findsNothing);
    });
  });

  group('stopping and failing', () {
    testWidgets('Stop asks the server and keeps what was written', (
      tester,
    ) async {
      final chat = await open(tester, chat: FakeChatRepository(isManual: true));
      await tester.tap(find.text(_question));
      await tester.pump();
      final reply = chat.replies.single
        ..add(const ChatStarted(conversationId: 'c1', generationId: 'g1'))
        ..add(const ChatDelta('Half'));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byTooltip('Stop reply'));
      await tester.pump();
      expect(chat.stopped, ['g1']);

      reply.add(
        const ChatFinished(reply: 'Half', status: ChatMessageStatus.stopped),
      );
      await tester.pumpAndSettle();
      expect(find.text('Half'), findsOneWidget);
      expect(find.text('You stopped this reply.'), findsOneWidget);
    });

    testWidgets('a connection lost after Stop still counts as stopped', (
      tester,
    ) async {
      final chat = await open(tester, chat: FakeChatRepository(isManual: true));
      await tester.tap(find.text(_question));
      await tester.pump();
      final reply = chat.replies.single
        ..add(const ChatStarted(conversationId: 'c1', generationId: 'g1'))
        ..add(const ChatDelta('Half'));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byTooltip('Stop reply'));
      await tester.pump();
      reply.addError(const ApiException(kind: ApiErrorKind.network));
      await tester.pumpAndSettle();
      expect(find.text('Half'), findsOneWidget);
      expect(find.text('You stopped this reply.'), findsOneWidget);
      // The server would only send the same stopped reply again.
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('Stop before the reply starts closes the connection', (
      tester,
    ) async {
      final chat = await open(tester, chat: FakeChatRepository(isManual: true));
      await tester.tap(find.text(_question));
      await tester.pump();
      await tester.tap(find.byTooltip('Stop reply'));
      await tester.pumpAndSettle();
      expect(chat.cancelled, [1]);
      expect(find.text('You stopped this reply.'), findsOneWidget);
    });

    testWidgets('explains a failure and retries with the same request id', (
      tester,
    ) async {
      final chat = await open(
        tester,
        language: AppLanguage.hi,
        chat: FakeChatRepository(
          error: const ApiException(kind: ApiErrorKind.network),
        ),
      );
      await tester.tap(find.text('उपलब्ध डॉक्टर खोजें।'));
      await tester.pumpAndSettle();
      expect(find.textContaining('सर्वर'), findsWidgets);

      chat.error = null;
      await tester.tap(find.text('फिर से कोशिश करें'));
      await tester.pumpAndSettle();
      expect(find.text('Reply 2'), findsOneWidget);
      expect(chat.asked[0].requestId, chat.asked[1].requestId);
    });

    testWidgets('each failed reply keeps its own explanation', (tester) async {
      const offline =
          'Cannot reach the server. Check the connection and try again.';
      const serverProblem = 'The server had a problem. Try again shortly.';
      final chat = await open(
        tester,
        chat: FakeChatRepository(
          error: const ApiException(kind: ApiErrorKind.network),
        ),
      );
      await tester.tap(find.text(_question));
      await tester.pumpAndSettle();
      expect(find.text(offline), findsOneWidget);

      chat.error = const ApiException(kind: ApiErrorKind.server);
      await ask(tester, 'Show my bill');
      expect(find.text(offline), findsOneWidget);
      expect(find.text(serverProblem), findsOneWidget);
    });

    testWidgets('marks a reply that was cut off', (tester) async {
      final chat = await open(tester, chat: FakeChatRepository(isManual: true));
      await tester.tap(find.text(_question));
      await tester.pump();
      chat.replies.single
        ..add(const ChatStarted(conversationId: 'c1', generationId: 'g1'))
        ..add(const ChatDelta('Half'))
        ..addError(const ApiException(kind: ApiErrorKind.network));
      await tester.pumpAndSettle();
      expect(find.text('Half'), findsOneWidget);
      expect(
        find.text('This reply was cut off before it was finished.'),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('fetches the reply when only the connection was lost', (
      tester,
    ) async {
      final chat = await open(
        tester,
        chat: FakeChatRepository(isManual: true)..finished = 'The whole reply',
      );
      await tester.tap(find.text(_question));
      await tester.pump();
      chat.replies.single
        ..add(const ChatStarted(conversationId: 'c1', generationId: 'g1'))
        ..add(const ChatDelta('The wh'))
        ..addError(const ApiException(kind: ApiErrorKind.network));
      await tester.pumpAndSettle();
      expect(find.text('The whole reply'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('drops the text when access ends part-way', (tester) async {
      final chat = await open(tester, chat: FakeChatRepository(isManual: true));
      await tester.tap(find.text(_question));
      await tester.pump();
      chat.replies.single
        ..add(const ChatStarted(conversationId: 'c1', generationId: 'g1'))
        ..add(const ChatDelta('Private'))
        ..add(const ChatFailed('No access.'));
      await tester.pumpAndSettle();
      expect(find.text('Private'), findsNothing);
      expect(find.text('No access.'), findsOneWidget);
    });
  });

  group('keeping the conversation', () {
    testWidgets('closing the sheet keeps chat, draft and a reply in progress', (
      tester,
    ) async {
      final chat = await open(tester, chat: FakeChatRepository(isManual: true));
      await tester.tap(find.text(_question));
      await tester.pump();
      await tester.enterText(input, 'my next question');
      chat.replies.single.add(
        const ChatStarted(conversationId: 'c1', generationId: 'g1'),
      );
      await tester.tap(find.byTooltip('Close chat'));
      await tester.pumpAndSettle();
      expect(find.byType(ChatPanel), findsNothing);

      chat.replies.single.add(const ChatFinished(reply: 'Written meanwhile'));
      await tester.pumpAndSettle();
      await tapAssistant(tester);
      expect(find.text('Written meanwhile'), findsOneWidget);
      expect(find.text('my next question'), findsOneWidget);
    });

    testWidgets('comes back after the app restarts, from the server', (
      tester,
    ) async {
      final memory = InMemoryChatMemory();
      await open(tester, memory: memory);
      await ask(tester, 'Hello');
      expect(memory.saved.values, ['c1']);

      final chat = await open(
        tester,
        memory: memory,
        chat: FakeChatRepository(
          savedMessages: [
            ChatMessage(
              key: 'saved-1',
              serverId: 1,
              role: ChatRole.assistant,
              text: 'Saved reply',
              time: DateTime(2026, 5),
            ),
          ],
        ),
      );
      expect(chat.opened, ['c1']);
      expect(find.text('Saved reply'), findsOneWidget);
    });

    testWidgets('a deleted conversation is simply forgotten', (tester) async {
      final memory = InMemoryChatMemory()..saved['patient:41@7'] = 'gone';
      await open(
        tester,
        memory: memory,
        chat: FakeChatRepository()
          ..openError = const ApiException(kind: ApiErrorKind.notFound),
      );
      expect(memory.saved, isEmpty);
      expect(find.text(_question), findsOneWidget);
    });

    testWidgets('signing out closes the chat and forgets it', (tester) async {
      final memory = InMemoryChatMemory();
      await open(tester, memory: memory);
      await ask(tester, 'Hello');
      await services.session.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(ChatPanel), findsNothing);
      expect(memory.saved, isEmpty);
    });

    testWidgets('another hospital starts another conversation', (tester) async {
      await open(
        tester,
        session: patientSession(
          hospitals: const [
            HospitalContext(id: 7, name: 'One', role: 'Patient'),
            HospitalContext(id: 8, name: 'Two', role: 'Patient'),
          ],
        ),
      );
      await ask(tester, 'Hello');
      await services.session.selectHospital(8);
      await tester.pumpAndSettle();
      expect(find.text('Reply 1'), findsNothing);
    });

    testWidgets('a late reply does not enter the next chat', (tester) async {
      final chat = await open(tester, chat: FakeChatRepository(isManual: true));
      await tester.tap(find.text(_question));
      await tester.pump();
      chat.replies.single.add(
        const ChatStarted(conversationId: 'c1', generationId: 'g1'),
      );
      await tester.tap(find.byTooltip('New chat'));
      await tester.pumpAndSettle();
      chat.replies.single.add(const ChatFinished(reply: 'Late'));
      await tester.pumpAndSettle();
      expect(find.text('Late'), findsNothing);
      expect(chat.cancelled, isEmpty);
    });
  });

  group('history', () {
    FakeChatRepository withHistory() => FakeChatRepository(
      saved: [
        for (final (id, title) in [('c7', 'Bills in May'), ('c8', 'MRI')])
          ConversationSummary(
            id: id,
            title: title,
            updatedAt: DateTime(2026, 5, 2),
          ),
      ],
      savedMessages: [
        ChatMessage(
          key: 'saved-5',
          serverId: 5,
          role: ChatRole.assistant,
          text: 'May is paid',
          time: DateTime(2026, 5, 2),
        ),
      ],
    );

    testWidgets('searches and opens an earlier chat', (tester) async {
      final chat = await open(tester, chat: withHistory());
      await tester.tap(find.byTooltip('Chat history'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Bills');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(chat.searches.last, 'Bills');
      expect(find.text('MRI'), findsNothing);

      await tester.tap(find.text('Bills in May'));
      await tester.pumpAndSettle();
      expect(chat.opened, ['c7']);
      expect(find.text('May is paid'), findsOneWidget);
      expect(find.byType(ChatHistory), findsNothing);
    });

    testWidgets('renames, and deletes only after a confirmation', (
      tester,
    ) async {
      final chat = await open(tester, chat: withHistory());
      await tester.tap(find.byTooltip('Chat history'));
      await tester.pumpAndSettle();
      final menu = find.byIcon(
        (tester
                    .widget<PopupMenuButton<Object?>>(
                      find.byWidgetPredicate((w) => w is PopupMenuButton).last,
                    )
                    .icon!
                as Icon)
            .icon!,
      );
      await tester.tap(menu.first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rename chat'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Paid bills');
      await tester.tap(find.byTooltip('Save name'));
      await tester.pumpAndSettle();
      expect(find.text('Paid bills'), findsOneWidget);

      await tester.tap(menu.first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete chat'));
      await tester.pumpAndSettle();
      expect(chat.deleted, isEmpty);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(chat.deleted, ['c7']);
      expect(find.text('Paid bills'), findsNothing);
    });
  });

  group('cards', () {
    testWidgets('shows the next appointments and opens their page', (
      tester,
    ) async {
      await open(
        tester,
        chat: FakeChatRepository(intent: 'CHECK_APPOINTMENT'),
        patient: FakePatientRepository(
          appointmentRows: [
            Appointment(
              id: 1,
              status: 'Scheduled',
              doctorName: 'Dr. Demo',
              date: DateTime(2099),
              time: '10:30',
            ),
            const Appointment(
              id: 2,
              status: 'Completed',
              doctorName: 'Dr. Past',
            ),
          ],
        ),
      );
      await ask(tester, 'My appointments');
      Finder inChat(String text) => find.descendant(
        of: find.byType(ChatPanel),
        matching: find.text(text),
      );
      expect(inChat('Dr. Demo'), findsOneWidget);
      expect(inChat('Dr. Past'), findsNothing);

      await tester.tap(
        find.descendant(
          of: find.byType(ChatPanel),
          matching: find.text('My Appointments'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ChatPanel), findsNothing);
      expect(find.text('Dr. Past'), findsOneWidget);
    });

    testWidgets("shows the patient's own details", (tester) async {
      await open(tester, chat: FakeChatRepository(intent: 'PATIENT_PROFILE'));
      await ask(tester, 'My details');
      expect(
        find.descendant(
          of: find.byType(ChatPanel),
          matching: find.textContaining('9000000001'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('staff only get links their role may open', (tester) async {
      for (final (permissions, matcher) in [
        (const {'Dashboard.View', 'Billing.View'}, findsOneWidget),
        (const {'Dashboard.View'}, findsNothing),
      ]) {
        await open(
          tester,
          session: staffSession(
            role: 'Billing Staff',
            permissions: permissions,
          ),
          chat: FakeChatRepository(intent: 'BILLING_STATUS'),
        );
        await ask(tester, 'Unpaid invoices');
        expect(
          find.descendant(
            of: find.byType(ChatMessageList),
            matching: find.text('Billing'),
          ),
          matcher,
        );
      }
    });

    testWidgets("gives the hospital's phone number", (tester) async {
      await open(
        tester,
        chat: FakeChatRepository(
          contact: const SupportContact(name: 'City Care', phone: '011 5550'),
        ),
      );
      await tester.tap(find.byTooltip('Talk to a person'));
      await tester.pumpAndSettle();
      expect(find.text('011 5550'), findsOneWidget);
    });
  });

  group('availability', () {
    testWidgets('the online mark and notice come from the server', (
      tester,
    ) async {
      await open(
        tester,
        chat: FakeChatRepository(
          assistant: const AssistantStatus(
            enabled: true,
            disclaimer: 'Not medical advice.',
          ),
        ),
      );
      expect(find.byKey(const Key('chat-online')), findsOneWidget);
      expect(find.text('Not medical advice.'), findsOneWidget);
    });

    testWidgets('switched off: says so and takes no question', (tester) async {
      await open(
        tester,
        chat: FakeChatRepository(
          assistant: const AssistantStatus(enabled: false),
        ),
      );
      expect(find.byKey(const Key('chat-online')), findsNothing);
      expect(find.textContaining('switched off'), findsOneWidget);
      expect(tester.widget<TextField>(input).enabled, isFalse);
    });
  });

  group('phone layout', () {
    testWidgets('fits a small phone with the keyboard open', (tester) async {
      await open(tester, size: smallPhoneSize);
      tester.view.viewInsets = const FakeViewPadding(bottom: 280 * 3);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(input).bottom,
        lessThanOrEqualTo(smallPhoneSize.height - 280),
      );
    });

    testWidgets('stays below the notch when the keyboard opens', (
      tester,
    ) async {
      const iPhone = Size(402, 874);
      const notch = 62.0;
      tester.view.padding = const FakeViewPadding(top: notch * 3);
      tester.view.viewPadding = const FakeViewPadding(top: notch * 3);
      await open(tester, size: iPhone);
      tester.view.viewInsets = const FakeViewPadding(bottom: 335 * 3);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final title = tester.getRect(find.text('Hospital Automate AI'));
      expect(title.top, greaterThanOrEqualTo(notch));
      expect(
        tester.getRect(input).bottom,
        lessThanOrEqualTo(iPhone.height - 335),
      );
    });

    testWidgets('fits a phone held sideways', (tester) async {
      await open(tester, size: const Size(732, 360));
      expect(tester.takeException(), isNull);
      expect(find.byType(ChatHistory), findsNothing);
      tester.view.viewInsets = const FakeViewPadding(bottom: 170 * 3);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('fits a phone with very large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester);
      await ask(tester, 'Hello');
      expect(tester.takeException(), isNull);
    });
  });

  group('iPad layout', () {
    const iPads = {
      'mini portrait': Size(744, 1133),
      'mini landscape': Size(1133, 744),
      '11-inch portrait': Size(834, 1210),
      '11-inch landscape': Size(1210, 834),
      '13-inch portrait': Size(1032, 1376),
      '13-inch landscape': Size(1376, 1032),
    };
    for (final MapEntry(key: name, value: size) in iPads.entries) {
      testWidgets('$name: history left, chat right', (tester) async {
        await open(tester, size: size);
        await ask(tester, 'Hello');
        final history = tester.getRect(find.byType(ChatHistory));
        final messages = tester.getRect(find.byType(ChatMessageList));
        expect(history.right, lessThanOrEqualTo(messages.left));
        expect(messages.width, greaterThan(history.width));
        expect(find.byTooltip('Chat history'), findsNothing);

        // The on-screen keyboard takes about 40 % in landscape.
        final keyboard = size.height * (size.width > size.height ? 0.42 : 0.3);
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard * 3);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(input).bottom,
          lessThanOrEqualTo(size.height - keyboard),
        );
      });
    }

    testWidgets('rotating and Split View keep the chat and the draft', (
      tester,
    ) async {
      await open(tester, size: iPads['11-inch landscape']!);
      await ask(tester, 'Hello');
      await tester.enterText(input, 'half typed');
      for (final size in [
        iPads['11-inch portrait']!,
        const Size(375, 1210),
        iPads['11-inch landscape']!,
      ]) {
        tester.view.physicalSize = size * 3;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size');
        expect(find.text('Reply 1'), findsOneWidget, reason: '$size');
        expect(find.text('half typed'), findsOneWidget, reason: '$size');
        expect(
          find.byType(ChatHistory),
          size.width > 680 ? findsOneWidget : findsNothing,
        );
      }
    });
  });
}
