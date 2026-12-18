# ppb_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Gemini API

Buat API key di [Google AI Studio](https://aistudio.google.com/app/apikey), lalu jalankan aplikasi dengan key tersebut:

```powershell
flutter run --dart-define="GEMINI_API_KEY=API_KEY_ANDA"
```

Fitur rekomendasi memakai model `gemini-3.5-flash-lite`, yang saat ini memiliki akses free tier. Jangan commit API key ke source code. Key yang disertakan saat build aplikasi tetap bisa diekstrak dari aplikasi; gunakan backend sebagai proxy sebelum merilis aplikasi ke pengguna.
