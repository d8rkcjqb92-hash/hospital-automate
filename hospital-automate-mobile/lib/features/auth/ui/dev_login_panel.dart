import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../auth_errors.dart';
import '../auth_models.dart';
import '../auth_service.dart';
import 'auth_card.dart';

/// DevLoginPanel.jsx: the temporary development sign-in. One shared mobile
/// number or email and one password open the demo account of any role.
///
/// The server decides whether it exists (DEBUG + DEV_LOGIN_* settings,
/// backend users/dev_login.py); everywhere else it answers 404 and this
/// widget renders nothing. The password stays in its text field only.
class DevLoginPanel extends StatefulWidget {
  const DevLoginPanel({super.key, this.defaultRole = 'Admin'});

  /// Selected at first when the server offers it (else its first role).
  final String defaultRole;

  @override
  State<DevLoginPanel> createState() => _DevLoginPanelState();
}

class _DevLoginPanelState extends State<DevLoginPanel> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();

  Future<DevLoginStatus>? _status;
  String? _role;
  bool _busy = false;
  String? _error;

  AuthService get _auth => AppScope.of(context).auth;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _status ??= _auth.devLoginStatus();
  }

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  String _selectedRole(List<String> roles) {
    final role = _role;
    if (role != null && roles.contains(role)) return role;
    return roles.contains(widget.defaultRole)
        ? widget.defaultRole
        : roles.first;
  }

  Future<void> _signIn(String role) async {
    if (_busy) return;
    final t = context.l10n;
    if (_identifier.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = t.authFieldsRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _auth.devSignIn(_identifier.text, _password.text, role);
      _password.clear();
      if (mounted) context.go(AppRoutes.home);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = authErrorMessage(t, error, AuthStep.credentials),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<DevLoginStatus>(
    future: _status,
    builder: (context, snapshot) {
      final status = snapshot.data;
      if (status == null || !status.available) return const SizedBox.shrink();
      return _panel(context.l10n, status.roles);
    },
  );

  Widget _panel(AppLocalizations t, List<String> roles) {
    final role = _selectedRole(roles);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.x5),
      padding: const EdgeInsets.all(AppSpacing.x4),
      decoration: BoxDecoration(
        color: AppColors.cardTintWarning,
        borderRadius: AppRadii.button,
        border: Border.all(color: AppColors.amber500),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.flaskConical,
                size: 18,
                color: AppColors.onCard,
              ),
              const SizedBox(width: AppSpacing.x2),
              Expanded(
                child: Text(
                  t.devSignInTitle,
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x1),
          Text(t.devSignInIntro, style: AppTypography.small()),
          const SizedBox(height: AppSpacing.x4),
          if (_error != null) AuthNotice(message: _error!),
          HmsTextField(
            label: t.devSignInIdentifier,
            controller: _identifier,
            required: true,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.username],
          ),
          const SizedBox(height: AppSpacing.x4),
          HmsTextField(
            label: t.devSignInPassword,
            controller: _password,
            required: true,
            obscure: true,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _signIn(role),
          ),
          const SizedBox(height: AppSpacing.x4),
          Text(t.devSignInRole, style: AppTypography.small()),
          const SizedBox(height: AppSpacing.x2),
          _RoleChips(
            roles: roles,
            selected: role,
            // Taps are ignored while signing in; a disabled chip would turn
            // white text on a white fill.
            onSelect: (value) {
              if (!_busy) setState(() => _role = value);
            },
          ),
          const SizedBox(height: AppSpacing.x5),
          HmsButton(
            label: t.devSignInAs(role),
            size: HmsButtonSize.large,
            surface: HmsSurface.card,
            expand: true,
            loading: _busy,
            onPressed: () => _signIn(role),
          ),
        ],
      ),
    );
  }
}

/// Every role the server offers, one tap each (a dropdown hides them).
class _RoleChips extends StatelessWidget {
  const _RoleChips({
    required this.roles,
    required this.selected,
    required this.onSelect,
  });

  final List<String> roles;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.x2,
    runSpacing: AppSpacing.x2,
    children: [
      for (final role in roles)
        ChoiceChip(
          label: Text(role),
          selected: role == selected,
          onSelected: (_) => onSelect(role),
          showCheckmark: false,
          backgroundColor: AppColors.cardButton,
          selectedColor: AppColors.brand400,
          side: const BorderSide(color: AppColors.onCardLineStrong),
          labelStyle: AppTypography.small(
            color: AppColors.onCard,
            weight: role == selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
    ],
  );
}
