import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/models.dart';

class GeminiService {
  static const String apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String _model = 'gemini-3.5-flash-lite';
  static bool get isApiKeyConfigured => apiKey.trim().isNotEmpty;

  static Future<String> fetchWorkoutRecommendations({
    required UserProfile user,
    required List<WorkoutItem> recentWorkouts,
  }) async {
    final cleanKey = apiKey.trim();
    if (cleanKey.isEmpty) {
      throw const GeminiApiException(
        'API key belum diatur. Jalankan aplikasi dengan '
        '--dart-define=GEMINI_API_KEY=API_KEY_ANDA.',
      );
    }

    final workoutsSummary = recentWorkouts.isEmpty
        ? 'Belum ada catatan latihan sebelumnya.'
        : recentWorkouts
              .map(
                (workout) =>
                    '- ${workout.title} (${workout.subtitle}, ${workout.value})',
              )
              .join('\n');

    final prompt =
        '''
Bertindaklah sebagai pelatih kebugaran profesional. Berdasarkan data profil pengguna berikut:
- Nama: ${user.name}
- Jenis Kelamin: ${user.jenisKelamin == 'L' ? 'Laki-laki' : 'Perempuan'}
- Tinggi Badan: ${user.heightCm} cm
- Berat Badan: ${user.weightKg} kg
- Level Aktivitas: ${user.levelAktivitas}
- Tujuan Kebugaran: ${user.tujuan} (cutting/bulking/maintain)
- Target Kalori Harian: ${user.targetKcal} kkal
- Target Protein Harian: ${user.targetProteinG} gram

Riwayat Latihan Terakhir Pengguna:
$workoutsSummary

Tugas Anda:
Berikan 3 rekomendasi olahraga atau latihan fisik harian yang paling sesuai dan efisien untuk membantu pengguna mencapai tujuannya.
Sertakan nama latihan, estimasi durasi (dalam menit), target repetisi/set, serta penjelasan singkat manfaatnya.

ATURAN DILARANG:
1. DILARANG MENGGUNAKAN EMOJI DALAM BENTUK APA PUN DI SELURUH TEKS.
2. Gunakan bahasa Indonesia yang sopan, rasional, dan mudah dipahami.
3. Buat format respons terstruktur dalam bentuk poin-poin yang rapi.
''';

    final endpoint = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/$_model:generateContent',
    );

    late final http.Response response;
    try {
      response = await http
          .post(
            endpoint,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': cleanKey,
            },
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt},
                  ],
                },
              ],
              'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 1024},
            }),
          )
          .timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw const GeminiApiException(
        'Permintaan ke Gemini timeout. Periksa koneksi internet lalu coba lagi.',
      );
    } on http.ClientException catch (error) {
      throw GeminiApiException('Tidak dapat terhubung ke Gemini: $error');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw GeminiApiException(
        _errorMessage(response),
        statusCode: response.statusCode,
      );
    }

    late final dynamic data;
    try {
      data = jsonDecode(response.body);
    } on FormatException {
      throw const GeminiApiException(
        'Respons Gemini tidak dapat dibaca. Coba lagi beberapa saat.',
      );
    }

    final candidates = data is Map ? data['candidates'] : null;
    if (candidates is! List || candidates.isEmpty) {
      throw const GeminiApiException(
        'Gemini tidak mengembalikan rekomendasi. Coba ubah permintaan.',
      );
    }

    final content = candidates.first is Map
        ? candidates.first['content']
        : null;
    final parts = content is Map ? content['parts'] : null;
    final result = parts is List
        ? parts
              .whereType<Map>()
              .map((part) => part['text'])
              .whereType<String>()
              .join('\n')
              .trim()
        : '';
    if (result.isEmpty) {
      throw const GeminiApiException(
        'Gemini tidak mengembalikan teks rekomendasi. Coba lagi.',
      );
    }
    return _sanitizeText(result);
  }

  static String _errorMessage(http.Response response) {
    var details = '';
    try {
      final body = jsonDecode(response.body);
      final error = body is Map ? body['error'] : null;
      final message = error is Map ? error['message'] : null;
      if (message != null) details = ' $message';
    } on FormatException {
      // The HTTP status still identifies the failure when the body is not JSON.
    }

    switch (response.statusCode) {
      case 400:
        return 'Permintaan Gemini tidak valid.$details';
      case 403:
        return 'API key atau akses proyek ditolak. Pastikan key berasal dari '
            'Google AI Studio dan tidak dibatasi untuk API lain.$details';
      case 404:
        return 'Model Gemini tidak ditemukan atau belum tersedia untuk '
            'proyek ini.$details';
      case 429:
        return 'Kuota atau batas permintaan Gemini tercapai. Tunggu sebentar '
            'atau periksa kuota free tier di AI Studio.$details';
      default:
        return 'Permintaan Gemini gagal (HTTP ${response.statusCode}).$details';
    }
  }

  static String _sanitizeText(String input) {
    return input.replaceAll(
      RegExp(
        r'[\u{1F600}-\u{1F64F}'
        r'|\u{1F300}-\u{1F5FF}'
        r'|\u{1F680}-\u{1F6FF}'
        r'|\u{1F700}-\u{1F77F}'
        r'|\u{1F780}-\u{1F7FF}'
        r'|\u{1F800}-\u{1F8FF}'
        r'|\u{1F900}-\u{1F9FF}'
        r'|\u{1FA00}-\u{1FA6F}'
        r'|\u{1FA70}-\u{1FAFF}'
        r'|\u{2600}-\u{26FF}'
        r'|\u{2700}-\u{27BF}'
        r'|\u{FE00}-\u{FE0F}'
        r'|\u{1F1E6}-\u{1F1FF}]',
        unicode: true,
      ),
      '',
    );
  }
}

class GeminiApiException implements Exception {
  final String message;
  final int? statusCode;

  const GeminiApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
