import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// The ink model of the digital prescription pad. Pure Dart, no widgets: the
/// stroke format is the server's (backend/rxpad/strokes.py) and the web's
/// (src/components/prescriptionPad/inkModel.js), in page units
/// (1 unit = 1 CSS px of an A4 page, 794 x 1123).
const double pageWidth = 794;
const double pageHeight = 1123;
const double defaultPressure = 0.5;
const int maxHistory = 100;

enum InkTool {
  pen('pen'),
  pencil('pencil'),
  highlighter('highlighter'),
  eraser('eraser');

  const InkTool(this.wire);
  final String wire;

  bool get draws => this != eraser;
}

/// Line width at one point: the rule the PDF and the web use.
double effectiveWidth(double width, double pressure, InkTool tool) =>
    tool == InkTool.highlighter ? width : width * (0.5 + pressure);

double _round(double value, int places) {
  var factor = 1.0;
  for (var i = 0; i < places; i++) {
    factor *= 10;
  }
  return (value * factor).round() / factor;
}

@immutable
class Stroke {
  const Stroke({
    required this.id,
    required this.tool,
    required this.color,
    required this.width,
    required this.opacity,
    required this.pts,
  });

  /// Builds a stroke from page-space points, rounded as the server stores them.
  factory Stroke.fromPoints({
    required String id,
    required InkTool tool,
    required int color,
    required double width,
    required double opacity,
    required List<InkPoint> points,
  }) {
    final flat = <double>[];
    for (final p in points) {
      flat
        ..add(_round(p.x, 2))
        ..add(_round(p.y, 2))
        ..add(_round(p.pressure, 3));
    }
    return Stroke(
      id: id,
      tool: tool,
      color: color,
      width: _round(width, 2),
      opacity: _round(opacity, 2),
      pts: flat,
    );
  }

  factory Stroke.fromJson(Map<String, Object?> json) {
    final tool = InkTool.values.firstWhere(
      (t) => t.wire == json['tool'],
      orElse: () => InkTool.pen,
    );
    final hex = (json['color'] as String).replaceFirst('#', '');
    return Stroke(
      id: json['id'] as String,
      tool: tool,
      color: int.parse(hex, radix: 16),
      width: (json['width'] as num).toDouble(),
      opacity: ((json['opacity'] ?? 1) as num).toDouble(),
      pts: [for (final v in json['pts'] as List) (v as num).toDouble()],
    );
  }

  final String id;
  final InkTool tool;

  /// 0xRRGGBB.
  final int color;
  final double width;
  final double opacity;

  /// x0, y0, p0, x1, y1, p1, ...
  final List<double> pts;

  int get pointCount => pts.length ~/ 3;

  Map<String, Object?> toJson() => {
    'id': id,
    'tool': tool.wire,
    'color': '#${color.toRadixString(16).padLeft(6, '0')}',
    'width': width,
    'opacity': opacity,
    'pts': pts,
  };
}

@immutable
class InkPoint {
  const InkPoint(this.x, this.y, [this.pressure = defaultPressure]);
  final double x;
  final double y;
  final double pressure;
}

/// One page's ink as saved on the server.
@immutable
class InkDocument {
  const InkDocument(this.strokes);

  factory InkDocument.fromJson(Map<String, Object?> json) => InkDocument([
    for (final s in (json['strokes'] as List? ?? const []))
      Stroke.fromJson((s as Map).cast<String, Object?>()),
  ]);

  static const empty = InkDocument([]);

  final List<Stroke> strokes;

  Map<String, Object?> toJson() => {
    'schema': 1,
    'width': pageWidth.toInt(),
    'height': pageHeight.toInt(),
    'strokes': [for (final s in strokes) s.toJson()],
  };
}

/// Undo/redo over immutable snapshots; a new action drops the redo branch.
@immutable
class InkHistory {
  const InkHistory(
    this.strokes, [
    this.past = const [],
    this.future = const [],
  ]);

  final List<Stroke> strokes;
  final List<List<Stroke>> past;
  final List<List<Stroke>> future;

  bool get canUndo => past.isNotEmpty;
  bool get canRedo => future.isNotEmpty;

  InkHistory _commit(List<Stroke> next) {
    final trimmed = [...past, strokes];
    return InkHistory(
      next,
      trimmed.length > maxHistory
          ? trimmed.sublist(trimmed.length - maxHistory)
          : trimmed,
    );
  }

  InkHistory add(Stroke stroke) => _commit([...strokes, stroke]);

  InkHistory remove(Iterable<String> ids) {
    final drop = ids.toSet();
    final kept = [
      for (final s in strokes)
        if (!drop.contains(s.id)) s,
    ];
    return kept.length == strokes.length ? this : _commit(kept);
  }

  InkHistory clear() => strokes.isEmpty ? this : _commit(const []);

  InkHistory undo() => past.isEmpty
      ? this
      : InkHistory(past.last, past.sublist(0, past.length - 1), [
          strokes,
          ...future,
        ]);

  InkHistory redo() => future.isEmpty
      ? this
      : InkHistory(future.first, [...past, strokes], future.sublist(1));
}

double _distanceToSegment(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final dx = bx - ax;
  final dy = by - ay;
  final lengthSquared = dx * dx + dy * dy;
  final t = lengthSquared == 0
      ? 0.0
      : (((px - ax) * dx + (py - ay) * dy) / lengthSquared).clamp(0.0, 1.0);
  final cx = ax + t * dx;
  final cy = ay + t * dy;
  final ex = px - cx;
  final ey = py - cy;
  return _sqrt(ex * ex + ey * ey);
}

double _sqrt(double v) => math.sqrt(v);

/// Ids of the strokes the eraser at ([x], [y]) touches.
List<String> strokesHitBy(
  List<Stroke> strokes,
  double x,
  double y,
  double radius,
) {
  final hit = <String>[];
  for (final stroke in strokes) {
    final reach = radius + stroke.width / 2;
    final p = stroke.pts;
    var touched =
        p.length == 3 &&
        _sqrt((x - p[0]) * (x - p[0]) + (y - p[1]) * (y - p[1])) <= reach;
    for (var i = 3; !touched && i < p.length; i += 3) {
      touched =
          _distanceToSegment(x, y, p[i - 3], p[i - 2], p[i], p[i + 1]) <= reach;
    }
    if (touched) hit.add(stroke.id);
  }
  return hit;
}

int _counter = 0;

/// A stroke id the server accepts (letters, digits, `_`, `-`; up to 64).
String newStrokeId() {
  _counter++;
  final now = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  return 's$now${_counter.toRadixString(36)}';
}
