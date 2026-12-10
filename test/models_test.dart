import 'package:flutter_test/flutter_test.dart';
import 'package:ppb_app/models/models.dart';

void main() {
  test('UserProfile.fromJson membaca data backend', () {
    final profile = UserProfile.fromJson({
      'data': {
        'id': 1,
        'nama': 'Budi',
        'email': 'budi@example.com',
        'tinggi_cm': 172,
        'target_kalori': 2200,
        'target_protein': 130,
        'target_karbo': 240,
        'target_lemak': 65,
      },
    });

    expect(profile.name, 'Budi');
    expect(profile.heightCm, 172);
    expect(profile.targetKcal, 2200);
    expect(profile.targetProteinG, 130);
  });
}