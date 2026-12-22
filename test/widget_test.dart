
import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:lifegrid/main.dart';

void main() {
  testWidgets('LIFEGRID dashboard loads successfully',
      (WidgetTester tester) async {

    // Simulate a desktop screen.
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LifeGridApp());

    expect(find.text('Welcome back.'), findsOneWidget);
    expect(find.text('LIFEGRID'), findsOneWidget);
  });
}
