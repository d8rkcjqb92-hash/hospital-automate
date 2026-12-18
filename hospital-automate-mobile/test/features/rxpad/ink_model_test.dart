import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/rxpad/data/ink.dart';

Stroke stroke(
  String id, {
  double x = 10,
  double y = 10,
  InkTool tool = InkTool.pen,
}) => Stroke.fromPoints(
  id: id,
  tool: tool,
  color: 0x111827,
  width: 2,
  opacity: 1,
  points: [InkPoint(x, y, 0.5), InkPoint(x + 40, y, 0.8)],
);

void main() {
  test(
    'width follows pressure for pen and pencil, not for the highlighter',
    () {
      expect(effectiveWidth(2, 0.5, InkTool.pen), 2);
      expect(effectiveWidth(2, 1, InkTool.pencil), 3);
      expect(effectiveWidth(10, 0.1, InkTool.highlighter), 10);
    },
  );

  test('a document round-trips through the server JSON shape', () {
    final doc = InkDocument([
      stroke('a'),
      stroke('b', tool: InkTool.highlighter),
    ]);
    final json = doc.toJson();
    expect(json['schema'], 1);
    expect(json['width'], 794);
    final back = InkDocument.fromJson(json);
    expect(back.strokes.map((s) => s.id), ['a', 'b']);
    expect(back.strokes.last.tool, InkTool.highlighter);
    expect(back.strokes.first.toJson()['color'], '#111827');
    expect(back.strokes.first.pts, [10, 10, 0.5, 50, 10, 0.8]);
  });

  test('undo and redo walk the history; a new action drops redo', () {
    var h = const InkHistory([]);
    h = h.add(stroke('a')).add(stroke('b'));
    expect(h.strokes.length, 2);
    h = h.undo();
    expect(h.strokes.single.id, 'a');
    expect(h.canRedo, isTrue);
    h = h.redo();
    expect(h.strokes.length, 2);
    h = h.undo().add(stroke('c'));
    expect(h.canRedo, isFalse);
    expect(h.strokes.map((s) => s.id), ['a', 'c']);
  });

  test('clear is undoable and clearing an empty page changes nothing', () {
    const empty = InkHistory([]);
    expect(identical(empty.clear(), empty), isTrue);
    final cleared = empty.add(stroke('a')).clear();
    expect(cleared.strokes, isEmpty);
    expect(cleared.undo().strokes.single.id, 'a');
  });

  test('history is capped', () {
    var h = const InkHistory([]);
    for (var i = 0; i < maxHistory + 20; i++) {
      h = h.add(stroke('s$i'));
    }
    expect(h.past.length, maxHistory);
  });

  test('the eraser hits strokes it touches and no others', () {
    final strokes = [stroke('near', y: 100), stroke('far', y: 400)];
    expect(strokesHitBy(strokes, 30, 103, 8), ['near']);
    expect(strokesHitBy(strokes, 300, 300, 8), isEmpty);
  });

  test('stroke ids are unique', () {
    expect({for (var i = 0; i < 200; i++) newStrokeId()}.length, 200);
  });
}
