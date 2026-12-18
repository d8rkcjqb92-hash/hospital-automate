import 'package:flutter/material.dart';

import '../chatbot_avatar.dart';

/// The assistant's dark teal look, the same as the web chat window.
abstract final class ChatColors {
  static const top = Color(0xFF154A53);
  static const bottom = Color(0xFF0B272D);
  static const outline = Color(0xFF155964);
  static const accent = Color(0xFF258893);
  static const accentDark = Color(0xFF186D79);
  static const muted = Color(0xFF7EC4CA);
  static const soft = Color(0xFFAFDDE0);
  static const line = Color(0x26AFDDE0);
  static const card = Color(0x1AFFFFFF);
  static const online = Color(0xFF2F9A5C);

  static const background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [top, bottom],
  );
  static const button = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, accentDark],
  );
}

/// Sizes for a phone or a tablet. A tablet is read from further away.
@immutable
class ChatMetrics {
  const ChatMetrics.phone() : text = 14, small = 11, gap = 16, maxBubble = 560;
  const ChatMetrics.tablet() : text = 16, small = 13, gap = 24, maxBubble = 620;

  final double text;
  final double small;

  /// Space at the sides of the conversation.
  final double gap;
  final double maxBubble;
}

/// The robot in its round teal badge.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      gradient: ChatColors.button,
      shape: BoxShape.circle,
    ),
    child: Center(child: ChatbotRobotIcon(size: size * 0.64)),
  );
}

/// A tappable question: the quick questions and the follow-ups.
class ChatChips extends StatelessWidget {
  const ChatChips({
    super.key,
    required this.questions,
    required this.onAsk,
    required this.metrics,
    this.label,
  });

  final List<String> questions;
  final ValueChanged<String> onAsk;
  final ChatMetrics metrics;
  final String? label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label != null) ...[
        Text(
          label!,
          style: TextStyle(
            color: ChatColors.muted,
            fontSize: metrics.small,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
      ],
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final question in questions)
            Material(
              color: ChatColors.card,
              shape: const StadiumBorder(
                side: BorderSide(color: ChatColors.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onAsk(question),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Text(
                    question,
                    style: TextStyle(
                      fontSize: metrics.text - 1,
                      fontWeight: FontWeight.w500,
                      color: ChatColors.soft,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

/// The rounded dark text fields: the question, the search and a chat's name.
InputDecoration chatFieldDecoration({required String hint, IconData? icon}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    isDense: true,
    hintText: hint,
    hintStyle: TextStyle(color: ChatColors.muted.withValues(alpha: 0.8)),
    filled: true,
    fillColor: ChatColors.card,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    prefixIcon: icon == null
        ? null
        : Icon(icon, size: 18, color: ChatColors.muted),
    border: border(ChatColors.outline),
    enabledBorder: border(ChatColors.outline),
    focusedBorder: border(ChatColors.accent, 1.5),
  );
}
