import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ppb_app/models/models.dart';
import 'package:ppb_app/state/app_state.dart';
import 'package:ppb_app/theme/app_theme.dart';
import 'package:ppb_app/widgets/add_food_sheet.dart';
import 'package:ppb_app/widgets/add_workout_sheet.dart';
import 'package:ppb_app/widgets/edit_meal_sheet.dart';
import 'package:ppb_app/widgets/edit_profile_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithAppState(AppState state, Widget child) {
  return AppStateProvider(
    appState: state,
    child: MaterialApp(
      theme: AppTheme.theme,
      home: Scaffold(
        body: SizedBox(
          width: 412,
          height: 1200,
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Widget Tests: Modal Bottom Sheets & Form Validation', () {
    testWidgets('AddFoodSheet menolak kalori <= 0 / nama kosong dan menyimpan input valid dengan kalkulasi makro otomatis', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 3000);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppState()..loginAsGuest();
      await tester.pumpWidget(_wrapWithAppState(state, const AddFoodSheet()));

      // 1. Submit kosong -> harus menampilkan SnackBar error dan tidak menambah meal
      await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan Makanan'));
      await tester.pump();
      expect(
        find.text('Harap masukkan nama makanan dan jumlah kalori yang valid.'),
        findsOneWidget,
      );
      expect(state.meals.length, 2);

      // 2. Pilih waktu makan 'Malam', isi nama & kalori (400 kkal, 30g protein)
      await tester.tap(find.text('Malam'));
      await tester.pump();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Nasi Goreng Ayam');
      await tester.enterText(fields.at(1), '1 piring · 300g');
      await tester.enterText(fields.at(2), '400');
      await tester.enterText(fields.at(3), '30');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan Makanan'));
      await tester.pumpAndSettle();

      expect(state.meals.length, 3);
      final saved = state.meals.first;
      expect(saved.title, 'Nasi Goreng Ayam');
      expect(saved.totalCalories, 400);
      expect(saved.proteinG, 30);
      expect(saved.carbsG, 40);
      expect(saved.fatG, 13);
      expect(saved.categoryTime.startsWith('MALAM'), isTrue);
    });

    testWidgets('AddWorkoutSheet mengabaikan nama kosong dan menyimpan latihan kategori Kardio', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 3000);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppState()..loginAsGuest();
      await tester.pumpWidget(_wrapWithAppState(state, const AddWorkoutSheet()));

      await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan Latihan'));
      await tester.pump();
      expect(state.filteredWorkouts, isEmpty);

      await tester.tap(find.text('Kardio'));
      await tester.pump();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Lari Sore');
      await tester.enterText(fields.at(1), '1 sesi · 5 km');
      await tester.enterText(fields.at(2), '30 mnt');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan Latihan'));
      await tester.pumpAndSettle();

      expect(state.filteredWorkouts.length, 1);
      expect(state.filteredWorkouts.first.title, 'Lari Sore');
      expect(state.filteredWorkouts.first.category, WorkoutCategory.kardio);
      expect(state.filteredWorkouts.first.value, '30 mnt');
    });

    testWidgets('EditMealSheet menghitung ulang total kalori saat kalori bahan diubah', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 3000);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppState()..loginAsGuest();
      final targetMeal = state.meals.first;

      await tester.pumpWidget(_wrapWithAppState(state, EditMealSheet(meal: targetMeal)));

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(2), '300');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan Perubahan'));
      await tester.pumpAndSettle();

      expect(state.meals.first.totalCalories, 600);
      expect(state.caloriesConsumed, 1200);
    });

    testWidgets('EditProfileSheet memperbarui berat, tinggi, dan target kalori harian', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 3000);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppState()..loginAsGuest();
      await tester.pumpWidget(_wrapWithAppState(state, const EditProfileSheet()));

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '72');
      await tester.enterText(fields.at(1), '175');
      await tester.enterText(fields.at(2), '2400');
      await tester.enterText(fields.at(3), '150');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan Target'));
      await tester.pumpAndSettle();

      expect(state.userProfile.weightKg, 72);
      expect(state.userProfile.heightCm, 175);
      expect(state.userProfile.targetKcal, 2400);
      expect(state.userProfile.targetProteinG, 150);
    });
  });
}