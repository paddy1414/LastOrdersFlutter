import 'package:flutter_test/flutter_test.dart';
import 'package:last_orders/screens/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('rings the bell, then finishes once', (tester) async {
    var done = 0;
    await tester.pumpWidget(
      MaterialApp(home: SplashScreen(onDone: () => done++)),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('Last Orders'), findsOneWidget);
    expect(done, 0);
    await tester.pumpAndSettle();
    expect(done, 1);
  });

  testWidgets('does not hold up people who turned animations off', (
    tester,
  ) async {
    var done = 0;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: SplashScreen(onDone: () => done++),
      ),
    );
    await tester.pump();
    expect(done, 1);
  });
}
