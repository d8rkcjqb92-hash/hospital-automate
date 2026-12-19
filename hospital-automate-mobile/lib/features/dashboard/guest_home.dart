import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/app_scope.dart';
import '../../core/localization/l10n.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/hms_button.dart';
import '../../shared/widgets/hms_card.dart';
import '../../shared/widgets/hms_dialog.dart';
import '../../shared/widgets/page_header.dart';
import '../../shared/widgets/stat_tile.dart';
import '../navigation/nav_config.dart';
import 'role_homes.dart';

/// GuestHome.jsx: the home page before sign-in. It mirrors the staff home
/// so the hospital's services are visible, but shows no figures.
/// The sign-in choices open by themselves once per app run.
class GuestHome extends StatefulWidget {
  const GuestHome({super.key});

  @override
  State<GuestHome> createState() => _GuestHomeState();
}

class _GuestHomeState extends State<GuestHome> {
  static const _popupDelay = Duration(milliseconds: 2500);

  /// The running app's services that already showed the popup, so coming back
  /// to this page does not open it again.
  static final _popupShown = Expando<bool>();

  Timer? _popupTimer;

  @override
  void initState() {
    super.initState();
    _popupTimer = Timer(_popupDelay, _openPopup);
  }

  @override
  void dispose() {
    _popupTimer?.cancel();
    super.dispose();
  }

  void _openPopup() {
    if (!mounted) return;
    final services = AppScope.of(context);
    if (_popupShown[services] ?? false) return;
    // Never cover a dialog or the menu the visitor already opened.
    final busy =
        !(ModalRoute.of(context)?.isCurrent ?? true) ||
        (Scaffold.maybeOf(context)?.isDrawerOpen ?? false);
    if (busy) return;
    _popupShown[services] = true;
    _showSignInChoices(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Hero(),
        const SizedBox(height: AppSpacing.x8),
        Semantics(
          label: l10n.todayAtAGlance,
          container: true,
          child: StatTileGrid(
            children: [
              _GlanceTile(emoji: '🧑‍🤝‍🧑', label: l10n.tilePatientsToday),
              _GlanceTile(emoji: '📅', label: l10n.tileAppointmentsToday),
              _GlanceTile(emoji: '🕒', label: l10n.tileWaitingInQueue),
              _GlanceTile(emoji: '🛏️', label: l10n.tileBedsAvailable),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.x8),
        SectionHeading(
          title: l10n.departments,
          description: l10n.departmentsIntro,
        ),
        const SizedBox(height: AppSpacing.x4),
        const _DepartmentGrid(),
        const SizedBox(height: AppSpacing.x8),
        const _BookingSteps(),
      ],
    );
  }
}

/// GuestHome.css `.guest-hero`: deep teal gradient with a soft glow on the
/// right, a fine white dot grid, a cyan edge, and the doctor photo fading in
/// at the bottom right. A phone shows only the buttons on the left and the
/// doctor on the right; the welcome text needs a wider screen.
class _Hero extends StatelessWidget {
  const _Hero();

  /// Photo height on the web (`h-[340px]`).
  static const _photoHeightWide = 340.0;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoints.sm;
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(AppRadii.xxxl)),
        boxShadow: [
          BoxShadow(
            color: Color(0xB300282A),
            offset: Offset(0, 18),
            blurRadius: 40,
            spreadRadius: -24,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadii.xxxl)),
        child: CustomPaint(
          painter: const _HeroBackgroundPainter(),
          foregroundPainter: const _HeroEdgePainter(),
          child: wide
              ? ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 342),
                  child: Stack(
                    children: [
                      const Positioned(
                        right: 0,
                        bottom: 0,
                        child: _DoctorPhoto(height: _photoHeightWide),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(42, 62, 40, 30),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 700),
                          child: const _HeroText(),
                        ),
                      ),
                    ],
                  ),
                )
              : const _PhoneHero(),
        ),
      ),
    );
  }
}

/// The phone hero: the buttons on the left, the doctor on the right.
/// The title is not drawn, but screen readers still announce it.
class _PhoneHero extends StatelessWidget {
  const _PhoneHero();

