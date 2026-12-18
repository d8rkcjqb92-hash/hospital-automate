import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/network/api_exception.dart';
import '../chat_controller.dart';
import '../data/chat_models.dart';
import 'chat_cards.dart';
import 'chat_history.dart';
import 'chat_messages.dart';
import 'chat_style.dart';

/// From this width the history stands beside the chat.
const _splitWidth = 680.0;

/// The shortest side of a window that is a tablet's, not a phone held sideways.
const _tabletShortestSide = 600.0;

/// Windows lower than this (a phone held sideways) give the chat all they have.
const _shortWindow = 500.0;

/// Opens the assistant: a sheet from the bottom on phones, a large
/// two-column window on tablets.
Future<void> showChatPanel(BuildContext context, ChatController controller) {
  // Where the chat's links lead; the panel itself sits above the router's pages.
  final router = GoRouter.of(context);
  final size = MediaQuery.sizeOf(context);
  final panel = ChatPanel(controller: controller, onGo: router.go);
  if (size.shortestSide >= _tabletShortestSide && size.width >= _splitWidth) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.l10n.chatClose,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 200),
      transitionBuilder: (_, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
      pageBuilder: (_, _, _) => _TabletWindow(child: panel),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    // Below the status bar and notch, also when the keyboard lifts it.
    useSafeArea: true,
    // The sheet draws its own handle.
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    builder: (_) => _PhoneSheet(child: panel),
  );
}

