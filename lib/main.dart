// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/moderation_provider.dart';
import 'providers/api_provider.dart';
import 'providers/story_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';
import 'utils/app_constants.dart';
import 'firebase_options.dart';
import 'utils/view_state.dart';
import 'widgets/pulsing_logo.dart';

// ===== INISIALISASI APLIKASI =====
void main() async {
  // Memastikan binding framework Flutter telah siap sebelum pemanggilan asinkron
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase Core dengan konfigurasi khwmovie-8f74c
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const KHWMovieApp());
}

// ===== ROOT APLIKASI DENGAN MULTIPROVIDER =====
class KHWMovieApp extends StatelessWidget {
  const KHWMovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provider Anggota 1 (Melani Astuti - 2411500036): Autentikasi dan Profil
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),

        // Provider Anggota 2 (Duwi Galu Gandimi - 2411500010): CRUD Cerita & Cloud Storage
        ChangeNotifierProxyProvider<AuthProvider, StoryProvider>(
          create: (_) => StoryProvider(),
          update: (_, auth, storyProvider) {
            final provider = storyProvider ?? StoryProvider();
            final uid = auth.firebaseUser?.uid;
            Future.microtask(() => provider.syncUser(uid));
            return provider;
          },
        ),

        // Provider Anggota 3 (Fathurrahman Safari Lubis - 2411500025): TMDB REST API & Favorit
        ChangeNotifierProvider<ApiProvider>(
          create: (_) => ApiProvider(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, FavoriteProvider>(
          create: (_) => FavoriteProvider(),
          update: (_, auth, favoriteProvider) {
            final provider = favoriteProvider ?? FavoriteProvider();
            final uid = auth.firebaseUser?.uid;
            if (provider.currentUserId != uid) {
              Future.microtask(() => provider.syncUser(uid));
            }
            return provider;
          },
        ),

        // Provider Anggota 4 (Hanin Fadhilah - 2411500033): Moderasi Admin
        ChangeNotifierProxyProvider<AuthProvider, ModerationProvider>(
          create: (_) => ModerationProvider(autoInit: false),
          update: (_, auth, moderationProvider) {
            final provider =
                moderationProvider ?? ModerationProvider(autoInit: false);
            final isAdmin = auth.isAdmin;
            if (provider.isListening != isAdmin) {
              Future.microtask(() => provider.syncAuthState(isAdmin: isAdmin));
            }
            return provider;
          },
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: AppColors.background,
          primaryColor: AppColors.primary,
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            secondary: AppColors.accent,
            surface: AppColors.surface,
            error: AppColors.error,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.surface,
            elevation: 0,
            centerTitle: false,
            iconTheme: IconThemeData(color: AppColors.textPrimary),
            titleTextStyle: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.surface,
            labelStyle: const TextStyle(color: AppColors.textSecondary),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        // AuthGate mengarahkan pengguna secara reaktif berdasarkan status login
        home: const AuthGate(),
      ),
    );
  }
}

// ===== PINTU AUTENTIKASI (AUTH GATE) =====
// Memeriksa status autentikasi secara realtime melalui AuthProvider
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return switch (authProvider.sessionState) {
      ViewState.initial || ViewState.loading => Scaffold(
          backgroundColor: AppColors.background,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const PulsingLogo(),
                const SizedBox(height: 24),
                const CircularProgressIndicator(
                  valueColor:
                      AlwaysStoppedAnimation<Color>(AppColors.primaryLight),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Menyiapkan KHW Movie...',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ViewState.loaded => const HomeScreen(),
      ViewState.empty || ViewState.error => const LoginScreen(),
    };
  }
}
