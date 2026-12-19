import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/polling.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../patient/data/record_models.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../patient/ui/queue_screen.dart' show queuePollInterval;
import '../../../shared/widgets/hms_search_field.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../admin/ui/staff_admin_widgets.dart' show FilterMenu;
import '../../patient/data/appointment_models.dart';
import 'queue_desk_actions.dart';
import '../data/doctor_repository.dart';
import 'doctor_ui.dart';

/// Moves the server allows from each status (encounters/views.py
/// `allowed_from`). "Call next" is not offered here; the doctor calls a
/// chosen token. The server refuses to start a second consultation while one
/// is open (409), and never closes one on its own.
List<QueueAction> actionsFor(String status) => switch (status) {
  'Waiting' => const [QueueAction.call, QueueAction.skip, QueueAction.noShow],
  'Called' || 'Acknowledged' || 'Ready' => const [
    QueueAction.startConsultation,
    QueueAction.skip,
    QueueAction.noShow,
  ],
  'In Consultation' => const [QueueAction.complete, QueueAction.skip],
  'Skipped' || 'No Show' => const [QueueAction.requeue],
  _ => const [],
};

/// `/queue` for a doctor: today's tokens, grouped by where they are.
class QueueBoardScreen extends StatefulWidget {
  const QueueBoardScreen({
    super.key,
    this.pollInterval = queuePollInterval,
    this.now,
    this.readOnly = false,
    this.desk = false,
  });

  final Duration pollInterval;
  final DateTime Function()? now;

  /// The front desk's view: the same board, without queue moves or links
  /// into consultations (those are the doctor's).
  final bool readOnly;

  /// The front desk's board (web queue.jsx for non-doctor roles): queue
  /// moves, "Call next patient" and "Issue token" for today's booked
  /// appointments; links into consultations stay the doctor's.
  final bool desk;

  @override
  State<QueueBoardScreen> createState() => _QueueBoardScreenState();
}

class _QueueBoardScreenState extends State<QueueBoardScreen> {
  late final DoctorRepository _repository = AppScope.read(context).doctor;
  late final RecordLoader<List<QueueToken>> _loader = RecordLoader(
    () => _repository.queue(date: today(widget.now)),
  );
  late final Poller _poller;
  final Set<int> _busy = {};
  String? _actionError;
  String? _notice;
  DateTime? _checkedAt;

  // Desk only: today's booked appointments, and which header call runs.
  List<Appointment> _booked = const [];
  bool _bookedFailed = false;
  DeskCall? _deskCall;

  // queue.jsx: status tiles as a filter, search and department filter.
  String? _tile;
  String _search = '';
  String _department = '';

  List<QueueToken> _filtered(List<QueueToken> tokens) {
    final text = _search.trim().toLowerCase();
    return [
      for (final token in tokens)
        if ((_tile == null || _tileStatuses[_tile]!.contains(token.status)) &&
            (_department.isEmpty || token.department == _department) &&
            (text.isEmpty ||
                [
                  token.patientName ?? '',
                  token.doctorName ?? '',
                  '${token.tokenNumber ?? ''}',
                ].any((v) => v.toLowerCase().contains(text))))
          token,
    ];
  }

  @override
  void initState() {
    super.initState();
    _poller = Poller(
      interval: widget.pollInterval,
      onTick: _refresh,
      // No poll while a load or a queue move is running.
      isBusy: () => _loader.loading || _busy.isNotEmpty || _deskCall != null,
    );
    _refresh();
  }

  @override
  void dispose() {
    _poller.dispose();
    _loader.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await Future.wait([_loader.load(), if (widget.desk) _loadBooked()]);
    if (mounted && _loader.error == null) {
      setState(() => _checkedAt = DateTime.now());
    }
  }

  Future<void> _loadBooked() async {
    try {
      final rows = await _repository.appointments(
        date: today(widget.now),
        status: AppointmentStatus.scheduled,
      );
      if (mounted) {
        setState(() {
          _booked = rows;
          _bookedFailed = false;
        });
      }
    } on Object {
      // Shown as an alert; tokens cannot be issued from a list not loaded.
      if (mounted) {
        setState(() {
          _booked = const [];
          _bookedFailed = true;
        });
      }
    }
  }

