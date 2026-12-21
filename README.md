<p align="center">
  <img src="assets/images/vetcare_logo.png" width="108" alt="Logo VetCare" />
</p>

<h1 align="center">VetCare</h1>

<p align="center">
  Aplikasi Android untuk mengelola pasien, janji temu, pemeriksaan, dan pengingat vaksin klinik hewan.
</p>

<p align="center">
  <a href="https://github.com/noviaputri28/vet-care_uas/releases/latest/download/app-release.apk">
    <img src="https://img.shields.io/badge/Download-APK%20v1.0.0-315744?style=for-the-badge&logo=android&logoColor=white" alt="Download APK VetCare v1.0.0" />
  </a>
</p>

| Informasi | Keterangan |
| --- | --- |
| **Nama aplikasi** | VetCare — Janji Temu Klinik Hewan |
| **Mahasiswa** | Putu Novia Putri Wijayanti |
| **NIM** | 2401010049 |
| **Mata kuliah** | Pemrograman Mobile (`SI23P0704`) |
| **Kelas** | SI PAGI 2 (Kelas B) |
| **Dosen pengampu** | Ida Bagus Kresna Sudiatmika, S.Kom., M.T. |
| **Platform** | Android |

## Tentang aplikasi

VetCare adalah aplikasi Flutter untuk membantu operasional klinik hewan. Aplikasi mengelola data pemilik dan hewan, janji temu, catatan pemeriksaan, serta riwayat dan pengingat vaksin. Data disimpan di SQLite pada perangkat, sehingga fitur utama dapat digunakan tanpa koneksi internet.

## Unduh dan instal

