import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/security/session_controller.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../doctor/data/doctor_models.dart';
import '../../doctor/ui/doctor_ui.dart' show today;
import '../../patient/ui/patient_ui.dart';
import '../data/patient_record.dart';
import '../data/reception_repository.dart';
import 'patient_edit_form.dart';
import 'patient_sheets.dart';

export 'reception_appointments_screen.dart';

/// The role these screens are for (front desk). The server checks every
/// request; these pages only offer what the desk may do.
const receptionistRole = 'Receptionist';

bool isReceptionist(SessionState session) =>
    session.isStaff && session.activeRole == receptionistRole;

const _minSearchLength = 2;
const _phoneDigits = 10;

/// The server's patient page size until a full page shows it (DRF: 50).
const _defaultPageSize = 50;

/// `/patients` for the front desk: find a patient, register a new one, or
/// register an existing patient (for example a patient-app account) here.
class ReceptionPatientsScreen extends StatefulWidget {
  const ReceptionPatientsScreen({super.key});

  @override
  State<ReceptionPatientsScreen> createState() =>
      _ReceptionPatientsScreenState();
}

class _ReceptionPatientsScreenState extends State<ReceptionPatientsScreen> {
  final _query = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _linkPhone = TextEditingController();

  List<PatientSummary>? _results;
  bool _searching = false;
  String? _searchError;

  DateTime? _dob;
  String _gender = 'Female';
  bool _registering = false;
  String? _registerError;
  String? _registered;
  bool _offerRegisterAnyway = false;

  DateTime? _linkDob;
  bool _linking = false;
  String? _linkError;
  String? _linked;

  // Web Patients list: the hospital's patients, page by page.
  int _page = 1;
  int _pageSize = _defaultPageSize;
  PatientListPage? _pageData;
  bool _pageLoading = false;
  String? _pageError;
  String? _listNotice;
  String? _listError;

  @override
  void initState() {
    super.initState();
    _loadPage(1);
  }

  Future<void> _loadPage(int page) async {
    setState(() {
      _pageLoading = true;
      _pageError = null;
    });
    try {
      final data = await AppScope.read(context).reception.patientPage(page);
      if (!mounted) return;
      setState(() {
        _page = page;
        _pageData = data;
        // The server sets the page size; a page with a next page is full.
        if (data.hasNext && data.rows.isNotEmpty) _pageSize = data.rows.length;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _pageError = apiErrorMessage(context.l10n, error));
      }
    } finally {
      if (mounted) setState(() => _pageLoading = false);
    }
  }

  void _clearSearch() {
    _query.clear();
    setState(() {
      _results = null;
      _searchError = null;
    });
  }

  /// Opens the patient's details; Edit and Remove act from there and the
  /// list reloads after a change (web Patients view, edit and remove).
  Future<void> _openPatient(PatientSummary summary) async {
    final t = context.l10n;
    final services = AppScope.read(context);
    setState(() {
      _listNotice = null;
      _listError = null;
    });
    final PatientRecord record;
    try {
      record = await services.reception.patientRecord(summary.id);
    } catch (error) {
      if (mounted) setState(() => _listError = apiErrorMessage(t, error));
      return;
    }
    if (!mounted) return;
    final choice = await showPatientDetails(
      context,
      record,
      canEdit: services.session.state.can('Patients', 'Edit'),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case PatientChoice.edit:
        final saved = await showPatientEditForm(context, record);
        if (saved == null || !mounted) return;
        setState(() => _listNotice = t.ptUpdated);
      case PatientChoice.remove:
        final reason = await askRemovalReason(context, record);
        if (reason == null || !mounted) return;
        try {
          await services.reception.removePatient(record.id, reason);
          if (mounted) setState(() => _listNotice = t.ptRemoved);
        } catch (error) {
          if (mounted) {
            setState(
              () => _listError = t.ptNotRemoved(apiErrorMessage(t, error)),
            );
          }
          return;
        }
    }
    if (_results != null) {
      _clearSearch();
    }
    await _loadPage(_page);
  }

