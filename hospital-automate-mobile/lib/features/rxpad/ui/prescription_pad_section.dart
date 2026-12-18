import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../doctor/ui/consultation_sections.dart';
import '../../patient/record_loader.dart';
import '../data/ink.dart';
import '../data/page_session.dart';
import '../data/pending_store.dart';
import '../data/rxpad_models.dart';
import '../data/rxpad_repository.dart';
import 'pad_editor.dart';

/// The visit's Digital Prescription Pad: handwritten, one document per visit,
/// never a pharmacy order and never converted into structured prescriptions.
class PrescriptionPadSection extends StatefulWidget {
  const PrescriptionPadSection({super.key, required this.context});

  final ConsultationContext context;

  @override
  State<PrescriptionPadSection> createState() => _PrescriptionPadSectionState();
}

class _PrescriptionPadSectionState extends State<PrescriptionPadSection> {
  ConsultationContext get _c => widget.context;
  late final RxpadRepository _repo = AppScope.read(context).rxpad;
  late final PendingInkStore _store = AppScope.read(context).rxpadPending;
  late final RecordLoader<List<HandwrittenRx>> _loader = RecordLoader(
    () => _repo.forVisit(_c.visit.id),
  );

  HandwrittenRx? _rx;
  List<HandwrittenRx> _docs = [];
  int _pageIndex = 0;
  PageSession? _session;
  String? _error;
  bool _busy = false;
  int _sessionRequest = 0;

  @override
  void initState() {
    super.initState();
    _loader.addListener(_loaded);
    _loader.load();
  }

  @override
  void dispose() {
    _loader.removeListener(_loaded);
    _loader.dispose();
    // Let the last strokes reach the server before the session goes away.
    final session = _session;
    session?.flush().whenComplete(session.dispose);
    super.dispose();
  }

  void _loaded() {
    final rows = _loader.data;
    if (rows != null && !_loader.loading) {
      _docs = [...rows]..sort((a, b) => a.id.compareTo(b.id));
      if (_rx == null && _docs.isNotEmpty) {
        // The newest live document: an open amendment, not the original.
        _show(
          _docs.lastWhere(
            (r) => r.status != RxStatus.voided,
            orElse: () => _docs.last,
          ),
          0,
        );
      }
    }
    if (mounted) setState(() {});
  }

  void _remember(HandwrittenRx rx) {
    final index = _docs.indexWhere((d) => d.id == rx.id);
    _docs = index < 0
        ? [..._docs, rx]
        : [for (final d in _docs) d.id == rx.id ? rx : d];
  }

  /// After the server locked or changed the document elsewhere: start over.
  void _reload() {
    _rx = null;
    _loader.load();
  }

  bool get _mayWrite => _c.canWrite && (_rx?.canWrite ?? false);

  Future<void> _show(HandwrittenRx rx, int index) async {
    final request = ++_sessionRequest;
    final previous = _session;
    if (previous != null) await previous.flush();
    final safe = rx.pages.isEmpty ? 0 : index.clamp(0, rx.pages.length - 1);
    if (rx.pages.isEmpty) {
      _remember(rx);
      setState(() {
        _rx = rx;
        _session = null;
      });
      return;
    }
    final page = rx.pages[safe];
    try {
      final content = await _repo.page(rx.id, page.pageId);
      if (!mounted || request != _sessionRequest) return;
      final session = PageSession(
        repository: _repo,
        store: _store,
        prescriptionId: rx.id,
        page: page,
        revision: content.revision,
        initial: InkDocument.fromJson(content.document),
        editable: rx.isEditable && _c.canWrite && rx.canWrite,
      );
      await session.recover();
      if (!mounted || request != _sessionRequest) {
        session.dispose();
        return;
      }
      previous?.dispose();
      _remember(rx);
      setState(() {
        _rx = rx;
        _pageIndex = safe;
        _session = session;
        _error = null;
      });
    } on ApiException catch (error) {
      if (mounted && request == _sessionRequest) {
        setState(() => _error = apiErrorMessage(context.l10n, error));
      }
    }
  }

