# Automated E2E Testing Flow (`test.md`)

## Aplikasi Janji Temu Klinik Hewan (Administrator Role)

Dokumen ini berisi urutan skenario pengujian otomatis (*End-to-End Test Cases*) dengan kode pengenal **`T1` hingga `T15`**. Setiap langkah dirancang berurutan (*stateful*) agar *Testing Agent* dapat menjalankan seluruh alur aplikasi mulai dari kondisi database kosong, operasi CRUD, validasi form, aturan slot waktu, kalkulasi vaksin, hingga uji persistensi data setelah aplikasi ditutup.

---

## Prasyarat Eksekusi Agent (*Pre-Conditions*)

* **Target Perangkat:** Android Emulator / Physical Device terhubung.
* **Status Awal Aplikasi:** Aplikasi terinstal dan dijalankan dalam keadaan penyimpanan lokal bersih (*fresh install / clear storage*) untuk menguji tampilan *Empty State* di awal.
* **Referensi Elemen UI:** Menggunakan gaya *Neumorphism* hijau dengan 3 tab pada *Floating Bottom Navigation Bar*: `Beranda`, `Booking`, dan `Pasien`.

---

## Skenario Pengujian Berurutan (`T1` – `T15`)

### Tahap 1: Validasi Kondisi Awal (*Empty State* & Navigasi)

* **`T1` — Verifikasi Layar Beranda Awal (*Empty State*)**
  * **Aksi Agent:** Buka aplikasi untuk pertama kali dan amati layar utama (`Beranda`).
  * **Ekspektasi:**
    * Tampil ringkasan **"Janji Hari Ini"** bernilai `0`.
    * Tampil ringkasan **"Slot Tersedia"** bernilai `18`.
    * Bagian daftar janji temu hari ini menampilkan tampilan *Empty State* (pesan bahwa belum ada jadwal hari ini).
    * *Floating Bottom Navigation Bar* terlihat melayang di bagian bawah dengan tab `Beranda` aktif.

* **`T2` — Navigasi ke Tab Pasien & Verifikasi *Empty State***
  * **Aksi Agent:** Ketuk ikon/tab **`Pasien`** pada *Floating Navigation Bar*.
  * **Ekspektasi:**
    * Berpindah ke layar daftar pemilik & hewan.
    * Tampil komponen *Empty State* karena belum ada data hewan yang terdaftar.
    * Tombol tambah data pasien/hewan terlihat jelas.

---

### Tahap 2: Manajemen Data Pemilik & Hewan (CRUD & Validasi Form)

* **`T3` — Validasi Form Input Kosong (*Negative Test*)**
  * **Aksi Agent:**
    1. Ketuk tombol **Tambah Hewan/Pasien**.
    2. Biarkan seluruh kolom (Nama Pemilik, No. Telepon, Nama Hewan, Jenis Hewan, Tanggal Lahir) dalam keadaan kosong.
    3. Ketuk tombol **Simpan**.
  * **Ekspektasi:**
    * Data **tidak** tersimpan dan layar tetap berada di halaman form.
    * Muncul pesan error validasi yang jelas pada setiap kolom wajib yang kosong.

* **`T4` — Tambah Data Pemilik & Hewan Pertama (`Create`)**
  * **Aksi Agent:**
    1. Isi Nama Pemilik: `"Budi Santoso"`.
    2. Isi No. Telepon: `"081234567890"`.
    3. Isi Nama Hewan: `"Mochi"`.
    4. Pilih Jenis Hewan: `"Kucing"`.
    5. Pilih Tanggal Lahir: `"10 Januari 2025"`.
    6. Ketuk tombol **Simpan**.
  * **Ekspektasi:**
    * Kembali ke layar daftar `Pasien`.
    * Kartu data `"Mochi"` (Jenis: Kucing, Pemilik: Budi Santoso) tampil pada daftar.

