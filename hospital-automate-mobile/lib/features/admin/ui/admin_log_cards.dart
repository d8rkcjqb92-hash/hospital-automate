import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../laboratory/ui/lab_ui.dart' show ToneBadge;
import '../data/admin_models.dart';

/// A list the page loaded, or why it could not (403: not for this role).
@immutable
class Loaded<T> {
  const Loaded.value(T this.value) : error = null;
  const Loaded.failed(Object this.error) : value = null;

  final T? value;
  final Object? error;

  bool get forbidden =>
      error is ApiException && (error as ApiException).statusCode == 403;
}

/// Runs [fetch] and keeps a failure as a value, like `Promise.allSettled`.
Future<Loaded<T>> settle<T>(Future<T> Function() fetch) async {
  try {
    return Loaded.value(await fetch());
  } catch (error) {
    return Loaded.failed(error);
  }
}

String _when(AppLocalizations t, DateTime? value) => value == null
    ? '—'
    : DateFormat.yMd(t.localeName).add_jm().format(value.toLocal());

/// StatusBadge colours for notification statuses.
AlertTone _deliveryTone(String status) => switch (status.toLowerCase()) {
  'sent' || 'delivered' || 'completed' || 'answered' => AlertTone.success,
  'failed' || 'error' => AlertTone.danger,
  'skipped' || 'queued' || 'pending' || 'retrying' => AlertTone.warning,
  _ => AlertTone.info,
};

String _capitalised(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// One card of the page: header, then the list, an empty state or why not.
class _LogCard<T> extends StatelessWidget {
  const _LogCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.data,
    required this.failedTitle,
    required this.emptyTitle,
    required this.isEmpty,
    required this.rows,
  });

  final IconData icon;
  final String title;
  final String description;
  final Loaded<T>? data;
  final String failedTitle;
  final String emptyTitle;
  final bool Function(T value) isEmpty;
  final Widget Function(T value) rows;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final loaded = data;
    final value = loaded?.value;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(title: title, description: description, icon: icon),
          if (loaded == null)
            HmsLoading(label: t.loading)
          else if (loaded.forbidden)
            HmsEmptyState(compact: true, icon: icon, title: t.adminNotForRole)
          else if (value == null)
            HmsEmptyState(compact: true, icon: icon, title: failedTitle)
          else if (isEmpty(value))
            HmsEmptyState(compact: true, icon: icon, title: emptyTitle)
          else
            rows(value),
        ],
      ),
    );
  }
}

/// A row: main text left, badge right, small lines below.
class _LogRow extends StatelessWidget {
  const _LogRow({
    required this.title,
    required this.badge,
    this.lines = const [],
  });

  final String title;
  final Widget badge;
  final List<String> lines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.x5,
      vertical: AppSpacing.x3,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.small(weight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: AppSpacing.x2),
            badge,
          ],
        ),
        for (final line in lines)
          if (line.isNotEmpty) Text(line, style: AppTypography.caption()),
      ],
    ),
  );
}

/// DeliveryLog.jsx: each attempt to send a notification (latest 30).
class DeliveryLogCard extends StatelessWidget {
  const DeliveryLogCard({super.key, required this.data});

  final Loaded<List<MessageDelivery>>? data;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return _LogCard<List<MessageDelivery>>(
      icon: LucideIcons.send,
      title: t.adminDeliveryTitle,
      description: t.adminDeliveryIntro,
      data: data,
      failedTitle: t.adminDeliveryFailed,
      emptyTitle: t.adminNoDeliveries,
      isEmpty: (rows) => rows.isEmpty,
      rows: (rows) => HmsDividedColumn(
        children: [
          for (final row in rows.take(30))
            _LogRow(
              title: row.patientName,
              badge: ToneBadge(
                label: _capitalised(row.status),
                tone: _deliveryTone(row.status),
              ),
              lines: [
                t.adminChannelStatus(
                  row.channel.toUpperCase(),
                  _when(t, row.attemptedAt),
                ),
                row.error ?? '',
              ],
            ),
        ],
      ),
    );
  }
}

/// VoiceCallLog.jsx: calls queued after a text message failed (latest 25).
class VoiceCallLogCard extends StatelessWidget {
  const VoiceCallLogCard({super.key, required this.data});

  final Loaded<List<VoiceCall>>? data;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return _LogCard<List<VoiceCall>>(
      icon: LucideIcons.phoneCall,
      title: t.adminVoiceTitle,
      description: t.adminVoiceIntro,
      data: data,
      failedTitle: t.adminVoiceFailed,
      emptyTitle: t.adminNoVoice,
      isEmpty: (rows) => rows.isEmpty,
      rows: (rows) => HmsDividedColumn(
        children: [
          for (final row in rows.take(25))
            _LogRow(
              title: row.patientName,
              badge: ToneBadge(
                label: _capitalised(row.status),
                tone: _deliveryTone(row.status),
              ),
              lines: [row.reason, _when(t, row.createdAt), row.error ?? ''],
            ),
        ],
      ),
    );
  }
}

