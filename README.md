# VetCare - Aplikasi Janji Temu Klinik Hewan

| Identitas | Keterangan |
| :--- | :--- |
| **Nama Mahasiswa** | [Nama Lengkap] |
| **NIM** | [NIM] |
| **Mata Kuliah** | Pemrograman Mobile (`SI23P0704`) |
| **Kelas** | SI PAGI 2 (Kelas B) |
| **Dosen Pengampu** | Ida Bagus Kresna Sudiatmika, S.Kom., M.T. |
| **Platform** | Android |

> Ganti `[Nama Lengkap]` dan `[NIM]` dengan data mahasiswa sebelum dikumpulkan.

## Deskripsi Aplikasi

**VetCare** adalah aplikasi mobile berbasis Flutter untuk membantu staf administrasi dan dokter hewan mengelola operasional klinik hewan: pendaftaran pemilik dan hewan, penjadwalan janji temu berbasis slot waktu, pencatatan rekam medis dan vaksinasi, serta perhitungan jadwal vaksin berikutnya secara otomatis. Seluruh data disimpan secara lokal di perangkat (*offline-first*) menggunakan SQLite, sehingga aplikasi tetap berfungsi tanpa koneksi internet.

## Fitur

### Fitur Wajib

1. **Manajemen Data Pemilik & Hewan (CRUD)** - tambah, lihat, ubah, dan hapus data pemilik (nama, nomor telepon, alamat) beserta hewan peliharaan (nama, jenis, tanggal lahir). Usia hewan dihitung otomatis dari tanggal lahir.
2. **Pemesanan Janji Temu dengan Slot Waktu** - memilih hewan dan tanggal kunjungan, menampilkan 18 slot operasional secara dinamis, serta mengunci slot yang sudah terisi agar tidak terjadi *double booking*.
3. **Catatan Pemeriksaan & Vaksin per Hewan** - mencatat keluhan, diagnosis, catatan dokter, jenis vaksin (Dosis 1/2/3/Booster), dan tanggal aktual pemberian vaksin.
4. **Jadwal Vaksin Berikutnya per Hewan** - tanggal dan jenis vaksin berikutnya dihitung otomatis dan ditampilkan pada profil hewan serta daftar pengingat.
5. **Daftar Janji Temu Hari Ini** - ringkasan dan daftar janji temu hari ini di halaman utama, diurutkan berdasarkan jam slot terawal, lengkap dengan status.
6. **Pengubahan Status & Penghapusan Janji Temu** - status `Terjadwal`, `Selesai`, atau `Dibatalkan`, serta hapus janji temu dengan konfirmasi.

### Fitur Bonus & Pengembangan

- **Notifikasi lokal jadwal vaksin** (`flutter_local_notifications`) yang dijadwalkan otomatis saat catatan vaksin disimpan (pukul 09.00 pada tanggal vaksin berikutnya), termasuk tombol **Uji notifikasi sekarang**.
- **Reschedule janji temu** melalui halaman booking dengan data yang sudah terisi.
- **Alamat pemilik** pada form dan detail hewan.
- **Filter jenis hewan** (Kucing, Anjing, Kelinci, Burung, Lainnya) dan **pencarian** berdasarkan nama hewan atau pemilik.
- **Pengingat vaksin** dengan penanda `Segera` (<= 7 hari) dan `Terlambat`.

## Tangkapan Layar

<p align="center">
  <img src="screenshots/01-beranda.png" width="31%" alt="Halaman Beranda" />
  <img src="screenshots/02-data-pasien.png" width="31%" alt="Halaman Data Pasien" />
  <img src="screenshots/03-detail-hewan.png" width="31%" alt="Halaman Detail Hewan" />
</p>
<p align="center">
  <img src="screenshots/04-booking-janji-temu.png" width="31%" alt="Halaman Booking Janji Temu" />
  <img src="screenshots/05-form-pasien.png" width="31%" alt="Halaman Form Pasien" />
  <img src="screenshots/06-catatan-pemeriksaan.png" width="31%" alt="Halaman Catatan Pemeriksaan" />
</p>

## Aturan Bisnis

Seluruh konstanta aturan bisnis terpusat di `lib/services/clinic_business_logic.dart` agar mudah ditemukan dan diubah saat demo.

### Slot Waktu Klinik

| Aturan | Nilai |
| :--- | :--- |
| Jam operasional | 09.00 - 15.00 |
| Durasi per slot | 20 menit |
| Jumlah slot per hari | **18 slot** (`09:00` s.d. `14:40`) |
| Kapasitas per slot | 1 janji temu |

- Slot yang sudah dipesan pada tanggal terpilih berstatus terkunci dan tidak dapat dipilih. Janji temu berstatus `Dibatalkan` tidak mengunci slot.
- Tanggal booking yang dapat dipilih adalah hari ini sampai 365 hari ke depan (saat reschedule, tanggal appointment lama tetap dapat dipertahankan).
- Tanggal pemeriksaan dan tanggal lahir hewan tidak boleh melebihi hari ini.

### Penjadwalan Vaksin

| Vaksin Terakhir | Vaksin Berikutnya | Interval |
| :--- | :--- | :--- |
| Dosis 1 | Dosis 2 | +21 hari |
| Dosis 2 | Dosis 3 | +21 hari |
| Dosis 3 | Booster | +365 hari |
| Booster | Booster berikutnya | +365 hari |

