import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'chatbot_avatar.dart';

// ─── model ───────────────────────────────────────────────────────────────────

enum _Role { user, assistant }

class _ChatMessage {
  _ChatMessage({required this.role, required this.text, required this.time});
  final _Role role;
  final String text;
  final DateTime time;
}

// ─── constants ───────────────────────────────────────────────────────────────

const _kBrand950 = Color(0xFF0B272D);
const _kBrand800 = Color(0xFF154A53);
const _kBrand700 = Color(0xFF155964);
const _kBrand600 = Color(0xFF186D79);
const _kBrand500 = Color(0xFF258893);
const _kBrand300 = Color(0xFF7EC4CA);
const _kOnline = Color(0xFF2F9A5C);

const _kSuggestions = [
  'Show my upcoming appointments.',
  'Find an available doctor.',
  'What is my current billing status?',
  'How can I book an appointment?',
  'What departments are available?',
];

const _kNetworkError =
    'I\'m having trouble connecting right now. Please check your connection and try again.';

// ─── ChatbotSheet ─────────────────────────────────────────────────────────────

/// Full chat panel rendered inside a modal bottom sheet.
/// Opened by [ChatbotFab]. Sends messages to POST /api/chatbot/chat/.
class ChatbotSheet extends StatefulWidget {
  const ChatbotSheet({super.key});

  @override
  State<ChatbotSheet> createState() => _ChatbotSheetState();
}

class _ChatbotSheetState extends State<ChatbotSheet> {
  final _messages = <_ChatMessage>[];
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _showSuggestions = true;
  bool _isLoading = false;
  String? _conversationId;

  late final Dio _dio;

  @override
  void initState() {
    super.initState();
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _dio.close();
    super.dispose();
  }

