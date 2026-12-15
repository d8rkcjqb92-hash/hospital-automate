import 'package:flutter/foundation.dart';

import '../../../core/localization/locale_controller.dart';
import '../../../core/network/api_client.dart';

/// The assistant's answer, and the conversation to continue.
@immutable
class ChatReply {
  const ChatReply({required this.text, this.conversationId});

  final String text;
  final String? conversationId;
}

/// The hospital assistant (web `api.chatbot.chat`).
abstract interface class ChatRepository {
  /// Asks [message]; the answer comes in [language].
  Future<ChatReply> send(
    String message, {
    required AppLanguage language,
    String? conversationId,
  });
}

/// Talks to `chatbot/chat/`. The shared client adds the sign-in token and
/// the acting hospital (`X-Hospital-ID`).
class ApiChatRepository implements ChatRepository {
  const ApiChatRepository(this._api);

  final ApiClient _api;

  /// Longer than the server's own 30-second limit on the AI model.
  static const _replyTimeout = Duration(seconds: 40);

  @override
  Future<ChatReply> send(
    String message, {
    required AppLanguage language,
    String? conversationId,
  }) => _api.post(
    'chatbot/chat/',
    body: {
      'message': message,
      'language': language.name,
      'conversation_id': ?conversationId,
    },
    receiveTimeout: _replyTimeout,
    decode: (json) {
      final data = json is Map ? json : const <String, Object?>{};
      final reply = data['reply'];
      final conversation = data['conversation_id'];
      return ChatReply(
        text: reply is String ? reply : '',
        conversationId: conversation is String ? conversation : null,
      );
    },
  );
}