  @override
  void dispose() {
    for (final c in [_query, _name, _phone, _linkPhone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _search() async {
    final query = _query.text.trim();
    if (query.length < _minSearchLength || _searching) return;
    setState(() {
      _searching = true;
      _searchError = null;
    });
    try {
      final rows = await AppScope.of(context).doctor.searchPatients(query);
      if (mounted) setState(() => _results = rows);
    } catch (error) {
      if (mounted) {
        setState(() => _searchError = apiErrorMessage(context.l10n, error));
      }
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<DateTime?> _pickDob(DateTime? current) {
    final now = today();
    return showDatePicker(
      context: context,
      initialDate: current ?? DateTime(now.year - 30, now.month, now.day),
      firstDate: DateTime(now.year - 120),
      lastDate: now,
      initialEntryMode: DatePickerEntryMode.input,
      helpText: context.l10n.dateOfBirth,
    );
  }

  Future<void> _register({bool confirmNew = false}) async {
    if (_registering) return;
    final t = context.l10n;
    final services = AppScope.read(context);
    final hospitalId = services.session.state.activeHospitalId;
    final name = _name.text.trim();
    final phone = _phone.text.trim();
    final dob = _dob;
    final problem = name.isEmpty
        ? t.authNameRequired
        : phone.length != _phoneDigits
        ? t.receptionPhoneInvalid
        : dob == null
        ? t.authDobRequired
        : null;
    if (problem != null || hospitalId == null) {
      setState(() => _registerError = problem ?? t.selectHospital);
      return;
    }
    setState(() {
      _registering = true;
      _registerError = null;
      _registered = null;
      _offerRegisterAnyway = false;
    });
    try {
      final patient = await services.reception.registerPatient(
        NewPatientDraft(
          name: name,
          dateOfBirth: dob!,
          gender: _gender,
          phone: phone,
        ),
        hospitalId,
        confirmNew: confirmNew,
      );
      if (!mounted) return;
      setState(() {
        _registered = t.receptionRegistered(patient.name, patient.uhid ?? '—');
        _name.clear();
        _phone.clear();
        _dob = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        if (error is ApiException && error.hasFlag('portal_account')) {
          // Same person, already known: register that record here instead.
          _registerError = t.receptionPortalAccount;
          _linkPhone.text = phone;
          _linkDob = dob;
        } else if (error is ApiException &&
            error.kind == ApiErrorKind.conflict) {
          _registerError = t.receptionPossibleDuplicate;
          _offerRegisterAnyway = true;
        } else {
          _registerError = apiErrorMessage(t, error);
        }
      });
    } finally {
      if (mounted) setState(() => _registering = false);
    }
  }

  Future<void> _link() async {
    if (_linking) return;
    final t = context.l10n;
    final phone = _linkPhone.text.trim();
    final dob = _linkDob;
    if (phone.length != _phoneDigits || dob == null) {
      setState(
        () => _linkError = phone.length != _phoneDigits
            ? t.receptionPhoneInvalid
            : t.authDobRequired,
      );
      return;
    }
    setState(() {
      _linking = true;
      _linkError = null;
      _linked = null;
    });
    try {
      final patient = await AppScope.read(context).reception
          .linkPatient(phone, dob);
      if (!mounted) return;
      setState(() {
        _linked = t.receptionLinked(patient.name, patient.uhid ?? '—');
        _linkPhone.clear();
        _linkDob = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _linkError = error is ApiException && error.hasFlag('multiple')
            ? t.receptionMultipleMatch
            : error is ApiException && error.kind == ApiErrorKind.notFound
            ? t.receptionNoMatch
            : apiErrorMessage(t, error),
      );
    } finally {
      if (mounted) setState(() => _linking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    // Registering and linking need Patients.Add (front desk, Admin); the
    // server refuses them to the others.
    final canAdd = AppScope.read(context).session.state.can('Patients', 'Add');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: t.navPatients, description: t.receptionPatientsIntro),
        const SizedBox(height: AppSpacing.x4),
        _searchCard(t),
        if (canAdd) ...[
          const SizedBox(height: AppSpacing.x4),
          _registerCard(t),
          const SizedBox(height: AppSpacing.x4),
          _linkCard(t),
        ],
      ],
    );
  }

  Widget _searchCard(AppLocalizations t) => HmsCard(
    padding: const EdgeInsets.all(AppSpacing.x4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HmsTextField(
          key: const Key('reception-search'),
          label: t.receptionSearchHint,
          controller: _query,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _search(),
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsButton(
          key: const Key('reception-search-submit'),
          label: t.receptionSearch,
          icon: LucideIcons.search,
          surface: HmsSurface.card,
          loading: _searching,
          onPressed: _search,
        ),
        if (_searchError != null) ...[
          const SizedBox(height: AppSpacing.x3),
          HmsAlert(tone: AlertTone.danger, title: _searchError!),
        ],
        if (_listNotice != null) ...[
          const SizedBox(height: AppSpacing.x3),
          HmsAlert(tone: AlertTone.success, title: _listNotice!),
        ],
        if (_listError != null) ...[
          const SizedBox(height: AppSpacing.x3),
          HmsAlert(tone: AlertTone.danger, title: _listError!),
        ],
        const SizedBox(height: AppSpacing.x3),
        if (_results != null) ...[
          if (_results!.isEmpty)
            HmsEmptyState(compact: true, title: t.receptionNoResults)
          else
            HmsDividedColumn(
              children: [for (final p in _results!) _patientRow(t, p)],
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: HmsButton(
              key: const ValueKey('patients-clear-search'),
              label: t.ptClearSearch,
              variant: HmsButtonVariant.ghost,
              surface: HmsSurface.card,
              onPressed: _clearSearch,
            ),
          ),
        ] else
          _pageList(t),
      ],
    ),
  );

  Widget _pageList(AppLocalizations t) {
    final data = _pageData;
    if (_pageError != null) {
      // The retry sits below the alert: an alert action overflows at 2x text.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HmsAlert(tone: AlertTone.danger, title: _pageError!),
          const SizedBox(height: AppSpacing.x2),
          HmsButton(
            label: t.retry,
            size: HmsButtonSize.small,
            variant: HmsButtonVariant.secondary,
            surface: HmsSurface.card,
            onPressed: () => _loadPage(_page),
          ),
        ],
      );
    }
    if (data == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (data.rows.isEmpty) {
      return HmsEmptyState(
        compact: true,
        title: t.ptNoneYet,
        description: t.ptNoneYetHint,
      );
    }
    final pages = data.hasNext || _page > 1
        ? math.max((data.count / _pageSize).ceil(), _page)
        : 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HmsDividedColumn(
          children: [for (final p in data.rows) _patientRow(t, p)],
        ),
        const SizedBox(height: AppSpacing.x2),
        Row(
          children: [
            Expanded(
              child: Text(
                t.ptPageOf('$_page', '$pages', '${data.count}'),
                style: AppTypography.small(),
              ),
            ),
            IconButton(
              key: const ValueKey('patients-prev'),
              tooltip: t.auditPrevious,
              icon: const Icon(LucideIcons.chevronLeft),
              onPressed: _pageLoading || _page <= 1
                  ? null
                  : () => _loadPage(_page - 1),
            ),
            IconButton(
              key: const ValueKey('patients-next'),
              tooltip: t.auditNext,
              icon: const Icon(LucideIcons.chevronRight),
              onPressed: _pageLoading || !data.hasNext
                  ? null
                  : () => _loadPage(_page + 1),
            ),
          ],
        ),
      ],
    );
  }

  Widget _patientRow(AppLocalizations t, PatientSummary p) => InkWell(
    key: ValueKey('patient-row-${p.id}'),
    onTap: () => _openPatient(p),
    child: Padding(
      padding: AppSpacing.cardRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(p.name, style: AppTypography.body(weight: FontWeight.w600)),
          Text(
            [
              if (p.uhid != null) '${t.patientId}: ${p.uhid}',
              if (p.age != null) t.ageYears('${p.age}'),
              ?p.gender,
              ?p.phone,
            ].join(' · '),
            style: AppTypography.small(),
          ),
        ],
      ),
    ),
  );

