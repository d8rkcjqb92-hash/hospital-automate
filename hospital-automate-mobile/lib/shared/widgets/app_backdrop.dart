import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// AppBackground.jsx: the deep-teal canvas gradient, the three soft colour
/// washes and the bright dot grid, drawn the way AppBackground.css draws
/// them. The washes sit still (the web drifts them very slowly) and the
/// pointer glow is a desktop flourish left out on touch screens.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.45, 1],
          colors: [
            AppColors.canvasTop,
            AppColors.canvas,
            AppColors.canvasBottom,
          ],
        ),
      ),
      child: CustomPaint(painter: const _BackdropPainter(), child: child),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();

  /// `.hms-backdrop__grid`: a 24px tile with the dot at its centre.
  static const _spacing = 24.0;

  /// The dot is solid out to 1px and fades to nothing at 1.6px.
  static const _coreRadius = 1.0;
  static const _fadeRadius = 1.6;

  /// A CSS `radial-gradient(circle, c, transparent 66%)` on a square box
  /// reaches transparent at 66% of the half-diagonal, which is this share of
  /// the box side.
  static const _washReach = 0.66 * math.sqrt1_2;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    _paintWashes(canvas, size);
    _paintDots(canvas, size);
  }

  /// Positions and sizes follow `.hms-backdrop__wash--brand|accent|mint`,
  /// where `vmax` is the longer side of the area.
  void _paintWashes(Canvas canvas, Size size) {
    final vmax = math.max(size.width, size.height) / 100;

    _wash(
      canvas,
      center: Offset(-14 * vmax + 26 * vmax, -24 * vmax + 26 * vmax),
      side: 52 * vmax,
      color: AppColors.canvasWashBrand,
    );
    _wash(
      canvas,
      center: Offset(size.width, size.height * 0.06 + 22 * vmax),
      side: 44 * vmax,
      color: AppColors.canvasWashAccent,
    );
    _wash(
      canvas,
      center: Offset(size.width * 0.28 + 26 * vmax, size.height + 4 * vmax),
      side: 52 * vmax,
      color: AppColors.canvasWashMint,
    );
  }

  void _wash(
    Canvas canvas, {
    required Offset center,
    required double side,
    required Color color,
  }) {
    final radius = side * _washReach;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withAlpha(0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  void _paintDots(Canvas canvas, Size size) {
    final points = <Offset>[
      for (var y = _spacing / 2; y < size.height; y += _spacing)
        for (var x = _spacing / 2; x < size.width; x += _spacing) Offset(x, y),
    ];
    const dot = AppColors.canvasDot;
    // The faint outer ring is the soft edge between 1px and 1.6px.
    final halo = Paint()
      ..color = dot.withValues(alpha: dot.a * 0.3)
      ..strokeWidth = _fadeRadius * 2
      ..strokeCap = StrokeCap.round;
    final core = Paint()
      ..color = dot
      ..strokeWidth = _coreRadius * 2
      ..strokeCap = StrokeCap.round;
    canvas.drawPoints(PointMode.points, points, halo);
    canvas.drawPoints(PointMode.points, points, core);
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) => false;
}
