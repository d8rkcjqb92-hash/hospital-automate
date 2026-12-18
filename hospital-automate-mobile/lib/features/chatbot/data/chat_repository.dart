import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;

import '../../../core/localization/locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'chat_models.dart';
import 'event_stream.dart';

/// The hospital assistant (web `api.chatbot`). All rules live on the server:
/// who may ask, what they may see, and every reply.
abstract interface class ChatRepository {
  /// Asks [message] and reports the reply as it is written, in [language].
  /// [requestId] names the question: repeating it never asks twice.
  /// Cancelling the subscription closes the connection.
  Stream<ChatEvent> ask(
    String message, {
    required AppLanguage language,
    required String requestId,
    String? conversationId,
  });

  /// Stops a reply; its stream then ends with what was written so far.
  Future<void> stop(String generationId);

  /// The finished reply of a question whose connection broke, or null.
  Future<String?> finishedReply(String generationId);

  Future<AssistantStatus> status(AppLanguage language);
  Future<ConversationPage> conversations({String search = '', int page = 1});

  /// The latest messages, or those before the message [before].
  Future<MessagePage> messages(String conversationId, {int? before});
  Future<ConversationSummary> rename(String conversationId, String title);
  Future<void> delete(String conversationId);
  Future<SupportContact?> supportContact(int hospitalId);
}

/// Talks to `chatbot/`. The shared client adds the sign-in token and the
/// acting hospital (`X-Hospital-ID`), and renews an expired token.
class ApiChatRepository implements ChatRepository {
  const ApiChatRepository(this._api);

  final ApiClient _api;

  /// The server writes to an open reply at least every 10 seconds.
  static const _silenceLimit = Duration(seconds: 30);

  /// Longer than the server's own 30 seconds for a reply in one piece.
  static const _replyTimeout = Duration(seconds: 40);

  @override
  Stream<ChatEvent> ask(
    String message, {
    required AppLanguage language,
    required String requestId,
    String? conversationId,
  }) {
    final cancel = CancelToken();
    final events = _events({
      'message': message,
      'language': language.name,
      'client_request_id': requestId,
      'conversation_id': ?conversationId,
    }, cancel);
    // A controller, because cancelling an async* stream only takes effect at
    // its next event: Stop must close the connection at once.
    final replies = StreamController<ChatEvent>(onCancel: cancel.cancel);
    replies.onListen = () async {
      try {
        await for (final event in events) {
          replies.add(event);
        }
      } on Exception catch (error, stack) {
        replies.addError(error, stack);
      } finally {
        unawaited(replies.close());
      }
    };
    return replies.stream;
  }

  Stream<ChatEvent> _events(
    Map<String, Object?> body,
    CancelToken cancel,
  ) async* {
    try {
      final bytes = _api.postForStream(
        'chatbot/chat/stream/',
        body: body,
        silenceLimit: _silenceLimit,
        cancelToken: cancel,
      );
      await for (final event in readServerEvents(bytes)) {
        final parsed = _eventFrom(event);
        if (parsed != null) yield parsed;
      }
    } on ApiException catch (error) {
      // A server without streaming does not know the address.
      if (error.statusCode != 404 && error.statusCode != 405) rethrow;
      yield* _askWhole(body);
    }
  }

  Stream<ChatEvent> _askWhole(Map<String, Object?> body) async* {
    final data = await _api.post(
      'chatbot/chat/',
      body: body,
      receiveTimeout: _replyTimeout,
      decode: _map,
    );
    yield ChatStarted(
      conversationId: _text(data['conversation_id']),
      intent: _text(data['intent']),
    );
    yield _finishedFrom(data);
  }

  static ChatEvent? _eventFrom(ServerEvent event) => switch (event.kind) {
    'start' => ChatStarted(
      conversationId: _text(event.data['conversation_id']),
      generationId: _text(event.data['generation_id']),
      intent: _text(event.data['intent']),
    ),
    'delta' => ChatDelta(_text(event.data['text'])),
    'replace' => ChatReplaced(_text(event.data['text'])),
    'done' => _finishedFrom(event.data),
    'error' => ChatFailed(_text(event.data['message'])),
    _ => null,
  };

