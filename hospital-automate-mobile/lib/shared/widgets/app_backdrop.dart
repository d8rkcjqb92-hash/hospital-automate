import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// AppBackground.jsx: the deep-teal canvas gradient with a fine light dot
/// grid. The drifting washes and pointer glow are desktop flourishes on the
/// web and are left out on touch screens.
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
      child: CustomPaint(painter: const _DotGridPainter(), child: child),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  static const _spacing = 24.0;
  static const _radius = 1.0;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()..color = AppColors.canvasDot;
    for (var y = _spacing / 2; y < size.height; y += _spacing) {
      for (var x = _spacing / 2; x < size.width; x += _spacing) {
        canvas.drawCircle(Offset(x, y), _radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) => false;
}
