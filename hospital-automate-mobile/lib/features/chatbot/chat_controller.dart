import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/localization/locale_controller.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/security/session_controller.dart';
import 'data/chat_memory.dart';
import 'data/chat_models.dart';
import 'data/chat_repository.dart';

enum ChatPhase {
  idle,

  /// Asked; no text yet.
  waiting,
  writing,
  stopping,
}

/// One question being answered.
class _Turn {
  _Turn(this.replyKey);

  final String replyKey;
  StreamSubscription<ChatEvent>? subscription;
  String? generationId;
  bool isFinished = false;

  /// The person pressed Stop, whether or not the server has answered yet.
  bool isStopped = false;
}

/// The open conversation. The app shell owns it, not the chat panel, so
/// closing the panel loses nothing and a reply keeps arriving meanwhile.
/// It starts afresh when the person or the hospital changes.
class ChatController extends ChangeNotifier {
  ChatController({
    required this._repository,
    required this._memory,
    required this._session,
    required this._locale,
  }) : _owner = _ownerOf(_session.state) {
    _session.addListener(_onSessionChanged);
    _removeCleanup = _session.onSignOut(_memory.clear);
  }

  final ChatRepository _repository;
  final ChatMemory _memory;
  final SessionController _session;
  final LocaleController _locale;
  late final VoidCallback _removeCleanup;

  String? _owner;
  _Turn? _turn;
  bool _isDisposed = false;

  /// Counts conversations shown, so late answers for an earlier one are dropped.
  int _view = 0;

  String? _conversationId;
  List<ChatMessage> _messages = const [];
  ChatPhase _phase = ChatPhase.idle;
  bool _hasOlder = false;
  bool _isOpening = false;
  Object? _openError;

  /// What the person has typed but not sent, kept while the panel is closed.
  String draft = '';

  String? get conversationId => _conversationId;
  List<ChatMessage> get messages => _messages;
  ChatPhase get phase => _phase;
  bool get isBusy => _phase != ChatPhase.idle;
  bool get hasOlder => _hasOlder;
  bool get isOpening => _isOpening;
  Object? get openError => _openError;

  static String? _ownerOf(SessionState state) => state.isSignedIn
      ? '${state.user?.accountType.name}:${state.user?.patient?.id ?? state.user?.id ?? state.user?.username}'
            '@${state.activeHospitalId}'
      : null;

  void _onSessionChanged() {
    final owner = _ownerOf(_session.state);
    if (owner == _owner) return;
    _owner = owner;
    draft = '';
    _turn?.subscription?.cancel();
    _clear();
  }

