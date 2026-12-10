import 'package:flutter_test/flutter_test.dart';
import 'package:ppb_app/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('AppState memuat daftar nutrisi dan menghitung sisa kalori harian', () {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();

    expect(state.meals, isNotEmpty);
    expect(state.currentMeal.title, isNotEmpty);
    expect(state.remainingCalories, greaterThanOrEqualTo(0));
    expect(state.remainingCalories, lessThan(state.userProfile.targetKcal));
  });
}