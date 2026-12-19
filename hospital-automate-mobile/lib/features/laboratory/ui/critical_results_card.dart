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
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../operations/ops_ui.dart' show ToneBadge;
import '../../patient/data/record_models.dart';
import 'lab_ui.dart' hide ToneBadge;

/// Roles that may acknowledge a critical value (web CriticalResults).
const _acknowledgers = {'Doctor', 'Admin'};

/// The critical flags a result carries ("LL" or "HH").
const _criticalFlags = {'LL', 'HH'};

/// Web CriticalResults (H-14): verified results with a critical value no
/// doctor has acknowledged yet. A doctor records what was done; the server
/// audits it. Shows nothing while there are none.
class CriticalResultsCard extends StatefulWidget {
  const CriticalResultsCard({super.key, this.onChange});

  /// Called after an acknowledgement, so the page can reload its lists.
  final VoidCallback? onChange;

  @override
  State<CriticalResultsCard> createState() => _CriticalResultsCardState();
}

class _CriticalResultsCardState extends State<CriticalResultsCard> {
  late final _services = AppScope.read(context);
  List<LabTest> _rows = const [];
  String? _loadError;
  String? _notice;
  int? _busy;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final hospital = _services.session.activeHospitalId;
    if (hospital == null) return;
    try {
      final rows = await _services.laboratory.criticalResults(hospital);
      if (mounted) {
        setState(() {
          _rows = rows;
          _loadError = null;
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _loadError = labErrorMessage(context.l10n, error));
      }
    }
  }

  Future<void> _acknowledge(LabTest test) async {
    final t = context.l10n;
    final note = await _askNote(context);
    if (note == null || !mounted) return;
    setState(() {
      _busy = test.id;
      _notice = null;
    });
    try {
      await _services.laboratory.acknowledgeCritical(test.id, note);
      if (mounted) setState(() => _notice = t.labAcknowledged);
      widget.onChange?.call();
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _notice = t.labNotAcknowledged(labErrorMessage(t, error)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = null);
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final loadError = _loadError;
    if (loadError != null) {
      return HmsAlert(
        tone: AlertTone.danger,
        title: t.labCriticalLoadFailed(loadError),
      );
    }
    final notice = _notice;
    if (_rows.isEmpty) {
      return notice == null
          ? const SizedBox.shrink()
          : HmsAlert(tone: AlertTone.success, title: notice);
    }
    final canAck = _acknowledgers.contains(_services.session.state.activeRole);
    return HmsCard(
      key: const Key('critical-results'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.labCriticalTitle('${_rows.length}'),
            icon: LucideIcons.triangleAlert,
          ),
          if (notice != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x4,
                0,
                AppSpacing.x4,
                AppSpacing.x2,
              ),
              child: HmsAlert(tone: AlertTone.success, title: notice),
            ),
          HmsDividedColumn(
            children: [for (final test in _rows) _row(t, test, canAck)],
          ),
        ],
      ),
    );
  }

  Widget _row(AppLocalizations t, LabTest test, bool canAck) {
    final result = test.result;
    final critical = [
      if (result != null)
        for (final MapEntry(key: parameter, value: flag)
            in result.flags.entries)
          if (_criticalFlags.contains(flag))
            [parameter, ?result.values[parameter], '($flag)'].join(' '),
    ];
    return Padding(
      padding: AppSpacing.cardRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${test.patientName ?? '—'} · ${test.name}',
            style: AppTypography.body(weight: FontWeight.w600),
          ),
          if (critical.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.x1),
            Wrap(
              spacing: AppSpacing.x1,
              runSpacing: AppSpacing.x1,
              children: [
                for (final c in critical)
                  ToneBadge(label: c, tone: AlertTone.danger),
              ],
            ),
          ],
          if (test.doctorName != null)
            Text(
              t.labCriticalOrderedBy(test.doctorName!),
              style: AppTypography.small(color: AppColors.onCardMuted),
            ),
          if (canAck) ...[
            const SizedBox(height: AppSpacing.x2),
            HmsButton(
              key: Key('critical-ack-${test.id}'),
              label: t.labAcknowledge,
              size: HmsButtonSize.small,
              variant: HmsButtonVariant.danger,
              surface: HmsSurface.card,
              onPressed: _busy == null ? () => _acknowledge(test) : null,
            ),
          ],
        ],
      ),
    );
  }
}

/// "What was done about this critical value?" Null when backed out.
Future<String?> _askNote(BuildContext context) {
  final t = context.l10n;
  final ready = ValueNotifier<String?>(null);
  return showHmsModal<String>(
    context,
    title: t.labAcknowledge,
    body: _NoteField(ready: ready),
    actions: (dialogContext) => [
      HmsButton(
        label: t.cancel,
        variant: HmsButtonVariant.secondary,
        surface: HmsSurface.card,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
      ValueListenableBuilder<String?>(
        valueListenable: ready,
        builder: (_, note, _) => HmsButton(
          key: const ValueKey('critical-ack-confirm'),
          label: t.labAcknowledge,
          variant: HmsButtonVariant.danger,
          surface: HmsSurface.card,
          onPressed: note == null
              ? null
              : () => Navigator.of(dialogContext).pop(note),
        ),
      ),
    ],
  ).whenComplete(ready.dispose);
}

/// Owns its controller, so it lives exactly as long as the sheet.
class _NoteField extends StatefulWidget {
  const _NoteField({required this.ready});

  final ValueNotifier<String?> ready;

  @override
  State<_NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<_NoteField> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final note = _controller.text.trim();
      widget.ready.value = note.isEmpty ? null : note;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HmsTextField(
    key: const ValueKey('critical-note'),
    label: context.l10n.labAcknowledgeAsk,
    controller: _controller,
    required: true,
    textInputAction: TextInputAction.done,
  );
}
