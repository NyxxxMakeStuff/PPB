import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ppb_app/main.dart';

void main() {
  testWidgets('AuthScreen menolak login saat email dan password kosong', (
      WidgetTester tester,
      ) async {
    await tester.pumpWidget(const FitJournalApp());
    await tester.pumpAndSettle();

    // Kosongkan field default agar memicu validasi input kosong
    final fields = find.byType(TextField);
    expect(fields, findsAtLeastNWidgets(2));
    await tester.enterText(fields.at(0), '');
    await tester.enterText(fields.at(1), '');

    // Tekan tombol Masuk
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();

    // Pastikan tetap berada di layar autentikasi (tidak berpindah ke Beranda)
    expect(find.text('Lanjut tanpa akun'), findsOneWidget);
  });
}