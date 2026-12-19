import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/data/reception_repository.dart' show minRemovalReason;
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/visit_documents.dart';
import 'consultation_sections.dart';

/// Most catalogue suggestions shown under the service name.
const _maxSuggestions = 6;

String serviceOrderStatusLabel(AppLocalizations t, String status) =>
    switch (status) {
      'Pending' => t.soStatusPending,
      'Completed' => t.soStatusCompleted,
      'Cancelled' => t.soStatusCancelled,
      _ => status,
    };

/// Web consultation tab "Service orders": what was ordered on this visit,
/// added, edited and removed (with a reason) while the visit is open.
class ServiceOrdersSection extends StatefulWidget {
  const ServiceOrdersSection({super.key, required this.context});

  final ConsultationContext context;

  @override
  State<ServiceOrdersSection> createState() => _ServiceOrdersSectionState();
}

class _ServiceOrdersSectionState extends State<ServiceOrdersSection> {
  ConsultationContext get _c => widget.context;
  late final _repo = AppScope.read(context).visitDocuments;
  late final RecordLoader<List<ServiceOrder>> _loader = RecordLoader(
    () => _repo.serviceOrders(_c.visit.id),
  );
  List<CatalogueService> _catalogue = const [];
  String? _notice;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loader.load();
    _loadCatalogue();
  }

  @override
  void dispose() {
    _loader.dispose();
    super.dispose();
  }

  Future<void> _loadCatalogue() async {
    final hospital = _c.visit.hospitalId;
    if (hospital == null) return;
    try {
      final rows = await _repo.serviceCatalogue(hospital);
      if (mounted) setState(() => _catalogue = rows);
    } on Object {
      // Suggestions only help typing; any service name can still be ordered.
      if (mounted) setState(() => _catalogue = const []);
    }
  }

  Future<void> _open({ServiceOrder? editing}) async {
    final t = context.l10n;
    setState(() => _notice = _error = null);
    final saved = await _showOrderForm(context, _c, _repo, _catalogue, editing);
    if (saved == null || !mounted) return;
    setState(() => _notice = editing == null ? t.soAdded : t.soUpdated);
    await _loader.load();
  }

  Future<void> _remove(ServiceOrder order) async {
    final t = context.l10n;
    setState(() => _notice = _error = null);
    final reason = await _askReason(context);
    if (reason == null || !mounted) return;
    try {
      await _repo.removeServiceOrder(order.id, reason);
      if (mounted) setState(() => _notice = t.soDeleted);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    }
    await _loader.load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final canWrite = _c.canWrite;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(title: t.soTitle, icon: LucideIcons.clipboardList),
          if (_notice != null || _error != null || canWrite)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.x4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_notice != null) ...[
                    HmsAlert(tone: AlertTone.success, title: _notice!),
                    const SizedBox(height: AppSpacing.x3),
                  ],
                  if (_error != null) ...[
                    HmsAlert(tone: AlertTone.danger, title: _error!),
                    const SizedBox(height: AppSpacing.x3),
                  ],
                  if (canWrite)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: HmsButton(
                        key: const ValueKey('so-new'),
                        label: t.soAddTitle,
                        icon: LucideIcons.plus,
                        size: HmsButtonSize.small,
                        surface: HmsSurface.card,
                        onPressed: () => _open(),
                      ),
                    ),
                ],
              ),
            ),
          RecordSection<List<ServiceOrder>>(
            loader: _loader,
            builder: (context, orders) => orders.isEmpty
                ? HmsEmptyState(
                    compact: true,
                    icon: LucideIcons.clipboardList,
                    title: t.soNone,
                  )
                : HmsDividedColumn(
                    children: [for (final o in orders) _row(t, o, canWrite)],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _row(AppLocalizations t, ServiceOrder o, bool canWrite) => Padding(
    padding: AppSpacing.cardRow,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                o.serviceName,
                style: AppTypography.body(weight: FontWeight.w600),
              ),
              Text(
                [
                  t.soQtyLine('${o.quantity}'),
                  if (o.remarks.isNotEmpty) o.remarks,
                ].join(' · '),
                style: AppTypography.small(),
              ),
              const SizedBox(height: AppSpacing.x1),
              StatusBadge(
                status: o.status,
                label: serviceOrderStatusLabel(t, o.status),
              ),
            ],
          ),
        ),
        if (canWrite) ...[
          IconButton(
            key: ValueKey('so-edit-${o.id}'),
            tooltip: t.ptEdit,
            icon: const Icon(LucideIcons.pencil, size: 18),
            onPressed: () => _open(editing: o),
          ),
          IconButton(
            key: ValueKey('so-remove-${o.id}'),
            tooltip: t.ptRemove,
            icon: const Icon(LucideIcons.trash2, size: 18),
            onPressed: () => _remove(o),
          ),
        ],
      ],
    ),
  );
}

