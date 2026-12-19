import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'chatbot_avatar.dart';
import 'chatbot_sheet.dart';

/// Floating action button that opens the Hospital Automate AI chatbot panel.
///
/// Drop this widget into any Scaffold's [floatingActionButton] slot.
/// Scaffold positions it above the system navigation bar automatically.
class ChatbotFab extends StatelessWidget {
  const ChatbotFab({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        FloatingActionButton(
          heroTag: 'hms_chatbot_fab',
          onPressed: () => _openChatbot(context),
          backgroundColor: AppColors.brand600,
          foregroundColor: AppColors.onCard,
          tooltip: 'Hospital Automate AI Assistant',
          shape: const CircleBorder(),
          child: const ChatbotRobotIcon(size: 28),
        ),
        // Online indicator dot
        Positioned(
          top: 2,
          right: 2,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: const Color(0xFF2F9A5C),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.brand600, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  void _openChatbot(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ChatbotSheet(),
    );
  }
}
