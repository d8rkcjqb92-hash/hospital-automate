import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../data/consent_repository.dart';
import 'patient_ui.dart';

const _phoneDigits = 10;
const _detailsMax = 2000;

String contactChannelLabel(AppLocalizations t, String channel) =>
    switch (channel) {
      'sms' => t.csChannelSms,
      'whatsapp' => t.csChannelWhatsapp,
      'voice' => t.csChannelVoice,
      'email' => t.csChannelEmail,
      _ => channel,
    };

String rightsStatusLabel(AppLocalizations t, String status) => switch (status) {
  'received' => t.csStatusReceived,
  'in_progress' => t.csStatusInProgress,
  'completed' => t.csStatusCompleted,
  'refused' => t.csStatusRefused,
  _ => status,
};

Widget _body(List<Widget> children) => Padding(
  padding: const EdgeInsets.fromLTRB(
    AppSpacing.x4,
    0,
    AppSpacing.x4,
    AppSpacing.x4,
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: children,
  ),
);

/// Web NotificationPreferences (K7): how this hospital may contact the
/// patient. Each switch is a consent row the notification engine honours.
class ContactChoicesCard extends StatefulWidget {
  const ContactChoicesCard({super.key, required this.hospitalId});

  final int hospitalId;

  @override
  State<ContactChoicesCard> createState() => _ContactChoicesCardState();
}

class _ContactChoicesCardState extends State<ContactChoicesCard> {
  late final ConsentRepository _repo = AppScope.read(context).consent;
  Map<String, bool> _choices = const {};
  bool _loaded = false;
  String? _saving;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final choices = await _repo.contactChoices(widget.hospitalId);
      if (mounted) {
        setState(() {
          _choices = choices;
          _loaded = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _toggle(String channel, bool allow) async {
    final before = _choices;
    setState(() {
      _saving = channel;
      _choices = {..._choices, channel: allow};
    });
    try {
      await _repo.setContactChoice(widget.hospitalId, channel, allow);
    } catch (error) {
      // Put the switch back: the server kept the old answer.
      if (mounted) {
        setState(() => _choices = before);
        _snack(apiErrorMessage(context.l10n, error));
      }
    } finally {
      if (mounted) setState(() => _saving = null);
    }
  }

  void _snack(String text) =>
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return HmsCard(
      key: const Key('consent-contact'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.csContactTitle,
            description: t.csContactIntro,
            icon: LucideIcons.bell,
          ),
          _body([
            if (_failed)
              HmsAlert(tone: AlertTone.danger, title: t.csContactLoadFailed),
            for (final channel in contactChannels)
              SwitchListTile(
                key: Key('contact-$channel'),
                contentPadding: EdgeInsets.zero,
                title: Text(contactChannelLabel(t, channel)),
                value: _choices[channel] ?? false,
                // Locked until the saved answers load, so a late load can
                // never undo a change.
                onChanged: !_loaded || _saving == channel
                    ? null
                    : (v) => _toggle(channel, v),
              ),
            Text(t.csContactNote, style: AppTypography.caption()),
          ]),
        ],
      ),
    );
  }
}

/// Web DataRightsCard (P1-03, DPDP Act): the privacy notice, a request
/// form, and the patient's requests at this hospital with their answers.
class DataRightsCard extends StatefulWidget {
  const DataRightsCard({super.key, required this.hospitalId});

  final int hospitalId;

  @override
  State<DataRightsCard> createState() => _DataRightsCardState();
}

