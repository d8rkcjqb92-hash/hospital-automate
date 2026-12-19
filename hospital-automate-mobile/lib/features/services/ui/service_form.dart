import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/record_picker.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../doctor/data/doctor_models.dart' show PatientSummary;
import '../../doctor/ui/doctor_ui.dart' show today;
import '../../patient/data/json_read.dart' show isoDay;
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/hospital_services_repository.dart';
import 'service_configs.dart';

/// Sends the form's body; throws the server's refusal.
typedef ServiceSubmit = Future<void> Function(ServiceRow body);

/// Web FormDialog: [fields] as a sheet. True when [submit] succeeded.
Future<bool?> showServiceForm(
  BuildContext context, {
  required String title,
  required List<FieldSpec> fields,
  required ServiceSubmit submit,
}) {
  final t = context.l10n;
  final form = GlobalKey<_ServiceFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<bool>(
    context,
    title: title,
    body: _ServiceForm(
      key: form,
      fields: fields,
      submit: submit,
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
          key: const ValueKey('sv-save'),
          label: t.adminSave,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.send(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _ServiceForm extends StatefulWidget {
  const _ServiceForm({
    super.key,
    required this.fields,
    required this.submit,
    required this.saving,
  });

  final List<FieldSpec> fields;
  final ServiceSubmit submit;
  final ValueNotifier<bool> saving;

  @override
  State<_ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<_ServiceForm> {
  late final _services = AppScope.read(context);
  late final Map<String, TextEditingController> _text = {
    for (final f in widget.fields)
      if (_typed(f.kind)) f.name: TextEditingController(),
  };

  /// Dates, choices, picked ids and checkboxes by field name.
  final Map<String, Object?> _picked = {};
  final Map<String, List<ServiceRow>> _options = {};
  String? _error;

  int get _hospitalId => _services.session.activeHospitalId ?? 0;

  static bool _typed(FieldKind kind) =>
      kind == FieldKind.text ||
      kind == FieldKind.number ||
      kind == FieldKind.textarea;

  @override
  void initState() {
    super.initState();
    for (final f in widget.fields) {
      if (f.kind == FieldKind.checkbox) _picked[f.name] = false;
      if (f.source != null && f.source != SourceKind.patients) _loadOptions(f);
    }
  }

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Like the web, a list that cannot be read offers nothing.
  Future<void> _loadOptions(FieldSpec f) async {
    try {
      final rows = switch (f.source!) {
        SourceKind.departments => [
          for (final d in await _services.hospital.departments(
            hospitalId: _hospitalId,
          ))
            <String, Object?>{'id': d.id, 'name': d.name},
        ],
        SourceKind.doctors => [
          for (final d in await _services.directory.doctors())
            <String, Object?>{'id': d.id, 'name': d.name},
        ],
        SourceKind.service => await _services.hospitalServices.rows(
          f.resource!,
          _hospitalId,
        ),
        SourceKind.patients => const <ServiceRow>[],
      };
      if (!mounted) return;
      setState(
        () => _options[f.name] = [
          for (final r in rows)
            if (f.filter?.call(r) ?? true) r,
        ],
      );
    } on Object {
      if (mounted) setState(() => _options[f.name] = const []);
    }
  }

  /// The value to send, or null to leave it out (web drops empty values).
  Object? _valueOf(FieldSpec f) => switch (f.kind) {
    FieldKind.text || FieldKind.textarea => switch (_text[f.name]!.text
        .trim()) {
      '' => null,
      final v => v,
    },
    FieldKind.number => num.tryParse(_text[f.name]!.text.trim()),
    FieldKind.date => switch (_picked[f.name]) {
      final DateTime d => isoDay(d),
      _ => null,
    },
    FieldKind.dateTime => switch (_picked[f.name]) {
      final DateTime d => d.toUtc().toIso8601String(),
      _ => null,
    },
    FieldKind.checkbox => _picked[f.name] == true,
    FieldKind.choice || FieldKind.source => _picked[f.name],
  };

  Future<void> send() async {
    final t = context.l10n;
    final body = <String, Object?>{};
    for (final f in widget.fields) {
      final value = _valueOf(f);
      if (value == null) {
        if (f.required) {
          setState(() => _error = t.svNeedField(f.label(t)));
          return;
        }
        continue;
      }
      body[f.name] = value;
    }
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      await widget.submit(body);
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  Future<void> _pickDate(FieldSpec f) async {
    final now = today();
    final current = _picked[f.name] as DateTime?;
    final day = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (day == null || !mounted) return;
    if (f.kind == FieldKind.date) {
      setState(() => _picked[f.name] = day);
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current ?? DateTime.now()),
    );
    if (time == null || !mounted) return;
    setState(
      () => _picked[f.name] = DateTime(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          const SizedBox(height: AppSpacing.x3),
        ],
        for (final f in widget.fields)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.x3),
            child: _field(t, f),
          ),
      ],
    );
  }

  String _label(AppLocalizations t, FieldSpec f) =>
      f.required ? '${f.label(t)} *' : f.label(t);

  Widget _field(AppLocalizations t, FieldSpec f) {
    final key = ValueKey('sv-field-${f.name}');
    switch (f.kind) {
      case FieldKind.text || FieldKind.number || FieldKind.textarea:
        return HmsTextField(
          key: key,
          label: f.label(t),
          controller: _text[f.name]!,
          required: f.required,
          placeholder: f.placeholder?.call(t),
          keyboardType: switch (f.kind) {
            FieldKind.number => TextInputType.number,
            FieldKind.textarea => TextInputType.multiline,
            _ => TextInputType.text,
          },
          inputFormatters: f.kind == FieldKind.number
              ? [FilteringTextInputFormatter.digitsOnly]
              : null,
        );
      case FieldKind.date || FieldKind.dateTime:
        final value = _picked[f.name] as DateTime?;
        return HmsButton(
          key: key,
          label:
              '${_label(t, f)}: ${f.kind == FieldKind.date ? formatDay(t, value) : formatDateTime(t, value)}',
          icon: LucideIcons.calendarDays,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: () => _pickDate(f),
        );
      case FieldKind.checkbox:
        return CheckboxListTile(
          key: key,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _picked[f.name] == true,
          title: Text(f.label(t)),
          onChanged: (v) => setState(() => _picked[f.name] = v ?? false),
        );
      case FieldKind.choice:
        return DropdownButtonFormField<String>(
          key: key,
          initialValue: _picked[f.name] as String?,
          isExpanded: true,
          decoration: InputDecoration(labelText: _label(t, f)),
          hint: Text(t.reqChoose),
          items: [
            for (final o in f.options)
              DropdownMenuItem(value: o, child: Text(serviceValueLabel(t, o))),
          ],
          onChanged: (v) => setState(() => _picked[f.name] = v),
        );
      case FieldKind.source:
        if (f.source == SourceKind.patients) {
          return RecordPicker<PatientSummary>(
            key: key,
            hint: _label(t, f),
            search: _services.billing.searchPatients,
            selected: _picked['${f.name}:patient'] as PatientSummary?,
            minChars: 2,
            title: (p) => patientOptionLabel({'id': p.id, 'name': p.name}),
            subtitle: (p) => p.phone ?? '',
            onSelected: (p) => setState(() {
              _picked['${f.name}:patient'] = p;
              _picked[f.name] = p?.id;
            }),
          );
        }
        final options = _options[f.name] ?? const <ServiceRow>[];
        return DropdownButtonFormField<int>(
          key: key,
          initialValue: _picked[f.name] as int?,
          isExpanded: true,
          decoration: InputDecoration(labelText: _label(t, f)),
          hint: Text(t.reqChoose),
          items: [
            for (final o in options)
              DropdownMenuItem(
                value: o['id'] as int?,
                child: Text(
                  f.optionLabel?.call(o) ?? '${o['name'] ?? ''}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (v) => setState(() => _picked[f.name] = v),
        );
    }
  }
}
