import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/localization/l10n.dart';
import '../../core/security/session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../admin/data/role_catalog.dart';
import '../dashboard/role_homes.dart';

/// RoleFooter (Sidebar.jsx): the role and what it covers, or a sign-in link
/// for visitors.
class SidebarFooter extends StatelessWidget {
  const SidebarFooter({
    super.key,
    required this.session,
    required this.collapsed,
    required this.onSignIn,
  });

  final SessionState session;
  final bool collapsed;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    if (!session.isSignedIn) {
      return _GuestFooter(collapsed: collapsed, onSignIn: onSignIn);
    }
    return _RoleFooter(session: session, collapsed: collapsed);
  }
}

const _topEdge = BoxDecoration(
  border: Border(top: BorderSide(color: AppColors.sidebarDivider)),
);

class _GuestFooter extends StatelessWidget {
  const _GuestFooter({required this.collapsed, required this.onSignIn});

  final bool collapsed;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final text = context.l10n.notSignedInSignIn;
    final link = Semantics(
      button: true,
      label: text,
      excludeSemantics: true,
      onTap: onSignIn,
      child: InkWell(
        onTap: onSignIn,
        borderRadius: AppRadii.button,
        hoverColor: AppColors.sidebarHover,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.x2,
            vertical: AppSpacing.x1_5,
          ),
          child: Row(
            mainAxisSize: collapsed ? MainAxisSize.min : MainAxisSize.max,
            children: [
              Icon(
                LucideIcons.logIn,
                size: collapsed ? 24 : 15,
                color: AppColors.sidebarText,
              ),
              if (!collapsed) ...[
                const SizedBox(width: AppSpacing.x2),
                Flexible(child: Text(text, style: _footerStyle)),
              ],
            ],
          ),
        ),
      ),
    );
    if (collapsed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.x4),
        child: Center(
          child: Tooltip(message: text, child: link),
        ),
      );
    }
    return Container(decoration: _topEdge, padding: _padding, child: link);
  }
}

class _RoleFooter extends StatelessWidget {
  const _RoleFooter({required this.session, required this.collapsed});

  final SessionState session;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = session.activeRole;
    final text = l10n.signedInAs(
      role == null ? session.user!.displayName : roleLabel(l10n, role),
    );
    if (collapsed) {
      return Container(
        decoration: _topEdge,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.x3),
        child: Center(
          child: Tooltip(message: text, child: const _OnlineDot(size: 8)),
        ),
      );
    }
    final description = _roleDescription(l10n, role);
    return Container(
      decoration: _topEdge,
      padding: _padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _OnlineDot(size: 6),
              const SizedBox(width: AppSpacing.x2),
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _footerStyle,
                ),
              ),
            ],
          ),
          if (description != null)
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.x3_5,
                top: AppSpacing.x0_5,
              ),
              child: Text(
                description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.style(
                  11,
                  height: 16.5,
                  color: AppColors.sidebarFooterNote,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

String? _roleDescription(AppLocalizations l10n, String? role) {
  for (final builtIn in builtInStaffRoles) {
    if (builtIn.name == role) return builtIn.description(l10n);
  }
  return null;
}

const _padding = EdgeInsets.symmetric(
  horizontal: AppSpacing.x4,
  vertical: AppSpacing.x3,
);

final _footerStyle = AppTypography.caption(
  weight: FontWeight.w500,
  color: AppColors.sidebarText,
);

class _OnlineDot extends StatelessWidget {
  const _OnlineDot({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.green500,
        shape: BoxShape.circle,
      ),
    );
  }
}
