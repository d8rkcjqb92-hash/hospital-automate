import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/security/session_controller.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../data/consent_repository.dart';
import 'consent_cards.dart';
import 'patient_ui.dart';

/// Default and limits for how long another hospital may see shared records
/// (web PatientConsent: 30 days by default, 1 to 365).
const _defaultShareDays = 30;
const _maxShareDays = 365;
const _purposeMax = 200;

String shareScopeLabel(AppLocalizations t, String scope) => switch (scope) {
  'visits' => t.csScopeVisits,
  'diagnoses' => t.csScopeDiagnoses,
  'prescriptions' => t.csScopePrescriptions,
  'lab_results' => t.csScopeLabResults,
  'discharge_summaries' => t.csScopeDischarge,
  'allergies' => t.csScopeAllergies,
  _ => scope,
};

class _ConsentData {
  const _ConsentData(this.forms, this.records, this.shares);

  final List<ConsentForm> forms;
  final List<ConsentRecord> records;
  final List<RecordShare> shares;

  /// The latest signature for [formId] that has not been withdrawn.
  ConsentRecord? recordFor(String formId) {
    for (final r in records) {
      if (r.form == formId && r.isActive) return r;
    }
    return null;
  }
}

/// `/patient/consent` (web PatientConsent.jsx): contact choices, data
/// rights, consent forms to sign or withdraw, records shared with other
/// hospitals, and family access. A family member (proxy) reads it only.
class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  late final ConsentRepository _repo = AppScope.read(context).consent;
  _ConsentData? _data;
  bool _loadFailed = false;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        _repo.forms(),
        _repo.records(),
        _repo.shares(),
      ]);
      if (!mounted) return;
      setState(() {
        _loadFailed = false;
        _data = _ConsentData(
          results[0] as List<ConsentForm>,
          results[1] as List<ConsentRecord>,
          results[2] as List<RecordShare>,
        );
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  /// Runs a write; its success line becomes the notice, a refusal the error.
  Future<void> _run(Future<void> Function() write, String success) async {
    final t = context.l10n;
    setState(() {
      _error = null;
      _notice = null;
    });
    try {
      await write();
      if (!mounted) return;
      setState(() => _notice = success);
      await _load();
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(t, error));
    }
  }

  Future<void> _sign(ConsentForm form) async {
    final t = context.l10n;
    final name = await showHmsModal<String>(
      context,
      title: t.csSignTitle(form.name),
      body: _SignForm(form: form),
    );
    if (name == null || !mounted) return;
    await _run(() => _repo.sign(form.id, name), t.csSignedNotice(form.name));
  }

  Future<void> _withdraw(ConsentForm form, ConsentRecord record) async {
    final t = context.l10n;
    final name = record.formName ?? form.name;
    final ok = await showHmsConfirm(
      context,
      title: t.csWithdraw,
      message: t.csWithdrawAsk(name),
      confirmLabel: t.csWithdraw,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _run(() => _repo.withdraw(record.id), t.csWithdrawn(name));
  }

  Future<void> _stopSharing(RecordShare share) async {
    final t = context.l10n;
    final hospital = share.recipientHospitalName ?? '';
    final ok = await showHmsConfirm(
      context,
      title: t.csStopSharing,
      message: t.csStopAsk(hospital),
      confirmLabel: t.csStopSharing,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _run(() => _repo.stopSharing(share.id), t.csStopped(hospital));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final session = AppScope.read(context).session.state;
    final isProxy = session.user?.accountType == AccountType.proxy;
    final hospitalId = session.activeHospitalId;
    final data = _data;
    const gap = SizedBox(height: AppSpacing.x4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: t.csTitle, description: t.csIntro),
        gap,
        if (isProxy) ...[
          HmsAlert(tone: AlertTone.info, title: t.csFamilyViewOnly),
          gap,
        ],
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap,
        ],
        if (_notice != null && _error == null) ...[
          HmsAlert(tone: AlertTone.success, title: _notice!),
          gap,
        ],
        // K7 / P1-03: a family member cannot change the patient's choices.
        if (hospitalId != null && !isProxy) ...[
          ContactChoicesCard(hospitalId: hospitalId),
          gap,
          DataRightsCard(hospitalId: hospitalId),
          gap,
        ],
        if (_loadFailed)
          HmsAlert(tone: AlertTone.danger, title: t.csLoadFailed)
        else if (data == null)
          const Center(child: CircularProgressIndicator())
        else ...[
          _formsList(t, data, isProxy),
          gap,
          _ShareCard(
            shares: data.shares,
            canChange: !isProxy,
            onShared: () => _run(() async {}, t.csShared),
            onStop: _stopSharing,
          ),
          if (!isProxy) ...[gap, const FamilyAccessCard()],
        ],
      ],
    );
  }

  Widget _formsList(AppLocalizations t, _ConsentData data, bool isProxy) {
    if (data.forms.isEmpty) {
      return HmsCard(
        child: HmsEmptyState(
          icon: LucideIcons.clipboardList,
          title: t.csNoForms,
          description: t.csNoFormsHint,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final form in data.forms) ...[
          _FormCard(
            form: form,
            record: data.recordFor(form.id),
            canChange: !isProxy,
            onSign: () => _sign(form),
            onWithdraw: (record) => _withdraw(form, record),
          ),
          const SizedBox(height: AppSpacing.x3),
        ],
      ],
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({
    required this.form,
    required this.record,
    required this.canChange,
    required this.onSign,
    required this.onWithdraw,
  });

  final ConsentForm form;
  final ConsentRecord? record;
  final bool canChange;
  final VoidCallback onSign;
  final void Function(ConsentRecord) onWithdraw;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final signed = record;
    return HmsCard(
      key: Key('consent-form-${form.id}'),
      padding: const EdgeInsets.all(AppSpacing.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(form.name, style: AppTypography.body(weight: FontWeight.w600)),
          if (form.description != null)
            Text(form.description!, style: AppTypography.small()),
          if (form.version != null)
            Text(
              [
                t.csVersion(form.version!),
                if (form.required) t.csRequired,
              ].join(' · '),
              style: AppTypography.caption(),
            ),
          const SizedBox(height: AppSpacing.x3),
          Wrap(
            spacing: AppSpacing.x2,
            runSpacing: AppSpacing.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ToneBadgeChip(
                tone: signed == null ? AlertTone.danger : AlertTone.success,
                label: signed == null
                    ? t.csNotSigned
                    : t.csSignedOn(formatDay(t, signed.signedAt)),
              ),
              if (canChange && signed == null)
                HmsButton(
                  key: Key('consent-sign-${form.id}'),
                  label: t.csReviewSign,
                  size: HmsButtonSize.small,
                  surface: HmsSurface.card,
                  onPressed: onSign,
                ),
              if (canChange && signed != null)
                HmsButton(
                  key: Key('consent-withdraw-${form.id}'),
                  label: t.csWithdraw,
                  size: HmsButtonSize.small,
                  variant: HmsButtonVariant.secondary,
                  surface: HmsSurface.card,
                  onPressed: () => onWithdraw(signed),
                ),
            ],
          ),
          if (signed != null) ...[
            const SizedBox(height: AppSpacing.x2),
            Text(
              t.csSignedBy(
                signed.signedByProxy
                    ? t.csSignedByProxy(signed.proxyRelationship ?? '')
                    : t.csSignedByPatient,
              ),
              style: AppTypography.small(weight: FontWeight.w600),
            ),
            if (signed.signedName != null)
              Text(signed.signedName!, style: AppTypography.small()),
          ],
        ],
      ),
    );
  }
}

