# UI/UX Design Specification (`desain.md`)

## Aplikasi Janji Temu Klinik Hewan (PetCare Clinic)

## 1. Konsep & Gaya Visual (*Design Philosophy*)

Aplikasi ini mengusung gaya desain **Neumorphism (Soft UI)** modern yang dipadukan dengan elemen navigasi **iOS-style Floating Pill Navigation**.

* **Kesan Visual:** Bersih, menenangkan (*calming*), ramah hewan (*pet-friendly*), dan modern.

* **Prinsip Neumorphism:** Elemen kartu dan tombol tampak menyatu dengan latar belakang (menggunakan warna dasar yang sama) dan dibentuk secara visual menggunakan permainan dua arah bayangan (*highlight* terang di kiri-atas dan *drop shadow* lembut di kanan-bawah).

* **Prinsip Ergonomi (*Usability*):** Kontras teks tetap dijaga tinggi agar informasi jadwal janji temu, status slot waktu, dan tanggal vaksinasi mudah dibaca secara sekilas oleh staf klinik maupun dokter hewan.

## 2. Sistem Warna (*Color Palette*)

| Nama Token | Kode Hex | Peran & Penggunaan | 
| ----- | ----- | ----- | 
| **`bgMain` (Soft Sage Mint)** | `#E8EFEA` | Warna latar belakang utama (*Scaffold*) dan permukaan dasar kartu (*Neumorphic Surface*). | 
| **`surfacePressed` (Muted Sage)** | `#DFE7E2` | Warna permukaan untuk elemen cekung (*inset/pressed*), seperti kolom input teks dan slot waktu yang terkunci. | 
| **`primaryGreen` (Clinic Emerald)** | `#2E7D5B` | Warna identitas utama. Digunakan untuk tombol aksi utama (CTA), ikon tab aktif, indikator tanggal terpilih, dan highlight angka penting. | 
| **`secondaryMint` (Soft Leaf)** | `#52B788` | Warna hijau pendukung untuk gradasi halus, ikon kategori hewan, dan status vaksinasi aman/selesai. | 
| **`accentTerracotta` (Warm Coral)** | `#E07A5F` | Warna kontras komplementer untuk hijau. Digunakan khusus untuk peringatan vaksin jatuh tempo (*overdue/upcoming*), badge penting, dan tombol hapus. | 
| **`textPrimary` (Dark Forest Slate)** | `#1E2923` | Warna teks judul dan isi utama (pengganti hitam pekat agar nyaman di mata). | 
| **`textSecondary` (Muted Grey-Green)** | `#64746B` | Warna subjudul, keterangan waktu, dan label form. | 
| **`shadowLight` (Pure White)** | `#FFFFFF` | Bayangan cahaya di sisi kiri-atas (`offset: (-5, -5)`) untuk efek timbul (*extruded*). | 
| **`shadowDark` (Cool Sage Shadow)** | `#C5D1C9` | Bayangan gelap di sisi kanan-bawah (`offset: (5, 5)`) untuk menciptakan kedalaman dimensi. | 

## 3. Tipografi (*Typography*)

Menggunakan jenis huruf *sans-serif* yang membulat (*geometric/humanist*) seperti **Plus Jakarta Sans** atau **Poppins** (via `google_fonts`).

* **Page Title (H1):** `22sp`, *Bold* (`FontWeight.w700`), warna `textPrimary` (`#1E2923`).

* **Section Header (H2):** `16sp`, *SemiBold* (`FontWeight.w600`), warna `textPrimary` (`#1E2923`).

* **Card Title / Nama Hewan:** `15sp`, *SemiBold* (`FontWeight.w600`), warna `textPrimary` (`#1E2923`).

* **Body Text / Keterangan:** `13sp`, *Regular* (`FontWeight.w400`), warna `textSecondary` (`#64746B`).

* **Slot Time Label / Badge:** `12sp`, *SemiBold* (`FontWeight.w600`), huruf kapital/angka tabular.

## 4. Komponen UI Utama (*Component Guidelines*)

### 4.1. Kartu Neumorphic (*Extruded Card*)

Digunakan untuk menampilkan kartu ringkasan beranda, daftar pasien, dan kartu jadwal janji temu.

* **Warna Latar:** `#E8EFEA` (sama persis dengan `Scaffold.backgroundColor`).

* **Sudut Membulat (*Border Radius*):** `20px`.

* **Tanpa Garis Tepi:** `Border.none` (kedalaman murni dari bayangan).

* **Konfigurasi Bayangan:**

  * Shadow 1: `color: #FFFFFF`, `offset: Offset(-5, -5)`, `blurRadius: 10`

  * Shadow 2: `color: #C5D1C9`, `offset: Offset(5, 5)`, `blurRadius: 10`

### 4.2. Input Form & Kolom Pencarian (*Concave / Inset Field*)

Digunakan pada formulir pendaftaran hewan, input keluhan booking, dan *search bar*.

* **Warna Latar:** `#DFE7E2`.

* **Sudut Membulat:** `16px`.

* **Border:** `1px solid #D1DDD5` dengan *inner shadow* halus di bagian atas-kiri untuk memberikan efek cekung ke dalam.

* **Validasi Error:** Jika input kosong/tidak valid, border berubah menjadi `#E07A5F` (*Warm Coral*) dengan pesan error `12sp` di bawah field.

### 4.3. Grid Slot Waktu Pemesanan (18 Slot: `09:00` – `14:40`)

