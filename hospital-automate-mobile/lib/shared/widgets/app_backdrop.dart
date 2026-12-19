import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// AppBackground.jsx: the deep-teal canvas gradient with a fine light dot
/// grid that lights up around the finger, mouse or trackpad pointer. The
/// drifting washes are a desktop flourish on the web and are left out here.
class AppBackdrop extends StatefulWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  State<AppBackdrop> createState() => _AppBackdropState();
}

class _AppBackdropState extends State<AppBackdrop>
    with SingleTickerProviderStateMixin {
  static const _fadeDuration = Duration(milliseconds: 500);

  final _pointer = ValueNotifier<Offset>(Offset.zero);
  late final _glow = AnimationController(vsync: this, duration: _fadeDuration);

  void _light(PointerEvent event) {
    _pointer.value = event.localPosition;
    if (MediaQuery.disableAnimationsOf(context)) {
      _glow.value = 1;
    } else if (!_glow.isForwardOrCompleted) {
      _glow.forward();
    }
  }

  void _dim(PointerEvent event) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _glow.value = 0;
    } else {
      _glow.reverse();
    }
  }

  @override
  void dispose() {
    _glow.dispose();
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Listener only observes, so taps and scrolls still reach the page. The
    // boundaries keep the glow from repainting the page content or the shell.
    return MouseRegion(
      opaque: false,
      onExit: _dim,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _light,
        onPointerMove: _light,
        onPointerHover: _light,
        onPointerUp: _dim,
        onPointerCancel: _dim,
        child: RepaintBoundary(
          child: DecoratedBox(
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
            child: CustomPaint(
              painter: _DotGridPainter(pointer: _pointer, glow: _glow),
              child: RepaintBoundary(child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  _DotGridPainter({required this.pointer, required this.glow})
    : super(repaint: Listenable.merge([pointer, glow]));

  final ValueNotifier<Offset> pointer;
  final Animation<double> glow;

  static const _spacing = 24.0;
  static const _radius = 1.0;
  static const _litRadius = 1.2;

  /// Where the glow reaches zero: 70% of the web's 240px mask circle.
  static const _glowReach = 168.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()..color = AppColors.canvasDot;
    final litPaint = Paint();
    for (var y = _spacing / 2; y < size.height; y += _spacing) {
      for (var x = _spacing / 2; x < size.width; x += _spacing) {
        final dot = Offset(x, y);
        canvas.drawCircle(dot, _radius, paint);

        if (glow.value == 0) continue;
        final strength =
            glow.value * (1 - (dot - pointer.value).distance / _glowReach);
        if (strength <= 0) continue;
        litPaint.color = AppColors.canvasDotLit.withValues(
          alpha: AppColors.canvasDotLit.a * strength,
        );
        canvas.drawCircle(dot, _litRadius, litPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) =>
      oldDelegate.pointer != pointer || oldDelegate.glow != glow;
}