/// DataRightsRequests.jsx: open data requests, each answered in a sheet.
class RightsRequestsCard extends StatefulWidget {
  const RightsRequestsCard({
    super.key,
    required this.data,
    required this.onAnswer,
  });

  final Loaded<List<RightsRequest>>? data;

  /// Saves the answer; the card reloads the list afterwards.
  final Future<void> Function(RightsRequest, RightsOutcome, String) onAnswer;

  @override
  State<RightsRequestsCard> createState() => _RightsRequestsCardState();
}

class _RightsRequestsCardState extends State<RightsRequestsCard> {
  String? _notice;
  String? _error;

  Future<void> _answer(RightsRequest row) async {
    final t = context.l10n;
    final answer = _Answer();
    final saved = await showHmsModal<bool>(
      context,
      title: t.adminAnswerTitle,
      description: '${row.patientName} · ${row.kindLabel}',
      body: _AnswerForm(answer: answer),
      actions: (sheet) => [
        HmsButton(
          label: t.cancel,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: () => Navigator.of(sheet).pop(false),
        ),
        HmsButton(
          label: t.adminSave,
          surface: HmsSurface.card,
          onPressed: () => Navigator.of(sheet).pop(true),
        ),
      ],
    );
    if (saved != true || !mounted) return;
    try {
      await widget.onAnswer(row, answer.outcome, answer.text.trim());
      if (mounted) {
        setState(() {
          _notice = t.adminAnswerRecorded;
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = t.adminAnswerFailed;
          _notice = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final dates = DateFormat.yMMMd(t.localeName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_notice != null) HmsAlert(tone: AlertTone.success, title: _notice!),
        if (_error != null) HmsAlert(tone: AlertTone.danger, title: _error!),
        if (_notice != null || _error != null)
          const SizedBox(height: AppSpacing.x3),
        _LogCard<List<RightsRequest>>(
          icon: LucideIcons.shieldCheck,
          title: t.adminRightsTitle,
          description: t.adminRightsIntro,
          data: widget.data,
          failedTitle: t.adminRightsFailed,
          emptyTitle: t.adminNoRights,
          isEmpty: (rows) => rows.isEmpty,
          rows: (rows) => HmsDividedColumn(
            children: [
              for (final row in rows)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.x4),
                  child: Row(
                    children: [
                      Expanded(
                        child: _LogRow(
                          title: row.kindLabel,
                          badge: row.overdue
                              ? ToneBadge(
                                  label: t.adminOverdue,
                                  tone: AlertTone.danger,
                                )
                              : const SizedBox.shrink(),
                          lines: [
                            row.patientName,
                            row.details ?? '',
                            if (row.dueAt != null)
                              t.adminDue(dates.format(row.dueAt!.toLocal())),
                          ],
                        ),
                      ),
                      HmsButton(
                        label: t.adminAnswer,
                        size: HmsButtonSize.small,
                        variant: HmsButtonVariant.secondary,
                        surface: HmsSurface.card,
                        onPressed: () => _answer(row),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// What the person chose in the answer sheet (plain values, no controller).
class _Answer {
  RightsOutcome outcome = RightsOutcome.completed;
  String text = '';
}

/// The answer sheet's form. It owns its text controller, so the controller
/// lives exactly as long as the sheet (closing animation included).
class _AnswerForm extends StatefulWidget {
  const _AnswerForm({required this.answer});

  final _Answer answer;

  @override
  State<_AnswerForm> createState() => _AnswerFormState();
}

class _AnswerFormState extends State<_AnswerForm> {
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _note.addListener(() => widget.answer.text = _note.text);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final answer = widget.answer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(t.adminOutcome, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x2),
        Wrap(
          spacing: AppSpacing.x2,
          children: [
            for (final (value, label) in [
              (RightsOutcome.inProgress, t.adminInProgress),
              (RightsOutcome.completed, t.adminCompleted),
              (RightsOutcome.refused, t.adminRefused),
            ])
              ChoiceChip(
                label: Text(label),
                selected: answer.outcome == value,
                showCheckmark: false,
                backgroundColor: AppColors.cardButton,
                selectedColor: AppColors.brand400,
                labelStyle: AppTypography.small(color: AppColors.onCard),
                onSelected: (_) => setState(() => answer.outcome = value),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        Text(t.adminAnswerToPatient, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x2),
        TextField(
          controller: _note,
          minLines: 3,
          maxLines: 6,
          maxLength: 2000,
          style: AppTypography.body(),
        ),
        Text(t.adminAnswerHint, style: AppTypography.caption()),
      ],
    );
  }
}
