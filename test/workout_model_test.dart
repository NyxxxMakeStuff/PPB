import 'package:flutter_test/flutter_test.dart';
import 'package:ppb_app/models/models.dart';

void main() {
  test('WorkoutItem.fromJson mem-parsing data latihan dan deteksi kategori', () {
    final cardioWorkout = WorkoutItem.fromJson({
      'id': 10,
      'tanggal': '2026-12-11',
      'total_durasi_menit': 30,
      'catatan': 'Lari Pagi',
    });

    final strengthWorkout = WorkoutItem.fromJson({
      'id': 11,
      'tanggal': '2026-12-11',
      'total_durasi_menit': 45,
      'catatan': 'Bench Press',
    });

    expect(cardioWorkout.title, 'Lari Pagi');
    expect(cardioWorkout.category, WorkoutCategory.kardio);
    expect(strengthWorkout.title, 'Bench Press');
    expect(strengthWorkout.category, WorkoutCategory.beban);
  });
}