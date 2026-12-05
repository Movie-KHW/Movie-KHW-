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

### Versi Browser — Role User

<table>
  <tr>
    <th align="center">Login</th>
    <th align="center">Register</th>
    <th align="center">Beranda</th>
    <th align="center">Cerita</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/browser/user/login.png" alt="Login Browser User" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/user/register.png" alt="Register Browser User" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/user/beranda.png" alt="Beranda Browser User" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/user/cerita.png" alt="Cerita Browser User" width="170" /></td>
  </tr>
  <tr>
    <th align="center">Input Cerita</th>
    <th align="center">Cerita Saya</th>
    <th align="center">Katalog Film</th>
    <th align="center">Detail Film</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/browser/user/input_cerita.png" alt="Input Cerita Browser User" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/user/cerita_saya.png" alt="Cerita Saya Browser User" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/user/film.png" alt="Katalog Film Browser User" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/user/detail_film.png" alt="Detail Film Browser User" width="170" /></td>
  </tr>
  <tr>
    <th align="center">Favorit</th>
    <th align="center">Profil</th>
    <th></th>
    <th></th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/browser/user/favorit_film.png" alt="Favorit Browser User" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/user/profile.png" alt="Profil Browser User" width="170" /></td>
    <td></td>
    <td></td>
  </tr>
</table>

### Versi Browser — Role Admin

<table>
  <tr>
    <th align="center">Login</th>
    <th align="center">Cerita</th>
    <th align="center">Input Cerita</th>
    <th align="center">Cerita Saya</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/browser/admin/login.png" alt="Login Browser Admin" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/admin/cerita.png" alt="Cerita Browser Admin" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/admin/input_cerita.png" alt="Input Cerita Browser Admin" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/admin/cerita_saya.png" alt="Cerita Saya Browser Admin" width="170" /></td>
  </tr>
  <tr>
    <th align="center">Katalog Film</th>
    <th align="center">Detail Film</th>
    <th align="center">Favorit</th>
    <th align="center">Profil</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/browser/admin/film.png" alt="Katalog Film Browser Admin" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/admin/detail_film.png" alt="Detail Film Browser Admin" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/admin/favorit_film.png" alt="Favorit Browser Admin" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/admin/profile.png" alt="Profil Browser Admin" width="170" /></td>
  </tr>
  <tr>
    <th align="center">Moderasi</th>
    <th align="center">Setujui Cerita</th>
    <th align="center">Tolak Cerita</th>
    <th align="center">Daftar Disetujui</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/browser/admin/moderasi.png" alt="Moderasi Browser Admin" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/admin/setuju.png" alt="Setujui Cerita Browser Admin" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/admin/tolak.png" alt="Tolak Cerita Browser Admin" width="170" /></td>
    <td align="center"><img src="docs/screenshots/browser/admin/daftar_setuju.png" alt="Daftar Disetujui Browser Admin" width="170" /></td>
  </tr>
  <tr>
    <th align="center">Daftar Ditolak</th>
    <th></th>
    <th></th>
    <th></th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/browser/admin/daftar_tolak.png" alt="Daftar Ditolak Browser Admin" width="170" /></td>
    <td></td>
    <td></td>
    <td></td>
  </tr>
</table>

### Versi HP — Role User

<table>
  <tr>
    <th align="center">Login</th>
    <th align="center">Register</th>
    <th align="center">Beranda</th>
    <th align="center">Cerita</th>
    <th align="center">Input Cerita</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/hp/user/login.png" alt="Login HP User" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/user/register.png" alt="Register HP User" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/user/beranda.png" alt="Beranda HP User" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/user/cerita.png" alt="Cerita HP User" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/user/input_cerita.png" alt="Input Cerita HP User" width="130" /></td>
  </tr>
  <tr>
    <th align="center">Cerita Saya</th>
    <th align="center">Katalog Film</th>
    <th align="center">Detail Film</th>
    <th align="center">Favorit</th>
    <th align="center">Profil</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/hp/user/cerita_saya.png" alt="Cerita Saya HP User" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/user/film.png" alt="Katalog Film HP User" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/user/detail_film.png" alt="Detail Film HP User" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/user/favorit_film.png" alt="Favorit HP User" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/user/profile.png" alt="Profil HP User" width="130" /></td>
  </tr>
</table>

### Versi HP — Role Admin

<table>
  <tr>
    <th align="center">Login</th>
    <th align="center">Cerita</th>
    <th align="center">Input Cerita</th>
    <th align="center">Cerita Saya</th>
    <th align="center">Katalog Film</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/hp/admin/login.png" alt="Login HP Admin" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/admin/cerita.png" alt="Cerita HP Admin" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/admin/input_cerita.png" alt="Input Cerita HP Admin" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/admin/cerita_saya.png" alt="Cerita Saya HP Admin" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/admin/film.png" alt="Katalog Film HP Admin" width="130" /></td>
  </tr>
  <tr>
    <th align="center">Detail Film</th>
    <th align="center">Favorit</th>
    <th align="center">Profil</th>
    <th align="center">Moderasi</th>
    <th align="center">Setujui Cerita</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/hp/admin/detail_film.png" alt="Detail Film HP Admin" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/admin/favorit_film.png" alt="Favorit HP Admin" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/admin/profile.png" alt="Profil HP Admin" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/admin/moderasi.png" alt="Moderasi HP Admin" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/admin/setuju.png" alt="Setujui Cerita HP Admin" width="130" /></td>
  </tr>
  <tr>
    <th align="center">Tolak Cerita</th>
    <th align="center">Daftar Disetujui</th>
    <th align="center">Daftar Ditolak</th>
    <th></th>
    <th></th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/hp/admin/tolak.png" alt="Tolak Cerita HP Admin" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/admin/daftar_setuju.png" alt="Daftar Disetujui HP Admin" width="130" /></td>
    <td align="center"><img src="docs/screenshots/hp/admin/daftar_tolak.png" alt="Daftar Ditolak HP Admin" width="130" /></td>
    <td></td>
    <td></td>
  </tr>
</table>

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
