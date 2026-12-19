import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/imaging_repository.dart';
import 'radiology_forms.dart';
import 'study_images_sheet.dart';

/// Who orders and reports, and who schedules and performs (web Radiology;
/// the server enforces it).
const _reporters = {'Doctor', 'Admin'};
const _technicians = {'Lab Staff', 'Radiology Staff', 'Admin'};

enum _Tab { todo, report, done, all }

const _tabStatuses = {
  _Tab.todo: ImagingStatus.toPerform,
  _Tab.report: {ImagingStatus.performed},
  _Tab.done: {ImagingStatus.reported},
};

/// `/radiology` (web Radiology.jsx, G4): imaging orders, scans and reports.
/// A doctor orders and reports; the technician schedules and performs.
class RadiologyScreen extends StatefulWidget {
  const RadiologyScreen({super.key});

  @override
  State<RadiologyScreen> createState() => _RadiologyScreenState();
}

class _RadiologyScreenState extends State<RadiologyScreen> {
  late final _services = AppScope.read(context);
  late final RecordLoader<List<ImagingStudy>> _loader = RecordLoader(
    () => _services.imaging.studies(_services.session.activeHospitalId ?? 0),
  );
  late final String? _role = _services.session.state.activeRole;
  late final bool _isDoctor = _reporters.contains(_role);
  late final bool _isTechnician = _technicians.contains(_role);
  late _Tab _tab = _isDoctor && !_isTechnician ? _Tab.report : _Tab.todo;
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

  /// Opens a sheet; when it saved, shows [done] and reloads.
  Future<void> _run(Future<bool> Function() sheet, String done) async {
    setState(() => _notice = _error = null);
    if (!await sheet() || !mounted) return;
    setState(() => _notice = done);
    await _loader.load();
  }

  Future<void> _cancel(ImagingStudy study) async {
    final t = context.l10n;
    setState(() => _notice = _error = null);
    final ok = await showHmsConfirm(
      context,
      title: t.imgCancelTitle,
      message: t.imgCancelBody,
      confirmLabel: t.imgCancelOrder,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await _services.imaging.cancel(study.id);
      if (mounted) setState(() => _notice = t.imgCancelled);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    }
    await _loader.load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final hospital = _services.session.state.activeHospital?.name ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: t.navRadiology,
          description: t.imgIntro(hospital),
          actions: [
            // Rebuilt with the loader, so the button is enabled again once
            // the first load finishes.
            ListenableBuilder(
              listenable: _loader,
              builder: (context, _) => HmsButton(
                label: t.refresh,
                icon: LucideIcons.refreshCw,
                variant: HmsButtonVariant.secondary,
                onPressed: _loader.loading ? null : _loader.load,
              ),
            ),
            if (_isDoctor)
              HmsButton(
                key: const ValueKey('img-new'),
                label: t.imgNew,
                icon: LucideIcons.plus,
                onPressed: () =>
                    _run(() => showImagingOrderForm(context), t.imgOrdered),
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
        RecordSection<List<ImagingStudy>>(
          loader: _loader,
          builder: (context, studies) => _worklist(t, studies),
        ),
      ],
    );
  }

  Widget _worklist(AppLocalizations t, List<ImagingStudy> studies) {
    int count(_Tab tab) => _tabStatuses[tab] == null
        ? studies.length
        : studies.where((s) => _tabStatuses[tab]!.contains(s.status)).length;
    final shown = [
      for (final s in studies)
        if (_tabStatuses[_tab]?.contains(s.status) ?? true) s,
    ];
    final labels = {
      _Tab.todo: t.imgTabToPerform('${count(_Tab.todo)}'),
      _Tab.report: t.imgTabAwaiting('${count(_Tab.report)}'),
      _Tab.done: t.imgTabReported('${count(_Tab.done)}'),
      _Tab.all: t.imgTabAll('${count(_Tab.all)}'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            for (final MapEntry(key: tab, value: label) in labels.entries)
              ChoiceChip(
                label: Text(label),
                selected: _tab == tab,
                onSelected: (_) => setState(() => _tab = tab),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsCard(
          child: shown.isEmpty
              ? HmsEmptyState(
                  compact: true,
                  icon: LucideIcons.scanSearch,
                  title: t.imgNothing,
                )
              : HmsDividedColumn(children: [for (final s in shown) _row(t, s)]),
        ),
      ],
    );
  }

  Widget _row(AppLocalizations t, ImagingStudy s) {
    final toPerform = ImagingStatus.toPerform.contains(s.status);
    final urgent = s.priority != imagingPriorities.first;
    Widget action(
      String key,
      String label,
      IconData icon,
      VoidCallback onPressed, {
      HmsButtonVariant variant = HmsButtonVariant.secondary,
    }) => HmsButton(
      key: ValueKey('$key-${s.id}'),
      label: label,
      icon: icon,
      size: HmsButtonSize.small,
      variant: variant,
      surface: HmsSurface.card,
      onPressed: onPressed,
    );
    return Padding(
      padding: AppSpacing.cardRow,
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
                      s.patientName,
                      style: AppTypography.body(weight: FontWeight.w600),
                    ),
                    Text(
                      [s.accession, s.examination].join(' · '),
                      style: AppTypography.small(),
                    ),
                    if (s.indication.isNotEmpty)
                      Text(
                        s.indication,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.small(
                          color: AppColors.onCardMuted,
                        ),
                      ),
                    Text(
                      [
                        if (urgent) s.priority,
                        formatDateTime(t, s.when),
                      ].join(' · '),
                      style: AppTypography.small(
                        color: urgent
                            ? AppColors.red700
                            : AppColors.onCardMuted,
                        weight: urgent ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.x2),
              StatusBadge(status: s.status),
            ],
          ),
          const SizedBox(height: AppSpacing.x2),
          Wrap(
            spacing: AppSpacing.x2,
            runSpacing: AppSpacing.x2,
            children: [
              if (_isTechnician && toPerform) ...[
                action(
                  'img-schedule',
                  t.imgSchedule,
                  LucideIcons.calendarClock,
                  () =>
                      _run(() => showScheduleForm(context, s), t.imgScheduled),
                ),
                action(
                  'img-perform',
                  t.imgPerformed,
                  LucideIcons.zap,
                  () => _run(
                    () => showPerformForm(context, s),
                    t.imgPerformedDone,
                  ),
                ),
              ],
              if (_isDoctor && s.status == ImagingStatus.performed)
                action(
                  'img-report',
                  t.imgReport,
                  LucideIcons.filePenLine,
                  () => _run(() => showReportForm(context, s), t.imgSigned),
                  variant: HmsButtonVariant.primary,
                ),
              if (_isDoctor && toPerform)
                action(
                  'img-cancel',
                  t.imgCancel,
                  LucideIcons.circleX,
                  () => _cancel(s),
                  variant: HmsButtonVariant.ghost,
                ),
              if (s.status != ImagingStatus.cancelled)
                action(
                  'img-images',
                  t.imgImages,
                  LucideIcons.images,
                  () => showStudyImages(
                    context,
                    s,
                    canUpload: _isTechnician || _isDoctor,
                  ),
                  variant: HmsButtonVariant.ghost,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
