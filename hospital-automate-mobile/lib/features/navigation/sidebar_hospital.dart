import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/localization/l10n.dart';
import '../../core/security/session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import 'header_dialogs.dart';

/// The hospital in the patient sidebar (PatientLayout.jsx): a picker when the
/// patient is registered at several, otherwise just the name.
class SidebarHospital extends StatelessWidget {
  const SidebarHospital({
    super.key,
    required this.session,
    required this.onSelect,
  });

  final SessionState session;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final name = session.activeHospital?.name;
    final Widget content;
    if (session.hospitals.length > 1) {
      content = _HospitalSelect(
        session: session,
        name: name ?? context.l10n.selectHospitalTitle,
        onSelect: onSelect,
      );
    } else if (name != null) {
      content = _HospitalName(name: name);
    } else {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.x4),
      child: content,
    );
  }
}

class _HospitalName extends StatelessWidget {
  const _HospitalName({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x3,
        vertical: AppSpacing.x2,
      ),
      decoration: BoxDecoration(
        color: AppColors.sidebarHospitalFill,
        borderRadius: AppRadii.button,
        border: Border.all(
          color: AppColors.sidebarHospitalRing,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      child: Text(
        '🏥 $name',
        semanticsLabel: name,
        style: AppTypography.small(
          weight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _HospitalSelect extends StatelessWidget {
  const _HospitalSelect({
    required this.session,
    required this.name,
    required this.onSelect,
  });

  final SessionState session;
  final String name;
  final ValueChanged<int> onSelect;

  Future<void> _pick(BuildContext context) async {
    final id = await showHospitalPicker(context, session);
    if (id != null) onSelect(id);
  }

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.selectHospitalTitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: AppTypography.small(
              weight: FontWeight.w500,
              color: AppColors.sidebarCloseIcon,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.x1_5),
        Semantics(
          button: true,
          label: '$label: $name',
          excludeSemantics: true,
          onTap: () => _pick(context),
          child: Material(
            color: AppColors.surface,
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadii.input,
              side: BorderSide(color: AppColors.lineStrong),
            ),
            child: InkWell(
              onTap: () => _pick(context),
              borderRadius: AppRadii.input,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.control,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x3,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body(color: AppColors.ink900),
                        ),
                      ),
                      const Icon(
                        LucideIcons.chevronDown,
                        size: 16,
                        color: AppColors.ink900,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
