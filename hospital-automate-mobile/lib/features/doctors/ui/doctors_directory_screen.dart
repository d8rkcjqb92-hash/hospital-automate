import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_search_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/directory_repository.dart';
import 'doctor_form.dart';

/// The web's availability filter (`all`, `available`, `away`).
enum _Availability { all, available, away }

enum _DoctorChoice { edit, delete }

/// `/doctors`: the hospital's doctors, specialities and availability (web
/// Doctors page). Adding, editing and deleting follow the role's Doctors
/// permissions; the server decides in the end.
class DoctorsDirectoryScreen extends StatefulWidget {
  const DoctorsDirectoryScreen({super.key});

  @override
  State<DoctorsDirectoryScreen> createState() => _DoctorsDirectoryScreenState();
}

class _DoctorsDirectoryScreenState extends State<DoctorsDirectoryScreen> {
  late final RecordLoader<List<DirectoryDoctor>> _loader = RecordLoader(
    () => AppScope.read(context).directory.doctors(),
  );
  String _search = '';
  _Availability _filter = _Availability.all;
  String? _notice;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loader.load();
  }

  @override
  void dispose() {
    _loader.dispose();
    super.dispose();
  }

  bool _can(String action) =>
      AppScope.read(context).session.state.can('Doctors', action);

  Future<void> _openForm({DirectoryDoctor? editing}) async {
    final t = context.l10n;
    setState(() {
      _notice = null;
      _error = null;
    });
    final saved = await showDoctorForm(context, editing: editing);
    if (saved == null || !mounted) return;
    setState(() => _notice = editing == null ? t.drAdded : t.drUpdated);
    await _loader.load();
  }

  Future<void> _delete(DirectoryDoctor d) async {
    final t = context.l10n;
    final confirmed = await showHmsConfirm(
      context,
      title: t.drDeleteTitle,
      message: t.drDeleteMessage(d.name),
      confirmLabel: t.drDeleteConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _notice = null;
      _error = null;
    });
    try {
      await AppScope.read(context).directory.deleteDoctor(d.id);
      if (mounted) setState(() => _notice = t.drDeleted);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = t.drNotDeleted(bookingErrorMessage(t, error)));
      }
    }
    await _loader.load();
  }

  Future<void> _openDetails(DirectoryDoctor d) async {
    final choice = await _showDetails(
      context,
      d,
      canEdit: _can('Edit'),
      canDelete: _can('Delete'),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case _DoctorChoice.edit:
        await _openForm(editing: d);
      case _DoctorChoice.delete:
        await _delete(d);
    }
  }

  bool _matches(DirectoryDoctor d) {
    final q = _search.trim().toLowerCase();
    final inSearch =
        q.isEmpty ||
        d.name.toLowerCase().contains(q) ||
        d.specialization.toLowerCase().contains(q) ||
        d.ref.toLowerCase().contains(q);
    final inFilter = switch (_filter) {
      _Availability.all => true,
      _Availability.available => d.isAvailable,
      _Availability.away => !d.isAvailable,
    };
    return inSearch && inFilter;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final session = AppScope.read(context).session.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: t.navDoctors,
          description: t.drIntro(session.activeHospital?.name ?? ''),
          actions: [
            // Only a role that may write prescriptions (the Admin reads them).
            if (session.can('Prescriptions', 'Add'))
              HmsButton(
                label: t.drWritePrescription,
                icon: LucideIcons.fileText,
                variant: HmsButtonVariant.secondary,
                onPressed: () => context.go('/prescription'),
              ),
            if (_can('Add'))
              HmsButton(
                key: const ValueKey('doctors-add'),
                label: t.drAdd,
                icon: LucideIcons.userPlus,
                onPressed: () => _openForm(),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        if (_notice != null) ...[
          HmsAlert(tone: AlertTone.success, title: _notice!),
          const SizedBox(height: AppSpacing.x4),
        ],
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          const SizedBox(height: AppSpacing.x4),
        ],
        HmsSearchField(
          key: const ValueKey('doctors-search'),
          hint: t.drSearchHint,
          onChanged: (text) => setState(() => _search = text),
        ),
        const SizedBox(height: AppSpacing.x3),
        RecordSection<List<DirectoryDoctor>>(
          loader: _loader,
          builder: (context, rows) => _list(t, rows),
        ),
      ],
    );
  }

  Widget _list(AppLocalizations t, List<DirectoryDoctor> rows) {
    final available = rows.where((d) => d.isAvailable).length;
    final onLeave = rows.where((d) => d.status == DoctorStatus.onLeave).length;
    final shown = rows.where(_matches).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            for (final (value, label) in [
              (_Availability.all, t.drAllCount('${rows.length}')),
              (_Availability.available, t.drAvailableCount('$available')),
              (_Availability.away, t.drOnLeaveCount('$onLeave')),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _filter == value,
                onSelected: (_) => setState(() => _filter = value),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        if (shown.isEmpty)
          HmsCard(
            child: HmsEmptyState(
              icon: LucideIcons.stethoscope,
              title: rows.isEmpty ? t.drNoneYet : t.drNoMatch,
              description: rows.isEmpty ? t.drNoneYetHint : t.drNoMatchHint,
            ),
          )
        else
          for (final d in shown) ...[
            _DoctorCard(
              doctor: d,
              onOpen: () => _openDetails(d),
              onEdit: _can('Edit') ? () => _openForm(editing: d) : null,
              onDelete: _can('Delete') ? () => _delete(d) : null,
            ),
            const SizedBox(height: AppSpacing.x3),
          ],
      ],
    );
  }
}

