import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/billing_extras.dart';

/// Charged automatically from the work itself; the server refuses them on a
/// hand-added line (web billingLines.js AUTOMATIC_CATEGORIES).
const _automaticCategories = {'consultation', 'laboratory', 'bed'};

/// A picked price-list service and how many.
typedef PickedService = ({PriceEntry price, int quantity});

/// Web PricedServicePicker (B-4): add services to a bill from the price
/// list, so the price and GST come from the list. The amount is billed by
/// the server; the phone shows the unit price and GST only.
class PricedServicesPicker extends StatefulWidget {
  const PricedServicesPicker({
    super.key,
    required this.picked,
    required this.onChanged,
    this.enabled = true,
  });

  final List<PickedService> picked;
  final ValueChanged<List<PickedService>> onChanged;
  final bool enabled;

  @override
  State<PricedServicesPicker> createState() => _PricedServicesPickerState();
}

class _PricedServicesPickerState extends State<PricedServicesPicker> {
  late final _services = AppScope.read(context);
  final _quantity = TextEditingController(text: '1');
  List<PriceEntry>? _prices;
  Object? _error;
  int? _choice;
  int _round = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final all = await _services.billingExtras.prices(
        _services.session.activeHospitalId ?? 0,
      );
      if (!mounted) return;
      setState(
        () => _prices = [
          for (final p in all)
            if (!_automaticCategories.contains(p.category)) p,
        ],
      );
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  void _add() {
    final price = _prices?.where((p) => p.id == _choice).firstOrNull;
    final quantity = int.tryParse(_quantity.text.trim()) ?? 0;
    if (price == null || quantity < 1) return;
    widget.onChanged([...widget.picked, (price: price, quantity: quantity)]);
    _quantity.text = '1';
    setState(() {
      _choice = null;
      _round++;
    });
  }

  void _remove(int index) => widget.onChanged([
    for (final (i, line) in widget.picked.indexed)
      if (i != index) line,
  ]);

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final prices = _prices;
    return HmsCard(
      key: const ValueKey('priced-services'),
      padding: const EdgeInsets.all(AppSpacing.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.psTitle, style: AppTypography.body(weight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.x2),
          for (final (index, line) in widget.picked.indexed)
            Row(
              children: [
                Expanded(
                  child: Text(
                    [
                      '${line.price.name} × ${line.quantity}',
                      t.psEach(formatRupees(line.price.unitPrice)),
                      if (line.price.taxRate > 0)
                        t.psGst(_percent(line.price.taxRate)),
                    ].join(' · '),
                    style: AppTypography.small(),
                  ),
                ),
                IconButton(
                  key: ValueKey('ps-remove-$index'),
                  tooltip: t.billingRemoveLine,
                  icon: const Icon(LucideIcons.x, size: 18),
                  onPressed: widget.enabled ? () => _remove(index) : null,
                ),
              ],
            ),
          if (_error != null)
            HmsAlert(
              tone: AlertTone.danger,
              title: bookingErrorMessage(t, _error!),
            )
          else if (prices == null)
            const LinearProgressIndicator()
          else if (prices.isEmpty)
            Text(t.psNone, style: AppTypography.small())
          else
            _chooser(t, prices),
        ],
      ),
    );
  }

  Widget _chooser(AppLocalizations t, List<PriceEntry> prices) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KeyedSubtree(
        key: ValueKey('ps-round-$_round'),
        child: DropdownButtonFormField<int>(
          key: const ValueKey('ps-service'),
          initialValue: _choice,
          isExpanded: true,
          decoration: InputDecoration(labelText: t.psService),
          hint: Text(t.reqChoose),
          items: [
            for (final p in prices)
              DropdownMenuItem(
                value: p.id,
                child: Text(
                  '${p.name} · ${formatRupees(p.unitPrice)}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: widget.enabled ? (v) => setState(() => _choice = v) : null,
        ),
      ),
      const SizedBox(height: AppSpacing.x2),
      HmsTextField(
        key: const ValueKey('ps-qty'),
        label: t.quantity,
        controller: _quantity,
        enabled: widget.enabled,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      ),
      const SizedBox(height: AppSpacing.x2),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: HmsButton(
          key: const ValueKey('ps-add'),
          label: t.psAdd,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: widget.enabled && _choice != null ? _add : null,
        ),
      ),
    ],
  );
}

String _percent(double rate) => rate == rate.roundToDouble()
    ? rate.toStringAsFixed(0)
    : rate.toStringAsFixed(2);