  static const _height = 220.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(width: AppSpacing.x4),
          Expanded(
            flex: 11,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.x3,
              children: _heroButtons(context, large: false),
            ),
          ),
          Expanded(
            flex: 9,
            child: Semantics(
              header: true,
              image: true,
              label: context.l10n.guestTitle,
              child: const _DoctorPhotoCropped(),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroText extends StatelessWidget {
  const _HeroText();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.guestEyebrow.toUpperCase(),
          style: AppTypography.style(
            15,
            weight: FontWeight.w600,
            color: AppColors.heroEyebrow,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 18),
        Semantics(
          header: true,
          child: Text(
            l10n.guestTitle,
            style: AppTypography.style(
              44,
              weight: FontWeight.w700,
              height: 52,
              color: Colors.white,
              letterSpacing: -1.1,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.guestBody,
          style: AppTypography.style(19, height: 31, color: AppColors.heroBody),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: AppSpacing.x5,
          runSpacing: AppSpacing.x3,
          children: _heroButtons(context, large: true),
        ),
      ],
    );
  }
}

List<Widget> _heroButtons(BuildContext context, {required bool large}) {
  final l10n = context.l10n;
  return [
    _HeroButton(
      label: l10n.bookAppointment,
      icon: LucideIcons.calendarPlus,
      primary: true,
      large: large,
      onTap: () => context.go(AppRoutes.patientLogin),
    ),
  ];
}

const _doctorPhoto = 'assets/images/hero-doctor.webp';

/// The photo cropped around the doctor to fill its space, its left edge
/// fading into the hero next to the buttons.
class _DoctorPhotoCropped extends StatelessWidget {
  const _DoctorPhotoCropped();

  /// The doctor stands left of the photo's centre; this also keeps the
  /// cross on the right out of the crop.
  static const _doctorAlignment = Alignment(-0.45, 0);

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => const LinearGradient(
          colors: [Color(0x00000000), Color(0xFF000000)],
          stops: [0, 0.2],
        ).createShader(bounds),
        child: Image.asset(
          _doctorPhoto,
          fit: BoxFit.cover,
          alignment: _doctorAlignment,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}

/// `.guest-hero__doctor`: the photo with its left and top edges faded so its
/// backdrop melts into the hero.
class _DoctorPhoto extends StatelessWidget {
  const _DoctorPhoto({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0x00000000), Color(0xFF000000)],
            stops: [0, 0.24],
          ).createShader(bounds),
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00000000), Color(0xFF000000)],
              stops: [0, 0.06],
            ).createShader(bounds),
            child: Image.asset(
              _doctorPhoto,
              height: height,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      ),
    );
  }
}

/// The hero's layered background: base gradient, right-side glow, dot grid.
class _HeroBackgroundPainter extends CustomPainter {
  const _HeroBackgroundPainter();

  static const _dotSpacing = 22.0;
  static const _dotRadius = 1.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          // 110deg: from the left edge, slightly downward, to the right.
          begin: Alignment(-1, -0.36),
          end: Alignment(1, 0.36),
          colors: [AppColors.heroStart, AppColors.heroMid, AppColors.heroEnd],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.76, -0.1),
          radius: 0.7,
          colors: [AppColors.heroGlow, AppColors.heroGlow.withValues(alpha: 0)],
          stops: const [0, 1],
        ).createShader(rect),
    );
    final dot = Paint()..color = AppColors.heroDot;
    for (var y = _dotSpacing / 2; y < size.height; y += _dotSpacing) {
      for (var x = _dotSpacing / 2; x < size.width; x += _dotSpacing) {
        canvas.drawCircle(Offset(x, y), _dotRadius, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeroBackgroundPainter oldDelegate) => false;
}

/// The cyan edge, drawn over the photo.
class _HeroEdgePainter extends CustomPainter {
  const _HeroEdgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.5),
      const Radius.circular(AppRadii.xxxl),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.heroEdge,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroEdgePainter oldDelegate) => false;
}

