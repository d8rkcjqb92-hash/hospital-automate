import 'package:material_ui/material_ui.dart';

/// HMS robot avatar icon used by both the FAB and the chat sheet.
/// Drawn with CustomPainter to match the web SVG exactly.
class ChatbotRobotIcon extends StatelessWidget {
  const ChatbotRobotIcon({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _RobotPainter()),
    );
  }
}

class _RobotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Head
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.17, h * 0.28, w * 0.66, h * 0.52),
        Radius.circular(w * 0.14),
      ),
      Paint()..color = const Color(0xFFAFDDE0),
    );

    // Visor
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.25, h * 0.39, w * 0.5, h * 0.22),
        Radius.circular(w * 0.08),
      ),
      Paint()..color = const Color(0xFF186D79),
    );

    // Eyes
    final eyePaint = Paint()..color = const Color(0xFF7EC4CA);
    canvas.drawCircle(Offset(w * 0.37, h * 0.50), w * 0.09, eyePaint);
    canvas.drawCircle(Offset(w * 0.63, h * 0.50), w * 0.09, eyePaint);

    // Eye shine
    final shinePaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    canvas.drawCircle(Offset(w * 0.40, h * 0.47), w * 0.04, shinePaint);
    canvas.drawCircle(Offset(w * 0.66, h * 0.47), w * 0.04, shinePaint);

    // Mouth
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.36, h * 0.65, w * 0.28, h * 0.07),
        Radius.circular(w * 0.03),
      ),
      Paint()..color = const Color(0xFF186D79),
    );

    // Antenna stem
    canvas.drawLine(
      Offset(w * 0.5, h * 0.17),
      Offset(w * 0.5, h * 0.28),
      Paint()
        ..color = const Color(0xFF7EC4CA)
        ..strokeWidth = w * 0.05
        ..strokeCap = StrokeCap.round,
    );
    // Antenna ball
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.12),
      w * 0.07,
      Paint()..color = const Color(0xFF46A5AE),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