class _PhoneSheet extends StatelessWidget {
  const _PhoneSheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final available = media.size.height - keyboard - media.viewPadding.top - 16;
    final height = media.size.height < _shortWindow
        ? available
        : min(media.size.height * 0.85, available);
    return AnimatedPadding(
      duration: const Duration(milliseconds: 100),
      padding: EdgeInsets.only(bottom: keyboard),
      child: Container(
        height: height,
        // The system bar's strip keeps the sheet's colour.
        padding: EdgeInsets.only(bottom: media.padding.bottom),
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          gradient: ChatColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 10, bottom: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

/// Nearly the whole screen, above the keyboard. When an iPad window is made
/// narrow (Split View, Slide Over) the margins go and the panel folds into
/// one column by itself.
class _TabletWindow extends StatelessWidget {
  const _TabletWindow({required this.child});

  final Widget child;

  static const _maxSize = Size(1120, 920);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final isNarrow = media.size.width < _splitWidth;
    final margin = isNarrow
        ? 0.0
        : keyboard > 0
        ? 8.0
        : 24.0;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 100),
      padding: EdgeInsets.only(bottom: keyboard),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: SafeArea(
          bottom: keyboard == 0,
          child: Padding(
            padding: EdgeInsets.all(margin),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints.loose(_maxSize),
                child: Material(
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(isNarrow ? 0 : 20),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: ChatColors.background,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The chat itself: one column, or history and chat side by side when there
/// is room.
class ChatPanel extends StatefulWidget {
  const ChatPanel({super.key, required this.controller, required this.onGo});

  final ChatController controller;

  /// Opens a page of the app.
  final ValueChanged<String> onGo;

  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  late final _services = AppScope.read(context);
  late final _input = TextEditingController(text: widget.controller.draft);
  final _focus = FocusNode();
  final _historyKey = GlobalKey();
  final _listKey = GlobalKey();
  AssistantStatus? _status;
  AppLanguage? _statusLanguage;
  bool _isHistoryOpen = false;
  bool _isSupportOpen = false;

  @override
  void initState() {
    super.initState();
    _input.addListener(_keepDraft);
    _services.session.addListener(_onSession);
    _services.locale.addListener(_loadStatus);
    _loadStatus();
    widget.controller.restore();
  }

  @override
  void dispose() {
    _services.session.removeListener(_onSession);
    _services.locale.removeListener(_loadStatus);
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _keepDraft() => widget.controller.draft = _input.text;

  /// Signed out (or the session ended) while the chat was open.
  void _onSession() {
    if (mounted && !_services.session.state.isSignedIn) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _loadStatus() async {
    final language = _services.locale.language;
    if (language == _statusLanguage) return;
    _statusLanguage = language;
    AssistantStatus? status;
    try {
      status = await _services.chat.status(language);
    } on ApiException {
      // Unknown (offline, or an older server): no online mark, no notice.
    }
    if (mounted && language == _statusLanguage) {
      setState(() => _status = status);
    }
  }

  void _openPage(String path) {
    Navigator.of(context).pop();
    widget.onGo(path);
  }

  void _send() {
    final chat = widget.controller;
    if (_input.text.trim().isEmpty || chat.isBusy || chat.isOpening) return;
    HapticFeedback.lightImpact();
    chat.send(_input.text);
    _input.clear();
    // Submitting drops the focus; the next question is usually typed at once.
    _focus.requestFocus();
  }

  void _newChat() {
    widget.controller.newChat();
    setState(() {
      _isHistoryOpen = false;
      _isSupportOpen = false;
    });
  }

  List<String> _questions(AppLocalizations t) =>
      _services.session.state.isPatient
      ? [
          t.chatAskAppointments,
          t.chatAskDoctor,
          t.chatAskBill,
          t.chatAskBooking,
          t.chatAskDepartments,
        ]
      : [t.chatAskToday, t.chatAskDoctor, t.chatAskDepartments];

  @override
  // Buttons draw their ink on this Material, above the window's gradient.
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => LayoutBuilder(
        builder: (context, constraints) {
          final isSplit = constraints.maxWidth >= _splitWidth;
          final metrics = isSplit
              ? const ChatMetrics.tablet()
              : const ChatMetrics.phone();
          // Keys keep the search, scroll position and draft when the window
          // changes between one and two columns (rotation, Split View).
          final history = ChatHistory(
            key: _historyKey,
            controller: widget.controller,
            metrics: metrics,
            onOpened: () => setState(() => _isHistoryOpen = false),
          );
          if (!isSplit) {
            return Column(
              children: [
                _header(metrics, isSplit: false),
                const Divider(height: 1, color: ChatColors.line),
                if (_isHistoryOpen)
                  Expanded(child: history)
                else
                  ..._chat(metrics),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: (constraints.maxWidth * 0.32).clamp(240.0, 340.0),
                child: ColoredBox(
                  color: Colors.black12,
                  child: Column(
                    children: [
                      _HistoryHeader(onNew: _newChat),
                      Expanded(child: history),
                    ],
                  ),
                ),
              ),
              const VerticalDivider(width: 1, color: ChatColors.line),
              Expanded(
                child: Column(
                  children: [
                    _header(metrics, isSplit: true),
                    const Divider(height: 1, color: ChatColors.line),
                    ..._chat(metrics),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _header(ChatMetrics metrics, {required bool isSplit}) {
    final t = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              ChatAvatar(size: isSplit ? 44 : 38),
              // Only when the server has said the assistant is running.
              if (_status?.enabled ?? false)
                const Positioned(
                  key: Key('chat-online'),
                  right: -1,
                  bottom: -1,
                  child: CircleAvatar(
                    radius: 6,
                    backgroundColor: ChatColors.top,
                    child: CircleAvatar(
                      radius: 4,
                      backgroundColor: ChatColors.online,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hospital Automate AI',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: metrics.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  t.chatSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ChatColors.muted,
                    fontSize: metrics.small,
                  ),
                ),
              ],
            ),
          ),
          if (!isSplit) ...[
            _HeaderButton(
              icon: _isHistoryOpen
                  ? LucideIcons.messageSquare
                  : LucideIcons.history,
              label: _isHistoryOpen ? t.chatBack : t.chatHistory,
              onPressed: () => setState(() => _isHistoryOpen = !_isHistoryOpen),
            ),
            _HeaderButton(
              icon: LucideIcons.squarePen,
              label: t.chatNew,
              onPressed: _newChat,
            ),
          ],
          _HeaderButton(
            icon: LucideIcons.headset,
            label: t.chatHuman,
            onPressed: () => setState(() {
              _isSupportOpen = !_isSupportOpen;
              _isHistoryOpen = false;
            }),
          ),
          _HeaderButton(
            icon: LucideIcons.x,
            label: t.chatClose,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  List<Widget> _chat(ChatMetrics metrics) {
    final t = context.l10n;
    final status = _status;
    final isOff = status != null && !status.enabled;
    final disclaimer = status?.disclaimer ?? '';
    // With the keyboard open, the room goes to the conversation.
    final isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;
    return [
      if (_isSupportOpen)
        Padding(
          padding: EdgeInsets.fromLTRB(metrics.gap, 12, metrics.gap, 0),
          child: SupportCard(metrics: metrics),
        ),
      Expanded(
        child: ChatMessageList(
          key: _listKey,
          controller: widget.controller,
          metrics: metrics,
          questions: _questions(t),
          onOpenPage: _openPage,
          notice: isOff ? t.chatOff : null,
        ),
      ),
      if (disclaimer.isNotEmpty && !isTyping)
        Padding(
          padding: EdgeInsets.fromLTRB(metrics.gap, 4, metrics.gap, 6),
          child: Text(
            disclaimer,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ChatColors.muted,
              fontSize: metrics.small,
              height: 1.3,
            ),
          ),
        ),
      const Divider(height: 1, color: ChatColors.line),
      _composer(metrics, isOff: isOff),
    ];
  }

  Widget _composer(ChatMetrics metrics, {required bool isOff}) {
    final t = context.l10n;
    final chat = widget.controller;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _input,
              focusNode: _focus,
              enabled: !isOff,
              minLines: 1,
              maxLines: 4,
              // The keyboard's main key sends, also on an iPad's own keyboard.
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.send,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [LengthLimitingTextInputFormatter(_maxQuestion)],
              onSubmitted: (_) => _send(),
              style: TextStyle(color: Colors.white, fontSize: metrics.text),
              decoration: chatFieldDecoration(hint: t.chatHint),
            ),
          ),
          const SizedBox(width: 8),
          if (chat.isBusy)
            _RoundButton(
              icon: LucideIcons.square,
              label: t.chatStop,
              onPressed: chat.phase == ChatPhase.stopping ? null : chat.stop,
            )
          else
            ValueListenableBuilder(
              valueListenable: _input,
              builder: (_, value, _) => _RoundButton(
                icon: Icons.send_rounded,
                label: t.chatSend,
                onPressed: value.text.trim().isEmpty || isOff || chat.isOpening
                    ? null
                    : _send,
              ),
            ),
        ],
      ),
    );
  }

  /// The server's limit on one question.
  static const _maxQuestion = 2000;
}

class _HistoryHeader extends StatelessWidget {
  const _HistoryHeader({required this.onNew});

  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              t.chatHistory,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _HeaderButton(
            icon: LucideIcons.squarePen,
            label: t.chatNew,
            onPressed: onNew,
          ),
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    icon: Icon(icon, size: 20),
    color: ChatColors.muted,
    tooltip: label,
    visualDensity: VisualDensity.compact,
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? 0.4 : 1,
    child: Ink(
      decoration: const ShapeDecoration(
        gradient: ChatColors.button,
        shape: CircleBorder(),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        color: Colors.white,
        disabledColor: Colors.white,
        tooltip: label,
      ),
    ),
  );
}
