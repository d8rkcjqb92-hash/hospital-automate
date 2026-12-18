import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../data/ink.dart';

/// Palm rejection: a touch this soon after a stylus event is a resting hand.
const palmWindow = Duration(milliseconds: 800);

/// Paints strokes at [scale] canvas pixels per page unit. Pen strokes vary in
/// width with pressure; pencil and highlighter keep one width so translucent
/// overlaps inside a stroke do not show (same rule as the web and the PDF).
class InkPainter extends CustomPainter {
  InkPainter({
    required this.strokes,
    this.live,
    this.hidden = const {},
    required this.scale,
  });

  final List<Stroke> strokes;
  final Stroke? live;
  final Set<String> hidden;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (!hidden.contains(stroke.id)) paintStroke(canvas, stroke, scale);
    }
    if (live != null) paintStroke(canvas, live!, scale);
  }

  @override
  bool shouldRepaint(InkPainter old) =>
      old.strokes != strokes ||
      old.live != live ||
      old.hidden != hidden ||
      old.scale != scale;
}

void paintStroke(Canvas canvas, Stroke stroke, double scale) {
  final p = stroke.pts;
  final count = stroke.pointCount;
  if (count == 0) return;
  final color = Color(0xFF000000 | stroke.color)
      .withValues(alpha: stroke.opacity);
  double x(int i) => p[i * 3] * scale;
  double y(int i) => p[i * 3 + 1] * scale;
  double w(int i) =>
      (effectiveWidth(stroke.width, p[i * 3 + 2], stroke.tool) * scale).clamp(
        0.4,
        400.0,
      );
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = stroke.tool == InkTool.highlighter
        ? StrokeCap.butt
        : StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;
  if (count == 1) {
    canvas.drawCircle(
      Offset(x(0), y(0)),
      w(0) / 2,
      Paint()
        ..color = color
        ..isAntiAlias = true,
    );
    return;
  }
  if (stroke.tool == InkTool.pen) {
    for (var i = 1; i < count; i++) {
      final startX = i == 1 ? x(0) : (x(i - 1) + x(i)) / 2;
      final startY = i == 1 ? y(0) : (y(i - 1) + y(i)) / 2;
      final endX = i == count - 1 ? x(i) : (x(i) + x(i + 1)) / 2;
      final endY = i == count - 1 ? y(i) : (y(i) + y(i + 1)) / 2;
      final path = Path()
        ..moveTo(startX, startY)
        ..quadraticBezierTo(x(i), y(i), endX, endY);
      canvas.drawPath(path, paint..strokeWidth = w(i));
    }
    return;
  }
  var total = 0.0;
  for (var i = 0; i < count; i++) {
    total += p[i * 3 + 2];
  }
  final path = Path()..moveTo(x(0), y(0));
  for (var i = 1; i < count - 1; i++) {
    path.quadraticBezierTo(
      x(i),
      y(i),
      (x(i) + x(i + 1)) / 2,
      (y(i) + y(i + 1)) / 2,
    );
  }
  path.lineTo(x(count - 1), y(count - 1));
  canvas.drawPath(
    path,
    paint
      ..strokeWidth =
          (effectiveWidth(stroke.width, total / count, stroke.tool) * scale)
              .clamp(0.4, 400.0),
  );
}

/// Real vector ink from raw pointer events: Apple Pencil on iPad, an Android
/// stylus, a finger (only when [allowFinger]) and a mouse share one path.
/// Pressure comes from stylus events. Touches are ignored in stylus-only mode
/// so a finger can scroll and a resting palm never marks the page.
class InkCanvas extends StatefulWidget {
  const InkCanvas({
    super.key,
    required this.strokes,
    required this.tool,
    required this.color,
    required this.width,
    required this.opacity,
    required this.zoom,
    required this.readOnly,
    required this.allowFinger,
    required this.eraserRadius,
    required this.onStroke,
    required this.onErase,
    this.onPinch,
    this.onActive,
  });

  final List<Stroke> strokes;
  final InkTool tool;
  final int color;
  final double width;
  final double opacity;
  final double zoom;
  final bool readOnly;
  final bool allowFinger;
  final double eraserRadius;
  final ValueChanged<Stroke> onStroke;
  final ValueChanged<List<String>> onErase;

  /// Two fingers in stylus-only mode: the zoom factor they ask for.
  final ValueChanged<double>? onPinch;

  /// True while a pointer is writing (so the page does not scroll under it).
  final ValueChanged<bool>? onActive;

  @override
  State<InkCanvas> createState() => _InkCanvasState();
}

class _InkCanvasState extends State<InkCanvas> {
  int? _pointer;
  PointerDeviceKind? _kind;
  bool _erasing = false;
  final List<InkPoint> _points = [];
  final Set<String> _hit = {};
  DateTime _lastStylus = DateTime.fromMillisecondsSinceEpoch(0);
  final Map<int, Offset> _touches = {};
  double? _pinchStart;
  double? _zoomAtPinch;

  static bool _isStylus(PointerDeviceKind k) =>
      k == PointerDeviceKind.stylus || k == PointerDeviceKind.invertedStylus;

  InkPoint _point(PointerEvent e) {
    final local = e.localPosition / widget.zoom;
    var pressure = defaultPressure;
    if (_isStylus(e.kind) && e.pressureMax > e.pressureMin) {
      pressure =
          ((e.pressure - e.pressureMin) / (e.pressureMax - e.pressureMin))
              .clamp(0.05, 1.0);
    }
    return InkPoint(
      local.dx.clamp(0.0, pageWidth),
      local.dy.clamp(0.0, pageHeight),
      pressure,
    );
  }