  /// Runs one desk header call; its result becomes the notice or the error.
  Future<void> _runDesk(
    DeskCall call,
    Future<String> Function() run,
    String Function(Object error) describe,
  ) async {
    setState(() {
      _deskCall = call;
      _actionError = null;
      _notice = null;
    });
    try {
      final notice = await run();
      if (mounted) setState(() => _notice = notice);
    } on Object catch (error) {
      if (mounted) setState(() => _actionError = describe(error));
    } finally {
      if (mounted) setState(() => _deskCall = null);
    }
    await _refresh();
  }

  Future<void> _callNext() {
    final t = context.l10n;
    final services = AppScope.read(context);
    final hospitalId = services.session.activeHospitalId;
    if (hospitalId == null) return Future.value();
    return _runDesk(
      DeskCall.callNext,
      () async {
        final called = await services.reception.callNext(hospitalId);
        return t.queueCalledNext('${called.tokenNumber ?? '—'}');
      },
      (error) => deskErrorMessage(
        t,
        error,
        conflict: t.queueDoctorBusy,
        notFound: t.queueNobodyToCall,
      ),
    );
  }

  Future<void> _issueToken(List<Appointment> issueable) async {
    final t = context.l10n;
    final reception = AppScope.read(context).reception;
    if (issueable.isEmpty) {
      setState(() {
        _notice = null;
        _actionError = t.queueNoBooked;
      });
      return;
    }
    final chosen = await chooseAppointmentToIssue(context, issueable);
    if (chosen == null || !mounted) return;
    await _runDesk(DeskCall.issue, () async {
      final token = await reception.checkIn(chosen.id);
      return t.queueTokenIssued(
        '${token.tokenNumber ?? '—'}',
        chosen.patientName ?? t.patientLabel,
      );
    }, (error) => deskErrorMessage(t, error));
  }

  List<Widget> _deskActions(AppLocalizations t) {
    final tokens = _loader.data ?? const <QueueToken>[];
    final issueable = issueableAppointments(_booked, tokens);
    final idle = !_loader.loading && _deskCall == null;
    final anyWaiting = tokens.any((x) => x.status == 'Waiting');
    return [
      HmsButton(
        key: const ValueKey('queue-issue-token'),
        label: issueable.isEmpty
            ? t.queueIssueToken
            : t.queueIssueTokenCount('${issueable.length}'),
        icon: LucideIcons.ticket,
        variant: HmsButtonVariant.secondary,
        onPressed: idle ? () => _issueToken(issueable) : null,
      ),
      HmsButton(
        key: const ValueKey('queue-call-next'),
        label: t.queueCallNext,
        icon: LucideIcons.megaphone,
        onPressed: idle && anyWaiting ? _callNext : null,
      ),
    ];
  }

