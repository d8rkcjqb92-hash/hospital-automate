import 'package:flutter/material.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import 'chatbot_avatar.dart';
import 'chat_controller.dart';
import 'ui/chat_panel.dart';

/// Floating action button that opens the Hospital Automate AI chatbot panel.
///
/// `AppShell` shows it on every page of a signed-in person.
/// Scaffold positions it above the system navigation bar automatically.
class ChatbotFab extends StatelessWidget {
  const ChatbotFab({super.key, required this.controller});

  /// The conversation, kept by the shell while the panel is closed.
  final ChatController controller;

  @override
  Widget build(BuildContext context) => FloatingActionButton(
    heroTag: 'hms_chatbot_fab',
    onPressed: () => showChatPanel(context, controller),
    backgroundColor: AppColors.brand600,
    foregroundColor: AppColors.onCard,
    tooltip: context.l10n.chatOpen,
    shape: const CircleBorder(),
    child: const ChatbotRobotIcon(size: 28),
  );
}
