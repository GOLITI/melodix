import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/widgets/playing_indicator.dart';

void main() {
  Future<void> pump(WidgetTester tester, {required bool animating}) =>
      tester.pumpWidget(
        MaterialApp(
          home: Center(child: PlayingIndicator(animating: animating)),
        ),
      );

  List<double> heights(WidgetTester tester) => [
    for (final bar in tester.widgetList<Container>(
      find.descendant(
        of: find.byType(PlayingIndicator),
        matching: find.byType(Container),
      ),
    ))
      bar.constraints!.maxHeight,
  ];

  testWidgets('en lecture, les barres bougent', (tester) async {
    await pump(tester, animating: true);
    final before = heights(tester);

    await tester.pump(const Duration(milliseconds: 300));

    expect(heights(tester), isNot(before));
  });

  testWidgets('en pause, les barres sont figées', (tester) async {
    await pump(tester, animating: true);
    await pump(tester, animating: false);
    final paused = heights(tester);

    await tester.pump(const Duration(milliseconds: 300));

    expect(heights(tester), paused);
    expect(paused, [8, 16, 11.2]);
  });

  testWidgets('animations désactivées (accessibilité) : figées', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pump(tester, animating: true);
    final before = heights(tester);

    await tester.pump(const Duration(milliseconds: 300));

    expect(heights(tester), before);
  });
}
