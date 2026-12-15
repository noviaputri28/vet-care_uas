# Product Requirements Document (PRD)
## Aplikasi Janji Temu Klinik Hewan

---

## 1. Informasi Proyek & Akademik
* **Nama Aplikasi:** PetCare Clinic / Janji Temu Klinik Hewan
* **Mata Kuliah:** Pemrograman Mobile (`SI23P0704`)
* **Kelas:** SI PAGI 2 (Kelas B)
* **Dosen Pengampu:** Ida Bagus Kresna Sudiatmika, S.Kom., M.T.
* **Platform Target:** Android (Mobile)
* **Tech Stack:** Flutter (Stable Terbaru) & Dart 3

---

## 2. Ringkasan Produk (*Product Overview*)
Aplikasi **Janji Temu Klinik Hewan** adalah aplikasi *mobile* berbasis Flutter yang dirancang untuk membantu staf administrasi dan dokter hewan di klinik dalam mengelola pendaftaran pasien (pemilik dan hewan), mengatur jadwal kunjungan berdasarkan slot waktu operasional klinik, mencatat rekam medis pemeriksaan, serta menghitung jadwal vaksinasi berikutnya secara otomatis berdasarkan aturan medis klinik. Seluruh data tersimpan secara lokal di perangkat (*offline-first*).

---

## 3. Tujuan & Kriteria Keberhasilan (*Goals & Success Criteria*)
1. **Fungsionalitas Penuh:** Seluruh 5 fitur wajib dan aturan bisnis berjalan tanpa *bug*.
2. **Kepatuhan Arsitektur:** Kode terstruktur rapi dengan pemisahan antara tampilan (UI) dan logika bisnis (*business logic*), menggunakan *state management* dan penyimpanan lokal persisten.
3. **Kualitas & Pengujian:** Lolos `flutter analyze` tanpa error dan memiliki minimal 5 *unit test* (termasuk seluruh skenario contoh uji wajib) yang lulus 100%.
4. **Kesiapan Demo (*Live Coding*):** Konstanta aturan bisnis mudah ditemukan dan dimodifikasi secara cepat saat sesi tanya jawab dan uji coba perubahan aturan bersama dosen.

---

## 4. Lingkup Fitur (*Scope of Features*)

### 4.1. Fitur Wajib (*Core Features*)
1. **Manajemen Data Pemilik & Hewan (CRUD):**
   * Menambah, melihat daftar, mengubah (edit), dan menghapus data pemilik (Nama Pemilik, Nomor Telepon) serta data hewan peliharaan (Nama Hewan, Jenis Hewan [Kucing/Anjing/Lainnya], Tanggal Lahir).
   * Kalkulasi otomatis usia hewan berdasarkan tanggal lahir.
2. **Pemesanan Janji Temu dengan Slot Waktu:**
   * Memilih tanggal kunjungan dan hewan yang sudah terdaftar.
   * Menampilkan daftar slot waktu operasional klinik secara dinamis.
   * Mengunci slot waktu yang sudah dipesan pada tanggal yang dipilih agar tidak terjadi jadwal ganda (*double booking*).
   * Mengubah status janji temu (Terjadwal / Selesai / Dibatalkan) atau menghapus janji temu.
3. **Catatan Pemeriksaan & Vaksin per Hewan:**
   * Mencatat riwayat kunjungan medis setiap hewan (tanggal periksa, keluhan/diagnosa, catatan dokter).
   * Mencatat riwayat pemberian vaksin beserta jenis tahapannya (Dosis 1, Dosis 2, Dosis 3, atau *Booster* Tahunan) dan tanggal aktual pemberian vaksin.
4. **Jadwal Vaksin Berikutnya per Hewan:**
   * Menghitung dan menampilkan tanggal serta jenis vaksin berikutnya secara otomatis di profil hewan dan daftar pengingat.
5. **Daftar Janji Temu Hari Ini:**
   * Menampilkan ringkasan dan daftar janji temu khusus untuk tanggal hari ini di halaman utama, diurutkan berdasarkan jam slot terawal.

### 4.2. Fitur Bonus (*Optional - Nilai Tambah Maksimal 5 Poin*)
* **Notifikasi Lokal Jadwal Vaksin:** Menjadwalkan *local notification* (menggunakan `flutter_local_notifications`) secara otomatis saat catatan vaksin disimpan, untuk mengingatkan jadwal vaksin berikutnya.

---

## 5. Aturan Bisnis (*Business Rules*) & Skenario Uji

