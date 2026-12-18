import 'package:flutter/material.dart';

import '../data/ink.dart';
import '../data/rxpad_models.dart';

/// The page's printed layout in page units, matching the server PDF
/// (backend/rxpad/pdf.py) so the screen and the printout agree. Every value is
/// read from the HMS database by the server; nothing is made up here.
const double paperMargin = 36;
const double headerHeight = 150;
const double footerTop = 1083;

const _ink = Color(0xFF1F2933);
const _muted = Color(0xFF52606D);
const _rule = Color(0xFFD5DEE2);
const _guide = Color(0xFF9AA5B1);
const _teal = Color(0xFF186D79);

class PaperPainter extends CustomPainter {
  PaperPainter({
    required this.paper,
    required this.pageNumber,
    required this.pageCount,
    required this.showGuides,
    required this.scale,
    this.watermark,
  });

  final PaperInfo paper;
  final int pageNumber;
  final int pageCount;
  final bool showGuides;
  final double scale;
  final String? watermark;

  void _text(
    Canvas canvas,
    String text,
    double x,
    double y, {
    double size = 11,
    Color color = _ink,
    FontWeight weight = FontWeight.w400,
    TextAlign align = TextAlign.left,
    double? maxWidth,
  }) {
    if (text.isEmpty) return;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size * scale,
          color: color,
          fontWeight: weight,
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: (maxWidth ?? pageWidth - 2 * paperMargin) * scale);
    final dx = align == TextAlign.right
        ? x * scale - painter.width
        : align == TextAlign.center
        ? x * scale - painter.width / 2
        : x * scale;
    painter.paint(canvas, Offset(dx, y * scale));
  }

  void _line(
    Canvas canvas,
    double x1,
    double y1,
    double x2,
    double y2,
    Color color, [
    double w = 0.8,
  ]) {
    canvas.drawLine(
      Offset(x1 * scale, y1 * scale),
      Offset(x2 * scale, y2 * scale),
      Paint()
        ..color = color
        ..strokeWidth = w * scale,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final right = pageWidth - paperMargin;
    _text(
      canvas,
      paper.hospitalName,
      paperMargin,
      30,
      size: 17,
      color: _teal,
      weight: FontWeight.w700,
    );
    var y = 54.0;
    for (final line in paper.hospitalLines.take(3)) {
      _text(canvas, line, paperMargin, y, size: 9.5, color: _muted);
      y += 13;
    }
    _text(
      canvas,
      paper.doctorName,
      right,
      30,
      size: 12,
      weight: FontWeight.w700,
      align: TextAlign.right,
      maxWidth: 300,
    );
    y = 50;
    for (final line in paper.doctorLines.take(4)) {
      _text(
        canvas,
        line,
        right,
        y,
        size: 9.5,
        color: _muted,
        align: TextAlign.right,
        maxWidth: 300,
      );
      y += 13;
    }
    _line(canvas, paperMargin, 104, right, 104, _teal, 1.4);
    _text(
      canvas,
      'Patient: ${paper.patientName}',
      paperMargin,
      112,
      size: 11,
      weight: FontWeight.w600,
      maxWidth: 360,
    );
    _text(
      canvas,
      paper.patientLines.join('   '),
      paperMargin,
      128,
      size: 9.5,
      color: _muted,
      maxWidth: 360,
    );
    final date = paper.visitDate;
    if (date != null) {
      final stamp =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} '
          '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
      _text(
        canvas,
        'Visit #${paper.visitId}   $stamp',
        right,
        112,
        size: 10,
        align: TextAlign.right,
        maxWidth: 330,
      );
    }
    if (paper.vitals.isNotEmpty) {
      _text(
        canvas,
        paper.vitals,
        right,
        128,
        size: 9,
        color: _muted,
        align: TextAlign.right,
        maxWidth: 400,
      );
    }
    _line(canvas, paperMargin, headerHeight, right, headerHeight, _rule);
    if (showGuides) {
      for (final label in const ['Complaints', 'Diagnosis', 'Rx', 'Advice']) {
        final index = const [
          'Complaints',
          'Diagnosis',
          'Rx',
          'Advice',
        ].indexOf(label);
        _text(
          canvas,
          label,
          paperMargin,
          170 + index * 230.0,
          size: 10,
          color: _guide,
          weight: FontWeight.w600,
        );
      }
    }
    _line(canvas, paperMargin, 1010, 330, 1010, _ink);
    _text(
      canvas,
      'Doctor signature',
      paperMargin,
      1014,
      size: 9,
      color: _muted,
    );
    _line(canvas, paperMargin, footerTop, right, footerTop, _rule);
    _text(
      canvas,
      paper.hospitalName,
      paperMargin,
      1090,
      size: 9,
      color: _muted,
      maxWidth: 520,
    );
    _text(
      canvas,
      'Page $pageNumber of $pageCount',
      right,
      1090,
      size: 9,
      color: _muted,
      align: TextAlign.right,
      maxWidth: 200,
    );
    if (watermark != null) {
      canvas
        ..save()
        ..translate(size.width / 2, size.height / 2)
        ..rotate(-0.6);
      final painter = TextPainter(
        text: TextSpan(
          text: watermark,
          style: TextStyle(
            fontSize: 110 * scale,
            fontWeight: FontWeight.w800,
            color: const Color(0x14B91C1C),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(PaperPainter old) =>
      old.paper != paper ||
      old.pageNumber != pageNumber ||
      old.pageCount != pageCount ||
      old.showGuides != showGuides ||
      old.scale != scale ||
      old.watermark != watermark;
}
