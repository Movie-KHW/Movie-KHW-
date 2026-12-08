// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/api_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/story_provider.dart';
import '../utils/app_constants.dart';
import '../utils/app_theme.dart';
import 'moderation/moderation_screen.dart';
import 'movies/favorites_screen.dart';
import 'movies/movie_detail_screen.dart';
import 'movies/movie_list_screen.dart';
import 'profile_screen.dart';
import 'story/my_stories_screen.dart';
import 'story/story_form_screen.dart';
import 'story/story_list_screen.dart';

// ===== TAMPILAN BERANDA UTAMA =====
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Indeks tab aktif pada navigasi bawah
  int _currentIndex = 0;

  // ===== TAMPILAN DASHBOARD BERANDA (ROLE USER) =====
  Widget _buildHomeDashboard(AuthProvider authProvider) {
    final user = authProvider.userModel;
    final displayName = user?.displayName ?? 'Pengguna KHW';
    final isAdmin = user?.isAdmin ?? false;
    final initial =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U';

    final storyProvider = Provider.of<StoryProvider>(context);
    final apiProvider = Provider.of<ApiProvider>(context);
    final favoriteProvider = Provider.of<FavoriteProvider>(context);
    final featuredMovies = apiProvider.movies.take(6).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Sambutan Mewah
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF3B0D11),
                  Color(0xFF1A121B),
                  AppColors.surface,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.primaryLight.withValues(alpha: 0.28),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.28),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isAdmin
                                      ? Icons.admin_panel_settings_rounded
                                      : Icons.auto_awesome_rounded,
                                  size: 12,
                                  color: AppColors.accent,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  isAdmin ? 'ROLE: ADMIN' : 'ROLE: USER',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Selamat datang kembali,',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary
                                  .withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => setState(() => _currentIndex = 3),
                      child: Container(
                        width: 54,
                        height: 54,
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppColors.accent, AppColors.primaryLight],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          backgroundColor: AppColors.surface,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                // Ringkasan Metrik Ringkas
                Row(
                  children: [
                    _buildMiniStat(
                      label: 'Cerita Publik',
                      value: '${storyProvider.publicStories.length}',
                      icon: Icons.auto_stories_rounded,
                    ),
                    const SizedBox(width: 8),
                    _buildMiniStat(
                      label: 'Film Horor',
                      value: '${apiProvider.movies.length}',
                      icon: Icons.local_movies_rounded,
                    ),
                    const SizedBox(width: 8),
                    _buildMiniStat(
                      label: 'Favorit Saya',
                      value: '${favoriteProvider.favoritesCount}',
                      icon: Icons.favorite_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Aksi Cepat Penulis & Koleksi
          Row(
            children: [
              Expanded(
                child: _buildShortcutPill(
                  icon: Icons.edit_note_rounded,
                  label: 'Tulis Cerita',
                  color: AppColors.primaryLight,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StoryFormScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildShortcutPill(
                  icon: Icons.bookmark_rounded,
                  label: 'Cerita Saya',
                  color: AppColors.accent,
                  onTap: () {
                    final uid = authProvider.firebaseUser?.uid ?? '';
                    storyProvider.initUserStoriesStream(uid);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MyStoriesScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildShortcutPill(
                  icon: Icons.favorite_rounded,
                  label: 'Favorit',
                  color: const Color(0xFFF472B6),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FavoritesScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Bagian Eksplorasi Utama
          const Text(
            'Eksplorasi Fitur KHW Movie',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Pilih destinasi pengalaman horor Anda hari ini',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 14),

          // Menu Cepat Bento 2 Kolom
          Row(
            children: [
              Expanded(
                child: _buildBentoTile(
                  title: 'Cerita Horor',
                  subtitle: 'Kisah mistis nyata dari komunitas',
                  icon: Icons.auto_stories_rounded,
                  gradientColors: const [Color(0xFF451218), Color(0xFF191520)],
                  accentColor: AppColors.primaryLight,
                  onTap: () => setState(() => _currentIndex = 1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildBentoTile(
                  title: 'Katalog Film',
                  subtitle: 'Temukan sinema horor terbaik TMDB',
                  icon: Icons.movie_creation_rounded,
                  gradientColors: const [Color(0xFF332414), Color(0xFF171620)],
                  accentColor: AppColors.accent,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Kartu Profil & Perangkat
          _buildFeatureCard(
            title: 'Profil & Diagnostik Perangkat',
            subtitle: 'Kelola identitas akun, status sesi, dan perangkat Anda.',
            icon: Icons.person_pin_rounded,
            accentColor: const Color(0xFF60A5FA),
            onTap: () => setState(() => _currentIndex = 3),
          ),

          // Cuplikan Film Horor Terpopuler (jika data sudah dimuat)
          if (featuredMovies.isNotEmpty) ...[
            const SizedBox(height: 26),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sorotan Film Horor',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Text(
                      'Kurasi film horor teratas TMDB',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () => setState(() => _currentIndex = 2),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Lihat Semua'),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, size: 15),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 205,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: featuredMovies.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final movie = featuredMovies[index];
                  return GestureDetector(
                    onTap: () {
                      apiProvider.setSelectedMovie(movie);
                      Navigator.push(
                        context,
                        movieDetailRoute(
                          movieId: movie.id,
                          initialMovie: movie,
                        ),
                      );
                    },
                    child: Container(
                      width: 128,
                      decoration: AppTheme.luxuryCard(radius: 16),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (movie.posterUrl != null)
                                  Image.network(
                                    movie.posterUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      color: AppColors.surfaceLight,
                                      child: const Icon(
                                        Icons.local_movies_rounded,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    color: AppColors.surfaceLight,
                                    child: const Icon(
                                      Icons.local_movies_rounded,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.black.withValues(alpha: 0.78),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 12,
                                          color: AppColors.accent,
                                        ),
                                        const SizedBox(width: 2),
                                        Text(
                                          movie.formattedVote,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.accent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              movie.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMiniStat({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.accent),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShortcutPill({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: AppTheme.luxuryCard(radius: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBentoTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: accentColor, size: 24),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget Kartu Navigasi Fitur
  Widget _buildFeatureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: AppTheme.luxuryCard(radius: 18),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: accentColor, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 15,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===== NAVIGASI BAWAH MODERN =====
  Widget _buildModernBottomNav({required bool isAdmin}) {
    final activeColor = isAdmin ? AppColors.adminAccent : AppColors.primaryLight;
    final items = isAdmin
        ? const [
            (
              icon: Icons.admin_panel_settings_outlined,
              activeIcon: Icons.admin_panel_settings_rounded,
              label: 'Moderasi',
            ),
            (
              icon: Icons.auto_stories_outlined,
              activeIcon: Icons.auto_stories_rounded,
              label: 'Cerita',
            ),
            (
              icon: Icons.movie_outlined,
              activeIcon: Icons.movie_rounded,
              label: 'Film',
            ),
            (
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'Profil',
            ),
          ]
        : const [
            (
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: 'Beranda',
            ),
            (
              icon: Icons.auto_stories_outlined,
              activeIcon: Icons.auto_stories_rounded,
              label: 'Cerita',
            ),
            (
              icon: Icons.movie_outlined,
              activeIcon: Icons.movie_rounded,
              label: 'Film',
            ),
            (
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'Profil',
            ),
          ];

    return Container(
      decoration: BoxDecoration(
        color: isAdmin ? AppColors.adminSurface : AppColors.surface,
        border: const Border(
          top: BorderSide(color: AppColors.borderSubtle),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = _currentIndex == index;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _currentIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? activeColor.withValues(alpha: 0.14)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected ? item.activeIcon : item.icon,
                          size: 22,
                          color: isSelected
                              ? activeColor
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? activeColor
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  // ===== MEMBANGUN TAMPILAN =====
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.isAdmin;
    final displayName = authProvider.userModel?.displayName ?? 'Pengguna';
    final initial =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U';

    final pages = isAdmin
        ? const [
            ModerationScreen(),
            StoryListScreen(),
            MovieListScreen(),
            ProfileScreen(),
          ]
        : [
            _buildHomeDashboard(authProvider),
            const StoryListScreen(),
            const MovieListScreen(),
            const ProfileScreen(),
          ];

    final pageTitle = _currentIndex == 0
        ? (isAdmin ? 'Admin Console' : AppConstants.appName)
        : _currentIndex == 1
            ? 'Cerita Horor'
            : _currentIndex == 2
                ? 'Katalog Film'
                : 'Profil Akun';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: isAdmin ? AppColors.adminSurface : AppColors.background,
        title: Row(
          children: [
            KhwBrandMark(isAdmin: isAdmin, size: 32),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                pageTitle,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            if (isAdmin) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.adminAccent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.adminAccent.withValues(alpha: 0.4),
                  ),
                ),
                child: const Text(
                  'ADMIN',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: AppColors.adminAccent,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (_currentIndex != 3)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: GestureDetector(
                onTap: () => setState(() => _currentIndex = 3),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceElevated,
                    border: Border.all(
                      color: (isAdmin
                              ? AppColors.adminAccent
                              : AppColors.primaryLight)
                          .withValues(alpha: 0.45),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: _buildModernBottomNav(isAdmin: isAdmin),
    );
  }
}