class _HeroButton extends StatelessWidget {
  const _HeroButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
    this.large = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final foreground = primary ? AppColors.heroPrimaryText : Colors.white;
    const radius = BorderRadius.all(Radius.circular(AppRadii.xl));
    final button = Material(
      color: primary ? Colors.white : AppColors.heroOutlineFill,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: primary
            ? BorderSide.none
            : const BorderSide(color: AppColors.heroOutline),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          height: large ? 55 : 44,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: large ? (primary ? 22 : 26) : AppSpacing.x3,
            ),
            // Shrinks rather than cuts off a long or enlarged label.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: primary ? 20 : 19, color: foreground),
                  const SizedBox(width: 10),
                  Text(
                    label,
                    style: AppTypography.style(
                      large ? (primary ? 17 : 16) : 14,
                      weight: FontWeight.w600,
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      child: primary
          ? DecoratedBox(
              decoration: const BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x80000000),
                    offset: Offset(0, 6),
                    blurRadius: 16,
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: button,
            )
          : button,
    );
  }
}

/// `.guest-glass`: a glassy teal tile with a cyan edge.
class _GlassTile extends StatelessWidget {
  const _GlassTile({
    required this.child,
    required this.minHeight,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final double minHeight;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(AppRadii.xxxl));
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x5,
          vertical: AppSpacing.x4,
        ),
        child: Align(alignment: Alignment.centerLeft, child: child),
      ),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: Color(0x99000000),
              offset: Offset(0, 10),
              blurRadius: 24,
              spreadRadius: -16,
            ),
          ],
        ),
        child: Material(
          color: AppColors.glass,
          shape: const RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: AppColors.glassEdge),
          ),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0, 0.55],
                colors: [Color(0x12FFFFFF), Color(0x03FFFFFF)],
              ),
            ),
            child: onTap == null
                ? content
                : InkWell(
                    onTap: onTap,
                    hoverColor: AppColors.onCardHover,
                    splashColor: AppColors.onCardLine,
                    child: content,
                  ),
          ),
        ),
      ),
    );
  }
}

/// An emoji icon with the web's soft drop shadow (`EMOJI_SHADOW`).
class _Emoji extends StatelessWidget {
  const _Emoji(this.emoji, {required this.size});

  final String emoji;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Text(
        emoji,
        style: TextStyle(
          fontSize: size,
          height: 1,
          shadows: const [
            Shadow(
              color: Color(0x59000000),
              offset: Offset(0, 3),
              blurRadius: 4,
            ),
          ],
        ),
      ),
    );
  }
}

/// A "Today at a glance" tile: emoji, label, a dash and "Sign in to see".
class _GlanceTile extends StatelessWidget {
  const _GlanceTile({required this.emoji, required this.label});

  final String emoji;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final narrow = MediaQuery.sizeOf(context).width < AppBreakpoints.sm;
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.body(
            weight: FontWeight.w600,
            color: AppColors.onCard,
          ),
        ),
        const SizedBox(height: AppSpacing.x1),
        Text(
          '—',
          style: AppTypography.style(
            24,
            weight: FontWeight.w600,
            height: 24,
            color: AppColors.onCard,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.signInToSee,
          style: AppTypography.small(color: AppColors.heroEyebrow),
        ),
      ],
    );
    // On a phone a half-width tile is too narrow for emoji and text side by
    // side, so the emoji sits above the text.
    return _GlassTile(
      minHeight: 118,
      semanticLabel: '$label, ${l10n.signInToSee}',
      child: ExcludeSemantics(
        child: narrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.x1),
                  _Emoji(emoji, size: 34),
                  const SizedBox(height: AppSpacing.x3),
                  details,
                ],
              )
            : Row(
                children: [
                  _Emoji(emoji, size: 44),
                  const SizedBox(width: AppSpacing.x4),
                  Expanded(child: details),
                ],
              ),
      ),
    );
  }
}

@immutable
class _Department {
  const _Department(this.module, this.icon, this.title, this.text, this.roles);

  final String module;
  final IconData icon;
  final LocalizedText title;
  final LocalizedText text;

  /// Staff roles that may open this module, for the "only for …" message.
  /// Mirrors `eligibleRolesFor` on the web; the server enforces the real rule.
  final List<String> roles;
}

const _clinicalDesk = [
  'Admin',
  'Doctor',
  'Nurse',
  'Receptionist',
  'Hospital Manager',
];

