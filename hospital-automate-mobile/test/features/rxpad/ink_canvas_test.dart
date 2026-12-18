import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/rxpad/data/ink.dart';
import 'package:hms_mobile/features/rxpad/ui/ink_canvas.dart';

class InkHarness {
  final strokes = <Stroke>[];
  final erased = <String>[];
}

Future<InkHarness> mount(
  WidgetTester tester, {
  bool allowFinger = false,
  bool readOnly = false,
  InkTool tool = InkTool.pen,
  List<Stroke> initial = const [],
}) async {
  final h = InkHarness();
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: InkCanvas(
            strokes: initial,
            tool: tool,
            color: 0x111827,
            width: 2,
            opacity: 1,
            zoom: 1,
            readOnly: readOnly,
            allowFinger: allowFinger,
            eraserRadius: 8,
            onStroke: h.strokes.add,
            onErase: h.erased.addAll,
          ),
        ),
      ),
    ),
  );
  return h;
}

Future<void> draw(
  WidgetTester tester,
  PointerDeviceKind kind, {
  int pointer = 1,
  Offset from = const Offset(100, 100),
}) async {
  final p = TestPointer(pointer, kind);
  await tester.sendEventToBinding(p.down(from));
  await tester.sendEventToBinding(p.move(from + const Offset(30, 10)));
  await tester.sendEventToBinding(p.move(from + const Offset(60, 20)));
  await tester.sendEventToBinding(p.up());
  await tester.pump();
}

void main() {
  testWidgets('a stylus writes a vector stroke in page units', (tester) async {
    final h = await mount(tester);
    await draw(tester, PointerDeviceKind.stylus);
    expect(h.strokes, hasLength(1));
    final s = h.strokes.single;
    expect(s.tool, InkTool.pen);
    expect(s.pointCount, 3);
    expect(s.pts.first, 100);
    expect(s.color, 0x111827);
  });

  testWidgets('a finger is ignored in stylus-only mode so it can scroll', (
    tester,
  ) async {
    final h = await mount(tester);
    await draw(tester, PointerDeviceKind.touch);
    expect(h.strokes, isEmpty);
  });

  testWidgets('a finger writes once finger writing is on', (tester) async {
    final h = await mount(tester, allowFinger: true);
    await draw(tester, PointerDeviceKind.touch);
    expect(h.strokes, hasLength(1));
  });

  testWidgets('a palm right after the pencil does not mark the page', (
    tester,
  ) async {
    final h = await mount(tester, allowFinger: true);
    await draw(tester, PointerDeviceKind.stylus);
    await draw(
      tester,
      PointerDeviceKind.touch,
      pointer: 2,
      from: const Offset(300, 300),
    );
    expect(
      h.strokes,
      hasLength(1),
      reason: 'the touch inside the palm window is rejected',
    );
  });

  testWidgets('a mouse writes with the primary button', (tester) async {
    final h = await mount(tester);
    await draw(tester, PointerDeviceKind.mouse);
    expect(h.strokes, hasLength(1));
  });

  testWidgets('a read-only page takes no ink', (tester) async {
    final h = await mount(tester, readOnly: true);
    await draw(tester, PointerDeviceKind.stylus);
    expect(h.strokes, isEmpty);
  });

  testWidgets('the eraser removes the stroke it touches', (tester) async {
    final existing = Stroke.fromPoints(
      id: 'keep-me-not',
      tool: InkTool.pen,
      color: 0,
      width: 2,
      opacity: 1,
      points: const [InkPoint(90, 100), InkPoint(160, 100)],
    );
    final h = await mount(tester, tool: InkTool.eraser, initial: [existing]);
    await draw(tester, PointerDeviceKind.stylus, from: const Offset(100, 100));
    expect(h.erased, ['keep-me-not']);
    expect(h.strokes, isEmpty);
  });

  testWidgets('every pinch starts from the zoom at that moment', (
    tester,
  ) async {
    final starts = <double>[];
    var zoom = 1.0;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: InkCanvas(
                strokes: const [],
                tool: InkTool.pen,
                color: 0,
                width: 2,
                opacity: 1,
                zoom: zoom,
                readOnly: false,
                allowFinger: false,
                eraserRadius: 8,
                onStroke: (_) {},
                onErase: (_) {},
                onPinch: (value) => setState(() {
                  zoom = value;
                  starts.add(value);
                }),
              ),
            ),
          ),
        ),
      ),
    );
    Future<void> pinch() async {
      final a = TestPointer(1, PointerDeviceKind.touch);
      final b = TestPointer(2, PointerDeviceKind.touch);
      await tester.sendEventToBinding(a.down(const Offset(100, 100)));
      await tester.sendEventToBinding(b.down(const Offset(200, 100)));
      await tester.sendEventToBinding(b.move(const Offset(300, 100)));
      await tester.sendEventToBinding(a.up());
      await tester.sendEventToBinding(b.up());
      await tester.pump();
    }

    await pinch();
    final afterFirst = zoom;
    expect(afterFirst, greaterThan(1));
    starts.clear();
    await pinch();
    expect(
      starts.last,
      closeTo(afterFirst * 2, 0.01),
      reason: 'the second pinch scales the zoom the first one left',
    );
  });
}