* **`T5` — Tambah Data Pemilik & Hewan Kedua (`Create` untuk Uji Konflik Slot)**
  * **Aksi Agent:**
    1. Ketuk tombol **Tambah Hewan/Pasien**.
    2. Isi Nama Pemilik: `"Siti Aminah"`, No. Telepon: `"089876543210"`, Nama Hewan: `"Bruno"`, Jenis: `"Anjing"`, Tanggal Lahir: `"15 Mei 2024"`.
    3. Ketuk tombol **Simpan**.
  * **Ekspektasi:**
    * Daftar `Pasien` kini menampilkan 2 entitas: `"Mochi"` dan `"Bruno"`.

* **`T6` — Ubah Data Hewan (`Update`)**
  * **Aksi Agent:**
    1. Pilih opsi **Edit** pada data `"Bruno"`.
    2. Ubah Nama Hewan menjadi `"Bruno Junior"`.
    3. Ketuk tombol **Simpan**.
  * **Ekspektasi:**
    * Nama pada daftar `Pasien` berubah menjadi `"Bruno Junior"`.

---

### Tahap 3: Pemesanan Janji Temu & Aturan Slot Waktu (18 Slot)

* **`T7` — Verifikasi Jumlah Slot Harian (18 Slot: `09:00` – `14:40`)**
  * **Aksi Agent:**
    1. Ketuk tab **`Booking`** pada *Floating Navigation Bar*.
    2. Pastikan tanggal terpilih adalah **Hari Ini**.
    3. Hitung seluruh elemen pilihan slot waktu yang ditampilkan pada layar.
  * **Ekspektasi:**
    * Terdapat tepat **18 slot waktu** berurutan dengan interval 20 menit, dimulai dari `09:00`, `09:20`, `09:40`, hingga slot terakhir `14:40`.
    * Seluruh 18 slot berstatus tersedia (*enabled*).

* **`T8` — Pemesanan Janji Temu Pertama Hari Ini (`09:20`)**
  * **Aksi Agent:**
    1. Pilih Tanggal: **Hari Ini**.
    2. Pilih Pasien/Hewan: `"Mochi"`.
    3. Ketuk slot waktu **`09:20`**.
    4. Isi Keluhan: `"Vaksinasi dasar dosis pertama"`.
    5. Ketuk tombol **Konfirmasi / Simpan Janji Temu**.
  * **Ekspektasi:**
    * Pemesanan berhasil disimpan.
    * Kembali atau arahkan ke tab `Beranda`: angka **"Janji Hari Ini"** berubah menjadi `1`, **"Slot Tersedia"** berkurang menjadi `17`, dan jadwal `"Mochi"` pukul `09:20` tampil pada daftar janji temu hari ini.

* **`T9` — Validasi Slot Terkunci / Anti Double-Booking (*Business Rule Test*)**
  * **Aksi Agent:**
    1. Buka kembali tab **`Booking`**.
    2. Pastikan tanggal terpilih masih **Hari Ini**.
    3. Amati dan coba ketuk slot waktu **`09:20`**.
  * **Ekspektasi:**
    * Slot **`09:20`** memiliki tampilan terkunci (*disabled* / warna pudar / ikon gembok) dan **tidak dapat dipilih**.
    * Slot lain seperti `09:00` atau `09:40` tetap dapat dipilih.

* **`T10` — Pemesanan Janji Temu Kedua pada Slot Berbeda (`10:00`)**
  * **Aksi Agent:**
    1. Pada tanggal **Hari Ini**, pilih Pasien: `"Bruno Junior"`.
    2. Pilih slot waktu **`10:00`**.
    3. Isi Keluhan: `"Pemeriksaan kulit"`.
    4. Ketuk tombol **Simpan**.
  * **Ekspektasi:**
    * Layar `Beranda` menampilkan 2 jadwal hari ini secara berurutan: `09:20` (`Mochi`) diikuti `10:00` (`Bruno Junior`). Sisa slot tersedia menjadi `16`.

---

### Tahap 4: Catatan Pemeriksaan & Kalkulasi Jadwal Vaksin Otomatis

