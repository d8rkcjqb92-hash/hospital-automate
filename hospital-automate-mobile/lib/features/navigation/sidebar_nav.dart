import 'package:material_ui/material_ui.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import 'nav_config.dart';

/// NavItems (Sidebar.jsx): grouped entries with emoji icons; the current
/// page is a raised teal tile.
class SidebarNav extends StatelessWidget {
  const SidebarNav({
    super.key,
    required this.groups,
    required this.location,
    required this.collapsed,
    required this.roomy,
    required this.onNavigate,
  });

  final List<NavGroup> groups;
  final String location;
  final bool collapsed;

  /// The patient portal's slightly taller rows and larger text.
  final bool roomy;
  final ValueChanged<NavItem> onNavigate;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: collapsed ? AppSpacing.x2 : AppSpacing.x3,
        vertical: AppSpacing.x3,
      ),
      children: [
        for (final (index, group) in groups.indexed) ...[
          if (index > 0)
            SizedBox(height: collapsed ? AppSpacing.x1 : AppSpacing.x4),
          if (!collapsed && group.showsHeading) _GroupHeading(group: group),
          for (final (i, item) in group.items.indexed) ...[
            if (i > 0)
              SizedBox(
                height: collapsed || roomy ? AppSpacing.x1 : AppSpacing.x0_5,
              ),
            _NavTile(
              item: item,
              active: item.matches(location),
              collapsed: collapsed,
              roomy: roomy,
              onTap: () => onNavigate(item),
            ),
          ],
        ],
      ],
    );
  }
}

class _GroupHeading extends StatelessWidget {
  const _GroupHeading({required this.group});

  final NavGroup group;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x3,
        0,
        AppSpacing.x3,
        AppSpacing.x1_5,
      ),
      child: Semantics(
        header: true,
        child: Text(
          group.label(context.l10n).toUpperCase(),
          style: AppTypography.navGroup(),
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.item,
    required this.active,
    required this.collapsed,
    required this.roomy,
    required this.onTap,
  });

  static const _railTileSize = Size(62, 54);

  final NavItem item;
  final bool active;
  final bool collapsed;
  final bool roomy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = item.label(context.l10n);
    final radius = collapsed ? AppRadii.card : AppRadii.iconTile;
    final tile = DecoratedBox(
      decoration: active
          ? _activeDecoration(radius)
          : BoxDecoration(borderRadius: radius),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          hoverColor: active ? Colors.transparent : AppColors.sidebarHover,
          splashColor: AppColors.sidebarHover,
          highlightColor: AppColors.sidebarHover,
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              children: [
                collapsed ? _railContent() : _rowContent(label),
                if (active)
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 1,
                    child: ColoredBox(color: AppColors.sidebarActiveSheen),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      selected: active,
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: collapsed
          ? Center(
              child: Tooltip(message: label, child: tile),
            )
          : tile,
    );
  }

  Widget _railContent() => SizedBox.fromSize(
    size: _railTileSize,
    child: Center(child: _NavIcon(item: item, emojiSize: 30, iconSize: 26)),
  );

  Widget _rowContent(String label) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: AppSpacing.x3,
      vertical: roomy ? AppSpacing.x2_5 : AppSpacing.x2,
    ),
    child: Row(
      children: [
        _NavIcon(item: item, emojiSize: 20, iconSize: 20),
        const SizedBox(width: AppSpacing.x3),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.navItem(
              size: roomy ? 14 : 13.5,
              color: active
                  ? AppColors.sidebarActiveText
                  : AppColors.sidebarText,
            ),
          ),
        ),
      ],
    ),
  );
}

/// `ACTIVE_TILE`: gradient, drop shadow, cyan glow and a 1 px ring.
BoxDecoration _activeDecoration(BorderRadius radius) => BoxDecoration(
  borderRadius: radius,
  gradient: const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: AppColors.sidebarActiveGradient,
  ),
  boxShadow: const [
    BoxShadow(
      color: AppColors.sidebarActiveShadow,
      offset: Offset(0, 8),
      blurRadius: 20,
      spreadRadius: -8,
    ),
    BoxShadow(color: AppColors.sidebarActiveGlow, blurRadius: 14),
    BoxShadow(color: AppColors.sidebarActiveRing, spreadRadius: 1),
  ],
);

/// The entry's emoji with the web's soft shadow, or its line icon.
class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.item,
    required this.emojiSize,
    required this.iconSize,
  });

  final NavItem item;
  final double emojiSize;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final emoji = item.emoji;
    if (emoji == null) {
      return Icon(item.icon, size: iconSize, color: Colors.white);
    }
    return Text(
      emoji,
      // An icon, so it keeps its size when the reader enlarges text.
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontSize: emojiSize,
        height: 1,
        shadows: const [
          Shadow(color: Color(0x59000000), offset: Offset(0, 3), blurRadius: 4),
        ],
      ),
    );
  }
}
