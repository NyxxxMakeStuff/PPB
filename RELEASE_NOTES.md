# Catatan Rilis - Aplikasi FitJournal (v1.0.0-RC1)

## Informasi Umum
- **Nama Aplikasi**: FitJournal (PPB App)
- **Versi**: `1.0.0+1` (Release Candidate 1)
- **Application ID**: `com.fitjournal.app`
- **Target OS**: Android 5.0 (API Level 21) ke atas
- **Tanggal Build**: 26 Februari 2025
- **Status Signing**: Berhasil di-sign menggunakan Keystore Produksi (`upload-keystore.jks`)

---

## Lokasi Hasil Build (Artifacts)
- **Signed APK**: `build/app/outputs/flutter-apk/app-release.apk`
- **Signed AAB**: `build/app/outputs/bundle/release/app-release.aab`

---

## Rincian Fitur Utama

### 1. Autentikasi dan Manajemen Sesi
- **Registrasi dan Login**: Pengguna dapat membuat akun baru atau masuk menggunakan email dan kata sandi.
- **Penyimpanan Aman**: Token autentikasi disimpan secara aman di perangkat dengan `flutter_secure_storage` untuk mengelola sesi login.
- **Mode Tamu (Guest Mode)**: Menydiakan opsi "Lanjut tanpa akun" agar pengguna dapat mencoba dan menjelajahi aplikasi tanpa harus mendaftar terlebih dahulu.
- **Logout**: Pengguna dapat keluar dari sesi aplikasi kapan saja dan menghapus token tersimpan.

### 2. Beranda dan Ringkasan Aktivitas (Dashboard)
- **Ringkasan Kalori Harian**: Menampilkan perbandingan antara asupan kalori harian dengan target yang ditetapkan, serta jumlah kalori yang terbakar melalui latihan.
- **Rincian Makronutrisi**: Memantau konsumsi harian untuk tiga nutrisi utama, yaitu Protein, Karbohidrat, dan Lemak.
- **Pemantau Berat Badan**: Menyediakan grafik dan riwayat perubahan berat badan pengguna secara berkala.
- **Aksi Cepat (Quick Actions)**: Tombol pintas di beranda untuk mencatat kegiatan latihan atau makanan harian dengan cepat.

### 3. Pencatatan Latihan (Workout Logging)
- **Tambah Latihan**: Mencatat aktivitas olahraga baru lengkap dengan nama latihan, durasi dalam menit, dan estimasi kalori yang terbakar.
- **Riwayat Latihan**: Menampilkan daftar seluruh aktivitas fisik yang sudah dicatat.
- **Hapus Entri**: Menghapus catatan latihan jika terjadi kesalahan penginputan.

### 4. Pelacak Nutrisi dan Makanan (Nutrition Tracker)
- **Pencatatan Makanan**: Menambahkan catatan makanan berdasarkan kelompok waktu makan, yaitu Sarapan, Makan Siang, Makan Malam, atau Camilan.
- **Rincian Nutrisi**: Mengisi detail angka kalori, protein, karbohidrat, dan lemak untuk setiap porsi makanan.
- **Edit dan Hapus Makanan**: Mengubah porsi dan rincian nutrisi makanan atau menghapus entri dari daftar.

### 5. Profil dan Pengaturan Pengguna
- **Informasi Profil**: Menampilkan data pengguna seperti foto profil, nama, email, serta ringkasan target fisik.
- **Pembaruan Profil**: Memungkinkan pengguna mengubah nama, target berat badan, dan batas asupan kalori harian.

---

## Panduan Demonstrasi dan Pengujian (Demo Flow Script)

Berikut adalah panduan alur skenario untuk mendemonstrasikan aplikasi kepada penguji atau dosen:

### Skenario A: Pengujian Registrasi dan Autentikasi
1. Buka aplikasi **FitJournal**.
2. Pada halaman utama autentikasi, pilih tab **Daftar**.
3. Masukkan Nama, Email, dan Kata Sandi baru, kemudian tekan tombol **Daftar**.
4. Setelah berhasil masuk, buka tab **Profil** (menu paling kanan) untuk memastikan data akun sudah sesuai.
5. Tekan tombol **Keluar (Logout)** untuk kembali ke halaman awal.

### Skenario B: Pengujian Mode Tamu dan Fitur Utama
1. Pada halaman awal, pilih opsi **"Lanjut tanpa akun"**.
2. Aplikasi akan langsung mengarahkan Anda ke halaman **Beranda**.
3. **Mencatat Latihan Baru**:
   - Pindah ke tab **Latihan** atau pilih tombol `+` pada Beranda.
   - Masukkan nama latihan (contoh: *Lari Pagi*), durasi (contoh: *30 menit*), dan kalori (contoh: *250 kcal*).
   - Tekan **Simpan**, lalu periksa apakah kalori terbakar pada Beranda bertambah.
4. **Mencatat Makanan**:
   - Pindah ke tab **Nutrisi**.
   - Pilih kategori waktu makan (contoh: *Sarapan*) dan tambahkan makanan (contoh: *Nasi Goreng*, *350 kcal*, *Protein 12g*).
   - Tekan **Simpan**, lalu pastikan ringkasan makronutrisi pada Beranda terbarui.
5. **Mencatat Berat Badan**:
   - Pada halaman Beranda, masukkan angka berat badan terbaru pada bagian Pemantau Berat Badan.
   - Pastikan grafik perkembangan berat badan langsung berubah sesuai data baru.

---

## Cara Menginstal dan Menjalankan Release Candidate (RC1)

### Opsi 1: Menginstal via ADB Command
1. Hubungkan perangkat Android menggunakan USB Debugging (atau jalankan emulator Android).
2. Pergi ke direktori utama proyek dan jalankan perintah:
   ```bash
   adb install -r build/app/outputs/flutter-apk/app-release.apk
   ```

### Opsi 2: Menjalankan via Flutter CLI
```bash
flutter run --release
```