/// A small coloured label, as the web's signed / not signed pill.
class ToneBadgeChip extends StatelessWidget {
  const ToneBadgeChip({super.key, required this.tone, required this.label});

  final AlertTone tone;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x3,
        vertical: AppSpacing.x1,
      ),
      decoration: BoxDecoration(
        color: tone.fill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTypography.small(weight: FontWeight.w600, color: tone.text),
      ),
    );
  }
}

/// The signing sheet: the form text, a typed name and the agreement box.
/// Owns its controller, so closing the sheet never disposes it mid-animation.
class _SignForm extends StatefulWidget {
  const _SignForm({required this.form});

  final ConsentForm form;

  @override
  State<_SignForm> createState() => _SignFormState();
}

class _SignFormState extends State<_SignForm> {
  final _name = TextEditingController();
  bool _agreed = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.form.description != null)
          Text(widget.form.description!, style: AppTypography.body()),
        Text(
          t.csWithdrawLater(widget.form.version ?? '—'),
          style: AppTypography.caption(),
        ),
        const SizedBox(height: AppSpacing.x4),
        HmsTextField(
          key: const Key('consent-signature'),
          label: t.csSignatureLabel,
          placeholder: t.csSignaturePlaceholder,
          controller: _name,
          required: true,
          textInputAction: TextInputAction.done,
        ),
        CheckboxListTile(
          key: const Key('consent-agree'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _agreed,
          title: Text(t.csAgree, style: AppTypography.small()),
          onChanged: (v) => setState(() => _agreed = v ?? false),
        ),
        const SizedBox(height: AppSpacing.x3),
        ListenableBuilder(
          listenable: _name,
          builder: (context, _) => HmsButton(
            key: const Key('consent-sign-submit'),
            label: t.csSignDocument,
            icon: LucideIcons.penLine,
            surface: HmsSurface.card,
            onPressed: _agreed && _name.text.trim().isNotEmpty
                ? () => Navigator.of(context).pop(_name.text.trim())
                : null,
          ),
        ),
      ],
    );
  }
}

