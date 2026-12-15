import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/localization/locale_controller.dart';
import 'package:hms_mobile/core/network/api_client.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/core/security/session_controller.dart';
import 'package:hms_mobile/features/chatbot/chatbot_button.dart';
import 'package:hms_mobile/features/chatbot/data/chat_repository.dart';
import 'package:hms_mobile/features/dashboard/dashboard_screen.dart';
import 'package:hms_mobile/shared/widgets/hms_dialog.dart';

import '../../support/test_app.dart';

// Synthetic data only.
class _FakeChat implements ChatRepository {
  _FakeChat({this.error});

  final Object? error;
  final sent = <(String, AppLanguage, String?)>[];

  @override
  Future<ChatReply> send(
    String message, {
    required AppLanguage language,
    String? conversationId,
  }) async {
    sent.add((message, language, conversationId));
    if (error != null) throw error!;
    return ChatReply(text: 'Reply ${sent.length}', conversationId: 'c1');
  }
}

void main() {
  Future<_FakeChat> open(
    WidgetTester tester, {
    SessionState? session,
    AppLanguage language = AppLanguage.en,
    Object? error,
    Size size = phoneSize,
  }) async {
    final chat = _FakeChat(error: error);
    await pumpApp(
      tester,
      testServices(
        session: session ?? patientSession(),
        language: language,
        chat: chat,
      ),
      size: size,
    );
    await tester.tap(find.byType(ChatbotFab));
    await tester.pumpAndSettle();
    return chat;
  }

  testWidgets('every signed-in role sees the assistant button', (tester) async {
    for (final role in ['Admin', 'Doctor', 'Nurse', 'Receptionist']) {
      await pumpApp(tester, testServices(session: staffSession(role: role)));
      expect(find.byType(ChatbotFab), findsOneWidget, reason: role);
    }
    await pumpApp(tester, testServices(session: patientSession()));
    expect(find.byType(ChatbotFab), findsOneWidget);
  });

  testWidgets('no assistant button when signed out or view-only', (
    tester,
  ) async {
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

  testWidgets('shows the reply and continues the same conversation', (
    tester,
  ) async {
    final chat = await open(tester);
    await tester.tap(find.text('Find an available doctor.'));
    await tester.pumpAndSettle();
    expect(find.text('Reply 1'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'Show my bill');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(find.text('Reply 2'), findsOneWidget);
    expect(chat.sent, [
      ('Find an available doctor.', AppLanguage.en, null),
      ('Show my bill', AppLanguage.en, 'c1'),
    ]);
  });

  testWidgets('is in Hindi, and asks for Hindi replies, in Hindi mode', (
    tester,
  ) async {
    final chat = await open(tester, language: AppLanguage.hi);
    expect(find.text('आपका अस्पताल सहायक'), findsOneWidget);
    await tester.tap(find.text('मेरे बिल की स्थिति क्या है?'));
    await tester.pumpAndSettle();
    expect(chat.sent.single.$2, AppLanguage.hi);
  });

  testWidgets('explains a failed question', (tester) async {
    await open(
      tester,
      error: const ApiException(kind: ApiErrorKind.network),
      language: AppLanguage.hi,
    );
    await tester.tap(find.text('उपलब्ध डॉक्टर खोजें।'));
    await tester.pumpAndSettle();
    expect(find.text('Reply 1'), findsNothing);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('सर्वर'), findsWidgets);
  });

  testWidgets('fits a small phone with the keyboard open', (tester) async {
    await open(tester, size: smallPhoneSize);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280 * 3);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final input = tester.getRect(find.byType(TextField).last);
    expect(input.bottom, lessThanOrEqualTo(smallPhoneSize.height - 280));
  });

  testWidgets('stays below the notch when the keyboard opens', (tester) async {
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
    final input = tester.getRect(find.byType(TextField).last);
    expect(input.bottom, lessThanOrEqualTo(iPhone.height - 335));
  });

  testWidgets('fits a phone held sideways', (tester) async {
    await open(tester, size: const Size(732, 360));
    expect(tester.takeException(), isNull);
    tester.view.viewInsets = const FakeViewPadding(bottom: 170 * 3);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('sends the sign-in token, hospital and language', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody('{"reply": "ok", "conversation_id": "c9"}', 200),
    );
    final api = ApiClient(
      config: testConfig,
      accessToken: () async => 'test-token',
      hospitalId: () => 7,
      adapter: adapter,
      log: (_) {},
    );
    final reply = await ApiChatRepository(api)
        .send('Show my bill', language: AppLanguage.hi);

    final request = adapter.requests.single;
    expect(request.uri.toString(), '${testConfig.apiBaseUrl}/chatbot/chat/');
    expect(request.headers['Authorization'], 'Bearer test-token');
    expect(request.headers['X-Hospital-ID'], '7');
    expect(request.data, {'message': 'Show my bill', 'language': 'hi'});
    expect((reply.text, reply.conversationId), ('ok', 'c9'));
  });
}