final _departments = [
  _Department(
    'Patients',
    LucideIcons.usersRound,
    (t) => t.navPatients,
    (t) => t.deptPatientsText,
    _clinicalDesk,
  ),
  _Department(
    'Appointments',
    LucideIcons.calendarDays,
    (t) => t.navAppointments,
    (t) => t.deptAppointmentsText,
    _clinicalDesk,
  ),
  _Department(
    'Queue',
    LucideIcons.listOrdered,
    (t) => t.deptQueue,
    (t) => t.deptQueueText,
    _clinicalDesk,
  ),
  _Department(
    'Doctors',
    LucideIcons.stethoscope,
    (t) => t.navConsultation,
    (t) => t.deptConsultationText,
    const ['Admin', 'Doctor', 'Receptionist', 'Hospital Manager'],
  ),
  _Department(
    'Nurses',
    LucideIcons.userRound,
    (t) => t.deptNursing,
    (t) => t.deptNursingText,
    const ['Admin', 'Nurse', 'Hospital Manager'],
  ),
  _Department(
    'IPD',
    LucideIcons.bedDouble,
    (t) => t.deptWards,
    (t) => t.deptWardsText,
    const ['Admin', 'Doctor', 'Nurse', 'Hospital Manager'],
  ),
  _Department(
    'Emergency',
    LucideIcons.siren,
    (t) => t.navEmergency,
    (t) => t.deptEmergencyText,
    const ['Admin', 'Doctor', 'Nurse', 'Hospital Manager'],
  ),
  _Department(
    'Laboratory',
    LucideIcons.flaskConical,
    (t) => t.navLaboratory,
    (t) => t.deptLaboratoryText,
    const ['Admin', 'Doctor', 'Nurse', 'Lab Staff', 'Hospital Manager'],
  ),
  _Department(
    'Pharmacy',
    LucideIcons.pill,
    (t) => t.navPharmacy,
    (t) => t.deptPharmacyText,
    const ['Admin', 'Compounder', 'Pharmacist', 'Hospital Manager'],
  ),
  _Department(
    'BloodBank',
    LucideIcons.droplet,
    (t) => t.deptBloodBank,
    (t) => t.deptBloodBankText,
    const ['Admin', 'Doctor', 'Nurse', 'Blood Bank Staff', 'Hospital Manager'],
  ),
  _Department(
    'Billing',
    LucideIcons.receiptIndianRupee,
    (t) => t.navBilling,
    (t) => t.deptBillingText,
    const ['Admin', 'Receptionist', 'Billing Staff', 'Hospital Manager'],
  ),
  _Department(
    'Inventory',
    LucideIcons.package,
    (t) => t.navInventory,
    (t) => t.deptInventoryText,
    const [
      'Admin',
      'Compounder',
      'Pharmacist',
      'Inventory Staff',
      'Hospital Manager',
    ],
  ),
  _Department(
    'Reports',
    LucideIcons.chartColumn,
    (t) => t.navReports,
    (t) => t.deptReportsText,
    const [
      'Admin',
      'Doctor',
      'Nurse',
      'Compounder',
      'Receptionist',
      'Pharmacist',
      'Lab Staff',
      'Blood Bank Staff',
      'Billing Staff',
      'Inventory Staff',
      'Hospital Manager',
    ],
  ),
];

/// GuestHome.jsx `DEPARTMENT_EMOJI`: 3D-style icons for the department
/// tiles; a tile without one keeps its line icon.
const _departmentEmoji = {
  'Patients': '🧑‍🤝‍🧑',
  'Appointments': '📅',
  'Nurses': '👩‍⚕️',
  'IPD': '🛏️',
  'Emergency': '🚑',
  'Laboratory': '🧪',
  'Pharmacy': '💊',
  'BloodBank': '🩸',
  'Billing': '🧾',
  'Inventory': '📦',
  'Reports': '📊',
};

class _DepartmentGrid extends StatelessWidget {
  const _DepartmentGrid();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= AppBreakpoints.xl
        ? 4
        : width >= AppBreakpoints.lg
        ? 3
        : width >= AppBreakpoints.sm
        ? 2
        : 1;
    return ResponsiveGrid(
      columns: columns,
      gap: AppSpacing.x4,
      children: [for (final dept in _departments) _DepartmentCard(dept: dept)],
    );
  }
}

class _DepartmentCard extends StatelessWidget {
  const _DepartmentCard({required this.dept});

