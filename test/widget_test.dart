import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bhabin_radar/app/app.dart';

void main() {
  testWidgets('app opens the public login route', (tester) async {
    await tester.pumpWidget(const BhabinRadarApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
    expect(
      find.text(
        'Autentikasi akan dihubungkan pada T04. '
        'Belum ada sesi Supabase aktif.',
      ),
      findsOneWidget,
    );
  });
}
