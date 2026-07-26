// Smoke test: the login screen renders without a Supabase session.
// Run with: flutter test
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ta_parent/src/login_page.dart';

void main() {
  testWidgets('login page shows brand and phone entry', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('ar'),
      home: Directionality(textDirection: TextDirection.rtl, child: LoginPage()),
    ));
    expect(find.text('تاء'), findsOneWidget);
    expect(find.text('أرسل رمز التحقق'), findsOneWidget);
  });
}
