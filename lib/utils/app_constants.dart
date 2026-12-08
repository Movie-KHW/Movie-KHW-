// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';

// ===== KONSTANTA APLIKASI =====
class AppConstants {
  // Nama dan Informasi Aplikasi
  static const String appName = 'KHW Movie';
  static const String appTagline = 'Horror Stories & Movie Discovery';
  static const String appVersion = '1.0.0';

  // Nama Koleksi Cloud Firestore
  static const String usersCollection = 'users';
  static const String storiesCollection = 'stories';
  static const String favoritesCollection = 'favorites';

  // Peran Pengguna (Role)
  static const String roleUser = 'user';
  static const String roleAdmin = 'admin';

  // Status Moderasi Cerita
  static const String statusPending = 'pending';
  static const String statusPublished = 'published';
  static const String statusRejected = 'rejected';

  // Konfigurasi TMDB API (Anggota 3: Fathurrahman Safari Lubis)
  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3';
  static const String tmdbImageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static const String tmdbBackdropBaseUrl = 'https://image.tmdb.org/t/p/w780';
  static const int horrorGenreId = 27; // ID Genre Horor resmi TMDB
  static const String defaultTmdbApiKey = '4e44d9029b1270a757cddc766a1bcb63';
}

// ===== TEMA DAN WARNA APLIKASI =====
class AppColors {
  // Palet Warna Bernuansa Horor Sinematik & Mewah (Obsidian, Crimson & Champagne Gold)
  static const Color primary = Color(0xFFC62828); // Crimson mewah
  static const Color primaryDark = Color(0xFF7B1113); // Velvet crimson dalam
  static const Color primaryLight = Color(0xFFFF4D5A); // Luminous ruby
  static const Color accent = Color(0xFFE8B86D); // Champagne gold elegan

  // Warna Latar Belakang & Permukaan
  static const Color background = Color(0xFF09090D); // Obsidian pekat
  static const Color surface = Color(0xFF13131A); // Permukaan kartu elegan
  static const Color surfaceElevated = Color(0xFF1B1B24); // Kartu elevasi
  static const Color surfaceLight = Color(0xFF232330); // Highlight permukaan

  // Warna Khusus Admin Console
  static const Color adminSurface = Color(0xFF121420);
  static const Color adminAccent = Color(0xFFF59E0B); // Amber gold eksekutif
  static const Color adminBorder = Color(0xFF282C3F);

  // Warna Teks
  static const Color textPrimary = Color(0xFFF7F7FA); // Putih bersih
  static const Color textSecondary = Color(0xFFB4B4C2); // Abu-abu sejuk
  static const Color textMuted = Color(0xFF727282); // Abu-abu redup

  // Status Warna
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color divider = Color(0xFF262634);
  static const Color borderSubtle = Color(0x14FFFFFF); // Garis halus glass 8%
}