  static ChatFinished _finishedFrom(Map<String, Object?> data) => ChatFinished(
    reply: _text(data['reply']),
    status: ChatMessageStatus.parse(data['status']),
    suggestions: [
      for (final question in _list(data['suggested_questions']))
        if (question is String) question,
    ],
  );

  @override
  Future<void> stop(String generationId) => _api.post(
    'chatbot/generations/$generationId/stop/',
    body: const <String, Object?>{},
    decode: (_) {},
  );

  @override
  Future<String?> finishedReply(String generationId) => _api.get(
    'chatbot/generations/$generationId/',
    decode: (json) {
      final data = _map(json);
      if (data['status'] != 'completed') return null;
      final text = _text(_map(data['message'])['content']);
      return text.isEmpty ? null : text;
    },
  );

  @override
  Future<AssistantStatus> status(AppLanguage language) => _api.get(
    'chatbot/status/',
    query: {'language': language.name},
    decode: (json) {
      final data = _map(json);
      return AssistantStatus(
        enabled: data['enabled'] == true,
        disclaimer: _text(data['disclaimer']),
      );
    },
  );

  @override
  Future<ConversationPage> conversations({String search = '', int page = 1}) =>
      _api.get(
        'chatbot/conversations/',
        query: {'page': page, if (search.isNotEmpty) 'search': search},
        decode: (json) {
          final data = _map(json);
          return (
            items: [
              for (final row in _list(data['conversations']))
                _summaryFrom(_map(row)),
            ],
            hasMore: data['has_more'] == true,
          );
        },
      );

  @override
  Future<MessagePage> messages(String conversationId, {int? before}) =>
      _api.get(
        'chatbot/conversations/$conversationId/',
        query: {'before': ?before},
        decode: (json) {
          final data = _map(json);
          return (
            messages: _messagesFrom(_list(data['messages'])),
            hasMore: data['has_more'] == true,
          );
        },
      );

  @override
  Future<ConversationSummary> rename(String conversationId, String title) =>
      _api.patch(
        'chatbot/conversations/$conversationId/',
        body: {'title': title},
        decode: (json) => _summaryFrom(_map(json)),
      );

  @override
  Future<void> delete(String conversationId) =>
      _api.delete('chatbot/conversations/$conversationId/');

  @override
  Future<SupportContact?> supportContact(int hospitalId) => _api.get(
    'hospital/directory/',
    decode: (json) {
      for (final row in _list(json).map(_map)) {
        if (row['id'] != hospitalId) continue;
        return SupportContact(
          name: _text(row['name']),
          phone: _text(row['phone']),
        );
      }
      return null;
    },
  );

  static ConversationSummary _summaryFrom(Map<String, Object?> row) =>
      ConversationSummary(
        id: _text(row['id']),
        title: _text(row['title']),
        updatedAt: _time(row['updated_at']),
        lastMessage: _text(row['last_message']),
      );

  /// A reply takes the intent of the question before it.
  static List<ChatMessage> _messagesFrom(List<Object?> rows) {
    var intent = '';
    return [
      for (final row in rows.map(_map))
        () {
          final isUser = row['role'] == 'user';
          if (isUser) intent = _text(row['intent']);
          return ChatMessage(
            key: 'saved-${row['id']}',
            serverId: row['id'] is int ? row['id'] as int : null,
            role: isUser ? ChatRole.user : ChatRole.assistant,
            text: _text(row['content']),
            time: _time(row['created_at']),
            status: ChatMessageStatus.parse(row['status']),
            intent: intent,
          );
        }(),
    ];
  }
}

Map<String, Object?> _map(Object? json) =>
    json is Map<String, Object?> ? json : const {};
List<Object?> _list(Object? json) => json is List<Object?> ? json : const [];
String _text(Object? value) => value == null ? '' : '$value';
DateTime _time(Object? value) =>
    DateTime.tryParse(_text(value))?.toLocal() ?? DateTime.now();
