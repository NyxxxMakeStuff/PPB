import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ppb_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  testWidgets('E2E Flow: Pengguna masuk mode tamu dan mengakses fitur utama', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FitJournalApp());
    await tester.pumpAndSettle();

    // 1. Klik "Lanjut tanpa akun"
    final guestBtn = find.text('Lanjut tanpa akun');
    expect(guestBtn, findsOneWidget);
    await tester.tap(guestBtn);
    await tester.pumpAndSettle();

    // 2. Pastikan keluar dari halaman login
    expect(find.text('Lanjut tanpa akun'), findsNothing);

    // 3. Uji perpindahan tab pada navigasi bawah (jika menggunakan BottomNavigationBar / NavigationBar)
    final bottomNav = find.byType(BottomNavigationBar);
    final material3Nav = find.byType(NavigationBar);

    if (bottomNav.evaluate().isNotEmpty) {
      final navItems = find.descendant(of: bottomNav, matching: find.byType(InkResponse));
      if (navItems.evaluate().length > 1) {
        await tester.tap(navItems.at(1));
        await tester.pumpAndSettle();
      }
    } else if (material3Nav.evaluate().isNotEmpty) {
      final destinations = find.descendant(of: material3Nav, matching: find.byType(NavigationDestination));
      if (destinations.evaluate().length > 1) {
        await tester.tap(destinations.at(1));
        await tester.pumpAndSettle();
      }
    }
  });
}