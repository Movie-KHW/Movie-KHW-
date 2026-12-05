# KHW Movie — Horror Stories & Movie Discovery

> Proyek Ujian Akhir Semester mata kuliah Pemrograman Multi Platform — Kelas TA5J, Program Studi Teknologi Informasi, Institut Sains dan Bisnis Atma Luhur. Dosen pengampu: Rezky Yuranda, M.Kom.

## Tentang Proyek

**KHW Movie** adalah aplikasi mobile yang menggabungkan komunitas cerita horor dengan sarana untuk menemukan film horor. Proyek ini mengembangkan aplikasi UTS yang sudah ada: fitur cerita, peninjauan admin, katalog film, dan favorit tetap menjadi bagian dari satu aplikasi.

Aplikasi ditujukan untuk pengguna yang ingin membaca atau membagikan cerita horor, sekaligus mencari inspirasi tontonan. Cerita kiriman melewati peninjauan admin sebelum dapat dibaca oleh komunitas. Sementara itu, katalog film membantu pengguna menemukan judul berdasarkan pencarian dan melihat informasi film dalam satu tempat.

## Tujuan dan Fitur Utama

- **Membangun komunitas cerita:** pengguna dapat membaca cerita yang telah diterbitkan dan mengirimkan cerita mereka sendiri.
- **Menjaga kualitas publikasi:** admin meninjau cerita kiriman sebelum cerita tersebut tersedia bagi pembaca.
- **Mendukung penemuan film:** pengguna dapat menjelajahi katalog film horor, mencari judul, dan membuka informasi film seperti sinopsis, rating, dan tahun rilis.
- **Menyimpan pilihan pribadi:** pengguna dapat menambahkan film ke daftar favorit dan mengelola kembali daftar tersebut.
- **Menyediakan pengalaman akun:** pengguna dapat mendaftar, masuk, melihat profil, dan keluar dari aplikasi.

## Peran Pengguna

### Pengguna

Pengguna dapat membaca cerita yang sudah diterbitkan, mengirim cerita baru, memantau status kirimannya, menjelajahi dan mencari film, membuka detail film, serta menyimpan film yang disukai ke daftar favorit.

### Admin

Admin memiliki akses untuk meninjau cerita yang menunggu keputusan. Admin dapat menyetujui cerita agar diterbitkan atau menolaknya dengan catatan, sehingga penulis mengetahui hasil peninjauan.

## Anggota dan Pembagian Tugas

| No. | Nama | NIM | Tanggung Jawab |
|:---:|:---|:---:|:---|
| 1 | Melani Astuti | 2411500036 | Autentikasi, sesi akun, profil, dan alur navigasi pengguna |
| 2 | Duwi Galu Gandimi | 2411500010 | Fitur cerita horor dan pengelolaan data cerita |
| 3 | Fathurrahman Safari Lubis | 2411500025 | Katalog, pencarian, detail film, dan daftar film favorit |
| 4 | Hanin Fadhilah | 2411500033 | Moderasi admin, integrasi antarfitur, dan keamanan aplikasi |

## Alur Penggunaan Sistem

1. **Memulai dan masuk akun** — Pengguna membuka aplikasi, lalu masuk dengan akun yang sudah dimiliki atau mendaftar akun baru. Setelah autentikasi berhasil, pengguna menuju halaman utama untuk memilih fitur.
2. **Membaca cerita komunitas** — Dari halaman cerita, pengguna menjelajahi daftar cerita yang telah diterbitkan. Pengguna dapat membuka sebuah cerita untuk membaca isi dan informasi pendukungnya.
3. **Mengirim cerita** — Pengguna mengisi judul, kategori, lokasi kejadian (opsional), dan isi cerita horor. Setelah dikirim, cerita masuk ke tahap peninjauan dan belum ditampilkan sebagai cerita terbit. Penulis dapat melihat perkembangan status ceritanya melalui bagian cerita milik pengguna.
4. **Memoderasi kiriman** — Admin membuka daftar kiriman yang menunggu peninjauan, membaca isi cerita, lalu memilih untuk menyetujui atau menolak. Cerita yang disetujui menjadi tersedia bagi pembaca; cerita yang ditolak disertai catatan peninjauan.
5. **Menjelajahi film** — Pengguna berpindah ke katalog film, menelusuri pilihan yang tersedia, atau mencari judul tertentu. Dengan memilih poster atau kartu film, pengguna membuka halaman detail untuk melihat informasi film lebih lengkap.
6. **Mengelola film favorit** — Pengguna menyimpan film pilihan ke daftar favorit dari katalog atau halaman detail. Daftar favorit dapat dibuka kembali untuk melihat film tersimpan atau menghapus film yang tidak lagi diinginkan.
7. **Mengelola akun dan mengakhiri sesi** — Pengguna dapat membuka profil untuk melihat informasi akun, memeriksa informasi perangkat (baterai & uji getar via Platform Channel), kemudian keluar dari aplikasi setelah selesai.