  final _Department dept;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = dept.title(l10n);
    final emoji = _departmentEmoji[dept.module];
    return _GlassTile(
      onTap: () => _showLocked(context),
      semanticLabel: '$title, ${l10n.signInRequired}',
      minHeight: 96,
      child: ExcludeSemantics(
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.glassIconWell,
                borderRadius: BorderRadius.all(Radius.circular(AppRadii.xl)),
              ),
              child: emoji == null
                  ? Icon(dept.icon, size: 30, color: Colors.white)
                  : _Emoji(emoji, size: 34),
            ),
            const SizedBox(width: AppSpacing.x4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.style(
                      16,
                      weight: FontWeight.w700,
                      height: 24,
                      color: AppColors.onCard,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  Text(
                    dept.text(l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(color: AppColors.heroBody),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLocked(BuildContext context) {
    final l10n = context.l10n;
    final title = dept.title(l10n);
    showHmsModal<void>(
      context,
      title: l10n.notEligibleTitle,
      description: title,
      body: Text(
        l10n.notEligibleBody(
          title,
          dept.roles.map((r) => roleLabel(l10n, r)).join(', '),
        ),
        style: AppTypography.body().copyWith(height: 24 / 14),
      ),
      actions: (dialogContext) => [
        HmsButton(
          label: l10n.close,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: () => Navigator.of(dialogContext).pop(),
        ),
        HmsButton(
          label: l10n.staffSignIn,
          icon: LucideIcons.logIn,
          surface: HmsSurface.card,
          onPressed: () {
            Navigator.of(dialogContext).pop();
            context.go(AppRoutes.staffLogin);
          },
        ),
      ],
    );
  }
}

class _BookingSteps extends StatelessWidget {
  const _BookingSteps();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= AppBreakpoints.lg
        ? 4
        : width >= AppBreakpoints.sm
        ? 2
        : 1;
    final steps = [
      (LucideIcons.hospital, l10n.selectHospital, l10n.stepSelectHospitalText),
      (
        LucideIcons.stethoscope,
        l10n.stepSelectDoctor,
        l10n.stepSelectDoctorText,
      ),
      (LucideIcons.calendarCheck, l10n.stepChooseSlot, l10n.stepChooseSlotText),
      (LucideIcons.shieldCheck, l10n.stepConfirm, l10n.stepConfirmText),
    ];
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: l10n.howBookingWorks,
            description: l10n.howBookingWorksIntro,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.x5,
              vertical: AppSpacing.x6,
            ),
            child: ResponsiveGrid(
              columns: columns,
              gap: AppSpacing.x6,
              children: [
                for (var i = 0; i < steps.length; i++)
                  _Step(
                    number: i + 1,
                    icon: steps[i].$1,
                    title: steps[i].$2,
                    text: steps[i].$3,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.icon,
    required this.title,
    required this.text,
  });

  final int number;
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.cardButton,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: AppTypography.body(weight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: AppSpacing.x3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 15, color: AppColors.onCard),
                  const SizedBox(width: AppSpacing.x1_5),
                  Flexible(
                    child: Text(
                      title,
                      style: AppTypography.style(
                        16,
                        weight: FontWeight.w500,
                        height: 24,
                        color: AppColors.onCard,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(text, style: AppTypography.body()),
            ],
          ),
        ),
      ],
    );
  }
}

/// Lets a guest pick patient sign-in, staff sign-in or a new account.
Future<void> _showSignInChoices(BuildContext context) {
  final l10n = context.l10n;
  final choices = [
    (l10n.patientSignIn, LucideIcons.logIn, AppRoutes.patientLogin),
    (l10n.staffSignIn, LucideIcons.logIn, AppRoutes.staffLogin),
    (l10n.createAccount, LucideIcons.userPlus, AppRoutes.register),
  ];
  return showHmsModal<void>(
    context,
    title: l10n.guestTitle,
    body: Builder(
      builder: (dialogContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.x3,
        children: [
          // In the body, not the fixed title row, so large text can scroll.
          Text(l10n.guestBody, style: AppTypography.small()),
          for (final (index, (label, icon, route)) in choices.indexed)
            HmsButton(
              label: label,
              icon: icon,
              expand: true,
              surface: HmsSurface.card,
              variant: index == 0
                  ? HmsButtonVariant.primary
                  : HmsButtonVariant.secondary,
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.go(route);
              },
            ),
        ],
      ),
    ),
  );
}
