import 'dart:async';

import 'package:hms_mobile/core/localization/locale_controller.dart';
import 'package:hms_mobile/features/chatbot/data/chat_models.dart';
import 'package:hms_mobile/features/chatbot/data/chat_repository.dart';

typedef AskedQuestion = ({
  String message,
  AppLanguage language,
  String requestId,
  String? conversationId,
});

/// Answers from memory. With [isManual] the test writes each reply itself
/// through [replies]; otherwise "Reply n" arrives at once.
class FakeChatRepository implements ChatRepository {
  FakeChatRepository({
    this.isManual = false,
    this.error,
    this.intent = '',
    this.suggestions = const [],
    this.assistant = const AssistantStatus(enabled: true),
    this.contact,
    this.saved = const [],
    this.savedMessages = const [],
  });

  final bool isManual;

  /// Thrown instead of a reply; set to null to let the next one through.
  Object? error;
  String intent;
  List<String> suggestions;
  AssistantStatus assistant;
  SupportContact? contact;
  List<ConversationSummary> saved;
  List<ChatMessage> savedMessages;

  /// What [finishedReply] knows about a broken reply.
  String? finished;
  Object? openError;

  final asked = <AskedQuestion>[];
  final replies = <StreamController<ChatEvent>>[];
  final cancelled = <int>[];
  final stopped = <String>[];
  final opened = <String>[];
  final deleted = <String>[];
  final searches = <String>[];

  @override
  Stream<ChatEvent> ask(
    String message, {
    required AppLanguage language,
    required String requestId,
    String? conversationId,
  }) {
    asked.add((
      message: message,
      language: language,
      requestId: requestId,
      conversationId: conversationId,
    ));
    final number = asked.length;
    if (isManual) {
      final reply = StreamController<ChatEvent>(
        onCancel: () => cancelled.add(number),
      );
      replies.add(reply);
      return reply.stream;
    }
    final failure = error;
    if (failure != null) return Stream.error(failure);
    return Stream.fromIterable([
      ChatStarted(conversationId: 'c1', generationId: 'g1', intent: intent),
      ChatDelta('Reply $number'),
      ChatFinished(reply: 'Reply $number', suggestions: suggestions),
    ]);
  }

  @override
  Future<void> stop(String generationId) async => stopped.add(generationId);

  @override
  Future<String?> finishedReply(String generationId) async => finished;

  @override
  Future<AssistantStatus> status(AppLanguage language) async => assistant;

  @override
  Future<ConversationPage> conversations({
    String search = '',
    int page = 1,
  }) async {
    searches.add(search);
    return (
      items: [
        for (final item in saved)
          if (item.title.contains(search)) item,
      ],
      hasMore: false,
    );
  }

  @override
  Future<MessagePage> messages(String conversationId, {int? before}) async {
    opened.add(conversationId);
    if (openError != null) throw openError!;
    return (messages: savedMessages, hasMore: false);
  }

  @override
  Future<ConversationSummary> rename(String id, String title) async =>
      ConversationSummary(id: id, title: title, updatedAt: DateTime(2026, 5));

  @override
  Future<void> delete(String conversationId) async =>
      deleted.add(conversationId);

  @override
  Future<SupportContact?> supportContact(int hospitalId) async => contact;
}