* **`T11` — Input Vaksin Dosis 1 & Verifikasi Jadwal Dosis 2 (+21 Hari)**
  * **Aksi Agent:**
    1. Buka tab **`Pasien`**, lalu ketuk kartu **`Mochi`** untuk masuk ke halaman **Detail Hewan**.
    2. Ketuk tombol **Tambah Catatan Pemeriksaan / Vaksin**.
    3. Isi Diagnosa/Catatan: `"Kondisi sehat, suhu normal"`.
    4. Pilih Jenis Vaksin: **`Dosis 1`**.
    5. Atur Tanggal Pemberian Vaksin Aktual: **`1 Februari 2027`**.
    6. Ketuk tombol **Simpan**.
  * **Ekspektasi:**
    * Riwayat pemeriksaan & vaksin Dosis 1 (`1 Februari 2027`) muncul di daftar riwayat `Mochi`.
    * Kartu **Jadwal Vaksin Berikutnya** otomatis menampilkan: **`Dosis 2 — 22 Februari 2027`** (tepat +21 hari).

* **`T12` — Input Vaksin Dosis 2 & Verifikasi Jadwal Dosis 3 (+21 Hari)**
  * **Aksi Agent:**
    1. Masih di halaman Detail Hewan **`Mochi`**, ketuk **Tambah Catatan Pemeriksaan / Vaksin**.
    2. Isi Diagnosa/Catatan: `"Vaksin lanjutan kedua"`.
    3. Pilih Jenis Vaksin: **`Dosis 2`**.
    4. Atur Tanggal Pemberian Vaksin Aktual: **`22 Februari 2027`**.
    5. Ketuk tombol **Simpan**.
  * **Ekspektasi:**
    * Kartu **Jadwal Vaksin Berikutnya** otomatis diperbarui menjadi: **`Dosis 3 — 15 Maret 2027`** (tepat +21 hari dari 22 Februari 2027).

* **`T13` — Input Vaksin Dosis 3 & Verifikasi Jadwal Booster Tahunan (+365 Hari)**
  * **Aksi Agent:**
    1. Masih di halaman Detail Hewan **`Mochi`**, ketuk **Tambah Catatan Pemeriksaan / Vaksin**.
    2. Isi Diagnosa/Catatan: `"Vaksin dasar lengkap"`.
    3. Pilih Jenis Vaksin: **`Dosis 3`**.
    4. Atur Tanggal Pemberian Vaksin Aktual: **`15 Maret 2027`**.
    5. Ketuk tombol **Simpan**.
  * **Ekspektasi:**
    * Kartu **Jadwal Vaksin Berikutnya** otomatis diperbarui menjadi: **`Booster Tahunan — 14 Maret 2028`** (tepat +365 hari dari 15 Maret 2027, memperhitungkan Februari 2028 kabisat).

---

### Tahap 5: Uji Persistensi Data & Penghapusan (`Delete`)

* **`T14` — Uji Persistensi Data (*App Restart Test*)**
  * **Aksi Agent:**
    1. Tutup paksa (*force close / kill process*) aplikasi dari sistem Android.
    2. Buka kembali aplikasi dari *launcher*.
    3. Periksa tab `Beranda`, tab `Pasien`, dan halaman Detail `Mochi`.
  * **Ekspektasi:**
    * Seluruh data tidak hilang: 2 janji temu hari ini (`09:20` dan `10:00`), 2 data hewan (`Mochi` dan `Bruno Junior`), serta jadwal vaksin berikutnya (`14 Maret 2028`) tetap tersimpan utuh di perangkat.

* **`T15` — Hapus Data Hewan (`Delete`)**
  * **Aksi Agent:**
    1. Buka tab **`Pasien`**.
    2. Ketuk tombol **Hapus** pada data `"Bruno Junior"` dan konfirmasi penghapusan (jika ada dialog konfirmasi).
  * **Ekspektasi:**
    * Data `"Bruno Junior"` terhapus dari daftar `Pasien`.
    * Hanya data `"Mochi"` yang tersisa di daftar.