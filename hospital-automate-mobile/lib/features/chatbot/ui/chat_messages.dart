import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../chat_controller.dart';
import '../data/chat_models.dart';
import 'chat_cards.dart';
import 'chat_style.dart';

/// Text for a failed chat request. The server's chat refusals are already in
/// words meant for the person; everything else uses the app's own sentences.
String chatErrorText(AppLocalizations t, Object? error) {
  if (error is ApiException && error.kind == ApiErrorKind.conflict) {
    return t.chatStillAnswering;
  }
  return error == null ? t.chatNoReply : apiErrorMessage(t, error);
}

/// The conversation. It follows a reply being written, unless the reader
/// has scrolled back.
class ChatMessageList extends StatefulWidget {
  const ChatMessageList({
    super.key,
    required this.controller,
    required this.metrics,
    required this.questions,
    required this.onOpenPage,
    this.notice,
  });

  final ChatController controller;
  final ChatMetrics metrics;

  /// The quick questions shown in an empty chat.
  final List<String> questions;
  final ValueChanged<String> onOpenPage;

  /// Shown above the conversation (the assistant is switched off).
  final String? notice;

  @override
  State<ChatMessageList> createState() => _ChatMessageListState();
}

class _ChatMessageListState extends State<ChatMessageList> {
  /// This close to the end counts as reading the newest text.
  static const _followDistance = 80.0;

  final _scroll = ScrollController();
  bool _isFollowing = true;
  String? _lastKey;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _onUserScroll(ScrollUpdateNotification notification) {
    // Only the finger decides; growing text also moves the end away.
    if (_scroll.position.userScrollDirection != ScrollDirection.idle) {
      _isFollowing = notification.metrics.extentAfter < _followDistance;
    }
    return false;
  }

  /// Text, or a card that loaded later, made the list taller.
  bool _onGrown(ScrollMetricsNotification notification) {
    _follow();
    return false;
  }