- Jadwal berikutnya **selalu dihitung dari tanggal vaksin aktual** (`vaccineDate`), bukan tanggal rencana.
- Jika hewan memiliki beberapa catatan vaksin, acuan yang dipakai adalah catatan dengan tanggal pemberian terbaru.
- Pengingat berstatus `Segera` bila jaraknya <= 7 hari dan `Terlambat` bila tanggalnya sudah lewat.

## Arsitektur & Teknologi

- **Framework:** Flutter (stable) dengan Dart 3
- **State management:** `provider` (`ChangeNotifier`)
- **Navigasi:** `go_router` dengan `StatefulShellRoute.indexedStack` (3 tab: Beranda, Booking, Pasien)
- **Penyimpanan lokal:** `sqflite` + `path`
- **Notifikasi lokal:** `flutter_local_notifications`, `timezone`, `flutter_timezone`
- **Format tanggal:** `intl` dengan locale `id_ID`
- **UI:** `material_ui`, font Inter, komponen neumorphism, dan *floating pill navigation*

### Struktur Folder

```text
lib/
├── main.dart                       # Entry point, inisialisasi DB, provider, notifikasi, router
├── models/                         # Pet, Appointment, MedicalRecord (fromMap/toMap/fromJson/toJson)
├── services/
│   ├── clinic_business_logic.dart  # Slot waktu, jadwal vaksin, usia, pengingat
│   ├── database_helper.dart        # Konfigurasi & query SQLite
│   └── notification_service.dart   # Notifikasi lokal jadwal vaksin
├── providers/                      # PetProvider, AppointmentProvider
├── screens/                        # Beranda, daftar pasien, form pasien, detail hewan,
│                                   # form rekam medis, booking janji temu
├── router/                         # Konfigurasi go_router dan shell navigasi
├── theme/                          # Warna, tipografi, dan tema Material 3
├── utils/                          # Helper tanggal dan formatter
└── widgets/                        # Kartu, input, kalender, grid slot, state views, dll.
test/
├── clinic_business_logic_test.dart # 20 unit test aturan bisnis
└── screenshot_generator_test.dart  # Generator screenshot dengan data demo
```

### Skema Database

- `pets` - data hewan dan pemilik (nama pemilik, telepon, alamat, nama hewan, jenis, tanggal lahir).
- `appointments` - relasi ke `pets`, tanggal, slot, jenis kunjungan, keluhan, status.
- `medical_records` - relasi ke `pets`, tanggal periksa, keluhan, diagnosis, catatan, jenis & tanggal vaksin.

Foreign key memakai `ON DELETE CASCADE`. Pada instalasi pertama aplikasi dimulai dengan database kosong (*empty state*) agar alur demo dan pengujian berjalan dari kondisi awal.

## Cara Menjalankan Aplikasi

### Prasyarat

- Flutter SDK stable (proyek diuji dengan Flutter 3.50.1 / Dart 3.14.0)
- Android SDK dengan **compileSdk 37** dan JDK yang kompatibel
- Perangkat Android atau emulator (Android 8.0+)

### Langkah

```bash
flutter pub get
flutter run
```

Saat pertama kali dijalankan:

1. Izinkan permintaan notifikasi (Android 13+) agar pengingat vaksin dapat tampil.
2. Database SQLite dibuat otomatis dalam kondisi kosong.
3. Aplikasi siap digunakan secara offline.

### Build APK Release

```bash
flutter build apk --release
```

Hasil build: `build/app/outputs/flutter-apk/app-release.apk` (sekitar 52 MB). File APK inilah yang dikumpulkan sebagai deliverables.

## Pengujian

```bash
flutter analyze   # No issues found
flutter test      # 21 test lulus
```

Cakupan pengujian pada `test/clinic_business_logic_test.dart` (20 test):

- Jumlah dan rentang 18 slot waktu.
- Validasi slot terisi.
- Rantai jadwal vaksin Dosis 1 -> Dosis 2 -> Dosis 3 -> Booster.
- Pemilihan riwayat vaksin terbaru.
- Perhitungan usia hewan (termasuk bayi dan kasus belum berulang tahun).
- Batas pengingat 7 hari dan status terlambat.
- Seluruh contoh uji wajib PRD Test 1-5, termasuk kasus tahun kabisat 2028.

### Regenerasi Screenshot

```bash
flutter test test\screenshot_generator_test.dart
```

Test ini merender layar aplikasi dengan data demo tanpa SQLite, memuat font Inter dan Material Icons, lalu menulis enam gambar ke folder `screenshots/`.

## Data Contoh pada Screenshot

Data berikut hanya digunakan oleh generator screenshot; database aplikasi tetap kosong saat instalasi pertama.

| Hewan | Jenis | Pemilik | Jadwal Hari Ini |
| :--- | :--- | :--- | :--- |
| Milo | Kucing | Nadia Putri | 09:00 - Terjadwal |
| Luna | Anjing | Raka Pratama | 10:20 - Selesai |
| Babu | Kelinci | Dina Rahma | 13:40 - Terjadwal |
| Ciko | Anjing | Sari Wulandari | - |
| Kiko | Kucing | Bima Saputra | - |
| Piko | Burung | Ayu Lestari | - |

## Video Demo

[Link video demo (3-5 menit)](https://example.com) - ganti dengan tautan video demonstrasi seluruh fitur wajib.
