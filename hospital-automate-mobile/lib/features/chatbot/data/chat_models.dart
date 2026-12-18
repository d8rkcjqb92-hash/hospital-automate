import 'package:flutter/foundation.dart';

enum ChatRole { user, assistant }

/// How a message stands. [writing] and [failed] exist only in the app; the
/// others are the server's (`ChatMessage.Status`).
enum ChatMessageStatus {
  writing,
  complete,
  stopped,
  interrupted,
  failed;

  static ChatMessageStatus parse(Object? value) => switch (value) {
    'stopped' => stopped,
    'interrupted' => interrupted,
    _ => complete,
  };
}

/// One bubble of the conversation.
@immutable
class ChatMessage {
  const ChatMessage({
    required this.key,
    required this.role,
    required this.text,
    required this.time,
    this.status = ChatMessageStatus.complete,
    this.serverId,
    this.intent = '',
    this.suggestions = const [],
    this.question,
    this.requestId,
    this.error,
  });

  /// Identifies the bubble in the app, saved or not.
  final String key;
  final ChatRole role;
  final String text;
  final DateTime time;
  final ChatMessageStatus status;

  /// The saved message, for loading the ones before it.
  final int? serverId;

  /// What the server took the question to be about; picks the card.
  final String intent;
  final List<String> suggestions;

  /// On a reply asked for in this session: what to ask again, and the id
  /// that keeps the server from answering the same question twice.
  final String? question;
  final String? requestId;

  /// Why the reply failed, when the server sent no text for it.
  final Object? error;

  bool get isUser => role == ChatRole.user;

  bool get canRetry =>
      requestId != null &&
      (status == ChatMessageStatus.failed ||
          status == ChatMessageStatus.interrupted);

  /// [error] is not carried over: any other change means it is past.
  ChatMessage copyWith({
    String? text,
    ChatMessageStatus? status,
    String? intent,
    List<String>? suggestions,
    Object? error,
  }) => ChatMessage(
    key: key,
    role: role,
    text: text ?? this.text,
    time: time,
    status: status ?? this.status,
    serverId: serverId,
    intent: intent ?? this.intent,
    suggestions: suggestions ?? this.suggestions,
    question: question,
    requestId: requestId,
    error: error,
  );
}

/// What happens while a reply is written (the server's event stream).
sealed class ChatEvent {
  const ChatEvent();
}

class ChatStarted extends ChatEvent {
  const ChatStarted({
    required this.conversationId,
    this.generationId,
    this.intent = '',
  });

  final String conversationId;

  /// Null from a server that answers in one piece.
  final String? generationId;
  final String intent;
}

class ChatDelta extends ChatEvent {
  const ChatDelta(this.text);

  final String text;
}

/// The server withdrew the text shown so far in favour of [text].
class ChatReplaced extends ChatEvent {
  const ChatReplaced(this.text);

  final String text;
}

class ChatFinished extends ChatEvent {
  const ChatFinished({
    required this.reply,
    this.status = ChatMessageStatus.complete,
    this.suggestions = const [],
  });

  final String reply;
  final ChatMessageStatus status;
  final List<String> suggestions;
}

/// The reply ended with an error; [message] is in the reply's language.
class ChatFailed extends ChatEvent {
  const ChatFailed(this.message);

  final String message;
}

/// A row of the history list.
@immutable
class ConversationSummary {
  const ConversationSummary({
    required this.id,
    required this.title,
    required this.updatedAt,
    this.lastMessage = '',
  });

  final String id;
  final String title;
  final DateTime updatedAt;
  final String lastMessage;
}

typedef ConversationPage = ({List<ConversationSummary> items, bool hasMore});

typedef MessagePage = ({List<ChatMessage> messages, bool hasMore});

/// Whether the assistant is running, and the notice to show under it.
@immutable
class AssistantStatus {
  const AssistantStatus({required this.enabled, this.disclaimer = ''});

  final bool enabled;
  final String disclaimer;
}

/// How to reach a person at the hospital.
@immutable
class SupportContact {
  const SupportContact({required this.name, this.phone = ''});

  final String name;
  final String phone;
}