/// Web "Share My Records": share selected records with another hospital
/// until a date, see every share, and stop one at any time.
class _ShareCard extends StatefulWidget {
  const _ShareCard({
    required this.shares,
    required this.canChange,
    required this.onShared,
    required this.onStop,
  });

  final List<RecordShare> shares;
  final bool canChange;
  final Future<void> Function() onShared;
  final Future<void> Function(RecordShare) onStop;

  @override
  State<_ShareCard> createState() => _ShareCardState();
}

class _ShareCardState extends State<_ShareCard> {
  late final ConsentRepository _repo = AppScope.read(context).consent;
  final _purpose = TextEditingController();
  List<DirectoryHospital> _hospitals = const [];
  int? _hospital;
  final Set<String> _scope = {'diagnoses'};
  late DateTime _until = _dayFromToday(_defaultShareDays);
  bool _sharing = false;
  String? _error;

  static DateTime _dayFromToday(int days) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + days);
  }

  @override
  void initState() {
    super.initState();
    if (widget.canChange) _loadHospitals();
  }

  @override
  void dispose() {
    _purpose.dispose();
    super.dispose();
  }

  Future<void> _loadHospitals() async {
    try {
      final rows = await _repo.hospitals();
      if (mounted) setState(() => _hospitals = rows);
    } catch (error) {
      if (mounted) {
        setState(() => _error = apiErrorMessage(context.l10n, error));
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _until,
      firstDate: _dayFromToday(1),
      lastDate: _dayFromToday(_maxShareDays),
    );
    if (picked != null && mounted) setState(() => _until = picked);
  }

  Future<void> _share() async {
    final t = context.l10n;
    final hospital = _hospital;
    final purpose = _purpose.text.trim();
    if (hospital == null || _scope.isEmpty || purpose.isEmpty) {
      setState(() => _error = t.csShareMissing);
      return;
    }
    setState(() {
      _sharing = true;
      _error = null;
    });
    try {
      await _repo.share(
        recipientHospital: hospital,
        scope: [
          for (final s in shareScopes)
            if (_scope.contains(s)) s,
        ],
        purpose: purpose,
        // The end of the chosen day, as the web sends it (23:59 local).
        expiresAt: DateTime(_until.year, _until.month, _until.day, 23, 59),
      );
      if (!mounted) return;
      _purpose.clear();
      setState(() {
        _hospital = null;
        _scope
          ..clear()
          ..add('diagnoses');
        _until = _dayFromToday(_defaultShareDays);
      });
      await widget.onShared();
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(t, error));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return HmsCard(
      key: const Key('consent-share'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.csShareTitle,
            description: t.csShareIntro,
            icon: LucideIcons.share2,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x4,
              0,
              AppSpacing.x4,
              AppSpacing.x4,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.canChange) ..._form(t),
                if (widget.shares.isEmpty)
                  Text(t.csNoShares, style: AppTypography.small())
                else
                  HmsDividedColumn(
                    children: [for (final s in widget.shares) _shareRow(t, s)],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _form(AppLocalizations t) => [
    if (_error != null) ...[
      HmsAlert(tone: AlertTone.danger, title: _error!),
      const SizedBox(height: AppSpacing.x2),
    ],
    DropdownButtonFormField<int>(
      key: const Key('share-hospital'),
      initialValue: _hospital,
      isExpanded: true,
      decoration: InputDecoration(labelText: t.csShareWith),
      hint: Text(t.csSelectHospital),
      items: [
        for (final h in _hospitals)
          DropdownMenuItem(
            value: h.id,
            child: Text(h.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) => setState(() => _hospital = v),
    ),
    const SizedBox(height: AppSpacing.x3),
    HmsButton(
      key: const Key('share-until'),
      label: t.csAccessEnds(formatDay(t, _until)),
      icon: LucideIcons.calendarDays,
      variant: HmsButtonVariant.secondary,
      surface: HmsSurface.card,
      onPressed: _pickDate,
    ),
    const SizedBox(height: AppSpacing.x3),
    Text(
      t.csRecordsToShare,
      style: AppTypography.small(weight: FontWeight.w500),
    ),
    for (final scope in shareScopes)
      CheckboxListTile(
        key: Key('share-scope-$scope'),
        dense: true,
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: _scope.contains(scope),
        title: Text(shareScopeLabel(t, scope)),
        onChanged: (v) => setState(
          () => v == true ? _scope.add(scope) : _scope.remove(scope),
        ),
      ),
    HmsTextField(
      key: const Key('share-purpose'),
      label: t.csReason,
      placeholder: t.csReasonPlaceholder,
      controller: _purpose,
      maxLength: _purposeMax,
      textInputAction: TextInputAction.done,
    ),
    const SizedBox(height: AppSpacing.x3),
    HmsButton(
      key: const Key('share-submit'),
      label: t.csShareRecords,
      icon: LucideIcons.share2,
      surface: HmsSurface.card,
      onPressed: _sharing ? null : _share,
    ),
    const SizedBox(height: AppSpacing.x4),
  ];

  Widget _shareRow(AppLocalizations t, RecordShare s) {
    final status = s.isActive
        ? t.csShareActive
        : s.revokedAt != null
        ? t.csShareStopped
        : t.csShareExpired;
    return Padding(
      padding: AppSpacing.cardRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${s.recipientHospitalName ?? ''} · $status',
            style: AppTypography.body(weight: FontWeight.w600),
          ),
          Text(
            t.csShareLine(
              [for (final k in s.scope) shareScopeLabel(t, k)].join(', '),
              formatDay(t, s.expiresAt),
              '${s.accessCount}',
            ),
            style: AppTypography.small(),
          ),
          if (s.purpose != null)
            Text(s.purpose!, style: AppTypography.caption()),
          if (s.isActive && widget.canChange) ...[
            const SizedBox(height: AppSpacing.x2),
            HmsButton(
              key: Key('share-stop-${s.id}'),
              label: t.csStopSharing,
              size: HmsButtonSize.small,
              variant: HmsButtonVariant.danger,
              surface: HmsSurface.card,
              onPressed: () => widget.onStop(s),
            ),
          ],
        ],
      ),
    );
  }
}
