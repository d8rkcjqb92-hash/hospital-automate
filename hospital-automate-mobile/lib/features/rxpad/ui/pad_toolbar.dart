import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/localization/l10n.dart';
import '../data/ink.dart';

const penColors = [0x111827, 0x1D4ED8, 0xB91C1C, 0x047857];
const highlighterColors = [0xFDE047, 0x86EFAC, 0x93C5FD, 0xF9A8D4];

/// The pad's compact floating toolbar. Every control is at least 40 dp so it
/// can be hit with a fingertip or the pencil.
class PadToolbar extends StatelessWidget {
  const PadToolbar({
    super.key,
    required this.tool,
    required this.color,
    required this.width,
    required this.canUndo,
    required this.canRedo,
    required this.allowFinger,
    required this.showGuides,
    required this.onTool,
    required this.onColor,
    required this.onWidth,
    required this.onUndo,
    required this.onRedo,
    required this.onClear,
    required this.onZoom,
    required this.onFinger,
    required this.onGuides,
  });

  final InkTool tool;
  final int color;
  final double width;
  final bool canUndo;
  final bool canRedo;
  final bool allowFinger;
  final bool showGuides;
  final ValueChanged<InkTool> onTool;
  final ValueChanged<int> onColor;
  final ValueChanged<double> onWidth;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback onClear;
  final ValueChanged<double> onZoom;
  final ValueChanged<bool> onFinger;
  final ValueChanged<bool> onGuides;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    Widget button(
      String label,
      IconData icon,
      VoidCallback? onTap, {
      bool active = false,
      Key? key,
    }) => IconButton(
      key: key,
      tooltip: label,
      onPressed: onTap,
      style: IconButton.styleFrom(
        minimumSize: const Size(40, 40),
        backgroundColor: active ? const Color(0xFF2B8791) : null,
        foregroundColor: Colors.white,
        disabledForegroundColor: Colors.white38,
      ),
      icon: Icon(icon, size: 20, semanticLabel: label),
    );
    final palette = tool == InkTool.highlighter ? highlighterColors : penColors;
    return Material(
      color: const Color(0xFF0F3A41),
      elevation: 6,
      borderRadius: BorderRadius.circular(28),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 2,
          children: [
            button(
              t.rxPen,
              LucideIcons.penTool,
              () => onTool(InkTool.pen),
              active: tool == InkTool.pen,
              key: const Key('tool-pen'),
            ),
            button(
              t.rxPencil,
              LucideIcons.pencil,
              () => onTool(InkTool.pencil),
              active: tool == InkTool.pencil,
              key: const Key('tool-pencil'),
            ),
            button(
              t.rxHighlighter,
              LucideIcons.highlighter,
              () => onTool(InkTool.highlighter),
              active: tool == InkTool.highlighter,
              key: const Key('tool-highlighter'),
            ),
            button(
              t.rxEraser,
              LucideIcons.eraser,
              () => onTool(InkTool.eraser),
              active: tool == InkTool.eraser,
              key: const Key('tool-eraser'),
            ),
            if (tool.draws)
              for (final value in palette)
                Semantics(
                  button: true,
                  selected: color == value,
                  label: '#${value.toRadixString(16)}',
                  child: GestureDetector(
                    key: Key('color-$value'),
                    onTap: () => onColor(value),
                    child: Container(
                      width: 28,
                      height: 40,
                      alignment: Alignment.center,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: Color(0xFF000000 | value),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: color == value
                                ? Colors.white
                                : Colors.white30,
                            width: color == value ? 2.5 : 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            if (tool.draws)
              SizedBox(
                width: 110,
                child: Slider(
                  key: const Key('thickness'),
                  value: width.clamp(0.5, 12.0),
                  min: 0.5,
                  max: 12,
                  semanticFormatterCallback: (_) => t.rxThickness,
                  activeColor: Colors.white,
                  onChanged: onWidth,
                ),
              ),
            button(
              t.rxUndo,
              LucideIcons.undo2,
              canUndo ? onUndo : null,
              key: const Key('undo'),
            ),
            button(
              t.rxRedo,
              LucideIcons.redo2,
              canRedo ? onRedo : null,
              key: const Key('redo'),
            ),
            button(
              t.rxClear,
              LucideIcons.trash2,
              onClear,
              key: const Key('clear'),
            ),
            button(t.rxZoomOut, LucideIcons.zoomOut, () => onZoom(0.85)),
            button(t.rxZoomIn, LucideIcons.zoomIn, () => onZoom(1.18)),
            button(
              allowFinger ? t.rxFinger : t.rxStylusOnly,
              allowFinger ? LucideIcons.hand : LucideIcons.pencilLine,
              () => onFinger(!allowFinger),
              active: allowFinger,
              key: const Key('finger-toggle'),
            ),
            button(
              t.rxGuides,
              LucideIcons.listOrdered,
              () => onGuides(!showGuides),
              active: showGuides,
              key: const Key('guides-toggle'),
            ),
          ],
        ),
      ),
    );
  }
}
