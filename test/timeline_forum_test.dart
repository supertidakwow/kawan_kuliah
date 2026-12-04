import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kawan_kuliah/main.dart';
import 'package:kawan_kuliah/router.dart';
import 'package:kawan_kuliah/screens/coming_soon_screen.dart';

void main() {
  testWidgets('Students can read the semester agenda and visit the Forum tab', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KawanKuliahApp()));
    router.go('/home');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Timeline Perkuliahan'));
    await tester.pumpAndSettle();
    expect(find.text('Ujian Tengah Semester'), findsOneWidget);
    expect(find.text('Ujian Akhir Semester'), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);

    await tester.tap(find.text('Forum'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(ComingSoonScreen), matching: find.text('Coming soon')),
      findsOneWidget,
    );

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Timeline Perkuliahan'), findsOneWidget);
  });
}
