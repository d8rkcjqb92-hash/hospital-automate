import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/theme/app_colors.dart';
import 'package:hms_mobile/shared/widgets/app_backdrop.dart';

/// A dot of the 24px grid, near the middle of the 800x600 test screen.
const _dot = Offset(396, 300);

void main() {
  Future<void> pumpBackdrop(WidgetTester tester, {Widget? child}) =>
      tester.pumpWidget(
        MaterialApp(home: AppBackdrop(child: child ?? const SizedBox.expand())),
      );

  /// Brightness (0-255 green) of the pixel at the centre of [_dot].
  Future<int> dotBrightness(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find
          .descendant(
            of: find.byType(AppBackdrop),
            matching: find.byType(RepaintBoundary),
          )
          .first,
    );
    return (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final index = (_dot.dy.toInt() * image.width + _dot.dx.toInt()) * 4;
      image.dispose();
      return bytes!.getUint8(index + 1);
    }))!;
  }

  test('dots are 80% opaque, and 95% near the pointer', () {
    expect(AppColors.canvasDot.a, closeTo(0.80, 0.005));
    expect(AppColors.canvasDotLit.a, closeTo(0.95, 0.005));
  });

  testWidgets('lights the dots under a finger and dims them on release', (
    tester,
  ) async {
    await pumpBackdrop(tester);
    final resting = await dotBrightness(tester);

    final finger = await tester.startGesture(_dot);
    await tester.pumpAndSettle();
    expect(await dotBrightness(tester), greaterThan(resting));

    await finger.up();
    await tester.pumpAndSettle();
    expect(await dotBrightness(tester), resting);
  });

  testWidgets('lights the dots under a hovering mouse until it leaves', (
    tester,
  ) async {
    await pumpBackdrop(tester);
    final resting = await dotBrightness(tester);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(_dot);
    await tester.pumpAndSettle();
    expect(await dotBrightness(tester), greaterThan(resting));

    await mouse.moveTo(const Offset(-10, -10));
    await tester.pumpAndSettle();
    expect(await dotBrightness(tester), resting);
    await mouse.removePointer();
  });

  testWidgets('taps still reach the page content', (tester) async {
    var taps = 0;
    await pumpBackdrop(
      tester,
      child: Center(
        child: TextButton(onPressed: () => taps++, child: const Text('Go')),
      ),
    );

    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();

    expect(taps, 1);
  });
}