## Screenshot Aplikasi

### Versi Browser

| Layar Login & Registrasi | Beranda | Cerita Horor | Input Cerita | Katalog & Detail Film | Profil | Moderasi Admin |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| ![Login](docs/screenshots/browser/login.png) | ![Beranda](docs/screenshots/browser/stories.png) | ![Cerita](docs/screenshots/browser/stories.png) | ![Input](docs/screenshots/browser/input_cerita.png) | ![Film](docs/screenshots/browser/movies.png) | ![Profil](docs/screenshots/browser/profile.png) | ![Moderasi](docs/screenshots/browser/moderation.png) |

### Versi HP

| Layar Login & Registrasi | Beranda | Cerita Horor | Input Cerita | Katalog & Detail Film | Profil | Moderasi Admin |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| ![Login](docs/screenshots/hp/login.png) | ![Beranda](docs/screenshots/hp/stories.png) | ![Cerita](docs/screenshots/hp/stories.png) | ![Input](docs/screenshots/hp/input_cerita.png) | ![Film](docs/screenshots/hp/movies.png) | ![Profil](docs/screenshots/hp/profile.png) | ![Moderasi](docs/screenshots/hp/moderation.png) |

## Cara Menjalankan Aplikasi

### Prasyarat
- Flutter SDK (`^3.11.0`) & Dart SDK
- Akun & CLI Firebase / FlutterFire (`firebase-tools` dan `flutterfire_cli`)
- Android SDK / emulator atau perangkat fisik Android

### Langkah Instalasi & Konfigurasi Firebase
1. **Clone repositori dan masuk ke direktori proyek:**
   ```bash
   git clone https://github.com/Movie-KHW/Movie-KHW-.git
   cd Movie-KHW-
   ```
2. **Instal seluruh dependensi Flutter:**
   ```bash
   flutter pub get
   ```
3. **Konfigurasi Firebase dengan `flutterfire configure`:**
   Masuk ke akun Firebase yang memiliki proyek `khwmovie-8f74c` (atau proyek Firebase Anda sendiri), lalu jalankan:
   ```bash
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure --project=khwmovie-8f74c --platforms=android
   ```
   Perintah ini akan menghasilkan/memperbarui `lib/firebase_options.dart` dan `android/app/google-services.json` agar sesuai dengan `applicationId` proyek (`com.ta5j.khwmovie`).
4. **Pastikan aturan keamanan Firestore & Storage aktif:**
   Salin/deploy isi file `firestore.rules` dan `storage.rules` pada Firebase Console (**Firestore Database → Rules** dan **Storage → Rules**).
5. **Generate ikon launcher (opsional jika mengganti ikon):**
   ```bash
   dart run flutter_launcher_icons
   ```
6. **Jalankan aplikasi:**
   ```bash
   flutter run
   ```

### Pengujian, Analisis Kode, dan Build APK Release
```bash
# Analisis statis kode Dart
flutter analyze

# Menjalankan seluruh unit test dan widget test
flutter test

# Membangun APK release (konfigurasikan android/key.properties terlebih dahulu untuk signing rilis)
flutter build apk --release
```

## Video Demo Aplikasi

- **Link Video Demo & Presentasi:** `[Isi tautan YouTube / Google Drive video presentasi kelompok di sini]`
