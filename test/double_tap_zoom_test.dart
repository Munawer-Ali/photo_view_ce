import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_ce/photo_view.dart';

Future<PhotoViewController> pumpViewer(WidgetTester tester, bool toTap) async {
  final controller = PhotoViewController();
  await tester.pumpWidget(Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox(
        width: 400,
        height: 400,
        child: PhotoView.customChild(
          controller: controller,
          childSize: const Size(800, 400),
          zoomToDoubleTapPosition: toTap,
          child: const SizedBox(width: 800, height: 400),
        ),
      ),
    ),
  ));
  await tester.pump();
  return controller;
}

Future<void> doubleTap(WidgetTester tester, Offset at) async {
  await tester.tapAt(at);
  await tester.pump(kDoubleTapMinTime);
  await tester.tapAt(at);
  await tester.pumpAndSettle();
}

Offset contentUnder(PhotoViewController c, Offset screen, Offset center) =>
    (screen - center - c.position) / c.scale!;

void main() {
  testWidgets('double-tap zooms in toward the tapped point (#425)',
      (tester) async {
    final c = await pumpViewer(tester, true);
    final center = tester.getCenter(find.byType(PhotoView));
    final tap = center + const Offset(100, 0);
    final before = contentUnder(c, tap, center);

    await doubleTap(tester, tap);

    expect(c.scale, greaterThan(0.5));
    final after = contentUnder(c, tap, center);
    expect(after.dx, closeTo(before.dx, 0.5));
    expect(after.dy, closeTo(before.dy, 0.5));
  });

  testWidgets('zoomed position stays inside the image near the edge',
      (tester) async {
    final c = await pumpViewer(tester, true);
    final center = tester.getCenter(find.byType(PhotoView));
    await doubleTap(tester, center + const Offset(195, 0));
    final halfOverflow = (800 * c.scale! - 400) / 2;
    expect(c.position.dx, greaterThanOrEqualTo(-halfOverflow - 0.01));
  });

  testWidgets('double-tap zooming out goes back to the center', (tester) async {
    final c = await pumpViewer(tester, true);
    final center = tester.getCenter(find.byType(PhotoView));
    for (var i = 0; i < 3; i++) {
      await doubleTap(tester, center + const Offset(100, 0));
      if (c.scale == 0.5) break;
    }
    expect(c.scale, 0.5);
    expect(c.position, Offset.zero);
  });

  testWidgets('without the flag double-tap zooms to the center as before',
      (tester) async {
    final c = await pumpViewer(tester, false);
    final center = tester.getCenter(find.byType(PhotoView));
    await doubleTap(tester, center + const Offset(100, 0));
    expect(c.scale, greaterThan(0.5));
    expect(c.position, Offset.zero);
  });
}
