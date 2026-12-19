import 'package:material_ui/material_ui.dart';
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
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/inventory_repository.dart';

/// The web Inventory "Suppliers" tab: the list, and add/edit for the store.
class SuppliersPanel extends StatefulWidget {
  const SuppliersPanel({
    super.key,
    required this.loader,
    required this.canEdit,
  });

  final RecordLoader<List<Supplier>> loader;
  final bool canEdit;

  @override
  State<SuppliersPanel> createState() => _SuppliersPanelState();
}

class _SuppliersPanelState extends State<SuppliersPanel> {
  String? _notice;

  Future<void> _open([Supplier? supplier]) async {
    final t = context.l10n;
    setState(() => _notice = null);
    final saved = await _showSupplierForm(context, supplier);
    if (saved != true || !mounted) return;
    setState(() => _notice = supplier == null ? t.supAdded : t.supUpdated);
    await widget.loader.load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.canEdit) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: HmsButton(
              key: const ValueKey('supplier-add'),
              label: t.supAdd,
              icon: LucideIcons.plus,
              onPressed: _open,
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
        ],
        if (_notice != null) ...[
          HmsAlert(tone: AlertTone.success, title: _notice!),
          const SizedBox(height: AppSpacing.x3),
        ],
        RecordSection<List<Supplier>>(
          loader: widget.loader,
          builder: (context, suppliers) => HmsCard(
            child: suppliers.isEmpty
                ? HmsEmptyState(
                    compact: true,
                    title: t.supNone,
                    description: t.supNoneHint,
                  )
                : HmsDividedColumn(
                    children: [for (final s in suppliers) _row(t, s)],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _row(AppLocalizations t, Supplier s) => Padding(
    padding: AppSpacing.cardRow,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.name, style: AppTypography.body(weight: FontWeight.w600)),
              if ([s.contactPerson, s.phone, s.email].any((v) => v.isNotEmpty))
                Text(
                  [
                    s.contactPerson,
                    s.phone,
                    s.email,
                  ].where((v) => v.isNotEmpty).join(' · '),
                  style: AppTypography.small(),
                ),
              const SizedBox(height: AppSpacing.x1),
              StatusBadge(
                status: s.isActive ? 'Active' : 'Inactive',
                label: s.isActive ? t.supActive : t.supInactive,
              ),
            ],
          ),
        ),
        if (widget.canEdit)
          IconButton(
            key: ValueKey('supplier-edit-${s.id}'),
            tooltip: t.supEditTitle(s.name),
            icon: const Icon(LucideIcons.pencil, size: 18),
            onPressed: () => _open(s),
          ),
      ],
    ),
  );
}

Future<bool?> _showSupplierForm(BuildContext context, Supplier? supplier) {
  final t = context.l10n;
  final form = GlobalKey<_SupplierFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<bool>(
    context,
    title: supplier == null ? t.supAdd : t.supEditTitle(supplier.name),
    body: _SupplierForm(key: form, supplier: supplier, saving: saving),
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
          key: const ValueKey('supplier-save'),
          label: supplier == null ? t.supAdd : t.apptSaveChanges,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _SupplierForm extends StatefulWidget {
  const _SupplierForm({
    super.key,
    required this.supplier,
    required this.saving,
  });

  final Supplier? supplier;
  final ValueNotifier<bool> saving;

  @override
  State<_SupplierForm> createState() => _SupplierFormState();
}

class _SupplierFormState extends State<_SupplierForm> {
  late final _name = TextEditingController(text: widget.supplier?.name);
  late final _contact = TextEditingController(
    text: widget.supplier?.contactPerson,
  );
  late final _phone = TextEditingController(text: widget.supplier?.phone);
  late final _email = TextEditingController(text: widget.supplier?.email);
  late final _address = TextEditingController(text: widget.supplier?.address);
  late bool _active = widget.supplier?.isActive ?? true;
  String? _nameError;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _contact, _phone, _email, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    final t = context.l10n;
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = t.supNameRequired);
      return;
    }
    setState(() => _nameError = _error = null);
    final services = AppScope.read(context);
    widget.saving.value = true;
    try {
      await services.inventory.saveSupplier(
        SupplierDraft(
          name: _name.text,
          contactPerson: _contact.text,
          phone: _phone.text,
          email: _email.text,
          address: _address.text,
          isActive: _active,
        ),
        services.session.activeHospitalId ?? 0,
        id: widget.supplier?.id,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    Widget gap() => const SizedBox(height: AppSpacing.x3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap(),
        ],
        HmsTextField(
          key: const ValueKey('supplier-name'),
          label: t.supName,
          controller: _name,
          required: true,
          error: _nameError,
        ),
        gap(),
        HmsTextField(label: t.supContact, controller: _contact),
        gap(),
        HmsTextField(
          label: t.ptPhone,
          controller: _phone,
          keyboardType: TextInputType.phone,
        ),
        gap(),
        HmsTextField(
          label: t.supEmail,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
        ),
        gap(),
        HmsTextField(label: t.supAddress, controller: _address),
        if (widget.supplier != null)
          CheckboxListTile(
            key: const ValueKey('supplier-active'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _active,
            title: Text(t.supActive),
            subtitle: Text(t.supActiveHint),
            onChanged: (v) => setState(() => _active = v ?? _active),
          ),
      ],
    );
  }
}
