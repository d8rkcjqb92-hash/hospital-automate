import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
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
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../hospital/data/hospital_models.dart';
import '../../operations/ops_ui.dart' show ToneBadge;
import 'staff_admin_widgets.dart';

/// Hospitals.jsx list: totals, search, type and status filters, and each
/// hospital with edit, status toggle and delete. Added below the existing
/// overview; [openForm] is the page header's "Add hospital".
class HospitalListSection extends StatefulWidget {
  const HospitalListSection({super.key});

  @override
  State<HospitalListSection> createState() => HospitalListSectionState();
}

class HospitalListSectionState extends State<HospitalListSection> {
  late final _repository = AppScope.read(context).hospital;
  List<HospitalInfo>? _hospitals;
  String _search = '';
  String _type = '';
  StaffStatusFilter _status = StaffStatusFilter.all;
  String? _error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final rows = await _repository.hospitals();
      if (mounted) setState(() => _hospitals = rows);
    } catch (error) {
      if (mounted) {
        setState(() {
          _hospitals = const [];
          _error = adminErrorMessage(
            context.l10n,
            error,
            context.l10n.hospNoneFound,
          );
        });
      }
    }
  }

  bool _matches(HospitalInfo h) {
    final text = _search.toLowerCase().trim();
    final searchOk =
        text.isEmpty ||
        [
          h.name,
          ?h.code,
          ?h.address,
        ].any((v) => v.toLowerCase().contains(text));
    final typeOk = _type.isEmpty || h.type == _type;
    final statusOk = switch (_status) {
      StaffStatusFilter.all => true,
      StaffStatusFilter.active => h.isActive,
      StaffStatusFilter.inactive => !h.isActive,
    };
    return searchOk && typeOk && statusOk;
  }

  /// Add (no [editing]) or edit a hospital in a sheet.
  Future<void> openForm([HospitalInfo? editing]) async {
    final t = context.l10n;
    final form = GlobalKey<_HospitalFormState>();
    // Buttons in the sheet's fixed footer stay in view below a long form.
    final saved = await showHmsModal<bool>(
      context,
      title: editing == null ? t.hospAddTitle : t.hospEditTitle,
      description: t.hospFormIntro,
      body: _HospitalForm(
        key: form,
        editing: editing,
        onSave: (draft) => _repository.saveHospital(draft, id: editing?.id),
      ),
      actions: (sheet) => [
        HmsButton(
          label: t.cancel,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: () => Navigator.of(sheet).pop(false),
        ),
        HmsButton(
          label: editing == null ? t.hospAddTitle : t.hospUpdate,
          surface: HmsSurface.card,
          onPressed: () => form.currentState?.submit(),
        ),
      ],
    );
    if (saved == true) await load();
  }

  Future<void> _run(Future<void> Function() action, String fallback) async {
    setState(() => _error = null);
    try {
      await action();
      await load();
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = adminErrorMessage(context.l10n, error, fallback),
        );
      }
    }
  }

  Future<void> _delete(HospitalInfo h) async {
    final t = context.l10n;
    final sure = await showHmsConfirm(
      context,
      title: t.hospDelete,
      message: t.hospDeleteConfirm,
      confirmLabel: t.hospDelete,
      destructive: true,
    );
    if (sure) {
      await _run(() => _repository.deleteHospital(h.id), t.hospDeleteFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final all = _hospitals;
    if (all == null) return const HmsLoading();
    final rows = all.where(_matches).toList();
    int count(bool Function(HospitalInfo) test) => all.where(test).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(title: t.navHospitals),
        const SizedBox(height: AppSpacing.x2),
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          const SizedBox(height: AppSpacing.x3),
        ],
        Wrap(
          spacing: AppSpacing.x3,
          runSpacing: AppSpacing.x3,
          children: [
            _Total(label: t.hospTotal, value: all.length),
            _Total(
              label: t.hospActiveTotal,
              value: count((h) => h.isActive),
              color: AppColors.green500,
            ),
            _Total(
              label: t.hospGovernment,
              value: count((h) => h.type == 'Government'),
              color: AppColors.brand200,
            ),
            _Total(
              label: t.hospPrivate,
              value: count((h) => h.type == 'Private'),
              color: AppColors.amber500,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        HmsSearchField(
          key: const ValueKey('hosp-search'),
          hint: t.hospSearch,
          onChanged: (text) => setState(() => _search = text),
        ),
        const SizedBox(height: AppSpacing.x3),
        Wrap(
          spacing: AppSpacing.x2,
          children: [
            FilterMenu<String>(
              value: _type,
              options: [
                ('', t.hospAllTypes),
                ('Government', t.hospGovernment),
                ('Private', t.hospPrivate),
              ],
              onSelected: (type) => setState(() => _type = type),
            ),
            FilterMenu<StaffStatusFilter>(
              value: _status,
              options: [
                (StaffStatusFilter.all, t.deptAllStatus),
                (StaffStatusFilter.active, t.usersActive),
                (StaffStatusFilter.inactive, t.usersInactive),
              ],
              onSelected: (status) => setState(() => _status = status),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        HmsCard(
          child: rows.isEmpty
              ? HmsEmptyState(
                  icon: LucideIcons.hospital,
                  title: t.hospNoneFound,
                )
              : HmsDividedColumn(
                  children: [
                    for (final h in rows)
                      _HospitalRow(
                        key: ValueKey('hosp-row-${h.id}'),
                        hospital: h,
                        onEdit: () => openForm(h),
                        onToggle: () => _run(
                          () => _repository.setHospitalActive(
                            h.id,
                            active: !h.isActive,
                          ),
                          t.hospStatusFailed,
                        ),
                        onDelete: () => _delete(h),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.label,
    required this.value,
    this.color = AppColors.onCard,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 170,
    child: HmsCard(
      padding: const EdgeInsets.all(AppSpacing.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.small()),
          const SizedBox(height: AppSpacing.x1),
          Text('$value', style: AppTypography.statValue(color: color)),
        ],
      ),
    ),
  );
}

/// One hospital: name, address, code, contact, type, counts, status and
/// the web's Edit and Delete.
class _HospitalRow extends StatelessWidget {
  const _HospitalRow({
    super.key,
    required this.hospital,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  final HospitalInfo hospital;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final h = hospital;
    return Padding(
      padding: AppSpacing.cardRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  h.name,
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
              ),
              InkWell(
                onTap: onToggle,
                child: ToneBadge(
                  label: h.isActive ? t.usersActive : t.usersInactive,
                  tone: h.isActive ? AlertTone.success : AlertTone.danger,
                ),
              ),
            ],
          ),
          for (final line in [
            h.address,
            [?h.code, ?h.type].join(' · '),
            [?h.phone, ?h.email].join(' · '),
            t.hospCounts(
              '${h.departments ?? 0}',
              '${h.doctors ?? 0}',
              '${h.nurses ?? 0}',
            ),
          ])
            if (line != null && line.isNotEmpty)
              Text(line, style: AppTypography.small()),
          const SizedBox(height: AppSpacing.x2),
          Wrap(
            spacing: AppSpacing.x2,
            children: [
              HmsButton(
                label: t.deptEdit,
                icon: LucideIcons.pencil,
                size: HmsButtonSize.small,
                variant: HmsButtonVariant.secondary,
                surface: HmsSurface.card,
                onPressed: onEdit,
              ),
              HmsButton(
                label: t.hospDelete,
                icon: LucideIcons.trash2,
                size: HmsButtonSize.small,
                variant: HmsButtonVariant.danger,
                surface: HmsSurface.card,
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The add/edit form. It owns its controllers and stays open while saving,
/// so a refusal is shown inside it, as the web's modal does.
class _HospitalForm extends StatefulWidget {
  const _HospitalForm({super.key, required this.editing, required this.onSave});

  final HospitalInfo? editing;
  final Future<void> Function(HospitalDraft draft) onSave;

  @override
  State<_HospitalForm> createState() => _HospitalFormState();
}

class _HospitalFormState extends State<_HospitalForm> {
  late final HospitalInfo? _h = widget.editing;
  late final _name = TextEditingController(text: _h?.name);
  late final _code = TextEditingController(text: _h?.code);
  late final _uhid = TextEditingController(text: _h?.uhidPrefix);
  late final _gName = TextEditingController(text: _h?.grievanceOfficerName);
  late final _gEmail = TextEditingController(text: _h?.grievanceOfficerEmail);
  late final _gPhone = TextEditingController(text: _h?.grievanceOfficerPhone);
  late final _address = TextEditingController(text: _h?.address);
  late final _phone = TextEditingController(text: _h?.phone);
  late final _email = TextEditingController(text: _h?.email);
  late String _type = _h?.type ?? 'Private';
  late bool _active = _h?.isActive ?? true;
  bool _saving = false;
  String? _error;

  List<TextEditingController> get _all => [
    _name,
    _code,
    _uhid,
    _gName,
    _gEmail,
    _gPhone,
    _address,
    _phone,
    _email,
  ];

  @override
  void initState() {
    super.initState();
    // The UHID example follows the prefix and code as they are typed.
    _uhid.addListener(_refresh);
    _code.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    if (_saving) return;
    final t = context.l10n;
    final phone = _phone.text.replaceAll(RegExp(r'\D'), '');
    final problem = _name.text.trim().isEmpty
        ? t.hospNameRequired
        : _code.text.trim().isEmpty
        ? t.hospCodeRequired
        : phone.length != 10
        ? t.hospPhoneInvalid
        : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(
        HospitalDraft(
          name: _name.text.trim(),
          code: _code.text.trim(),
          phone: phone,
          uhidPrefix: _uhid.text.trim().toUpperCase(),
          type: _type,
          address: _address.text,
          email: _email.text.trim(),
          grievanceOfficerName: _gName.text.trim(),
          grievanceOfficerEmail: _gEmail.text.trim(),
          grievanceOfficerPhone: _gPhone.text.trim(),
          isActive: _active,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = adminErrorMessage(t, error, t.hospSaveFailed);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final prefix =
        (_uhid.text.isNotEmpty
                ? _uhid.text
                : _code.text.isNotEmpty
                ? _code.text
                : 'DCH')
            .toUpperCase();
    const gap = SizedBox(height: AppSpacing.x3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap,
        ],
        HmsTextField(label: t.hospNameLabel, controller: _name, required: true),
        gap,
        HmsTextField(
          label: t.hospCodeLabel,
          controller: _code,
          required: true,
          placeholder: t.hospCodeHint,
        ),
        gap,
        HmsTextField(
          label: t.hospUhidPrefix,
          controller: _uhid,
          hint: t.hospUhidHint('$prefix-${DateTime.now().year}-000001'),
        ),
        gap,
        Text(t.hospGrievanceTitle, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x2),
        HmsTextField(label: t.hospGrievanceName, controller: _gName),
        gap,
        HmsTextField(
          label: t.hospGrievanceEmail,
          controller: _gEmail,
          keyboardType: TextInputType.emailAddress,
        ),
        gap,
        HmsTextField(
          label: t.hospGrievancePhone,
          controller: _gPhone,
          keyboardType: TextInputType.phone,
        ),
        gap,
        HmsTextField(label: t.hospAddressLabel, controller: _address),
        gap,
        HmsTextField(
          label: t.hospContactNumber,
          controller: _phone,
          required: true,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        gap,
        HmsTextField(
          label: t.hospEmailLabel,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
        ),
        gap,
        Text(t.hospTypeLabel, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x2),
        ChoiceWrap<String>(
          options: [
            ('Private', t.hospPrivate),
            ('Government', t.hospGovernment),
          ],
          selected: _type,
          onSelected: (type) => setState(() => _type = type),
        ),
        gap,
        Text(t.deptStatus, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x2),
        ChoiceWrap<bool>(
          options: [(true, t.usersActive), (false, t.usersInactive)],
          selected: _active,
          onSelected: (active) => setState(() => _active = active),
        ),
      ],
    );
  }
}
