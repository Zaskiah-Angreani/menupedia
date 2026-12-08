# MenuPedia

Aplikasi mobile rekomendasi kuliner, pemesanan menu makanan, dan reservasi meja restoran di Kota Medan berbasis **Flutter**, **Firebase**, dan **Groq AI (Agent Nyamnyam)**.

Proyek ini disusun sebagai **Proyek Akhir / UAS Pemrograman Mobile** — Program Studi Ilmu Komputer, Fakultas Ilmu Komputer dan Teknologi Informasi, Universitas Sumatera Utara (Unit IKLC, Semester Ganjil T.A. 2026/2027).

---

## Informasi Kelompok

| Keterangan | Isi |
| :--- | :--- |
| **Nama Kelompok** | `[Kelompok Serbaguna]` |
| **Lab** | `[PM 4]` |


### Anggota Kelompok 

| No | Nama Lengkap | NIM |
| :---: | :--- | :--- | 
| 1 | `[Alya Defira]` | `[241401032]` | 
| 2 | `[Zaskiah Angreani]` | `[241401098]` | 
| 3 | `[Agnes Refaya]` | `[241401125]` | 
---

## Ringkasan Aplikasi

### 1. Tentang Aplikasi
**MenuPedia** adalah aplikasi pencarian dan pemesanan kuliner di Medan yang menghubungkan pelanggan dengan berbagai restoran lokal dalam satu platform terintegrasi—mulai dari melihat daftar menu & kisaran harga, berkonsultasi dengan asisten AI kuliner (**Agent Nyamnyam**), memesan makanan, hingga melakukan reservasi meja secara *real-time*.

### 2. Target Pengguna
1. **Pelanggan (`user`)**: Masyarakat atau wisatawan di Medan yang ingin mencari rekomendasi tempat makan, melihat menu beserta harganya, memesan makanan, dan membooking meja tanpa harus antre langsung.
2. **Admin Restoran (`admin_resto`)**: Pengelola restoran mitra yang perlu menerima/menolak pesanan dan reservasi masuk serta mengatur status ketersediaan tempat (*Full Booked* atau terbuka) secara *real-time*.
3. **Admin Utama (`admin`)**: Pengelola platform yang menambahkan restoran baru, memperbarui daftar menu beserta rentang harga otomatis, serta membuat akun `admin_resto` baru.

### 3. Masalah yang Diselesaikan
* Sulitnya mengetahui kisaran harga dan daftar menu secara akurat sebelum datang atau memesan tempat di restoran.
* Proses pesan makanan dan booking meja yang terpisah sehingga sering menimbulkan pencatatan ganda atau antrean tidak teratur.
* Pengguna membutuhkan rekomendasi kuliner cepat sesuai budget/kategori tanpa harus menelusuri banyak aplikasi, yang dijawab oleh asisten AI **Agent Nyamnyam**.
* Pihak restoran membutuhkan dashboard khusus untuk memantau antrean pesanan & reservasi (*FIFO*) serta langsung menutup reservasi ketika kapasitas meja penuh.

---

## Release Android (APK)

> Sesuai ketentuan UAS, versi **release Android (`app-release.apk`)** wajib disediakan (bukan mode debug).