### 5.1. Aturan Slot Waktu Klinik
* **Jam Operasional:** Pukul **09.00** sampai **15.00**.
* **Durasi per Slot:** **20 menit** per janji temu.
* **Kapasitas Slot:** 1 slot waktu hanya dapat diisi oleh **1 janji temu**.
* **Perhitungan Jumlah Slot:** Dari pukul 09.00 hingga 15.00 (durasi 6 jam = 360 menit) dibagi 20 menit menghasilkan tepat **18 slot waktu** per hari (`09:00`, `09:20`, `09:40`, `10:00`, `10:20`, `10:40`, `11:00`, `11:20`, `11:40`, `12:00`, `12:20`, `12:40`, `13:00`, `13:20`, `13:40`, `14:00`, `14:20`, `14:40`).

### 5.2. Aturan Penjadwalan Vaksin
* **Vaksin Dasar (3 Dosis):**
  * **Dosis 2:** Dijadwalkan **21 hari** setelah tanggal pemberian Dosis 1.
  * **Dosis 3:** Dijadwalkan **21 hari** setelah tanggal pemberian Dosis 2.
* **Vaksin Lanjutan (*Booster* Tahunan):**
  * **Booster:** Dijadwalkan **365 hari** setelah tanggal pemberian Dosis 3 (atau setelah *booster* tahunan sebelumnya).
* **Aturan Tanggal Acuan:** Jadwal berikutnya **selalu dihitung dari tanggal vaksin yang benar-benar diberikan (aktual)**, bukan dari tanggal estimasi/jadwal awal.

### 5.3. Contoh Uji Wajib (*Mandatory Unit Test Cases*)
| Skenario Uji | Input / Kondisi | Output yang Diharapkan |
| :--- | :--- | :--- |
| **Test 1: Jumlah Slot Harian** | Jam buka `09:00`, tutup `15:00`, interval `20` menit | Menghasilkan list berisi **18 slot** (`09:00` s.d. `14:40`) |
| **Test 2: Vaksin Dosis 2** | Dosis 1 diberikan pada `1 Februari 2027` | Jadwal Dosis 2: **`22 Februari 2027`** (+21 hari) |
| **Test 3: Vaksin Dosis 3** | Dosis 2 diberikan pada `22 Februari 2027` | Jadwal Dosis 3: **`15 Maret 2027`** (+21 hari) |
| **Test 4: Vaksin Booster** | Dosis 3 diberikan pada `15 Maret 2027` | Jadwal Booster: **`14 Maret 2028`** (+365 hari, memperhatikan tahun kabisat 2028) |
| **Test 5: Validasi Slot Terisi** | Tanggal `10 Mei 2027` slot `09:20` sudah dipesan | Status slot `09:20` pada tanggal tersebut tidak tersedia (`false`) |

> **Catatan Arsitektur untuk Demo:** Seluruh angka aturan bisnis (`jamBuka = 9`, `jamTutup = 15`, `durasiSlotMenit = 20`, `intervalDosisDasarHari = 21`, `intervalBoosterHari = 365`) wajib disimpan sebagai konstanta atau properti pada kelas *service/logic* khusus agar mudah diubah saat sesi uji coba langsung oleh dosen.

---

## 6. Spesifikasi Halaman & Alur Navigasi (`go_router`)

Aplikasi memiliki **5 Halaman (Layar)** yang terhubung menggunakan `go_router`:

1. **`/` — Halaman Utama (*Home Screen*)**
   * *Header:* Sapaan klinik, tanggal hari ini, dan kartu ringkasan (Total Janji Temu Hari Ini & Sisa Slot Tersedia).
   * *Section 1:* Daftar Janji Temu Hari Ini (menampilkan jam slot, nama hewan, jenis, nama pemilik, dan keluhan).
   * *Section 2:* Pengingat Jadwal Vaksin Terdekat/Jatuh Tempo.
   * *Navigasi:* Bottom Navigation Bar atau tombol aksi menuju Halaman Daftar Hewan dan Halaman Buat Janji Temu.
2. **`/pets` — Halaman Daftar Pemilik & Hewan (*Pets & Owners Screen*)**
   * Daftar seluruh hewan yang terdaftar beserta info pemiliknya.
   * Fitur pencarian (*search bar*) berdasarkan nama hewan atau pemilik.
   * Tombol tambah hewan baru (`FloatingActionButton`), serta opsi edit & hapus pada tiap item.
3. **`/pets/form` — Halaman Form Tambah/Edit Hewan & Pemilik (*Pet Form Screen*)**
   * Input teks: Nama Pemilik, No. Telepon Pemilik, Nama Hewan.
   * Dropdown/Pilihan: Jenis Hewan (Kucing, Anjing, Kelinci, Burung, Lainnya).
   * Date Picker: Tanggal Lahir Hewan.
   * Validasi ketat: Semua field wajib diisi, tidak boleh kosong, dan menampilkan pesan error spesifik di bawah input jika tidak valid.