  Future<void> _move(QueueToken token, QueueAction action) async {
    if (_busy.contains(token.id)) return;
    final t = context.l10n;
    if (action == QueueAction.skip || action == QueueAction.noShow) {
      final confirmed = await showHmsConfirm(
        context,
        title: action == QueueAction.skip ? t.skipTokenTitle : t.noShowTitle,
        message: t.queueMoveConfirm('${token.tokenNumber ?? '—'}'),
        confirmLabel: queueActionLabel(t, action),
        destructive: true,
      );
      if (!confirmed || !mounted) return;
    }
    setState(() {
      _busy.add(token.id);
      _actionError = null;
    });
    try {
      final moved = await _repository.moveToken(token.id, action);
      final rows = _loader.data ?? const <QueueToken>[];
      _loader.replace([
        for (final row in rows) row.id == moved.id ? moved : row,
      ]);
    } catch (error) {
      if (mounted) {
        final t = context.l10n;
        // A queue move is only refused as a conflict when this doctor already
        // has a patient in consultation; it is not a signed record.
        final doctorBusy =
            error is ApiException && error.kind == ApiErrorKind.conflict;
        setState(
          () => _actionError = doctorBusy
              ? t.queueDoctorBusy
              : clinicalErrorMessage(t, error),
        );
      }
    } finally {
      if (mounted) setState(() => _busy.remove(token.id));
    }
    // The server recalculates positions and estimates for everyone.
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: t.navQueue,
          description: widget.desk
              ? t.deskQueueIntro(
                  AppScope.read(context).session.state.activeHospital?.name ??
                      '',
                )
              : widget.readOnly
              ? t.receptionQueueIntro
              : t.doctorQueueIntro,
          actions: [
            if (widget.desk) ..._deskActions(t),
            // Rebuilt with the loader, so the button is enabled again once
            // the first load finishes.
            ListenableBuilder(
              listenable: _loader,
              builder: (context, _) => HmsButton(
                label: t.refresh,
                icon: LucideIcons.refreshCw,
                variant: HmsButtonVariant.secondary,
                onPressed: _loader.loading ? null : _refresh,
              ),
            ),
          ],
        ),
        if (_checkedAt != null) ...[
          const SizedBox(height: AppSpacing.x2),
          Text(
            t.lastChecked(formatClock(t, _checkedAt)),
            style: AppTypography.small(color: AppColors.onCardMuted),
          ),
        ],
        const SizedBox(height: AppSpacing.x4),
        if (_notice != null) ...[
          HmsAlert(tone: AlertTone.success, title: _notice!),
          const SizedBox(height: AppSpacing.x4),
        ],
        if (widget.desk && _bookedFailed) ...[
          HmsAlert(tone: AlertTone.warning, title: t.queueBookedFailed),
          const SizedBox(height: AppSpacing.x4),
        ],
        if (_actionError != null) ...[
          HmsAlert(
            tone: AlertTone.danger,
            title: t.queueMoveFailed,
            message: _actionError,
          ),
          const SizedBox(height: AppSpacing.x4),
        ],
        RecordSection<List<QueueToken>>(
          loader: _loader,
          builder: (context, tokens) {
            final departments = {
              for (final token in tokens)
                if (token.department?.isNotEmpty ?? false) token.department!,
            }.toList()..sort();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StatusTiles(
                  tokens: tokens,
                  selected: _tile,
                  onTap: (tile) =>
                      setState(() => _tile = _tile == tile ? null : tile),
                ),
                const SizedBox(height: AppSpacing.x4),
                HmsSearchField(
                  key: const ValueKey('queue-search'),
                  hint: t.queueSearchHint,
                  onChanged: (text) => setState(() => _search = text),
                ),
                const SizedBox(height: AppSpacing.x3),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilterMenu<String>(
                    value: _department,
                    options: [
                      ('', t.queueAllDepartments),
                      for (final d in departments) (d, d),
                    ],
                    onSelected: (d) => setState(() => _department = d),
                  ),
                ),
                const SizedBox(height: AppSpacing.x4),
                _Board(
                  tokens: _filtered(tokens),
                  busy: _busy,
                  onMove: _move,
                  readOnly: widget.readOnly,
                  desk: widget.desk,
                  title: _tile == null ? null : _tileLabel(t, _tile!),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Statuses behind each tile (queue.jsx counts).
const _tileStatuses = {
  'Waiting': {'Waiting'},
  'Called': {'Called', 'Acknowledged', 'Ready'},
  'InConsultation': {'In Consultation'},
  'Completed': {'Completed'},
};

String _tileLabel(AppLocalizations t, String tile) => switch (tile) {
  'Waiting' => t.queueTileWaiting,
  'Called' => t.queueTileCalled,
  'InConsultation' => t.queueTileInConsultation,
  _ => t.queueTileCompleted,
};

/// The four status tiles; tapping one lists only that status.
class _StatusTiles extends StatelessWidget {
  const _StatusTiles({
    required this.tokens,
    required this.selected,
    required this.onTap,
  });

  final List<QueueToken> tokens;
  final String? selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    const icons = {
      'Waiting': (LucideIcons.listOrdered, HmsTone.warning),
      'Called': (LucideIcons.bellRing, HmsTone.brand),
      'InConsultation': (LucideIcons.stethoscope, HmsTone.accent),
      'Completed': (LucideIcons.circleCheck, HmsTone.success),
    };
    return StatTileGrid(
      children: [
        for (final MapEntry(key: tile, value: statuses)
            in _tileStatuses.entries)
          GestureDetector(
            key: ValueKey('queue-tile-$tile'),
            onTap: () => onTap(tile),
            child: Opacity(
              opacity: selected == null || selected == tile ? 1 : 0.6,
              child: StatTile(
                label: _tileLabel(t, tile),
                value:
                    '${tokens.where((x) => statuses.contains(x.status)).length}',
                icon: icons[tile]!.$1,
                tone: icons[tile]!.$2,
              ),
            ),
          ),
      ],
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({
    required this.tokens,
    required this.busy,
    required this.onMove,
    required this.readOnly,
    this.desk = false,
    this.title,
  });

  final bool desk;

  /// When a tile is chosen: one list of [tokens] under this title.
  final String? title;
  final bool readOnly;
  final List<QueueToken> tokens;
  final Set<int> busy;
  final Future<void> Function(QueueToken, QueueAction) onMove;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    List<QueueToken> where(Set<String> statuses) => [
      for (final token in tokens)
        if (statuses.contains(token.status)) token,
    ]..sort((a, b) => (a.tokenNumber ?? 0).compareTo(b.tokenNumber ?? 0));
    final serving = where({'In Consultation'});
    final called = where({'Called', 'Acknowledged', 'Ready'});
    final waiting = where({'Waiting'});
    // Web parity: skipped and no-show tokens can go back to the queue.
    final missed = where({'Skipped', 'No Show'});
    final done =
        tokens.length -
        serving.length -
        called.length -
        waiting.length -
        missed.length;
    Widget group(String title, List<QueueToken> rows, String empty) => HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(title: '$title (${rows.length})'),
          if (rows.isEmpty)
            HmsEmptyState(compact: true, title: empty)
          else
            HmsDividedColumn(
              children: [
                for (final token in rows)
                  _TokenRow(
                    token: token,
                    busy: busy.contains(token.id),
                    onMove: onMove,
                    readOnly: readOnly,
                    desk: desk,
                  ),
              ],
            ),
        ],
      ),
    );
    final heading = title;
    if (heading != null) {
      return group(
        heading,
        [...tokens]
          ..sort((a, b) => (a.tokenNumber ?? 0).compareTo(b.tokenNumber ?? 0)),
        t.queueNoMatch,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        group(t.nowServing, serving, t.nobodyInConsultation),
        const SizedBox(height: AppSpacing.x4),
        group(t.calledPatients, called, t.nobodyCalled),
        const SizedBox(height: AppSpacing.x4),
        group(t.waitingPatients, waiting, t.nobodyWaiting),
        const SizedBox(height: AppSpacing.x4),
        if (missed.isNotEmpty) ...[
          group(t.queueMissedGroup, missed, ''),
          const SizedBox(height: AppSpacing.x4),
        ],
        Text(t.queueFinishedToday(done), style: AppTypography.small()),
      ],
    );
  }
}

