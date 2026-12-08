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
import 'screens/splash_screen.dart';
import 'utils/app_constants.dart';
import 'utils/app_theme.dart';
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
        theme: AppTheme.darkTheme(),
        // SplashGate menampilkan splash horor 2.5 detik lalu masuk ke AuthGate
        home: const SplashGate(),
      ),
    );
  }
}

// ===== GERBANG SPLASH AWAL APLIKASI =====
class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _minDurationElapsed = false;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAuthReady =
        authProvider.sessionState != ViewState.initial &&
        authProvider.sessionState != ViewState.loading;
    final showMainFlow = _minDurationElapsed && isAuthReady;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: showMainFlow
          ? const AuthGate(key: ValueKey('auth_gate'))
          : SplashScreen(
              key: const ValueKey('splash_screen'),
              duration: const Duration(milliseconds: 3000),
              onCompleted: () {
                if (mounted && !_minDurationElapsed) {
                  setState(() => _minDurationElapsed = true);
                }
              },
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
          body: Stack(
            children: [
              // Ambient glow sinematik di latar belakang
              Positioned(
                top: -120,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 320,
                    height: 320,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.22),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const PulsingLogo(size: 88),
                    const SizedBox(height: 28),
                    const Text(
                      AppConstants.appName,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      AppConstants.appTagline,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 28),
                    const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Menyiapkan pengalaman sinematik...',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ViewState.loaded => const HomeScreen(),
      ViewState.empty || ViewState.error => const LoginScreen(),
    };
  }
}
