import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// `.hms-input` with a search icon: raised teal with light text, as on the
/// web. Every page is teal now, so there is no white variant.
class HmsSearchField extends StatelessWidget {
  const HmsSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.semanticLabel,
    this.autofocus = false,
    this.onSubmitted,
  });

  final String hint;
  final String? semanticLabel;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    const hintColor = AppColors.onCardMuted;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: AppRadii.input,
      borderSide: BorderSide(color: color),
    );
    return Semantics(
      label: semanticLabel,
      textField: true,
      child: TextField(
        autofocus: autofocus,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        cursorColor: AppColors.onCard,
        style: AppTypography.body(color: AppColors.onCard),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTypography.body(color: hintColor),
          filled: true,
          fillColor: AppColors.cardRaised,
          prefixIcon: const Icon(
            LucideIcons.search,
            size: 16,
            color: hintColor,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 36),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.x3,
            vertical: 12,
          ),
          border: border(AppColors.onCardLineStrong),
          enabledBorder: border(AppColors.onCardLineStrong),
          focusedBorder: border(AppColors.brand300),
        ),
      ),
    );
  }
}