4. **`/appointments/book` — Halaman Pemesanan Janji Temu (*Booking Screen*)**
   * Pemilih Tanggal (*Date Picker*).
   * Dropdown pilih Hewan dari database.
   * *Grid* 18 Slot Waktu (`09:00` - `14:40`). Slot yang sudah dipesan berwarna abu-abu dan tidak dapat diklik (*disabled*).
   * Input teks: Keluhan / Tujuan Kunjungan.
   * Validasi form sebelum menyimpan jadwal.
5. **`/pets/:id` — Halaman Detail Hewan & Rekam Medis (*Pet Detail Screen*)**
   * Kartu profil hewan (Nama, Jenis, Umur, Nama & Kontak Pemilik).
   * Kartu *Highlight* **Jadwal Vaksin Berikutnya** (menampilkan jenis vaksin selanjutnya dan tanggal target, atau status "Belum ada riwayat vaksin").
   * Daftar riwayat pemeriksaan & vaksinasi secara kronologis.
   * Tombol/Modal Form **Tambah Catatan Pemeriksaan & Vaksin** (input diagnosa, pilih jenis vaksin [Tidak Vaksin / Dosis 1 / Dosis 2 / Dosis 3 / Booster], dan pilih tanggal pemberian vaksin aktual).

---

## 7. Spesifikasi Teknis & Struktur Proyek

### 7.1. Syarat Teknis Wajib
* **State Management:** Menggunakan `Provider` atau `Riverpod` (direkomendasikan `Provider` untuk kemudahan struktur dan pembacaan saat demo).
* **Penyimpanan Lokal:** Menggunakan `sqflite` (database relasional lokal untuk menyimpan tabel `pets`, `appointments`, dan `medical_records`).
* **Model Data:** Setiap entitas utama (`Pet`, `Appointment`, `MedicalRecord`) memiliki kelas Dart dengan method `fromMap()` dan `toMap()` (serta `fromJson()` / `toJson()`).
* **UI States:** Setiap layar yang memuat data wajib menangani 3 kondisi tampilan:
  1. *Loading State* (`CircularProgressIndicator`)
  2. *Empty State* (Ilustrasi/ikon dan pesan informatif saat data kosong)
  3. *Error State* (Pesan kesalahan dan tombol coba lagi jika terjadi kegagalan sistem)

### 7.2. Struktur Folder Proyek
```text
lib/
├── main.dart                     # Entry point, inisialisasi DB, Provider, & GoRouter
├── models/                       # Kelas model data (fromMap, toMap, fromJson, toJson)
│   ├── pet_model.dart
│   ├── appointment_model.dart
│   └── medical_record_model.dart
├── services/                     # Logika bisnis murni & akses database (tanpa widget)
│   ├── clinic_business_logic.dart # Aturan slot waktu & kalkulasi jadwal vaksin
│   ├── database_helper.dart      # Konfigurasi & query SQLite (sqflite)
│   └── notification_service.dart # (Opsional) Layanan notifikasi lokal
├── providers/                    # State management (ChangeNotifier)
│   ├── pet_provider.dart
│   └── appointment_provider.dart
├── screens/                      # Halaman UI utama (5 layar)
│   ├── home_screen.dart
│   ├── pet_list_screen.dart
│   ├── pet_form_screen.dart
│   ├── booking_screen.dart
│   └── pet_detail_screen.dart
└── widgets/                      # Komponen UI reusable (Card, SlotGrid, EmptyState, dll.)
    ├── slot_time_grid.dart
    ├── appointment_card.dart
    └── state_views.dart          # Widget Loading, Empty, dan Error state
test/
└── clinic_business_logic_test.dart # Minimal 5 unit test termasuk contoh uji wajib
```

---

## 8. Deliverables Pengumpulan UAS
1. **Repository GitHub:** Berisi seluruh *source code* proyek (status *Public* atau mengundang akun GitHub dosen).
2. **File `README.md`:** Mencantumkan Nama Mahasiswa, NIM, Judul Aplikasi, Deskripsi Aturan Bisnis, Cara Menjalankan Aplikasi, dan minimal **4 screenshot** tampilan layar aplikasi.
3. **File APK Release:** Dibangun menggunakan perintah `flutter build apk --release`.
4. **Video Demo:** Durasi **3 sampai 5 menit** yang mendemonstrasikan seluruh 5 fitur wajib (CRUD Hewan, Booking Slot, Validasi Slot Penuh, Catat Pemeriksaan & Vaksin, Perhitungan Otomatis Jadwal Vaksin Berikutnya, dan Daftar Janji Temu Hari Ini).