/// Web RemoveRecordDialog: why the order was entered in error (at least
/// [minRemovalReason] letters). Null when kept.
Future<String?> _askReason(BuildContext context) {
  final t = context.l10n;
  final ready = ValueNotifier<String?>(null);
  return showHmsModal<String>(
    context,
    title: t.soRemoveTitle,
    description: t.soRemoveMessage,
    body: _ReasonField(ready: ready),
    actions: (dialogContext) => [
      HmsButton(
        label: t.cancel,
        variant: HmsButtonVariant.secondary,
        surface: HmsSurface.card,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
      ValueListenableBuilder<String?>(
        valueListenable: ready,
        builder: (_, reason, _) => HmsButton(
          key: const ValueKey('so-remove-confirm'),
          label: t.ptRemove,
          variant: HmsButtonVariant.danger,
          surface: HmsSurface.card,
          onPressed: reason == null
              ? null
              : () => Navigator.of(dialogContext).pop(reason),
        ),
      ),
    ],
  ).whenComplete(ready.dispose);
}

/// Owns its controller, so it lives exactly as long as the sheet.
class _ReasonField extends StatefulWidget {
  const _ReasonField({required this.ready});

  final ValueNotifier<String?> ready;

  @override
  State<_ReasonField> createState() => _ReasonFieldState();
}

class _ReasonFieldState extends State<_ReasonField> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final reason = _controller.text.trim();
      widget.ready.value = reason.length >= minRemovalReason ? reason : null;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.ptRemoveKept, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x3),
        HmsTextField(
          key: const ValueKey('so-reason'),
          label: t.ptRemoveReason,
          controller: _controller,
          required: true,
          placeholder: t.ptRemoveReasonHint,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}

Future<ServiceOrder?> _showOrderForm(
  BuildContext context,
  ConsultationContext c,
  VisitDocumentsRepository repo,
  List<CatalogueService> catalogue,
  ServiceOrder? editing,
) {
  final t = context.l10n;
  final form = GlobalKey<_OrderFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<ServiceOrder>(
    context,
    title: editing == null ? t.soAddTitle : t.soEditTitle,
    body: _OrderForm(
      key: form,
      c: c,
      repo: repo,
      catalogue: catalogue,
      editing: editing,
      saving: saving,
    ),
    actions: (dialogContext) => [
      HmsButton(
        label: t.cancel,
        variant: HmsButtonVariant.secondary,
        surface: HmsSurface.card,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
      ValueListenableBuilder<bool>(
        valueListenable: saving,
        builder: (_, busy, _) => HmsButton(
          key: const ValueKey('so-save'),
          label: editing == null ? t.soAdd : t.apptSaveChanges,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _OrderForm extends StatefulWidget {
  const _OrderForm({
    super.key,
    required this.c,
    required this.repo,
    required this.catalogue,
    required this.editing,
    required this.saving,
  });

  final ConsultationContext c;
  final VisitDocumentsRepository repo;
  final List<CatalogueService> catalogue;
  final ServiceOrder? editing;
  final ValueNotifier<bool> saving;

  @override
  State<_OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends State<_OrderForm> {
  late final ServiceOrder? _o = widget.editing;
  late final _service = TextEditingController(text: _o?.serviceName ?? '');
  late final _quantity = TextEditingController(text: '${_o?.quantity ?? 1}');
  late final _remarks = TextEditingController(text: _o?.remarks ?? '');
  late String _status = _o?.status ?? serviceOrderStatuses.first;

  /// The name last taken from the suggestions (none are shown for it).
  String _pickedName = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _pickedName = _service.text;
    _service.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _service.dispose();
    _quantity.dispose();
    _remarks.dispose();
    super.dispose();
  }

  List<CatalogueService> get _suggestions {
    final q = _service.text.trim().toLowerCase();
    if (q.length < 2 || _service.text == _pickedName) return const [];
    return [
      for (final s in widget.catalogue)
        if (s.name.toLowerCase().contains(q)) s,
    ].take(_maxSuggestions).toList();
  }

  void _pick(CatalogueService s) {
    _pickedName = s.name;
    _service.text = s.name;
  }

  Future<void> submit() async {
    final t = context.l10n;
    final quantity = int.tryParse(_quantity.text.trim());
    final problem = _service.text.trim().isEmpty
        ? t.soNameRequired
        : quantity == null || quantity < 1
        ? t.soQuantityInvalid
        : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      final saved = await widget.repo.saveServiceOrder(
        ServiceOrderDraft(
          visitId: widget.c.visit.id,
          serviceName: _service.text,
          quantity: quantity!,
          status: _status,
          remarks: _remarks.text,
        ),
        id: _o?.id,
      );
      if (mounted) Navigator.of(context).pop(saved);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    const gap = SizedBox(height: AppSpacing.x3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap,
        ],
        HmsTextField(
          key: const ValueKey('so-service'),
          label: t.soService,
          controller: _service,
          required: true,
          placeholder: t.soServiceHint,
        ),
        for (final s in _suggestions)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(s.name),
            subtitle: s.category.isEmpty ? null : Text(s.category),
            onTap: () => _pick(s),
          ),
        gap,
        HmsTextField(
          key: const ValueKey('so-quantity'),
          label: t.soQuantity,
          controller: _quantity,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        gap,
        DropdownButtonFormField<String>(
          key: const ValueKey('so-status'),
          initialValue: _status,
          isExpanded: true,
          decoration: InputDecoration(labelText: t.status),
          items: [
            for (final s in {...serviceOrderStatuses, _status})
              DropdownMenuItem(
                value: s,
                child: Text(serviceOrderStatusLabel(t, s)),
              ),
          ],
          onChanged: (s) => setState(() => _status = s ?? _status),
        ),
        gap,
        HmsTextField(
          key: const ValueKey('so-remarks'),
          label: t.soRemarks,
          controller: _remarks,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