String doctorStatusLabel(AppLocalizations t, String status) => switch (status) {
  DoctorStatus.available => t.drStatusAvailable,
  DoctorStatus.onLeave => t.drStatusOnLeave,
  _ => status,
};

/// Badge tone: available is good news, leave a warning (web StatusBadge).
Widget _statusBadge(AppLocalizations t, DirectoryDoctor d) => StatusBadge(
  status: d.isAvailable ? 'Active' : 'On Hold',
  label: doctorStatusLabel(t, d.status),
);

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.doctor,
    required this.onOpen,
    this.onEdit,
    this.onDelete,
  });

  final DirectoryDoctor doctor;
  final VoidCallback onOpen;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final d = doctor;
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.x1),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.onCardMuted),
          const SizedBox(width: AppSpacing.x2),
          Expanded(child: Text(text, style: AppTypography.small())),
        ],
      ),
    );
    return HmsCard(
      key: ValueKey('doctor-card-${d.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.x4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.name,
                              style: AppTypography.body(
                                weight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              d.specialization.isEmpty
                                  ? t.drSpecialityNotSet
                                  : d.specialization,
                              style: AppTypography.small(),
                            ),
                            Text(
                              d.ref,
                              style: AppTypography.small(
                                color: AppColors.onCardMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.x2),
                      _statusBadge(t, d),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  line(
                    LucideIcons.clock,
                    d.availability.isEmpty ? t.drHoursNotSet : d.availability,
                  ),
                  line(LucideIcons.phone, d.phone.isEmpty ? '—' : d.phone),
                  line(
                    LucideIcons.briefcase,
                    d.experience.isEmpty ? '—' : d.experience,
                  ),
                ],
              ),
            ),
          ),
          if (onEdit != null || onDelete != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x2,
                0,
                AppSpacing.x2,
                AppSpacing.x2,
              ),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.x1,
                children: [
                  if (onEdit != null)
                    HmsButton(
                      key: ValueKey('card-edit-${d.id}'),
                      label: t.ptEdit,
                      icon: LucideIcons.pencil,
                      size: HmsButtonSize.small,
                      variant: HmsButtonVariant.ghost,
                      surface: HmsSurface.card,
                      onPressed: onEdit,
                    ),
                  if (onDelete != null)
                    IconButton(
                      key: ValueKey('card-delete-${d.id}'),
                      tooltip: t.apptDelete,
                      icon: const Icon(
                        LucideIcons.trash2,
                        color: AppColors.red600,
                      ),
                      onPressed: onDelete,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Web "Doctor details", with Delete, Close and Edit by permission.
Future<_DoctorChoice?> _showDetails(
  BuildContext context,
  DirectoryDoctor d, {
  required bool canEdit,
  required bool canDelete,
}) {
  final t = context.l10n;
  return showHmsModal<_DoctorChoice>(
    context,
    title: t.drDetails,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    d.name,
                    style: AppTypography.body(weight: FontWeight.w600),
                  ),
                  Text(d.specialization, style: AppTypography.small()),
                ],
              ),
            ),
            _statusBadge(t, d),
          ],
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsDividedColumn(
          children: [
            DetailRow(label: t.drId, value: d.ref),
            DetailRow(label: t.ptPhone, value: d.phone),
            DetailRow(label: t.drExperience, value: d.experience),
            DetailRow(label: t.drOpdHours, value: d.availability),
          ],
        ),
      ],
    ),
    actions: (dialogContext) => [
      if (canDelete)
        HmsButton(
          key: const ValueKey('doctor-delete'),
          label: t.apptDelete,
          icon: LucideIcons.trash2,
          variant: HmsButtonVariant.danger,
          surface: HmsSurface.card,
          onPressed: () =>
              Navigator.of(dialogContext).pop(_DoctorChoice.delete),
        ),
      HmsButton(
        label: t.close,
        variant: HmsButtonVariant.secondary,
        surface: HmsSurface.card,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
      if (canEdit)
        HmsButton(
          key: const ValueKey('doctor-edit'),
          label: t.ptEdit,
          icon: LucideIcons.pencil,
          surface: HmsSurface.card,
          onPressed: () => Navigator.of(dialogContext).pop(_DoctorChoice.edit),
        ),
    ],
  );
}