  Future<int?> _getHospitalId() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('selectedHospital');
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      final id = decoded is Map ? decoded['id'] : decoded;
      return id != null ? int.tryParse(id.toString()) : null;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    // Falls back to the standard API base used elsewhere in the app.
    return prefs.getString('apiBaseUrl') ?? 'http://10.0.2.2:8000/api';
  }

  void _addUserMessage(String text) {
    setState(() {
      _messages.add(
        _ChatMessage(role: _Role.user, text: text, time: DateTime.now()),
      );
      _showSuggestions = false;
    });
    _scrollToBottom();
  }

  void _addAssistantMessage(String text) {
    if (!mounted) return;
    setState(() {
      _messages.add(
        _ChatMessage(role: _Role.assistant, text: text, time: DateTime.now()),
      );
    });
    _scrollToBottom();
  }

  Future<void> _sendToApi(String text) async {
    setState(() => _isLoading = true);
    try {
      final hospitalId = await _getHospitalId();
      final baseUrl = await _getBaseUrl();
      final body = <String, dynamic>{'message': text};
      if (hospitalId != null) body['hospital_id'] = hospitalId;
      if (_conversationId != null) body['conversation_id'] = _conversationId;

      final response = await _dio.post(
        '$baseUrl/chatbot/chat/',
        data: body,
        options: Options(extra: {'withCredentials': true}),
      );

      final data = response.data as Map<String, dynamic>;
      final convId = data['conversation_id'] as String?;
      if (convId != null && _conversationId == null) {
        _conversationId = convId;
      }
      _addAssistantMessage(
        (data['reply'] as String?) ?? 'Sorry, I could not generate a response.',
      );
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 401 || statusCode == 403) {
        _addAssistantMessage('Please sign in to use the AI assistant.');
      } else {
        _addAssistantMessage(_kNetworkError);
      }
    } catch (_) {
      _addAssistantMessage(_kNetworkError);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSuggestion(String text) {
    _addUserMessage(text);
    _sendToApi(text);
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;
    _controller.clear();
    _addUserMessage(text);
    _sendToApi(text);
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    // 72 % of screen height, capped at 640 dp — leaves room on tablets.
    final sheetHeight = (mq.size.height * 0.72).clamp(0.0, 640.0);

    return SafeArea(
      top: false,
      child: Container(
        height: sheetHeight,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_kBrand800, _kBrand950],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(
            top: BorderSide(color: Color(0x26AFDDE0)),
            left: BorderSide(color: Color(0x26AFDDE0)),
            right: BorderSide(color: Color(0x26AFDDE0)),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHandle(),
            _buildHeader(context),
            const Divider(color: Color(0x1AAFDDE0), height: 1),
            Expanded(child: _buildMessageList()),
            if (_showSuggestions) _buildSuggestions(),
            const Divider(color: Color(0x1AAFDDE0), height: 1),
            _buildInputRow(mq),
          ],
        ),
      ),
    );
  }

  // ── Drag handle ──────────────────────────────────────────────────────────

  Widget _buildHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.only(top: 10, bottom: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  // ── Header ───────────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 12, 12),
      child: Row(
        children: [
          // Avatar with online indicator
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_kBrand500, _kBrand600],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Center(child: ChatbotRobotIcon(size: 28)),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _kOnline,
                    shape: BoxShape.circle,
                    border: Border.all(color: _kBrand800, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hospital Automate AI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Your Hospital Assistant',
                  style: TextStyle(
                    color: _kBrand300.withValues(alpha: 0.85),
                    fontSize: 11,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
            icon: const Icon(Icons.close_rounded, size: 20),
            color: _kBrand300,
            tooltip: 'Close chat',
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  // ── Message list ─────────────────────────────────────────────────────────

  Widget _buildMessageList() {
    // Welcome bubble is always index 0; real messages follow.
    // Loading indicator is appended when _isLoading is true.
    final extra = _isLoading ? 1 : 0;
    final itemCount = _messages.length + 1 + extra;
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: itemCount,
      separatorBuilder: (context, i) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        if (index == 0) return const _WelcomeBubble();
        final msgIndex = index - 1;
        if (msgIndex < _messages.length) {
          return _MessageBubble(message: _messages[msgIndex]);
        }
        // Loading dots
        return const _TypingIndicator();
      },
    );
  }

  // ── Suggestions ──────────────────────────────────────────────────────────

  Widget _buildSuggestions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'QUICK QUESTIONS',
            style: TextStyle(
              color: _kBrand300.withValues(alpha: 0.6),
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _kSuggestions
                .map(
                  (s) => _SuggestionChip(
                    text: s,
                    onTap: () => _handleSuggestion(s),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  // ── Input row ────────────────────────────────────────────────────────────

  Widget _buildInputRow(MediaQueryData mq) {
    // Extra bottom padding when soft keyboard is open (keyboard-aware layout).
    final bottomInset = mq.viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottomInset),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              onSubmitted: (_) => _handleSend(),
              textInputAction: TextInputAction.send,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Ask anything about your hospital…',
                hintStyle: TextStyle(
                  color: _kBrand300.withValues(alpha: 0.5),
                  fontSize: 13,
                ),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.10),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(
                    color: _kBrand700.withValues(alpha: 0.5),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(
                    color: _kBrand700.withValues(alpha: 0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: _kBrand500, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _SendButton(onPressed: _isLoading ? null : _handleSend),
        ],
      ),
    );
  }
}

// ─── _WelcomeBubble ───────────────────────────────────────────────────────────

class _WelcomeBubble extends StatelessWidget {
  const _WelcomeBubble();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SmallAvatar(),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              border: Border.all(color: const Color(0x1FAFDDE0)),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Colors.white,
                ),
                children: [
                  const TextSpan(text: '👋 Hello! Welcome to '),
                  const TextSpan(
                    text: 'Hospital Automate',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: '.\n'),
                  TextSpan(
                    text: 'How can I help you today?',
                    style: TextStyle(
                      color: const Color(0xFFAFDDE0).withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── _MessageBubble ───────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == _Role.user;
    final timeStr =
        '${message.time.hour.toString().padLeft(2, '0')}:${message.time.minute.toString().padLeft(2, '0')}';

    return Row(
      mainAxisAlignment: isUser
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isUser) ...[const _SmallAvatar(), const SizedBox(width: 8)],
        Flexible(
          child: Column(
            crossAxisAlignment: isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: isUser
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_kBrand500, _kBrand600],
                        )
                      : null,
                  color: isUser ? null : Colors.white.withValues(alpha: 0.10),
                  border: isUser
                      ? null
                      : Border.all(color: const Color(0x1FAFDDE0)),
                  borderRadius: isUser
                      ? const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                          bottomRight: Radius.circular(4),
                        )
                      : const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                          bottomRight: Radius.circular(16),
                        ),
                ),
                child: Text(
                  message.text,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                timeStr,
                style: TextStyle(
                  fontSize: 10,
                  color: const Color(0xFF7EC4CA).withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── _SmallAvatar ─────────────────────────────────────────────────────────────

class _SmallAvatar extends StatelessWidget {
  const _SmallAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_kBrand500, _kBrand600],
        ),
        shape: BoxShape.circle,
      ),
      child: const Center(child: ChatbotRobotIcon(size: 18)),
    );
  }
}

// ─── _SuggestionChip ─────────────────────────────────────────────────────────

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({required this.text, required this.onTap});
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          border: Border.all(color: const Color(0x26AFDDE0)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: const Color(0xFFAFDDE0).withValues(alpha: 0.9),
          ),
        ),
      ),
    );
  }
}

// ─── _TypingIndicator ─────────────────────────────────────────────────────────

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SmallAvatar(),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            border: Border.all(color: const Color(0x1FAFDDE0)),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              3,
              (i) => Padding(
                padding: EdgeInsets.only(right: i < 2 ? 4 : 0),
                child: _Dot(delay: Duration(milliseconds: i * 200)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatefulWidget {
  const _Dot({required this.delay});
  final Duration delay;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(color: _kBrand300, shape: BoxShape.circle),
      ),
    );
  }
}

// ─── _SendButton ─────────────────────────────────────────────────────────────

class _SendButton extends StatelessWidget {
  const _SendButton({required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return GestureDetector(
      onTap: enabled
          ? () {
              HapticFeedback.lightImpact();
              onPressed!();
            }
          : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.4,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_kBrand500, _kBrand600],
            ),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
        ),
      ),
    );
  }
}
