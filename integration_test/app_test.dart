import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:ppb_app/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Smoke test: aplikasi menampilkan halaman autentikasi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FitJournalApp());
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ElevatedButton, 'Masuk'), findsOneWidget);
    expect(find.text('Lanjut tanpa akun'), findsOneWidget);
  });
}