  void _follow() {
    if (!_isFollowing) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients || !_isFollowing) return;
      final end = _scroll.position.maxScrollExtent;
      if (_scroll.offset != end) _scroll.jumpTo(end);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final chat = widget.controller;
    final messages = chat.messages;
    final metrics = widget.metrics;
    final last = messages.lastOrNull;
    if (last?.key != _lastKey) {
      // A new question, or another conversation: go to its end.
      _lastKey = last?.key;
      _isFollowing = true;
      _follow();
    }
    final isEmpty = messages.isEmpty && !chat.isOpening;
    final items = <Widget>[
      if (widget.notice != null) _Notice(text: widget.notice!),
      if (chat.hasOlder)
        Center(
          child: TextButton(
            onPressed: chat.loadOlder,
            child: Text(
              t.chatEarlier,
              style: const TextStyle(color: ChatColors.soft),
            ),
          ),
        )
      else
        _Welcome(metrics: metrics),
      if (chat.isOpening)
        const Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(color: ChatColors.muted),
          ),
        ),
      if (chat.openError != null)
        _Notice(text: chatErrorText(t, chat.openError)),
      for (final message in messages)
        _MessageRow(
          key: ValueKey(message.key),
          message: message,
          isLast: identical(message, last),
          controller: chat,
          metrics: metrics,
          onOpenPage: widget.onOpenPage,
        ),
      if (isEmpty && widget.notice == null)
        ChatChips(
          label: t.chatQuickQuestions,
          questions: widget.questions,
          onAsk: chat.send,
          metrics: metrics,
        ),
      if (!chat.isBusy && (last?.suggestions.isNotEmpty ?? false))
        ChatChips(
          questions: last!.suggestions,
          onAsk: chat.send,
          metrics: metrics,
        ),
    ];
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: _onGrown,
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: _onUserScroll,
        child: ListView.separated(
          controller: _scroll,
          // Dragging the conversation puts the keyboard away (iOS habit).
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.symmetric(horizontal: metrics.gap, vertical: 12),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, index) => items[index],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ChatColors.card,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.isUser, required this.child});

  final bool isUser;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const round = Radius.circular(16);
    const tail = Radius.circular(4);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: isUser ? ChatColors.button : null,
        color: isUser ? null : ChatColors.card,
        border: isUser ? null : Border.all(color: ChatColors.line),
        borderRadius: BorderRadius.only(
          topLeft: isUser ? round : tail,
          topRight: round,
          bottomLeft: round,
          bottomRight: isUser ? tail : round,
        ),
      ),
      child: child,
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.metrics});

  final ChatMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final style = TextStyle(
      fontSize: metrics.text,
      height: 1.5,
      color: Colors.white,
    );
    return _ReplyLayout(
      metrics: metrics,
      children: [
        _Bubble(
          isUser: false,
          child: Text.rich(
            TextSpan(
              style: style,
              children: [
                TextSpan(text: '👋 ${t.chatWelcome}\n'),
                TextSpan(
                  text: t.chatHowHelp,
                  style: const TextStyle(color: ChatColors.soft),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The avatar, and beside it what the assistant says.
class _ReplyLayout extends StatelessWidget {
  const _ReplyLayout({required this.metrics, required this.children});

  final ChatMetrics metrics;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const ChatAvatar(size: 28),
      const SizedBox(width: 8),
      Flexible(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: metrics.maxBubble),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: children,
          ),
        ),
      ),
      const SizedBox(width: 24),
    ],
  );
}

class _MessageRow extends StatelessWidget {
  const _MessageRow({
    super.key,
    required this.message,
    required this.isLast,
    required this.controller,
    required this.metrics,
    required this.onOpenPage,
  });

  final ChatMessage message;
  final bool isLast;
  final ChatController controller;
  final ChatMetrics metrics;
  final ValueChanged<String> onOpenPage;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final small = TextStyle(fontSize: metrics.small, color: ChatColors.muted);
    final time = Text(
      TimeOfDay.fromDateTime(message.time).format(context),
      style: small,
    );
    final text = TextStyle(
      fontSize: metrics.text,
      height: 1.5,
      color: Colors.white,
    );
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: metrics.maxBubble),
          child: Padding(
            padding: const EdgeInsets.only(left: 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 4,
              children: [
                _Bubble(isUser: true, child: Text(message.text, style: text)),
                time,
              ],
            ),
          ),
        ),
      );
    }
    final isWriting = message.status == ChatMessageStatus.writing;
    if (isWriting && message.text.isEmpty) {
      return _ReplyLayout(
        metrics: metrics,
        children: const [_Bubble(isUser: false, child: _TypingDots())],
      );
    }
    final shown = message.text.isNotEmpty
        ? message.text
        : switch (message.status) {
            ChatMessageStatus.failed => chatErrorText(t, message.error),
            ChatMessageStatus.complete => t.chatNoReply,
            _ => '',
          };
    final note = switch (message.status) {
      ChatMessageStatus.stopped => t.chatStopped,
      ChatMessageStatus.interrupted => t.chatInterrupted,
      _ => null,
    };
    return _ReplyLayout(
      metrics: metrics,
      children: [
        if (shown.isNotEmpty)
          Semantics(
            // Read out once, when finished; not every piece of it.
            liveRegion: isLast && !isWriting,
            child: _Bubble(isUser: false, child: Text(shown, style: text)),
          ),
        if (note != null) Text(note, style: small),
        if (isLast && message.canRetry)
          FilledButton.tonal(
            style: FilledButton.styleFrom(
              backgroundColor: ChatColors.card,
              foregroundColor: Colors.white,
            ),
            onPressed: () => controller.retry(message),
            child: Text(t.tryAgain),
          ),
        if (isLast && message.status == ChatMessageStatus.complete)
          ChatReplyCard(
            intent: message.intent,
            metrics: metrics,
            onOpenPage: onOpenPage,
          ),
        if (!isWriting) time,
      ],
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.chatTyping,
    child: AnimatedBuilder(
      animation: _pulse,
      builder: (_, _) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          for (var dot = 0; dot < 3; dot++)
            Opacity(
              opacity: 0.3 + 0.7 * _wave(_pulse.value - dot / 6),
              child: const CircleAvatar(
                radius: 3.5,
                backgroundColor: ChatColors.muted,
              ),
            ),
        ],
      ),
    ),
  );

  /// Up and down once per cycle.
  static double _wave(double at) => 1 - ((at % 1) * 2 - 1).abs();
}
