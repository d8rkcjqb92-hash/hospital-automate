import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../chat_controller.dart';
import '../data/chat_models.dart';
import 'chat_messages.dart' show chatErrorText;
import 'chat_style.dart';

/// The person's own conversations at this hospital, newest first.
class ChatHistory extends StatefulWidget {
  const ChatHistory({
    super.key,
    required this.controller,
    required this.metrics,
    required this.onOpened,
  });

  final ChatController controller;
  final ChatMetrics metrics;

  /// A conversation was chosen (a phone then shows it instead of the list).
  final VoidCallback onOpened;

  @override
  State<ChatHistory> createState() => _ChatHistoryState();
}

class _ChatHistoryState extends State<ChatHistory> {
  static const _searchDelay = Duration(milliseconds: 300);

  final _search = TextEditingController();
  Timer? _searchTimer;
  List<ConversationSummary>? _items;
  Object? _error;
  bool _hasMore = false;
  int _page = 1;
  int _request = 0;
  late (String?, bool) _seen = _chatState;

  /// Changes when a reply finishes or another conversation is open.
  (String?, bool) get _chatState =>
      (widget.controller.conversationId, widget.controller.isBusy);

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChat);
    _load();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChat);
    _searchTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onChat() {
    if (_chatState == _seen) return;
    _seen = _chatState;
    // So a new conversation appears, and a continued one moves up.
    if (!widget.controller.isBusy) _load();
    setState(() {});
  }

  void _onSearch(String _) {
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDelay, _load);
  }

  Future<void> _load({int page = 1}) async {
    final request = ++_request;
    final chat = AppScope.read(context).chat;
    try {
      final found = await chat.conversations(
        search: _search.text.trim(),
        page: page,
      );
      if (!mounted || request != _request) return;
      setState(() {
        _items = page == 1 ? found.items : [...?_items, ...found.items];
        _hasMore = found.hasMore;
        _page = page;
        _error = null;
      });
    } on Exception catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _items ??= const [];
        _error = error;
      });
    }
  }

  void _open(ConversationSummary item) {
    if (item.id != widget.controller.conversationId) {
      widget.controller.open(item.id);
    }
    widget.onOpened();
  }

  void _renamed(ConversationSummary renamed) => setState(
    () => _items = [
      for (final item in _items!) item.id == renamed.id ? renamed : item,
    ],
  );

  void _deleted(String id) {
    setState(
      () => _items = [
        for (final item in _items!)
          if (item.id != id) item,
      ],
    );
    if (id == widget.controller.conversationId) widget.controller.newChat();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final items = _items;
    final hint = TextStyle(
      color: ChatColors.muted,
      fontSize: widget.metrics.text - 1,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: TextField(
            controller: _search,
            onChanged: _onSearch,
            textInputAction: TextInputAction.search,
            style: TextStyle(
              color: Colors.white,
              fontSize: widget.metrics.text,
            ),
            decoration: chatFieldDecoration(
              hint: t.chatSearch,
              icon: LucideIcons.search,
            ),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              chatErrorText(t, _error),
              style: hint.copyWith(color: Colors.white),
            ),
          ),
        Expanded(
          child: items == null
              ? const Center(
                  child: CircularProgressIndicator(color: ChatColors.muted),
                )
              : items.isEmpty && _error == null
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _search.text.trim().isEmpty
                        ? t.chatNoHistory
                        : t.chatNoMatch,
                    style: hint,
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                  children: [
                    for (final item in items)
                      _ConversationRow(
                        key: ValueKey(item.id),
                        item: item,
                        metrics: widget.metrics,
                        isOpen: item.id == widget.controller.conversationId,
                        onOpen: () => _open(item),
                        onRenamed: _renamed,
                        onDeleted: () => _deleted(item.id),
                      ),
                    if (_hasMore)
                      TextButton(
                        onPressed: () => _load(page: _page + 1),
                        child: Text(
                          t.chatMore,
                          style: const TextStyle(color: ChatColors.soft),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

enum _RowMode { view, rename, delete }

class _ConversationRow extends StatefulWidget {
  const _ConversationRow({
    super.key,
    required this.item,
    required this.metrics,
    required this.isOpen,
    required this.onOpen,
    required this.onRenamed,
    required this.onDeleted,
  });

  final ConversationSummary item;
  final ChatMetrics metrics;
  final bool isOpen;
  final VoidCallback onOpen;
  final ValueChanged<ConversationSummary> onRenamed;
  final VoidCallback onDeleted;

  @override
  State<_ConversationRow> createState() => _ConversationRowState();
}

class _ConversationRowState extends State<_ConversationRow> {
  static const _titleLimit = 120;

  late final _title = TextEditingController(text: widget.item.title);
  _RowMode _mode = _RowMode.view;
  Object? _error;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _rename() async {
    final title = _title.text.trim();
    if (title.isEmpty || title == widget.item.title) {
      setState(() => _mode = _RowMode.view);
      return;
    }
    await _run(() async {
      final renamed = await AppScope.read(context).chat
          .rename(widget.item.id, title);
      if (mounted) widget.onRenamed(renamed);
    });
  }

  Future<void> _delete() => _run(() async {
    await AppScope.read(context).chat.delete(widget.item.id);
    if (mounted) widget.onDeleted();
  });

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _error = null);
    try {
      await action();
      if (mounted) setState(() => _mode = _RowMode.view);
    } on Exception catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final metrics = widget.metrics;
    final item = widget.item;
    final small = TextStyle(fontSize: metrics.small, color: ChatColors.muted);
    return Material(
      color: widget.isOpen ? const Color(0x2BFFFFFF) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_mode == _RowMode.rename)
            Padding(
              padding: const EdgeInsets.all(6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _title,
                      autofocus: true,
                      maxLength: _titleLimit,
                      onSubmitted: (_) => _rename(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: metrics.text,
                      ),
                      decoration: chatFieldDecoration(hint: t.chatName)
                          .copyWith(counterText: ''),
                    ),
                  ),
                  IconButton(
                    onPressed: _rename,
                    icon: const Icon(LucideIcons.check, size: 18),
                    color: Colors.white,
                    tooltip: t.chatSaveName,
                  ),
                ],
              ),
            )
          else
            Semantics(
              selected: widget.isOpen,
              child: InkWell(
                onTap: widget.onOpen,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title.isEmpty ? t.chatNew : item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: metrics.text - 1,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                [
                                  DateFormat.MMMd(t.localeName)
                                      .format(item.updatedAt),
                                  if (item.lastMessage.isNotEmpty)
                                    item.lastMessage.replaceAll('\n', ' '),
                                ].join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: small,
                              ),
                            ],
                          ),
                        ),
                      ),
                      PopupMenuButton<_RowMode>(
                        icon: const Icon(
                          LucideIcons.ellipsisVertical,
                          size: 18,
                          color: ChatColors.muted,
                        ),
                        onSelected: (mode) => setState(() {
                          _title.text = item.title;
                          _error = null;
                          _mode = mode;
                        }),
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: _RowMode.rename,
                            child: Text(t.chatRename),
                          ),
                          PopupMenuItem(
                            value: _RowMode.delete,
                            child: Text(t.chatDelete),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (_mode == _RowMode.delete)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 6, 6),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                children: [
                  Text(
                    t.chatDeleteAsk,
                    style: small.copyWith(color: Colors.white),
                  ),
                  TextButton(
                    onPressed: _delete,
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFB91C1C),
                      foregroundColor: Colors.white,
                    ),
                    child: Text(t.chatDeleteYes),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _mode = _RowMode.view),
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    child: Text(t.chatKeep),
                  ),
                ],
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
              child: Text(
                chatErrorText(t, _error),
                style: small.copyWith(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
