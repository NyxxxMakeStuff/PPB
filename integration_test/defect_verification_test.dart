import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ppb_app/main.dart';
import 'package:ppb_app/models/models.dart';
import 'package:ppb_app/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Verifikasi Penanganan Defect Kritis & Edge Cases', () {
    test('UserProfile.fromJson tetap aman jika field backend null atau kosong', () {
      final profile = UserProfile.fromJson({'data': {}});
      expect(profile.name, isNotNull);
      expect(profile.targetKcal, greaterThanOrEqualTo(0));
    });

    test('WorkoutItem.fromJson menangani catatan kosong tanpa crash', () {
      final workout = WorkoutItem.fromJson({
        'id': 99,
        'tanggal': '2026-12-11',
        'total_durasi_menit': 15,
        'catatan': '',
      });
      expect(workout.title, isNotNull);
    });

    test('AppState menjaga sisa kalori tidak bernilai NaN/null', () {
      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      expect(state.remainingCalories.isNaN, isFalse);
    });

    testWidgets('AuthScreen menolak format email tidak valid', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const FitJournalApp());
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'email-salah');
      await tester.enterText(fields.at(1), '12345');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Lanjut tanpa akun'), findsOneWidget);
    });
  });
}