**[Unduh VetCare v1.0.0 untuk Android](https://github.com/noviaputri28/vet-care_uas/releases/latest/download/app-release.apk)**

1. Ketuk tombol **Download APK** di bagian atas README.
2. Buka file `app-release.apk` setelah selesai diunduh.
3. Jika Android meminta izin, izinkan browser memasang aplikasi dari sumber ini.
4. Ketuk **Install**.

Jika tombol unduh tidak langsung memulai unduhan, buka [halaman GitHub Releases](https://github.com/noviaputri28/vet-care_uas/releases/latest) dan ketuk `app-release.apk` pada daftar aset.

## Fitur

- Kelola data pemilik dan hewan: tambah, lihat, ubah, dan hapus; umur hewan dihitung dari tanggal lahir.
- Cari pasien berdasarkan nama hewan atau pemilik, dan filter berdasarkan jenis hewan.
- Pesan dan jadwalkan ulang janji temu dengan pilihan tanggal dan slot waktu.
- Lihat janji temu hari ini, lalu ubah status menjadi `Terjadwal`, `Selesai`, atau `Dibatalkan`, maupun hapus janji temu.
- Catat pemeriksaan, keluhan, diagnosis, catatan dokter, jenis vaksin, dan tanggal aktual vaksin.
- Hitung jadwal vaksin berikutnya dan tampilkan pengingat berstatus `Segera` atau `Terlambat`.
- Jadwalkan notifikasi lokal vaksin pukul 09.00 pada tanggal vaksin berikutnya dan kirim notifikasi uji.

## Aturan klinik

| Aturan | Nilai |
| --- | --- |
| Jam operasional | 09.00–15.00 |
| Durasi slot | 20 menit |
| Slot per hari | 18, dari 09:00 sampai 14:40 |
| Kapasitas | 1 janji temu per slot |
| Dosis 1 ke Dosis 2 | 21 hari setelah tanggal vaksin aktual |
| Dosis 2 ke Dosis 3 | 21 hari setelah tanggal vaksin aktual |
| Dosis 3 ke Booster | 365 hari setelah tanggal vaksin aktual |
| Booster berikutnya | 365 hari setelah booster terakhir |

Janji temu yang dibatalkan tidak mengunci slot. Logika dan konstanta aturan bisnis berada di [`clinic_business_logic.dart`](lib/services/clinic_business_logic.dart).

## Tampilan aplikasi

<p align="center">
  <img src="screenshots/01-beranda.png" width="31%" alt="Beranda VetCare" />
  <img src="screenshots/02-data-pasien.png" width="31%" alt="Daftar pasien" />
  <img src="screenshots/03-detail-hewan.png" width="31%" alt="Detail hewan dan vaksin" />
</p>
<p align="center">
  <img src="screenshots/04-booking-janji-temu.png" width="31%" alt="Pemesanan janji temu" />
  <img src="screenshots/05-form-pasien.png" width="31%" alt="Form data pasien" />
  <img src="screenshots/06-catatan-pemeriksaan.png" width="31%" alt="Catatan pemeriksaan" />
</p>

## Teknologi

- Flutter dan Dart
- Provider untuk state management
- `go_router` untuk navigasi tiga tab: Beranda, Booking, dan Pasien
- SQLite melalui `sqflite` untuk penyimpanan lokal
- `flutter_local_notifications`, `timezone`, dan `flutter_timezone` untuk notifikasi
- `intl` dengan locale Indonesia (`id_ID`)
- Font Inter dan komponen UI bergaya neumorphism

## Struktur proyek

```text
lib/
├── main.dart
├── models/       # Model pasien, janji temu, dan rekam medis
├── providers/    # State data pasien dan janji temu
├── router/       # Rute dan navigasi aplikasi
├── screens/      # Beranda, booking, pasien, detail, dan formulir
├── services/     # Database, aturan bisnis, dan notifikasi
├── theme/        # Warna, tipografi, dan tema aplikasi
├── utils/        # Format tanggal dan helper
└── widgets/      # Komponen UI yang digunakan ulang

test/
├── clinic_business_logic_test.dart
└── screenshot_generator_test.dart
```

Database memiliki tabel `pets`, `appointments`, dan `medical_records`. Instalasi baru dimulai dengan database kosong; data contoh untuk screenshot hanya dibuat oleh generator screenshot.

## Menjalankan aplikasi

### Prasyarat

- Flutter SDK dengan Dart yang memenuhi batas SDK proyek (`^3.14.0`)
- Android SDK, termasuk Android SDK Platform 37 (nilai `compileSdk` proyek)
- JDK 17
- Emulator Android atau perangkat Android

### Jalankan di emulator/perangkat

```bash
flutter pub get
flutter run
```

Pada Android 13 ke atas, izinkan notifikasi agar pengingat vaksin dapat ditampilkan.

### Buat APK

```bash
flutter build apk --release
```

APK dibuat di `build/app/outputs/flutter-apk/app-release.apk`. Konfigurasi Gradle proyek saat ini menandatangani varian release dengan debug signing config; siapkan konfigurasi signing release tersendiri sebelum distribusi publik.

## Pengujian

Jalankan pemeriksaan berikut dari root proyek:

```bash
flutter analyze
flutter test
```

`clinic_business_logic_test.dart` berisi 20 unit test, termasuk skenario jumlah slot, konflik slot, urutan vaksin, perhitungan umur, pengingat, dan contoh wajib pada PRD. `screenshot_generator_test.dart` berisi widget test yang menghasilkan enam gambar screenshot ke folder `screenshots/`.

Untuk menjalankan generator screenshot saja:

```bash
flutter test test/screenshot_generator_test.dart
```

Panduan uji manual tersedia di [`rencana_uji_manual_t1_vet_care.md`](rencana_uji_manual_t1_vet_care.md). Skenario end-to-end juga didokumentasikan di [`alur_pengujian_otomatis_aplikasi_agent_test_flow.md`](alur_pengujian_otomatis_aplikasi_agent_test_flow.md).

## Video demo

Tambahkan tautan video demo berdurasi 3–5 menit di sini setelah video diunggah. Demo sebaiknya mencakup CRUD pasien, booking dan validasi slot, janji temu hari ini, catatan pemeriksaan/vaksin, serta jadwal vaksin otomatis.