Ditampilkan dalam tata letak *Grid* 3 kolom $\times$ 6 baris dengan jarak antar item `12px`. Memiliki 3 status visual yang jelas:

1. **Tersedia (*Available*):** Kartu timbul warna `#E8EFEA`, teks hijau `#2E7D5B`.

2. **Dipilih (*Selected*):** Kartu hijau solid `#2E7D5B` dengan bayangan hijau lembut (`#2E7D5B` opacity 30%), teks putih `#FFFFFF`.

3. **Terkunci / Sudah Dipesan (*Booked/Disabled*):** Kartu cekung warna `#DFE7E2`, teks pudar `#94A39B` disertai ikon gembok kecil (`Icons.lock_outline`, ukuran `12px`). Tidak merespons sentuhan.

### 4.4. Kartu Highlight Vaksin Berikutnya

Ditempatkan di bagian atas halaman Detail Hewan dan Beranda:

* **Status Aman (Masih Lama):** Aksen strip vertikal di sisi kiri berwarna `#52B788` dengan ikon perisai/vaksin hijau.

* **Status Segera / Jatuh Tempo ($\le 7$ hari):** Aksen strip vertikal berwarna `#E07A5F` (*Warm Coral*) dengan badge bertuliskan *"Jadwal Vaksin Terdekat"*.

## 5. Navigasi Bawah Melayang (*iPhone-Style Floating Navigation Bar*)

Navigasi utama menggunakan konsep **Floating Pill Bar** yang melayang di atas konten layar (`Scaffold(extendBody: true)`).

* **Struktur Navigasi (`go_router` StatefulShellRoute):**

  1. **Tab 1 — Beranda (`/`)**: Ikon `Icons.home_rounded` (Janji temu hari ini & pengingat vaksin).

  2. **Tab 2 — Booking (`/booking`)**: Ikon `Icons.calendar_month_rounded` (Pemesanan slot waktu janji temu).

  3. **Tab 3 — Pasien (`/pets`)**: Ikon `Icons.pets_rounded` (Daftar pemilik, hewan, & rekam medis).

* **Spesifikasi Visual Kapsul Navigasi:**

  * **Margin dari tepi layar:** `Left: 28px`, `Right: 28px`, `Bottom: 16px` (di dalam `SafeArea`).

  * **Bentuk:** Kapsul penuh (`BorderRadius.circular(35)`).

  * **Latar & Efek Kaca:** Warna `#E8EFEA` dengan transparansi `92%` (`withValues(alpha: 0.92)`), dipadukan dengan border tipis putih semi-transparan (`1.5px`) di sekeliling kapsul untuk meniru pantulan tepi layar kaca iPhone.

  * **Animasi Tab Aktif:** Menggunakan `AnimatedContainer` (`250ms`, `Curves.easeOutCubic`). Saat tab dipilih, latar ikon melebar menjadi kapsul kecil berwarna `#2E7D5B` dan memunculkan label teks putih di samping ikon.

* **Catatan Tata Letak Layar:** Karena navigasi melayang di atas layar, setiap halaman yang memiliki daftar (*ListView* / *SingleChildScrollView*) wajib diberi `padding: EdgeInsets.only(bottom: 100)` agar item paling bawah tidak tertutup oleh bilah navigasi melayang.

## 6. Tata Letak Per Halaman (*Wireframe Description*)

1. **Halaman Beranda (`HomeScreen`)**

   * *Top Bar:* Judul klinik ("PetCare Clinic") + Tanggal hari ini di kiri, tombol pintasan tambah pasien di kanan.

   * *Hero Summary Card:* Dua kartu neumorphic berdampingan menampilkan jumlah **"Janji Hari Ini"** (angka hijau besar) dan **"Slot Tersedia"** (sisa dari 18 slot).

   * *Section 1:* Daftar horizontal pengingat vaksin terdekat dengan aksen *Warm Coral*.

   * *Section 2:* Daftar vertikal janji temu hari ini (menampilkan kapsul jam di kiri, detail hewan & pemilik di tengah, tombol detail di kanan).

2. **Halaman Booking (`BookingScreen`)**

   * *Step 1:* Kartu pemilih tanggal (*Horizontal Date Strip* atau *Date Picker*).

   * *Step 2:* Dropdown pemilih pasien (hewan terdaftar).

   * *Step 3:* *Grid* 18 slot waktu (`09:00` - `14:40`) dengan indikator warna status.

   * *Step 4:* Input keluhan dan tombol besar hijau (`#2E7D5B`) bertuliskan **"Konfirmasi Janji Temu"**.

3. **Halaman Daftar Pasien (`PetListScreen`)**

   * *Top Area:* Kolom pencarian neumorphic cekung + Tombol bulat timbul untuk menambah hewan baru.

   * *Body:* Kartu daftar hewan dengan avatar ikon jenis hewan (kucing/anjing), nama hewan, nama pemilik, dan indikator tanggal vaksin berikutnya.

4. **Halaman Detail Hewan & Rekam Medis (`PetDetailScreen`)**

   * *Header:* Tombol kembali neumorphic bulat di kiri atas.

   * *Profile Card:* Info lengkap hewan (Jenis, Umur otomatis, Pemilik, No. HP).

   * *Next Vaccine Banner:* Kartu informasi jadwal dosis berikutnya (`+21 hari` atau `+365 hari`).

   * *Timeline Riwayat:* Daftar vertikal pemeriksaan dokter dan riwayat dosis vaksin yang telah diberikan, dilengkapi tombol tambah catatan medis.