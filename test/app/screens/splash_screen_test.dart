import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bhabin_radar/app/screens/splash_screen.dart';

void main() {
  testWidgets('splash shows before its child and fades to the app', (
    tester,
  ) async {
    var childActionCalled = false;
    await tester.pumpWidget(
      SplashScreen(
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: TextButton(
                key: const ValueKey('app-action'),
                onPressed: () => childActionCalled = true,
                child: const Text('App route'),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('splash-logo')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-action')), findsNothing);

    await tester.pumpAndSettle(const Duration(milliseconds: 16));

    expect(find.byKey(const ValueKey('splash-logo')), findsNothing);
    expect(find.byKey(const ValueKey('app-action')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('app-action')));
    expect(childActionCalled, isTrue);
  });
}