  bool _accepts(PointerDownEvent e) {
    if (widget.readOnly || _pointer != null) return false;
    return switch (e.kind) {
      PointerDeviceKind.mouse => (e.buttons & kPrimaryMouseButton) != 0,
      PointerDeviceKind.touch =>
        widget.allowFinger &&
            DateTime.now().difference(_lastStylus) > palmWindow &&
            // Contact radius: a palm is far wider than a fingertip.
            e.radiusMajor <= 40,
      _ => true, // stylus, inverted stylus
    };
  }

  void _down(PointerDownEvent e) {
    if (_isStylus(e.kind)) _lastStylus = DateTime.now();
    if (e.kind == PointerDeviceKind.touch && !widget.allowFinger) {
      _trackPinch(e);
      return;
    }
    if (!_accepts(e)) return;
    _pointer = e.pointer;
    _kind = e.kind;
    _erasing =
        widget.tool == InkTool.eraser ||
        e.kind == PointerDeviceKind.invertedStylus;
    _points
      ..clear()
      ..add(_point(e));
    _hit.clear();
    if (_erasing) _eraseAt(_points.first);
    widget.onActive?.call(true);
    setState(() {});
  }

  void _eraseAt(InkPoint p) {
    final found = strokesHitBy(
      widget.strokes,
      p.x,
      p.y,
      widget.eraserRadius,
    ).where((id) => !_hit.contains(id)).toList();
    if (found.isEmpty) return;
    _hit.addAll(found);
    setState(() {});
  }

  void _move(PointerMoveEvent e) {
    if (_isStylus(e.kind)) _lastStylus = DateTime.now();
    if (e.kind == PointerDeviceKind.touch && _pointer != e.pointer) {
      _trackPinch(e);
      return;
    }
    if (e.pointer != _pointer) return;
    final p = _point(e);
    final last = _points.last;
    if (!_erasing && (p.x - last.x).abs() + (p.y - last.y).abs() < 0.35) return;
    _points.add(p);
    if (_erasing) {
      _eraseAt(p);
    } else {
      setState(() {});
    }
  }

  void _up(PointerEvent e, {required bool cancelled}) {
    _touches.remove(e.pointer);
    if (_touches.length < 2) {
      _pinchStart = null;
      _zoomAtPinch = null;
    }
    if (e.pointer != _pointer) return;
    final points = List<InkPoint>.of(_points);
    final erased = _hit.toList();
    final erasing = _erasing;
    final kind = _kind;
    setState(() {
      _pointer = null;
      _kind = null;
      _points.clear();
      _hit.clear();
    });
    widget.onActive?.call(false);
    if (erasing) {
      if (erased.isNotEmpty) widget.onErase(erased);
      return;
    }
    // A cancelled touch is a gesture taking over, not writing.
    if (cancelled && kind == PointerDeviceKind.touch) return;
    widget.onStroke(
      Stroke.fromPoints(
        id: newStrokeId(),
        tool: widget.tool,
        color: widget.color,
        width: widget.width,
        opacity: widget.opacity,
        points: points,
      ),
    );
  }

  void _trackPinch(PointerEvent e) {
    if (widget.onPinch == null) return;
    _touches[e.pointer] = e.position;
    if (_touches.length == 2) {
      final pts = _touches.values.toList();
      final distance = (pts[0] - pts[1]).distance;
      _pinchStart ??= distance;
      _zoomAtPinch ??= widget.zoom;
      if (_pinchStart! > 0) {
        widget.onPinch!(_zoomAtPinch! * distance / _pinchStart!);
      }
    } else {
      _zoomAtPinch = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final live = _pointer != null && !_erasing && _points.isNotEmpty
        ? Stroke.fromPoints(
            id: 'live',
            tool: widget.tool,
            color: widget.color,
            width: widget.width,
            opacity: widget.opacity,
            points: _points,
          )
        : null;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: (e) => _up(e, cancelled: false),
      onPointerCancel: (e) => _up(e, cancelled: true),
      child: RawGestureDetector(
        // Claims the drag for the pen (and a writing finger) so the page does
        // not scroll under the nib. A finger in stylus-only mode is left to scroll.
        gestures: {
          PanGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
                PanGestureRecognizer.new,
                (recognizer) {
                  recognizer
                    ..supportedDevices = widget.readOnly
                        ? const <PointerDeviceKind>{}
                        : {
                            PointerDeviceKind.stylus,
                            PointerDeviceKind.invertedStylus,
                            PointerDeviceKind.mouse,
                            if (widget.allowFinger) PointerDeviceKind.touch,
                          }
                    ..onStart = (_) {};
                },
              ),
        },
        child: Semantics(
          label: widget.readOnly
              ? 'Handwritten prescription page, read only'
              : 'Writing area: draw with a stylus, finger or mouse',
          child: RepaintBoundary(
            child: CustomPaint(
              key: const Key('ink-surface'),
              size: Size(pageWidth * widget.zoom, pageHeight * widget.zoom),
              painter: InkPainter(
                strokes: widget.strokes,
                live: live,
                hidden: Set.of(_hit),
                scale: widget.zoom,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders strokes to a PNG, for a thumbnail or a test.
Future<ui.Image> renderInk(List<Stroke> strokes, double scale) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  InkPainter(
    strokes: strokes,
    scale: scale,
  ).paint(canvas, Size(pageWidth * scale, pageHeight * scale));
  return recorder.endRecording().toImage(
    (pageWidth * scale).round(),
    (pageHeight * scale).round(),
  );
}