class _DataRightsCardState extends State<DataRightsCard> {
  late final ConsentRepository _repo = AppScope.read(context).consent;
  final _details = TextEditingController();
  PrivacyNotice? _notice;
  List<RightsRequest> _requests = const [];
  String? _kind;
  bool _saving = false;
  bool _loadFailed = false;
  String? _error;
  String? _sent;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        _repo.privacyNotice(widget.hospitalId),
        _repo.rightsRequests(),
      ]);
      if (!mounted) return;
      final notice = results[0] as PrivacyNotice;
      setState(() {
        _notice = notice;
        _kind ??= notice.kinds.isEmpty ? null : notice.kinds.first.value;
        _requests = [
          for (final r in results[1] as List<RightsRequest>)
            if ((r.hospital ?? widget.hospitalId) == widget.hospitalId) r,
        ];
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<void> _submit() async {
    final kind = _kind;
    if (kind == null || _saving) return;
    final t = context.l10n;
    setState(() {
      _saving = true;
      _error = null;
      _sent = null;
    });
    try {
      final created = await _repo.askRights(
        widget.hospitalId,
        kind,
        _details.text.trim(),
      );
      if (!mounted) return;
      _details.clear();
      setState(() {
        _requests = [created, ..._requests];
        _sent = t.csRequestSent(formatDay(t, created.dueAt));
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is ApiException
              ? apiErrorMessage(t, error)
              : t.csRequestNotSent,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final notice = _notice;
    return HmsCard(
      key: const Key('consent-rights'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.csRightsTitle,
            description: t.csRightsIntro,
            icon: LucideIcons.shieldCheck,
          ),
          _body([
            if (_loadFailed) ...[
              HmsAlert(tone: AlertTone.danger, title: t.csRightsLoadFailed),
              const SizedBox(height: AppSpacing.x3),
            ],
            if (notice != null) ...[
              Text(
                [
                  if ((notice.officerName ?? '').isNotEmpty)
                    t.csOfficer(notice.officerName!)
                  else
                    t.csNoOfficer,
                  ?notice.officerEmail,
                  ?notice.officerPhone,
                ].where((s) => s.isNotEmpty).join(' · '),
                style: AppTypography.small(color: AppColors.onCard),
              ),
              if (notice.responseDays != null)
                Text(
                  t.csAnswersWithin('${notice.responseDays}'),
                  style: AppTypography.small(color: AppColors.onCardMuted),
                ),
              const SizedBox(height: AppSpacing.x3),
              DropdownButtonFormField<String>(
                key: const Key('rights-kind'),
                initialValue: _kind,
                isExpanded: true,
                decoration: InputDecoration(labelText: t.csAskingFor),
                items: [
                  for (final k in notice.kinds)
                    DropdownMenuItem(
                      value: k.value,
                      child: Text(k.label, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => _kind = v),
              ),
              const SizedBox(height: AppSpacing.x3),
              HmsTextField(
                key: const Key('rights-details'),
                label: t.csDetails,
                hint: t.csDetailsHint,
                controller: _details,
                maxLength: _detailsMax,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: AppSpacing.x3),
              if (_error != null) ...[
                HmsAlert(tone: AlertTone.danger, title: _error!),
                const SizedBox(height: AppSpacing.x2),
              ],
              if (_sent != null) ...[
                HmsAlert(tone: AlertTone.success, title: _sent!),
                const SizedBox(height: AppSpacing.x2),
              ],
              HmsButton(
                key: const Key('rights-send'),
                label: t.csSendRequest,
                surface: HmsSurface.card,
                onPressed: _saving || _kind == null ? null : _submit,
              ),
            ],
            if (_requests.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.x3),
              HmsDividedColumn(
                children: [
                  for (final r in _requests)
                    Padding(
                      padding: AppSpacing.cardRow,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.kindLabel ?? '',
                            style: AppTypography.body(weight: FontWeight.w600),
                          ),
                          Text(
                            [
                              rightsStatusLabel(t, r.status),
                              formatDay(t, r.createdAt),
                              if (r.overdue) t.csOverdue,
                            ].join(' · '),
                            style: AppTypography.small(),
                          ),
                          if ((r.response ?? '').isNotEmpty)
                            Text(r.response!, style: AppTypography.small()),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ]),
        ],
      ),
    );
  }
}

/// Web FamilyAccessCard: family members who may view the patient's
/// records, view-only, signing in with an OTP on their own mobile.
class FamilyAccessCard extends StatefulWidget {
  const FamilyAccessCard({super.key});

  @override
  State<FamilyAccessCard> createState() => _FamilyAccessCardState();
}

class _FamilyAccessCardState extends State<FamilyAccessCard> {
  late final ConsentRepository _repo = AppScope.read(context).consent;
  final _name = TextEditingController();
  final _relationship = TextEditingController();
  final _phone = TextEditingController();
  List<FamilyGrant>? _grants;
  bool _saving = false;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_name, _relationship, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final grants = await _repo.familyAccess();
      if (mounted) setState(() => _grants = grants);
    } catch (error) {
      if (mounted) {
        setState(() {
          _grants = const [];
          _error = apiErrorMessage(context.l10n, error);
        });
      }
    }
  }

  Future<void> _give() async {
    if (_saving) return;
    final t = context.l10n;
    final phone = _phone.text.trim();
    if (phone.length != _phoneDigits) {
      setState(() => _error = t.csFamilyPhoneInvalid);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _notice = null;
    });
    try {
      final grant = await _repo.giveFamilyAccess(
        name: _name.text.trim(),
        relationship: _relationship.text.trim(),
        phone: phone,
      );
      if (!mounted) return;
      for (final c in [_name, _relationship, _phone]) {
        c.clear();
      }
      setState(() {
        _grants = [grant, ...?_grants];
        _notice = t.csFamilyGranted(grant.name, grant.phone ?? phone);
      });
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(t, error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove(FamilyGrant grant) async {
    final t = context.l10n;
    final ok = await showHmsConfirm(
      context,
      title: t.csRemoveAccess,
      message: t.csFamilyRemoveAsk(grant.name),
      confirmLabel: t.csRemoveAccess,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await _repo.removeFamilyAccess(grant.id);
      if (!mounted) return;
      setState(() {
        _grants = [
          for (final g in _grants ?? const <FamilyGrant>[])
            if (g.id != grant.id) g,
        ];
        _notice = t.csFamilyRemoved(grant.name);
        _error = null;
      });
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(t, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final grants = _grants;
    return HmsCard(
      key: const Key('consent-family'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.csFamilyTitle,
            description: t.csFamilyIntro,
            icon: LucideIcons.users,
          ),
          _body([
            if (_error != null) ...[
              HmsAlert(tone: AlertTone.danger, title: _error!),
              const SizedBox(height: AppSpacing.x2),
            ],
            if (_notice != null) ...[
              HmsAlert(tone: AlertTone.success, title: _notice!),
              const SizedBox(height: AppSpacing.x2),
            ],
            HmsTextField(
              key: const Key('family-name'),
              label: t.csFamilyName,
              placeholder: t.csFamilyNamePlaceholder,
              controller: _name,
            ),
            const SizedBox(height: AppSpacing.x3),
            HmsTextField(
              key: const Key('family-relationship'),
              label: t.csFamilyRelationship,
              placeholder: t.csFamilyRelationshipPlaceholder,
              controller: _relationship,
            ),
            const SizedBox(height: AppSpacing.x3),
            HmsTextField(
              key: const Key('family-phone'),
              label: t.csFamilyPhone,
              placeholder: t.csFamilyPhonePlaceholder,
              controller: _phone,
              prefixText: '+91 ',
              keyboardType: TextInputType.phone,
              maxLength: _phoneDigits,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppSpacing.x3),
            HmsButton(
              key: const Key('family-give'),
              label: t.csGiveAccess,
              icon: LucideIcons.userPlus,
              surface: HmsSurface.card,
              onPressed: _saving ? null : _give,
            ),
            const SizedBox(height: AppSpacing.x3),
            if (grants == null)
              const Center(child: CircularProgressIndicator())
            else if (grants.isEmpty)
              HmsEmptyState(compact: true, title: t.csNoFamily)
            else
              HmsDividedColumn(
                children: [
                  for (final g in grants)
                    Padding(
                      padding: AppSpacing.cardRow,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  g.name,
                                  style: AppTypography.body(
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  [
                                    ?g.relationship,
                                    if (g.phone != null) '+91 ${g.phone}',
                                  ].join(' · '),
                                  style: AppTypography.small(),
                                ),
                              ],
                            ),
                          ),
                          HmsButton(
                            key: Key('family-remove-${g.id}'),
                            label: t.csRemoveAccess,
                            size: HmsButtonSize.small,
                            variant: HmsButtonVariant.secondary,
                            surface: HmsSurface.card,
                            onPressed: () => _remove(g),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
          ]),
        ],
      ),
    );
  }
}