  Widget _registerCard(AppLocalizations t) => HmsCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HmsCardHeader(title: t.receptionRegisterTitle),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.x4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_registered != null) ...[
                HmsAlert(tone: AlertTone.success, title: _registered!),
                const SizedBox(height: AppSpacing.x3),
              ],
              if (_registerError != null) ...[
                HmsAlert(tone: AlertTone.warning, title: _registerError!),
                const SizedBox(height: AppSpacing.x3),
              ],
              HmsTextField(
                key: const Key('reception-name'),
                label: t.fullName,
                controller: _name,
                required: true,
              ),
              const SizedBox(height: AppSpacing.x3),
              HmsTextField(
                key: const Key('reception-phone'),
                label: t.mobileNumber,
                controller: _phone,
                required: true,
                prefixText: '+91 ',
                keyboardType: TextInputType.phone,
                maxLength: _phoneDigits,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: AppSpacing.x3),
              Text(
                t.gender,
                style: AppTypography.small(weight: FontWeight.w500),
              ),
              const SizedBox(height: AppSpacing.x1_5),
              DropdownButtonFormField<String>(
                key: const Key('reception-gender'),
                initialValue: _gender,

                items: [
                  DropdownMenuItem(
                    value: 'Female',
                    child: Text(t.genderFemale),
                  ),
                  DropdownMenuItem(value: 'Male', child: Text(t.genderMale)),
                  DropdownMenuItem(value: 'Other', child: Text(t.genderOther)),
                ],
                onChanged: (value) =>
                    setState(() => _gender = value ?? _gender),
              ),
              const SizedBox(height: AppSpacing.x3),
              _DobButton(
                key: const Key('reception-dob'),
                value: _dob,
                onPick: () async {
                  final picked = await _pickDob(_dob);
                  if (picked != null && mounted) setState(() => _dob = picked);
                },
              ),
              const SizedBox(height: AppSpacing.x4),
              HmsButton(
                key: const Key('reception-register'),
                label: t.receptionRegister,
                icon: LucideIcons.userPlus,
                surface: HmsSurface.card,
                loading: _registering,
                onPressed: _register,
              ),
              if (_offerRegisterAnyway) ...[
                const SizedBox(height: AppSpacing.x2),
                HmsButton(
                  key: const Key('reception-register-anyway'),
                  label: t.receptionRegisterAnyway,
                  variant: HmsButtonVariant.secondary,
                  surface: HmsSurface.card,
                  onPressed: _registering
                      ? null
                      : () => _register(confirmNew: true),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  Widget _linkCard(AppLocalizations t) => HmsCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HmsCardHeader(
          title: t.receptionLinkTitle,
          description: t.receptionLinkIntro,
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.x4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_linked != null) ...[
                HmsAlert(tone: AlertTone.success, title: _linked!),
                const SizedBox(height: AppSpacing.x3),
              ],
              if (_linkError != null) ...[
                HmsAlert(tone: AlertTone.warning, title: _linkError!),
                const SizedBox(height: AppSpacing.x3),
              ],
              HmsTextField(
                key: const Key('reception-link-phone'),
                label: t.mobileNumber,
                controller: _linkPhone,
                required: true,
                prefixText: '+91 ',
                keyboardType: TextInputType.phone,
                maxLength: _phoneDigits,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: AppSpacing.x3),
              _DobButton(
                key: const Key('reception-link-dob'),
                value: _linkDob,
                onPick: () async {
                  final picked = await _pickDob(_linkDob);
                  if (picked != null && mounted) {
                    setState(() => _linkDob = picked);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.x4),
              HmsButton(
                key: const Key('reception-link'),
                label: t.receptionLink,
                icon: LucideIcons.link,
                surface: HmsSurface.card,
                loading: _linking,
                onPressed: _link,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DobButton extends StatelessWidget {
  const _DobButton({super.key, required this.value, required this.onPick});

  final DateTime? value;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${t.dateOfBirth} *',
          style: AppTypography.small(weight: FontWeight.w500),
        ),
        const SizedBox(height: AppSpacing.x1_5),
        HmsButton(
          label: value == null ? t.chooseDateOfBirth : formatDay(t, value),
          icon: LucideIcons.calendarDays,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: onPick,
        ),
      ],
    );
  }
}
