import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_ce/photo_view.dart';

Future<PhotoViewController> pumpViewer(WidgetTester tester,
    {bool wheel = true, double maxScale = 4}) async {
  final controller = PhotoViewController();
  await tester.pumpWidget(Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox(
        width: 400,
        height: 400,
        child: PhotoView.customChild(
          controller: controller,
          childSize: const Size(400, 400),
          initialScale: 1.0,
          minScale: 1.0,
          maxScale: maxScale,
          enableMouseWheelZoom: wheel,
          child: const SizedBox(width: 400, height: 400),
        ),
      ),
    ),
  ));
  await tester.pump();
  return controller;
}

Future<void> wheel(WidgetTester tester, Offset at, double dy) async {
  final pointer = TestPointer(1, PointerDeviceKind.mouse);
  await tester.sendEventToBinding(pointer.hover(at));
  await tester.sendEventToBinding(pointer.scroll(Offset(0, dy)));
  await tester.pump();
}

Offset contentPointUnder(PhotoViewController c, Offset screen, Offset center) =>
    (screen - center - c.position) / c.scale!;

void main() {
  testWidgets('wheel up zooms in around the cursor', (tester) async {
    final c = await pumpViewer(tester);
    final center = tester.getCenter(find.byType(PhotoView));
    final cursor = center + const Offset(100, -60);
    final before = contentPointUnder(c, cursor, center);

    await wheel(tester, cursor, -100);

    expect(c.scale, greaterThan(1.0));
    final after = contentPointUnder(c, cursor, center);
    expect(after.dx, closeTo(before.dx, 0.01));
    expect(after.dy, closeTo(before.dy, 0.01));
  });

  testWidgets('wheel down zooms back out, never past min or max',
      (tester) async {
    final c = await pumpViewer(tester, maxScale: 2);
    final center = tester.getCenter(find.byType(PhotoView));
    for (var i = 0; i < 10; i++) {
      await wheel(tester, center, -200);
    }
    expect(c.scale, 2.0);
    for (var i = 0; i < 10; i++) {
      await wheel(tester, center, 200);
    }
    expect(c.scale, 1.0);
  });

  testWidgets('wheel does nothing when enableMouseWheelZoom is off',
      (tester) async {
    final c = await pumpViewer(tester, wheel: false);
    await wheel(tester, tester.getCenter(find.byType(PhotoView)), -100);
    expect(c.scale, 1.0);
  });
}
