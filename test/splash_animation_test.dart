import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kawan_kuliah/screens/splash_screen.dart';

void main() {
  testWidgets('Splash branding fades in over 700 milliseconds', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SplashScreen())),
    );
    final fade = find.ancestor(
      of: find.text('KawanKuliah'),
      matching: find.byType(Opacity),
    );
    double opacity() => tester.widget<Opacity>(fade).opacity;

    expect(opacity(), 0);
    await tester.pump(const Duration(milliseconds: 350));
    expect(opacity(), allOf(greaterThan(0), lessThan(1)));
    await tester.pump(const Duration(milliseconds: 350));
    expect(opacity(), 1);
  });

  testWidgets('Reduced motion shows splash branding immediately', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SplashScreen())),
    );

    expect(find.text('KawanKuliah'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SplashScreen),
        matching: find.byType(TweenAnimationBuilder<double>),
      ),
      findsNothing,
    );
  });
}