class _TokenRow extends StatelessWidget {
  const _TokenRow({
    required this.token,
    required this.busy,
    required this.onMove,
    required this.readOnly,
    this.desk = false,
  });

  final bool readOnly;

  /// The desk moves tokens but does not open consultations.
  final bool desk;
  final QueueToken token;
  final bool busy;
  final Future<void> Function(QueueToken, QueueAction) onMove;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final minutes = token.estimatedWaitMinutes;
    return Padding(
      padding: AppSpacing.cardRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '#${token.tokenNumber ?? '—'}',
                style: AppTypography.style(
                  20,
                  weight: FontWeight.w700,
                  color: AppColors.onCard,
                ),
              ),
              const SizedBox(width: AppSpacing.x3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      token.patientName ?? t.patientLabel,
                      style: AppTypography.body(weight: FontWeight.w600),
                    ),
                    Text(
                      [
                        ?token.department,
                        if (token.queuePosition != null)
                          t.positionShort('${token.queuePosition}'),
                        if (minutes != null) t.estimatedWaitShort('$minutes'),
                      ].join(' · '),
                      style: AppTypography.small(),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: token.status),
            ],
          ),
          if (!readOnly) ...[
            const SizedBox(height: AppSpacing.x2),
            Wrap(
              spacing: AppSpacing.x2,
              runSpacing: AppSpacing.x2,
              children: [
                for (final action in actionsFor(token.status))
                  HmsButton(
                    key: ValueKey('queue-${token.id}-${action.path}'),
                    label: queueActionLabel(t, action),
                    size: HmsButtonSize.small,
                    surface: HmsSurface.card,
                    variant:
                        action == QueueAction.skip ||
                            action == QueueAction.noShow
                        ? HmsButtonVariant.secondary
                        : HmsButtonVariant.primary,
                    loading: busy,
                    onPressed: busy ? null : () => onMove(token, action),
                  ),
                if (token.visitId != null && !desk)
                  HmsButton(
                    label: t.openConsultation,
                    size: HmsButtonSize.small,
                    surface: HmsSurface.card,
                    variant: HmsButtonVariant.ghost,
                    onPressed: () =>
                        context.go(DoctorRoutes.visit(token.visitId!)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

String queueActionLabel(AppLocalizations t, QueueAction action) =>
    switch (action) {
      QueueAction.call => t.queueCall,
      QueueAction.startConsultation => t.queueStartConsultation,
      QueueAction.complete => t.queueComplete,
      QueueAction.skip => t.queueSkip,
      QueueAction.noShow => t.queueNoShow,
      QueueAction.requeue => t.queueRequeue,
    };