  void _clear() {
    _view++;
    _turn = null;
    _conversationId = null;
    _messages = const [];
    _phase = ChatPhase.idle;
    _hasOlder = false;
    _isOpening = false;
    _openError = null;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  void _remember(String? id) {
    final owner = _owner;
    if (owner == null) return;
    // Failing to remember only means the chat is not reopened after a restart.
    final saving = id == null ? _memory.clear() : _memory.write(owner, id);
    unawaited(saving.catchError((Object _) {}));
  }

  /// Starts an empty conversation. A reply still being written is read to
  /// its end in the background, so the server saves it whole.
  void newChat() {
    _clear();
    _remember(null);
  }

  /// Asks [question] in the open conversation.
  void send(String question) {
    final text = question.trim();
    if (text.isEmpty || isBusy || _isOpening) return;
    final requestId = ApiClient.newIdempotencyKey();
    final now = DateTime.now();
    _openError = null;
    _messages = [
      ..._messages,
      ChatMessage(
        key: 'question-$requestId',
        role: ChatRole.user,
        text: text,
        time: now,
      ),
      ChatMessage(
        key: 'reply-$requestId',
        role: ChatRole.assistant,
        text: '',
        time: now,
        status: ChatMessageStatus.writing,
        question: text,
        requestId: requestId,
      ),
    ];
    _ask(text, requestId);
  }

  /// Asks a failed question again, with its first request id.
  void retry(ChatMessage reply) {
    if (isBusy || !reply.canRetry) return;
    _change(
      reply.key,
      (m) => m.copyWith(text: '', status: ChatMessageStatus.writing),
    );
    _ask(reply.question!, reply.requestId!);
  }

  void _ask(String question, String requestId) {
    final turn = _Turn('reply-$requestId');
    _turn = turn;
    _phase = ChatPhase.waiting;
    _notify();
    turn.subscription = _repository
        .ask(
          question,
          language: _locale.language,
          requestId: requestId,
          conversationId: _conversationId,
        )
        .listen(
          (event) => _onEvent(turn, event),
          onError: (Object error) => _onBroken(turn, error),
          onDone: () => _onBroken(turn, null),
          cancelOnError: true,
        );
  }

  void _onEvent(_Turn turn, ChatEvent event) {
    if (event is ChatStarted) turn.generationId = event.generationId;
    if (!identical(turn, _turn)) return;
    switch (event) {
      case ChatStarted(:final conversationId, :final intent):
        if (conversationId.isNotEmpty) {
          _conversationId = conversationId;
          _remember(conversationId);
        }
        _change(turn.replyKey, (m) => m.copyWith(intent: intent));
      case ChatDelta(:final text):
        if (_phase == ChatPhase.waiting) _phase = ChatPhase.writing;
        _change(turn.replyKey, (m) => m.copyWith(text: m.text + text));
      case ChatReplaced(:final text):
        _change(turn.replyKey, (m) => m.copyWith(text: text));
      case ChatFinished(:final reply, :final status, :final suggestions):
        _finish(
          turn,
          (m) => m.copyWith(
            text: reply.isEmpty ? m.text : reply,
            status: status,
            suggestions: suggestions,
          ),
        );
      case ChatFailed(:final message):
        // What was shown may be withdrawn (access ended): keep none of it.
        _finish(
          turn,
          (m) => m.copyWith(
            text: message,
            status: ChatMessageStatus.failed,
            intent: '',
          ),
        );
    }
  }

  void _finish(_Turn turn, ChatMessage Function(ChatMessage) change) {
    turn.isFinished = true;
    if (!identical(turn, _turn)) return;
    _turn = null;
    _phase = ChatPhase.idle;
    _change(turn.replyKey, change);
  }

  /// The stream ended without a final event, or failed.
  Future<void> _onBroken(_Turn turn, Object? error) async {
    if (turn.isFinished || !identical(turn, _turn)) return;
    // The server may have finished the reply and only the connection broke.
    final generation = turn.generationId;
    String? finished;
    if (generation != null && generation.isNotEmpty) {
      try {
        finished = await _repository.finishedReply(generation);
      } on ApiException {
        // Still offline: the reply is offered for a retry below.
      }
    }
    if (finished != null) {
      _finish(
        turn,
        (m) => m.copyWith(text: finished, status: ChatMessageStatus.complete),
      );
      return;
    }
    _finish(turn, (m) {
      if (turn.isStopped) return m.copyWith(status: ChatMessageStatus.stopped);
      return m.text.isEmpty
          ? m.copyWith(status: ChatMessageStatus.failed, error: error)
          : m.copyWith(status: ChatMessageStatus.interrupted);
    });
  }

  Future<void> stop() async {
    final turn = _turn;
    if (turn == null || _phase == ChatPhase.stopping) return;
    turn.isStopped = true;
    _phase = ChatPhase.stopping;
    _notify();
    final generation = turn.generationId;
    if (generation != null && generation.isNotEmpty) {
      try {
        // The stream then ends by itself, with what was written so far.
        await _repository.stop(generation);
        return;
      } on ApiException {
        // Fall through: closing the connection stops the server too.
      }
    }
    if (turn.isFinished) return;
    unawaited(turn.subscription?.cancel());
    _finish(turn, (m) => m.copyWith(status: ChatMessageStatus.stopped));
  }

  /// Opens a saved conversation. [quiet]: a failure just leaves a new chat.
  Future<void> open(String id, {bool quiet = false}) async {
    _clear();
    final view = _view;
    _isOpening = true;
    _notify();
    try {
      final page = await _repository.messages(id);
      if (view != _view) return;
      _conversationId = id;
      _messages = page.messages;
      _hasOlder = page.hasMore;
      _remember(id);
    } on ApiException catch (error) {
      if (view != _view) return;
      // Deleted meanwhile, or not this person's: start afresh.
      if (error.kind == ApiErrorKind.notFound) _remember(null);
      if (!quiet) _openError = error;
    }
    _isOpening = false;
    _notify();
  }

  Future<void> loadOlder() async {
    final id = _conversationId;
    final first = _messages.where((m) => m.serverId != null).firstOrNull;
    if (id == null || first == null) return;
    final view = _view;
    try {
      final page = await _repository.messages(id, before: first.serverId);
      if (view != _view) return;
      _messages = [...page.messages, ..._messages];
      _hasOlder = page.hasMore;
      _openError = null;
    } on ApiException catch (error) {
      if (view != _view) return;
      _openError = error;
    }
    _notify();
  }

  /// Brings back the conversation that was open before the app restarted.
  Future<void> restore() async {
    final owner = _owner;
    if (owner == null || _conversationId != null || _messages.isNotEmpty) {
      return;
    }
    final view = _view;
    String? id;
    try {
      id = await _memory.read(owner);
    } on Exception {
      return;
    }
    if (id != null && view == _view && _messages.isEmpty) {
      await open(id, quiet: true);
    }
  }

  void _change(String key, ChatMessage Function(ChatMessage) change) {
    _messages = [for (final m in _messages) m.key == key ? change(m) : m];
    _notify();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _session.removeListener(_onSessionChanged);
    _removeCleanup();
    _turn?.subscription?.cancel();
    super.dispose();
  }
}
