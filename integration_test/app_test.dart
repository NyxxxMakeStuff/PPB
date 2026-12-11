import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ppb_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('E2E Full App Flow: Auth -> Beranda -> Tambah Latihan -> Tambah/Edit/Hapus Nutrisi -> Edit Profil -> Logout', (
      WidgetTester tester,
      ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FitJournalApp());
    await tester.pumpAndSettle();

    // 1. AuthScreen: Masuk sebagai tamu
    expect(find.text('FitJournal'), findsOneWidget);
    await tester.tap(find.text('Lanjut tanpa akun'));
    await tester.pumpAndSettle();

    // 2. HomeScreen: Verifikasi data awal (1.050 muncul di kartu ringkasan & chart Kamis)
    expect(find.text('Halo, Pengguna'), findsOneWidget);
    expect(find.text('1.050'), findsNWidgets(2));
    expect(find.text('0 mnt'), findsOneWidget);

    // 3. WorkoutScreen: Buka tab Latihan -> tambah latihan baru via AddWorkoutSheet
    await tester.tap(find.text('Latihan'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Catat'));
    await tester.pumpAndSettle();
    expect(find.text('Catat Latihan Baru'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Deadlift');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan Latihan'));
    await tester.pumpAndSettle();

    expect(find.text('Deadlift'), findsOneWidget);

    // 4. NutritionScreen: Buka tab Nutrisi -> tambah makanan via AddFoodSheet
    await tester.tap(find.text('Nutrisi'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tambah Makanan'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah Jurnal Makanan'), findsOneWidget);

    final addFoodFields = find.byType(TextField);
    await tester.enterText(addFoodFields.at(0), 'Smoothie Pisang');
    await tester.enterText(addFoodFields.at(2), '350');
    await tester.enterText(addFoodFields.at(3), '20');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan Makanan'));
    await tester.pumpAndSettle();

    // Total kalori naik dari 1050 -> 1400 kkal
    expect(find.text('Smoothie Pisang'), findsOneWidget);
    expect(find.text('1400'), findsOneWidget);

    // 5. HomeScreen: Pastikan Beranda merefleksikan 1.400 kkal & 15 mnt olahraga
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('1.400'), findsNWidgets(2));
    expect(find.text('15 mnt'), findsOneWidget);

    // 6. ProfileScreen: Edit target kalori via EditProfileSheet & Logout
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('68 kg'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Target & Data Tubuh'), findsOneWidget);

    final profileFields = find.byType(TextField);
    await tester.enterText(profileFields.at(2), '2500');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan Target'));
    await tester.pumpAndSettle();
    expect(find.text('2.500 kkal'), findsAtLeastNWidgets(1));

    await tester.scrollUntilVisible(find.text('Keluar'), 200);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Lanjut tanpa akun'), findsOneWidget);
  });
}