* **GitHub Releases**: [Lihat Halaman Releases](https://github.com/Zaskiah-Angreani/menupedia/releases)
* **Link Google Drive**: [Link Google Drive ](https://drive.google.com/drive/folders/1anS7ORtTguSxNXNNMyMzj_Zso4dFSVXC?usp=sharing)

### Cara Instalasi APK di Perangkat Android
1. Unduh file `app-release.apk` dari halaman **GitHub Releases** (atau link Google Drive di atas).
2. Buka `app-release.apk` di perangkat Android, izinkan pemasangan dari sumber tidak dikenal (*Install unknown apps*) bila diminta, lalu tekan **Install**.

---

## Fitur Utama

### A. Pelanggan (`user`)
* **Onboarding & Autentikasi**: `WelcomeScreen` dengan slider foto restoran otomatis, **Create Account** (menyimpan nama, email `@gmail.com`, password, dan nomor HP opsional), **Login**, serta fitur **Lupa Password?** melalui email reset Firebase.
* **Dashboard Kuliner (`HomeScreen`)**: Header **MenuPedia** (custom font Google Fonts *Bitter*), pencarian nama restoran/kafe, filter kategori pill (`Semua`, `Nusantara`, `Western`, `Asian`, `Healthy`), banner slider restoran unggulan (`FeaturedRestaurantSlider`), dan daftar restoran *real-time* dari Cloud Firestore.
* **Agent Nyamnyam (AI Kuliner via Groq API)**: Menu chatbot khusus di pojok kanan atas untuk menanyakan rekomendasi restoran, menu, kisaran harga, dan ketersediaan tempat di MenuPedia (dilengkapi pembatasan ruang lingkup agar tetap fokus pada topik restoran, makanan, dan booking tempat).
* **Pesan Makanan & Reservasi Meja Terintegrasi**:
  * **Pesan Makanan Saja (`order`)** dengan rincian subtotal, pajak 10%, dan biaya layanan.
  * **Reservasi Meja Saja (`booking`)** dengan pemilihan tanggal, jam, jumlah tamu, dan catatan khusus.
  * **Gabungan Pesan Makanan + Reservasi Meja (`booking_order`)** dalam satu transaksi dan satu kode antrean (`MP-XX-XXXX` / `OD-XX-XXXX`).
* **Riwayat & Tiket Antrean**: Memantau status `Pending`, `Accepted`, atau `Rejected` (beserta alasan penolakan), melihat detail bukti antrean, serta mengedit atau membatalkan reservasi (mengikuti aturan H-1).
* **Profil Pengguna**: Melihat dan memperbarui data profil (`name`, `phone`, `city`) yang tersinkron ke Firestore.

### B. Admin Restoran (`admin_resto`)
* **Status Ketersediaan Real-Time**: Toggle **Menerima Reservasi** / **Full Booked** yang langsung memblokir reservasi baru di sisi pelanggan.
* **Manajemen Pesanan & Reservasi Masuk**: Menampilkan antrean masuk berdasarkan urutan FIFO lengkap dengan jenis transaksi (`Pesanan Makanan`, `Reservasi Meja`, atau `Reservasi + Pesanan`), daftar menu yang dipesan, total pembayaran, serta aksi **Terima** atau **Tolak** (dengan alasan penolakan).

### C. Admin Utama (`admin`)
* **Manajemen Restoran & Menu**: Menambah, mengedit, dan menghapus data restoran beserta daftar menunya.
* **Rentang Harga Otomatis**: Menghitung field `price` (contoh: `Rp5k - Rp45k`) secara otomatis dari harga terendah dan tertinggi daftar menu saat tambah atau edit restoran.
* **Pembuatan Akun `admin_resto` Otomatis**: Saat menambahkan restoran baru (misal `resto_11` bernama `Ayam Nusantara`), sistem otomatis membuat akun Firebase Auth + dokumen `users` dengan format email `ayamnusantara@menupedia.com` dan password `adminresto11` menggunakan secondary `FirebaseApp` tanpa mengeluarkan sesi admin utama.

---

## Teknologi & Dependensi

| Komponen | Teknologi / Package |
| :--- | :--- |
| **Framework & Bahasa** | Flutter & Dart SDK `^3.13.2` |
| **Backend & Database** | Firebase (`firebase_core`, `firebase_auth`, `cloud_firestore`) |
| **AI Chatbot** | Groq API (`openai/gpt-oss-120b`) via `http` & `flutter_dotenv` |
| **Tipografi** | `google_fonts` (`Bitter`) & `Poppins` |
| **Target Minimum / SDK Android** | Konfigurasi Gradle AGP `9.1.0`, `compileSdk = 36` |

---

## Struktur Proyek

```text
menupedia/
├── android/                        # Konfigurasi native Android, Gradle & AndroidManifest.xml
├── assets/
│   └── images/                     # Aset foto restoran lokal (10 restoran)
├── lib/
│   ├── main.dart                   # Entry point, inisialisasi dotenv & Firebase
│   ├── firebase_options.dart       # Konfigurasi FlutterFire (Android, iOS, Web, Desktop)
│   ├── models/
│   │   ├── restaurant_store.dart   # Data awal restoran & typedef map
│   │   └── user_data.dart          # State data profil user aktif
│   ├── services/
│   │   ├── auth_service.dart       # Firebase Auth, profil Firestore, pembuat akun admin_resto
│   │   ├── firestore_service.dart  # CRUD restoran, kalkulasi range harga & stream reservasi
│   │   └── groq_chat_service.dart  # Integrasi Groq Chat Completions + guardrail & sanitasi teks
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── welcome_screen.dart
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── home_screen.dart
│   │   ├── agent_nyamnyam_screen.dart
│   │   ├── detail_restaurant_screen.dart
│   │   ├── reservation_form_screen.dart
│   │   ├── reservation_history_screen.dart
│   │   ├── profile_screen.dart
│   │   ├── edit_profile_screen.dart
│   │   ├── admin_screen.dart
│   │   └── admin_resto_dashboard_screen.dart
│   └── widgets/
│       ├── app_text_styles.dart
│       ├── auth_backdrop.dart
│       ├── custom_text_field.dart
│       ├── featured_restaurant_slider.dart
│       ├── primary_button.dart
│       ├── reservation_card.dart
│       ├── restaurant_card.dart
│       └── status_badge.dart
└── test/                           # Unit & widget tests (auth, home dashboard, admin helpers, AI chat)
```
---

## Pengujian & Verifikasi Kode

Proyek ini dilengkapi static analysis dan automated tests untuk helper admin resto, widget dashboard, layar autentikasi, serta layanan chatbot Agent Nyamnyam (menggunakan `MockClient`):

```bash
flutter analyze
flutter test test/admin_resto_helpers_test.dart test/agent_nyamnyam_test.dart test/auth_screens_test.dart test/home_dashboard_test.dart
```

---

## Kendala & Keputusan Teknis

1. **Pencegahan Sesi Admin Utama Ter-logout Saat Membuat Akun `admin_resto`**:
   Memanggil `FirebaseAuth.instance.createUserWithEmailAndPassword` secara langsung di client akan mengganti `currentUser` ke akun baru. Sebagai solusinya, `AuthService.createAdminRestoAccount` menginisialisasi instance `FirebaseApp` sekunder sementara sehingga akun `admin_resto` dapat dibuat langsung di Firebase tanpa memerlukan backend terpisah / Cloud Functions dan tanpa mengganggu sesi admin utama.
2. **Keamanan API Key Groq di Sisi Client**:
   `GROQ_API_KEY` dipisahkan ke file `.env` dan diblokir dari Git melalui `.gitignore` agar kredensial tidak bocor di repository publik.
3. **Pembatasan Ruang Lingkup & Format Balasan Agent Nyamnyam**:
   Model LLM pada Groq cenderung menjawab topik umum dan mengeluarkan format Markdown (`**...**`). Hal ini ditangani dengan *system prompt guardrail* ketat (`temperature: 0.2`) khusus kuliner/reservasi MenuPedia serta fungsi `sanitizeReply` untuk membersihkan tanda bintang agar tampilan chat tetap rapi.
4. **Penyatuan Transaksi Pesan Makanan & Booking Meja**:
   Penyimpanan transaksi ke Firestore dipusatkan pada `DetailRestaurantScreen._saveTransaction`, sedangkan `ReservationFormScreen` hanya mengembalikan data formulir untuk mencegah riwayat tercatat ganda saat pengguna memesan menu sekaligus booking meja.
