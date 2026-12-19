import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/localization/l10n.dart';
import '../../core/security/session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import 'brand_mark.dart';
import 'nav_config.dart';
import 'sidebar_footer.dart';
import 'sidebar_hospital.dart';
import 'sidebar_nav.dart';

/// Sidebar.jsx and the patient portal's sidebar (PatientLayout.jsx): brand
/// row, navigation and, for staff and visitors, the sign-in footer. Used as
/// the phone drawer, the tablet rail and the wide sidebar.
class Sidebar extends StatelessWidget {
  const Sidebar({
    super.key,
    required this.groups,
    required this.location,
    required this.session,
    required this.onNavigate,
    required this.onSignIn,
    required this.onSelectHospital,
    this.collapsed = false,
    this.onToggleCollapsed,
    this.onClose,
  });

  final List<NavGroup> groups;
  final String location;
  final SessionState session;
  final ValueChanged<NavItem> onNavigate;
  final VoidCallback onSignIn;
  final ValueChanged<int> onSelectHospital;
  final bool collapsed;

  /// Collapse to the icon rail and back. Null for the patient portal, whose
  /// wide sidebar does not collapse.
  final VoidCallback? onToggleCollapsed;

  /// Shown in the drawer: close it.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: AppColors.sidebarGradient,
        ),
        border: onClose == null
            ? const Border(right: BorderSide(color: AppColors.sidebarEdge))
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          right: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(),
              Expanded(
                child: Semantics(
                  label: context.l10n.navMain,
                  container: true,
                  child: SidebarNav(
                    groups: groups,
                    location: location,
                    collapsed: collapsed,
                    roomy: session.isPatient,
                    onNavigate: onNavigate,
                  ),
                ),
              ),
              if (!session.isPatient)
                SidebarFooter(
                  session: session,
                  collapsed: collapsed,
                  onSignIn: onSignIn,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    if (collapsed) return _RailLogo(onTap: onToggleCollapsed);
    if (session.isPatient) {
      return _PatientHeader(
        session: session,
        onSelectHospital: onSelectHospital,
        onClose: onClose,
      );
    }
    return _BrandRow(onToggleCollapsed: onToggleCollapsed, onClose: onClose);
  }
}

/// In the rail the logo itself opens the sidebar.
class _RailLogo extends StatelessWidget {
  const _RailLogo({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const logo = BrandMark(compact: true, large: true);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.x4, bottom: AppSpacing.x2),
      child: Center(
        child: onTap == null
            ? logo
            : Tooltip(
                message: context.l10n.expandSidebar,
                child: Semantics(
                  button: true,
                  child: InkWell(
                    onTap: onTap,
                    borderRadius: AppRadii.card,
                    child: logo,
                  ),
                ),
              ),
      ),
    );
  }
}

class _BrandRow extends StatelessWidget {
  const _BrandRow({this.onToggleCollapsed, this.onClose});

  final VoidCallback? onToggleCollapsed;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      // Grows with large text.
      constraints: const BoxConstraints(minHeight: AppDimensions.headerHeight),
      padding: EdgeInsets.only(
        left: AppSpacing.x4,
        right: onClose == null ? AppSpacing.x4 : _closeButtonInset,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.sidebarDivider)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Flexible(child: BrandMark()),
          if (onClose != null)
            _CloseButton(onTap: onClose!, iconSize: 20)
          else if (onToggleCollapsed != null)
            IconButton(
              onPressed: onToggleCollapsed,
              tooltip: l10n.collapseSidebar,
              icon: const Icon(
                LucideIcons.panelLeftClose,
                size: 18,
                color: AppColors.sidebarCollapseIcon,
              ),
              style: _iconButtonStyle(30)
                  .copyWith(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            ),
        ],
      ),
    );
  }

  /// The button is drawn 36 px wide, 16 px from the edge, inside a 48 px
  /// touch target.
  static const _closeButtonInset =
      AppSpacing.x4 - (AppDimensions.touchTarget - 36) / 2;
}

/// The patient portal's header: brand, then the hospital.
class _PatientHeader extends StatelessWidget {
  const _PatientHeader({
    required this.session,
    required this.onSelectHospital,
    this.onClose,
  });

  final SessionState session;
  final ValueChanged<int> onSelectHospital;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.sidebarDivider)),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.x5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  // Keeps the name clear of the close button.
                  padding: EdgeInsets.only(
                    right: onClose == null ? 0 : AppSpacing.x8,
                  ),
                  child: const BrandMark(),
                ),
                SidebarHospital(session: session, onSelect: onSelectHospital),
              ],
            ),
          ),
          if (onClose != null)
            // Drawn 34 px at `right-3 top-4`, inside a 48 px touch target.
            Positioned(
              top: AppSpacing.x4 - (AppDimensions.touchTarget - 34) / 2,
              right: AppSpacing.x3 - (AppDimensions.touchTarget - 34) / 2,
              child: _CloseButton(onTap: onClose!, iconSize: 18),
            ),
        ],
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap, required this.iconSize});

  final VoidCallback onTap;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: context.l10n.closeNavigation,
      icon: Icon(
        LucideIcons.x,
        size: iconSize,
        color: AppColors.sidebarCloseIcon,
      ),
      style: _iconButtonStyle(iconSize + AppSpacing.x4)
          .copyWith(tapTargetSize: MaterialTapTargetSize.padded),
    );
  }
}

ButtonStyle _iconButtonStyle(double size) => IconButton.styleFrom(
  fixedSize: Size.square(size),
  minimumSize: Size.square(size),
  padding: EdgeInsets.zero,
  visualDensity: VisualDensity.standard,
  hoverColor: AppColors.sidebarHover,
  shape: const RoundedRectangleBorder(borderRadius: AppRadii.button),
);