  Future<void> _run(
    Future<HandwrittenRx> Function() action, {
    int? page,
  }) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saved = await _session?.flush() ?? true;
      if (!saved) {
        setState(() => _error = context.l10n.rxFailed);
        return;
      }
      final next = await action();
      if (!mounted) return;
      await _show(next, page ?? _pageIndex);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = apiErrorMessage(context.l10n, error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmAnd(
    String title,
    String message,
    Future<HandwrittenRx> Function() action,
  ) async {
    final yes = await showHmsConfirm(
      context,
      title: title,
      message: message,
      confirmLabel: title,
    );
    if (yes && mounted) await _run(action);
  }

  Future<void> _deletePage() async {
    final t = context.l10n;
    final rx = _rx;
    final session = _session;
    if (rx == null || session == null || rx.pages.length < 2) return;
    final yes = await showHmsConfirm(
      context,
      title: t.rxDeletePage,
      message: t.rxDeletePageAsk,
      confirmLabel: t.rxDeletePage,
      destructive: true,
    );
    if (!yes || !mounted) return;
    setState(() => _busy = true);
    try {
      await _repo.removePage(rx.id, session.page.pageId);
      await _store.delete(pendingKey(rx.id, session.page.pageId));
      final fresh = await _repo.get(rx.id);
      if (mounted) {
        await _show(fresh, (_pageIndex - 1).clamp(0, fresh.pages.length - 1));
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(t, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _voidIt() async {
    final t = context.l10n;
    final controller = TextEditingController();
    final reason = await showHmsModal<String>(
      context,
      title: t.rxVoid,
      body: HmsTextField(label: t.rxVoidReason, controller: controller),
      actions: (dialogContext) => [
        HmsButton(
          label: t.rxVoid,
          variant: HmsButtonVariant.danger,
          surface: HmsSurface.card,
          onPressed: () =>
              Navigator.of(dialogContext).pop(controller.text.trim()),
        ),
      ],
    );
    controller.dispose();
    if (reason == null || reason.isEmpty || !mounted) return;
    await _run(() => _repo.voidIt(_rx!.id, reason));
  }

  Future<void> _showPdf() async {
    final rx = _rx;
    if (rx == null) return;
    setState(() => _busy = true);
    try {
      final saved = await _session?.flush() ?? true;
      if (!saved) {
        setState(() => _error = context.l10n.rxFailed);
        return;
      }
      final bytes = await _repo.pdf(rx.id);
      if (!mounted) return;
      await AppScope.read(context).deviceFiles
          .showPdf('${rx.reference}.pdf', bytes);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = apiErrorMessage(context.l10n, error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _statusText(String status) {
    final t = context.l10n;
    return switch (status) {
      RxStatus.draft => t.rxStatusDraft,
      RxStatus.finalized => t.rxStatusFinalized,
      RxStatus.signed => t.rxStatusSigned,
      RxStatus.voided => t.rxStatusVoided,
      _ => status,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final rx = _rx;
    final canOpen =
        _c.canWrite && _loader.data != null && !_loader.loading && rx == null;
    return HmsCard(
      key: const Key('prescription-pad'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.rxTitle,
            icon: LucideIcons.penLine,
            trailing: rx == null
                ? null
                : Text(
                    '${rx.reference} · ${_statusText(rx.status)}',
                    key: const Key('rx-status'),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.rxHint),
                const SizedBox(height: AppSpacing.x3),
                if (_loader.error != null)
                  HmsAlert(
                    tone: AlertTone.danger,
                    title: t.rxLoadFailed,
                    action: HmsButton(
                      label: t.retry,
                      size: HmsButtonSize.small,
                      onPressed: _loader.load,
                    ),
                  )
                else if (_loader.data == null)
                  const HmsLoading()
                else if (rx == null && !canOpen)
                  HmsAlert(title: t.rxReadOnly)
                else if (rx == null)
                  HmsButton(
                    key: const Key('open-pad'),
                    label: t.rxOpen,
                    icon: LucideIcons.penLine,
                    loading: _busy,
                    onPressed: () => _run(() => _repo.open(_c.visit.id)),
                  )
                else
                  ..._pad(rx),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.x2),
                  HmsAlert(tone: AlertTone.danger, title: _error!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _pad(HandwrittenRx rx) {
    final t = context.l10n;
    final session = _session;
    final canEdit = rx.isEditable && _mayWrite;
    return [
      if (_docs.length > 1) ...[
        Wrap(
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            for (final doc in _docs)
              ChoiceChip(
                key: Key('doc-chip-${doc.id}'),
                label: Text('${doc.reference} · ${_statusText(doc.status)}'),
                selected: doc.id == rx.id,
                onSelected: _busy || doc.id == rx.id
                    ? null
                    : (_) => _show(doc, 0),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x3),
      ],
      Wrap(
        spacing: AppSpacing.x2,
        runSpacing: AppSpacing.x2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < rx.pages.length; i++)
            ChoiceChip(
              key: Key('page-chip-$i'),
              label: Text('${t.rxPage} ${i + 1}'),
              selected: i == _pageIndex,
              onSelected: _busy ? null : (_) => _show(rx, i),
            ),
          if (canEdit)
            HmsButton(
              key: const Key('add-page'),
              label: t.rxAddPage,
              icon: LucideIcons.plus,
              size: HmsButtonSize.small,
              variant: HmsButtonVariant.secondary,
              surface: HmsSurface.card,
              onPressed: _busy
                  ? null
                  : () =>
                        _run(() => _repo.addPage(rx.id), page: rx.pages.length),
            ),
          if (canEdit && rx.pages.length > 1)
            HmsButton(
              key: const Key('delete-page'),
              label: t.rxDeletePage,
              icon: LucideIcons.trash2,
              size: HmsButtonSize.small,
              variant: HmsButtonVariant.secondary,
              surface: HmsSurface.card,
              onPressed: _busy ? null : _deletePage,
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.x3),
      if (session != null)
        PageEditor(
          key: ValueKey('${rx.id}-${session.page.pageId}'),
          session: session,
          paper: rx.paper,
          pageNumber: _pageIndex + 1,
          pageCount: rx.pages.length,
          status: rx.status,
          onReload: _reload,
        ),
      const SizedBox(height: AppSpacing.x3),
      Wrap(
        spacing: AppSpacing.x2,
        runSpacing: AppSpacing.x2,
        children: [
          HmsButton(
            key: const Key('pdf'),
            label: t.rxPdf,
            icon: LucideIcons.fileText,
            size: HmsButtonSize.small,
            variant: HmsButtonVariant.secondary,
            surface: HmsSurface.card,
            onPressed: _busy ? null : _showPdf,
          ),
          if (rx.status == RxStatus.draft && _mayWrite)
            HmsButton(
              key: const Key('finalize'),
              label: t.rxFinalize,
              size: HmsButtonSize.small,
              onPressed: _busy
                  ? null
                  : () => _confirmAnd(
                      t.rxFinalize,
                      t.rxFinalizeAsk,
                      () => _repo.finalize(rx.id),
                    ),
            ),
          if (rx.status == RxStatus.finalized && _mayWrite)
            HmsButton(
              key: const Key('sign'),
              label: t.rxSign,
              size: HmsButtonSize.small,
              onPressed: _busy
                  ? null
                  : () => _confirmAnd(
                      t.rxSign,
                      t.rxSignAsk,
                      () => _repo.sign(rx.id),
                    ),
            ),
          if (rx.canAmend &&
              (rx.status == RxStatus.finalized || rx.status == RxStatus.signed))
            HmsButton(
              key: const Key('amend'),
              label: t.rxAmend,
              size: HmsButtonSize.small,
              variant: HmsButtonVariant.secondary,
              surface: HmsSurface.card,
              onPressed: _busy
                  ? null
                  : () => _run(() => _repo.amend(rx.id), page: 0),
            ),
          if (rx.canVoid && rx.status != RxStatus.voided)
            HmsButton(
              key: const Key('void'),
              label: t.rxVoid,
              size: HmsButtonSize.small,
              variant: HmsButtonVariant.danger,
              surface: HmsSurface.card,
              onPressed: _busy ? null : _voidIt,
            ),
        ],
      ),
    ];
  }
}
