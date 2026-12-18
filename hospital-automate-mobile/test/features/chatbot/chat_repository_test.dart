// The chat over the shared API client: headers, bytes to events, token
// renewal, refusals and broken connections.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/localization/locale_controller.dart';
import 'package:hms_mobile/core/network/api_client.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/features/chatbot/data/chat_models.dart';
import 'package:hms_mobile/features/chatbot/data/chat_repository.dart';
import 'package:hms_mobile/features/chatbot/data/event_stream.dart';

import '../../support/test_app.dart';

const _start =
    'event: start\ndata: {"conversation_id": "c1", "generation_id": "g1", "intent": "UNKNOWN"}\n\n';
const _done =
    'event: done\ndata: {"status": "completed", "reply": "नमस्ते", "suggested_questions": ["A"]}\n\n';

ResponseBody _events(Stream<Uint8List> bytes) => ResponseBody(
  bytes,
  200,
  headers: {
    Headers.contentTypeHeader: ['text/event-stream; charset=utf-8'],
  },
);

Stream<Uint8List> _bytes(String text, {int size = 1 << 20}) async* {
  final all = utf8.encode(text);
  for (var at = 0; at < all.length; at += size) {
    yield Uint8List.fromList(all.skip(at).take(size).toList());
  }
}

class _Renewal implements TokenRefreshHandler {
  int calls = 0;

  @override
  Future<RefreshOutcome> refresh(String usedAccessToken) async {
    calls++;
    return RefreshOutcome.refreshed;
  }

  @override
  Future<void> onSessionExpired() async {}
}

void main() {
  (ApiChatRepository, FakeAdapter, _Renewal) repository(
    Future<ResponseBody> Function(RequestOptions) respond,
  ) {
    final adapter = FakeAdapter(respond);
    final renewal = _Renewal();
    final api = ApiClient(
      config: testConfig,
      accessToken: () async => 'test-token',
      hospitalId: () => 7,
      adapter: adapter,
      log: (_) {},
    )..attachRefreshHandler(renewal);
    return (ApiChatRepository(api), adapter, renewal);
  }

  Stream<ChatEvent> ask(ApiChatRepository chat) => chat.ask(
    'Show my bill',
    language: AppLanguage.hi,
    requestId: 'r1',
    conversationId: 'c1',
  );

  test('reads events cut anywhere, even inside a Hindi letter', () async {
    final events = await readServerEvents(
      _bytes(
        ': ping\n\nevent: delta\ndata: {"text": "नमस्ते\\nजी"}\n\n',
        size: 1,
      ),
    ).toList();
    expect(events.single.kind, 'delta');
    expect(events.single.data, {'text': 'नमस्ते\nजी'});
  });

  test('sends the token, hospital, language and request id', () async {
    final (chat, adapter, _) = repository(
      (_) async => _events(_bytes(_start + _done)),
    );
    final events = await ask(chat).toList();

    final request = adapter.requests.single;
    expect(
      request.uri.toString(),
      '${testConfig.apiBaseUrl}/chatbot/chat/stream/',
    );
    expect(request.headers['Authorization'], 'Bearer test-token');
    expect(request.headers['X-Hospital-ID'], '7');
    expect(request.data, {
      'message': 'Show my bill',
      'language': 'hi',
      'client_request_id': 'r1',
      'conversation_id': 'c1',
    });
    expect((events.first as ChatStarted).generationId, 'g1');
    final done = events.last as ChatFinished;
    expect(done.reply, 'नमस्ते');
    expect(done.suggestions, ['A']);
  });

  test('passes text on before the reply is finished', () async {
    final bytes = StreamController<Uint8List>();
    final (chat, _, _) = repository((_) async => _events(bytes.stream));
    final events = <ChatEvent>[];
    final finished = ask(chat).listen(events.add).asFuture<void>();
    bytes.add(utf8.encode('event: delta\ndata: {"text": "Hi"}\n\n'));
    await pumpEventQueue();
    expect((events.single as ChatDelta).text, 'Hi');
    bytes.add(utf8.encode(_done));
    unawaited(bytes.close());
    await finished;
    expect(events, hasLength(2));
  });

  test('renews an expired token once and asks again', () async {
    var calls = 0;
    final (chat, _, renewal) = repository(
      (_) async => ++calls == 1
          ? jsonBody('{"detail": "expired"}', 401)
          : _events(_bytes(_start + _done)),
    );
    expect(await ask(chat).last, isA<ChatFinished>());
    expect((calls, renewal.calls), (2, 1));
  });

  test("keeps the server's message when it refuses the question", () async {
    final (chat, _, _) = repository(
      (_) async => jsonBody('{"error": true, "message": "Slow down."}', 429),
    );
    await expectLater(
      ask(chat),
      emitsError(
        isA<ApiException>()
            .having((e) => e.kind, 'kind', ApiErrorKind.rateLimited)
            .having((e) => e.serverMessage, 'message', 'Slow down.'),
      ),
    );
  });

  test('reports a connection that breaks part-way', () async {
    Stream<Uint8List> broken() async* {
      yield utf8.encode(_start);
      throw const FormatException('socket closed');
    }

    final (chat, _, _) = repository((_) async => _events(broken()));
    await expectLater(
      ask(chat),
      emitsInOrder([isA<ChatStarted>(), emitsError(isA<ApiException>())]),
    );
  });

  test('cancelling closes the connection at once', () async {
    final closed = Completer<void>();
    final (chat, adapter, _) = repository((options) {
      options.cancelToken!.whenCancel.then((_) => closed.complete());
      return Completer<ResponseBody>().future;
    });
    final asked = ask(chat).listen((_) {});
    await pumpEventQueue();
    expect(adapter.requests, hasLength(1));
    await asked.cancel();
    await closed.future.timeout(const Duration(seconds: 1));
  });

  test('uses the plain endpoint when the server cannot stream', () async {
    final (chat, adapter, _) = repository(
      (options) async => options.path.endsWith('stream/')
          ? jsonBody('{"detail": "Not found."}', 404)
          : jsonBody('{"reply": "ok", "conversation_id": "c9"}', 200),
    );
    final events = await ask(chat).toList();
    expect(adapter.requests, hasLength(2));
    expect((events.first as ChatStarted).conversationId, 'c9');
    expect((events.last as ChatFinished).reply, 'ok');
  });

  test('gives each saved reply the intent of its question', () async {
    final (chat, _, _) = repository(
      (_) async => jsonBody(
        '{"messages": [{"id": 1, "role": "user", "content": "Q", "intent": "LAB_RESULTS", "status": "complete"},'
        '{"id": 2, "role": "assistant", "content": "A", "intent": "", "status": "stopped"}], "has_more": true}',
        200,
      ),
    );
    final page = await chat.messages('c1', before: 9);
    expect(page.hasMore, isTrue);
    expect(page.messages.last.intent, 'LAB_RESULTS');
    expect(page.messages.last.status, ChatMessageStatus.stopped);
  });

  test("finds the acting hospital's phone number", () async {
    final (chat, _, _) = repository(
      (_) async => jsonBody(
        '[{"id": 3, "name": "Other", "phone": "1"}, {"id": 7, "name": "Mine", "phone": "2"}]',
        200,
      ),
    );
    expect((await chat.supportContact(7))?.phone, '2');
    expect(await chat.supportContact(99), isNull);
  });
}
