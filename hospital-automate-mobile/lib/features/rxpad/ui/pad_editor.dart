import 'package:flutter/material.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../data/ink.dart';
import '../data/page_session.dart';
import '../data/rxpad_models.dart';
import 'ink_canvas.dart';
import 'pad_toolbar.dart';
import 'paper.dart';

/// Writing surface for one page: paper, ink, toolbar and the save status.
/// Owns the [PageSession] so switching pages flushes the previous one.
class PageEditor extends StatefulWidget {
  const PageEditor({
    super.key,
    required this.session,
    required this.paper,
    required this.pageNumber,
    required this.pageCount,
    required this.status,
    this.onReload,
  });

  final PageSession session;
  final PaperInfo paper;
  final int pageNumber;
  final int pageCount;
  final String status;

  /// Reloads the prescription from the server (after it was locked elsewhere).
  final VoidCallback? onReload;

  @override
  State<PageEditor> createState() => _PageEditorState();
}

class _PageEditorState extends State<PageEditor> {
  InkTool _tool = InkTool.pen;
  int _color = penColors.first;
  double _width = 2.2;
  double _userZoom = 1;
  bool _allowFinger = false;
  bool _guides = false;
  bool _writing = false;

  PageSession get _s => widget.session;

  @override
  void initState() {
    super.initState();
    _s.addListener(_changed);
  }

  @override
  void didUpdateWidget(PageEditor old) {
    super.didUpdateWidget(old);
    if (old.session != _s) {
      old.session.removeListener(_changed);
      _s.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _s.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _pickTool(InkTool tool) => setState(() {
    _tool = tool;
    if (tool == InkTool.highlighter) _color = highlighterColors.first;
    if ((tool == InkTool.pen || tool == InkTool.pencil) &&
        highlighterColors.contains(_color)) {
      _color = penColors.first;
    }
    if (tool == InkTool.highlighter) _width = _width < 8 ? 10 : _width;
  });

  Future<void> _clear() async {
    final t = context.l10n;
    if (_s.history.strokes.isEmpty) return;
    final yes = await showHmsConfirm(
      context,
      title: t.rxClear,
      message: t.rxClearAsk,
      confirmLabel: t.rxClear,
      destructive: true,
    );
    if (yes && mounted) _s.apply((h) => h.clear());
  }

  String _statusLabel() {
    final t = context.l10n;
    return switch (_s.state) {
      SaveState.saved => t.rxSaved,
      SaveState.saving => t.rxSaving,
      SaveState.unsaved => t.rxUnsaved,
      SaveState.offline => t.rxOffline,
      SaveState.failed => t.rxFailed,
      SaveState.conflict => t.rxConflict,
      SaveState.locked => t.rxLocked,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final readOnly = !_s.editable;
    final watermark = switch (widget.status) {
      RxStatus.draft => 'DRAFT',
      RxStatus.voided => 'VOID',
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_s.recovered)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.x2),
            child: HmsAlert(tone: AlertTone.warning, title: t.rxRecovered),
          ),
        if (_s.conflict != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.x2),
            child: HmsAlert(
              tone: AlertTone.warning,
              title: t.rxConflict,
              message: t.rxConflictAsk,
              action: Wrap(
                spacing: AppSpacing.x2,
                children: [
                  HmsButton(
                    label: t.rxKeepMine,
                    size: HmsButtonSize.small,
                    onPressed: _s.keepMine,
                  ),
                  HmsButton(
                    label: t.rxUseSaved,
                    variant: HmsButtonVariant.secondary,
                    size: HmsButtonSize.small,
                    onPressed: _s.useSaved,
                  ),
                ],
              ),
            ),
          ),
        Row(
          children: [
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  readOnly ? t.rxReadOnly : _statusLabel(),
                  key: const Key('save-status'),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: switch (_s.state) {
                      SaveState.saved => const Color(0xFF6EE7B7),
                      SaveState.failed ||
                      SaveState.conflict ||
                      SaveState.locked => const Color(0xFFFCA5A5),
                      _ => const Color(0xFFFCD34D),
                    },
                  ),
                ),
              ),
            ),
            if (_s.state == SaveState.locked && widget.onReload != null)
              TextButton(
                key: const Key('reload-pad'),
                onPressed: widget.onReload,
                child: Text(t.rxReload),
              ),
            if (_s.state == SaveState.failed || _s.state == SaveState.offline)
              TextButton(
                key: const Key('retry-save'),
                onPressed: _s.save,
                child: Text(t.retry),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x2),
        if (!readOnly) ...[
          Center(
            child: PadToolbar(
              tool: _tool,
              color: _color,
              width: _width,
              canUndo: _s.history.canUndo,
              canRedo: _s.history.canRedo,
              allowFinger: _allowFinger,
              showGuides: _guides,
              onTool: _pickTool,
              onColor: (value) => setState(() => _color = value),
              onWidth: (value) => setState(() => _width = value),
              onUndo: () => _s.apply((h) => h.undo()),
              onRedo: () => _s.apply((h) => h.redo()),
              onClear: _clear,
              onZoom: (f) =>
                  setState(() => _userZoom = (_userZoom * f).clamp(0.5, 3.0)),
              onFinger: (value) => setState(() => _allowFinger = value),
              onGuides: (value) => setState(() => _guides = value),
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
        ] else
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => _guides = !_guides),
              child: Text(t.rxGuides),
            ),
          ),
        LayoutBuilder(
          builder: (context, box) {
            final fit = (box.maxWidth / pageWidth).clamp(0.3, 2.0);
            final zoom = fit * _userZoom;
            final paperBox = SizedBox(
              width: pageWidth * zoom,
              height: pageHeight * zoom,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  boxShadow: const [
                    BoxShadow(blurRadius: 6, color: Color(0x33000000)),
                  ],
                  border: Border.all(color: const Color(0xFFD5DEE2)),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: PaperPainter(
                          paper: widget.paper,
                          pageNumber: widget.pageNumber,
                          pageCount: widget.pageCount,
                          showGuides: _guides,
                          scale: zoom,
                          watermark: watermark,
                        ),
                      ),
                    ),
                    InkCanvas(
                      strokes: _s.history.strokes,
                      tool: _tool,
                      color: _color,
                      width: _width,
                      opacity: _tool == InkTool.highlighter ? 0.35 : 1,
                      zoom: zoom,
                      readOnly: readOnly,
                      allowFinger: _allowFinger,
                      eraserRadius: 8,
                      onStroke: (stroke) => _s.apply((h) => h.add(stroke)),
                      onErase: (ids) => _s.apply((h) => h.remove(ids)),
                      onPinch: (value) => setState(
                        () => _userZoom = (value / fit).clamp(0.5, 3.0),
                      ),
                      onActive: (active) {
                        if (_writing != active && _allowFinger) {
                          setState(() => _writing = active);
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
            // A finger that writes must not also scroll the page.
            final physics = _writing
                ? const NeverScrollableScrollPhysics()
                : const ClampingScrollPhysics();
            // The page scrolls with the screen; only a zoomed-in paper pans sideways.
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: physics,
              child: Center(widthFactor: 1, child: paperBox),
            );
          },
        ),
      ],
    );
  }
}
