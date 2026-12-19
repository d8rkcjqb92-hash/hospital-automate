import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../hospital/data/hospital_models.dart';
import 'staff_admin_widgets.dart' show ChoiceWrap, adminErrorMessage;

const _wardTypes = [
  'General',
  'Private',
  'Semi-Private',
  'ICU',
  'NICU',
  'Maternity',
  'Emergency',
  'Isolation',
];
const _maxBedsPerRoom = 50;

/// One editable room row; owns its two text controllers.
class _Room {
  _Room(String number, {int beds = 4})
    : number = TextEditingController(text: number),
      beds = TextEditingController(text: '$beds');

  final TextEditingController number;
  final TextEditingController beds;

  int get bedCount => (int.tryParse(beds.text) ?? 0).clamp(0, _maxBedsPerRoom);

  void dispose() {
    number.dispose();
    beds.dispose();
  }
}

/// WardBedsForm.jsx: a new ward with its rooms; each room gets that many
/// beds, numbered by the server. Everything is saved together.
class WardBedsForm extends StatefulWidget {
  const WardBedsForm({super.key, required this.onCreate});

  final Future<void> Function(WardDraft draft) onCreate;

  @override
  State<WardBedsForm> createState() => _WardBedsFormState();
}

class _WardBedsFormState extends State<WardBedsForm> {
  final _name = TextEditingController();
  String _type = _wardTypes.first;
  late List<_Room> _rooms = [_newRoom('101')];
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  _Room _newRoom(String number) => _Room(number)..beds.addListener(_refresh);

  @override
  void dispose() {
    _name.dispose();
    for (final r in _rooms) {
      r.dispose();
    }
    super.dispose();
  }

  int get _totalBeds => _rooms.fold(0, (sum, r) => sum + r.bedCount);

  void _addRoom() {
    final last = int.tryParse(_rooms.last.number.text);
    final room = _newRoom(last != null && last > 0 ? '${last + 1}' : '');
    setState(() => _rooms = [..._rooms, room]);
  }

  void _removeRoom(_Room room) {
    setState(
      () => _rooms = [
        for (final r in _rooms)
          if (r != room) r,
      ],
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => room.dispose());
  }

  Future<void> _submit() async {
    final t = context.l10n;
    if (_rooms.any((r) => r.number.text.trim().isEmpty)) {
      setState(() => _error = t.setupRoomRequired);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onCreate(
        WardDraft(
          name: _name.text.trim(),
          wardType: _type,
          rooms: [
            for (final r in _rooms)
              WardRoomDraft(number: r.number.text.trim(), beds: r.bedCount),
          ],
        ),
      );
      if (!mounted) return;
      final old = _rooms;
      _name.clear();
      setState(() => _rooms = [_newRoom('101')]);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final r in old) {
          r.dispose();
        }
      });
    } catch (error) {
      if (mounted) {
        setState(() => _error = adminErrorMessage(t, error, t.setupWardFailed));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final total = _totalBeds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          const SizedBox(height: AppSpacing.x3),
        ],
        HmsTextField(
          label: t.setupWardName,
          controller: _name,
          required: true,
          placeholder: t.setupWardHint,
        ),
        const SizedBox(height: AppSpacing.x3),
        Text(t.setupWardType, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x2),
        ChoiceWrap<String>(
          options: [for (final w in _wardTypes) (w, w)],
          selected: _type,
          onSelected: (type) => setState(() => _type = type),
        ),
        const SizedBox(height: AppSpacing.x4),
        Text(t.setupRoomsBeds, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x2),
        for (final (index, room) in _rooms.indexed) ...[
          Row(
            key: ObjectKey(room),
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 3,
                child: HmsTextField(
                  label: t.setupRoom('${index + 1}'),
                  controller: room.number,
                ),
              ),
              const SizedBox(width: AppSpacing.x2),
              Expanded(
                flex: 2,
                child: HmsTextField(
                  label: t.setupBeds,
                  controller: room.beds,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
              IconButton(
                tooltip: t.setupRemoveRoom(
                  room.number.text.isEmpty ? '${index + 1}' : room.number.text,
                ),
                onPressed: _rooms.length == 1 ? null : () => _removeRoom(room),
                icon: const Icon(LucideIcons.trash2, color: AppColors.red500),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x2),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: HmsButton(
            label: t.setupAddRoom,
            icon: LucideIcons.plus,
            size: HmsButtonSize.small,
            variant: HmsButtonVariant.ghost,
            surface: HmsSurface.card,
            onPressed: _addRoom,
          ),
        ),
        const SizedBox(height: AppSpacing.x3),
        Align(
          alignment: Alignment.centerLeft,
          child: HmsButton(
            label: t.setupCreateWard('$total'),
            icon: LucideIcons.plus,
            surface: HmsSurface.card,
            onPressed: _saving || _name.text.trim().isEmpty || total < 1
                ? null
                : _submit,
          ),
        ),
      ],
    );
  }
}
