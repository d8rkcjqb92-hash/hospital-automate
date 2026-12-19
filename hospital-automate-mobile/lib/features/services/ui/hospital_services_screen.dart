import 'package:material_ui/material_ui.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/page_header.dart';
import 'resource_panel.dart';
import 'service_configs.dart';

/// `/services` (web HospitalServices.jsx): OT, ambulance, mortuary, CSSD,
/// laundry, staff leave, patient feedback and templates, each tab for the
/// roles that use it.
class HospitalServicesScreen extends StatefulWidget {
  const HospitalServicesScreen({super.key});

  @override
  State<HospitalServicesScreen> createState() => _HospitalServicesScreenState();
}

class _HospitalServicesScreenState extends State<HospitalServicesScreen> {
  late final _session = AppScope.read(context).session;
  late final String? _role = _session.state.activeRole;
  late final List<TabSpec> _tabs = [
    for (final tab in serviceTabs)
      if (tab.roles == null || tab.roles!.contains(_role)) tab,
  ];
  late String? _tabId = _tabs.firstOrNull?.id;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final hospital = _session.state.activeHospital?.name ?? '';
    final tab = _tabs.where((x) => x.id == _tabId).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: t.svTitle, description: t.svIntro(hospital)),
        const SizedBox(height: AppSpacing.x4),
        Wrap(
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            for (final x in _tabs)
              ChoiceChip(
                key: ValueKey('sv-tab-${x.id}'),
                label: Text(x.label(t)),
                selected: x.id == _tabId,
                onSelected: (_) => setState(() => _tabId = x.id),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        if (tab != null)
          for (final spec in tab.panels) ...[
            // A new key per tab, so each panel loads its own list.
            ResourcePanel(
              key: ValueKey('${tab.id}-${spec.resource}'),
              spec: spec,
              role: _role,
            ),
            const SizedBox(height: AppSpacing.x4),
          ],
      ],
    );
  }
}
