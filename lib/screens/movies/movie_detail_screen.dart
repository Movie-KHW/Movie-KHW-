// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/movie_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/api_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_theme.dart';
import '../../utils/view_state.dart';
import '../../widgets/state_view.dart';

// ===== ANIMATION ROUTE DETAIL =====
PageRoute<void> movieDetailRoute({
  required int movieId,
  MovieModel? initialMovie,
}) {
  return PageRouteBuilder<void>(
    pageBuilder: (context, animation, secondaryAnimation) =>
        MovieDetailScreen(movieId: movieId, initialMovie: initialMovie),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curvedAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curvedAnimation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curvedAnimation),
          child: child,
        ),
      );
    },
  );
}

// ===== DETAIL FILM HOROR TMDB =====
class MovieDetailScreen extends StatefulWidget {
  final int movieId;
  final MovieModel? initialMovie;

  const MovieDetailScreen({
    super.key,
    required this.movieId,
    this.initialMovie,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Ambil detail lengkap dari TMDB API saat layar dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ApiProvider>(
        context,
        listen: false,
      ).fetchMovieDetail(widget.movieId);
    });
  }

  // Format tanggal rilis
  String _formatReleaseDate(String? dateStr) {
    if (dateStr == null || dateStr.trim().isEmpty) {
      return 'Tanggal rilis tidak diketahui';
    }
    try {
      final date = DateTime.parse(dateStr);
      const months = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  // ===== TOGGLE FAVORIT DENGAN FEEDBACK =====
  Future<void> _handleToggleFavorite({
    required FavoriteProvider favoriteProvider,
    required String? userId,
    required MovieModel movie,
    required bool wasFavorite,
  }) async {
    if (favoriteProvider.isMovieActionPending(movie.id)) return;

    final success = await favoriteProvider.toggleFavorite(
      userId: userId,
      movie: movie,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            wasFavorite
                ? '"${movie.title}" dihapus dari daftar favorit.'
                : '"${movie.title}" berhasil disimpan ke favorit!',
          ),
          backgroundColor:
              wasFavorite ? AppColors.surfaceLight : AppColors.success,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            favoriteProvider.actionErrorMessage ??
                'Gagal memperbarui favorit.',
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ===== MEMBANGUN TAMPILAN =====
  @override
  Widget build(BuildContext context) {
    final movieProvider = Provider.of<ApiProvider>(context);
    final favoriteProvider = Provider.of<FavoriteProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUserId = authProvider.firebaseUser?.uid;

    final selectedMovie = movieProvider.selectedMovie;
    final movie = selectedMovie?.id == widget.movieId
        ? selectedMovie
        : widget.initialMovie;
    final isFav = favoriteProvider.isFavorite(widget.movieId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Builder(
        builder: (context) {
          if (movie == null) {
            return switch (movieProvider.detailState) {
              ViewState.initial || ViewState.loading => Scaffold(
                backgroundColor: AppColors.background,
                appBar: AppBar(backgroundColor: AppColors.background),
                body: const LoadingStateView(
                  message: 'Memuat informasi detail film dari TMDB...',
                ),
              ),
              ViewState.error => Scaffold(
                backgroundColor: AppColors.background,
                appBar: AppBar(backgroundColor: AppColors.background),
                body: ErrorStateView(
                  title: 'Gagal Memuat Detail',
                  errorMessage:
                      movieProvider.detailErrorMessage ??
                      'Terjadi kesalahan pada TMDB API.',
                  onRetry: () => movieProvider.fetchMovieDetail(widget.movieId),
                ),
              ),
              ViewState.empty || ViewState.loaded => Scaffold(
                backgroundColor: AppColors.background,
                appBar: AppBar(backgroundColor: AppColors.background),
                body: const EmptyStateView(
                  title: 'Data Tidak Ditemukan',
                  message: 'Informasi film tidak ditemukan di server TMDB.',
                ),
              ),
            };
          }

          // Loaded State: Tampilan Detail Sinematik Mewah
          return CustomScrollView(
            slivers: [
              // Sliver AppBar dengan Backdrop Gambar TMDB
              SliverAppBar(
                expandedHeight: 290,
                pinned: true,
                backgroundColor: AppColors.background,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.55),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: const CircleBorder(),
                      child: IconButton(
                        icon: Icon(
                          isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFav
                              ? AppColors.primaryLight
                              : Colors.white,
                        ),
                        tooltip:
                            isFav ? 'Hapus dari Favorit' : 'Simpan ke Favorit',
                        onPressed:
                            favoriteProvider.isMovieActionPending(movie.id)
                            ? null
                            : () => _handleToggleFavorite(
                                  favoriteProvider: favoriteProvider,
                                  userId: currentUserId,
                                  movie: movie,
                                  wasFavorite: isFav,
                                ),
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (movie.backdropUrl != null)
                        Image.network(
                          movie.backdropUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: AppColors.surfaceLight,
                                child: const Center(
                                  child: Icon(
                                    Icons.local_movies_rounded,
                                    size: 64,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                        )
                      else if (movie.posterUrl != null)
                        Image.network(
                          movie.posterUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(color: AppColors.surfaceLight),
                        )
                      else
                        Container(color: AppColors.surfaceLight),

                      // Gradient Overlay Sinematik
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.65),
                              Colors.transparent,
                              AppColors.background.withValues(alpha: 0.85),
                              AppColors.background,
                            ],
                            stops: const [0.0, 0.38, 0.82, 1.0],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Konten Detail Film
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Film: Poster Kecil + Informasi Utama
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // ===== ANIMATION HERO POSTER =====
                          Hero(
                            tag: 'poster_${movie.id}',
                            child: Container(
                              width: 106,
                              height: 158,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: AppColors.surface,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.14),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.55),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: movie.posterUrl != null
                                  ? Image.network(
                                      movie.posterUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(
                                                Icons.local_movies_rounded,
                                                color: AppColors.textMuted,
                                              ),
                                    )
                                  : const Icon(
                                      Icons.local_movies_rounded,
                                      color: AppColors.textMuted,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 16),

                          // Judul, Tagline, dan Info Singkat
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  movie.title,
                                  style: const TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                    height: 1.25,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                if (movie.tagline != null &&
                                    movie.tagline!.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    '"${movie.tagline}"',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                      color: AppColors.accent,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 10),

                                // Badge Rating & Runtime
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.accent
                                            .withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: AppColors.accent
                                              .withValues(alpha: 0.45),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.star_rounded,
                                            color: AppColors.accent,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            movie.formattedVote,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.accent,
                                            ),
                                          ),
                                          const Text(
                                            ' / 10',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (movie.formattedRuntime != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: AppColors.borderSubtle,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.schedule_rounded,
                                              size: 13,
                                              color: AppColors.textSecondary,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              movie.formattedRuntime!,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Daftar Badge Genre
                      if (movie.genres != null && movie.genres!.isNotEmpty) ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: movie.genres!.map((g) {
                            final isHorror =
                                g.toLowerCase().contains('horror') ||
                                g.toLowerCase().contains('horor');
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isHorror
                                    ? AppColors.primaryDark
                                        .withValues(alpha: 0.7)
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: isHorror
                                      ? AppColors.primaryLight
                                          .withValues(alpha: 0.55)
                                      : AppColors.borderSubtle,
                                ),
                              ),
                              child: Text(
                                g,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: isHorror
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                      ],

                      // Tanggal Rilis Lengkap
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: AppTheme.luxuryCard(radius: 16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.calendar_today_rounded,
                                size: 16,
                                color: AppColors.accent,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Tanggal Rilis',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  Text(
                                    _formatReleaseDate(movie.releaseDate),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'TMDB #27',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Sinopsis Lengkap
                      const Text(
                        'Sinopsis Cerita',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: AppTheme.luxuryCard(
                          color: AppColors.surface.withValues(alpha: 0.78),
                          radius: 18,
                        ),
                        child: SelectableText(
                          movie.overview.isNotEmpty
                              ? movie.overview
                              : 'Tidak ada deskripsi sinopsis yang tersedia untuk film ini.',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                            height: 1.75,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Tombol Tambah/Hapus Favorit Lebar
                      SizedBox(
                        width: double.infinity,
                        child: isFav
                            ? OutlinedButton.icon(
                                onPressed:
                                    favoriteProvider.isMovieActionPending(
                                          movie.id,
                                        )
                                        ? null
                                        : () => _handleToggleFavorite(
                                              favoriteProvider:
                                                  favoriteProvider,
                                              userId: currentUserId,
                                              movie: movie,
                                              wasFavorite: isFav,
                                            ),
                                icon: const Icon(
                                  Icons.favorite_rounded,
                                  color: AppColors.primaryLight,
                                ),
                                label: const Text(
                                  'Hapus dari Daftar Favorit',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryLight,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: AppColors.surface,
                                  side: BorderSide(
                                    color: AppColors.primaryLight
                                        .withValues(alpha: 0.6),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              )
                            : LuxuryGradientButton(
                                onPressed:
                                    favoriteProvider.isMovieActionPending(
                                          movie.id,
                                        )
                                        ? null
                                        : () => _handleToggleFavorite(
                                              favoriteProvider:
                                                  favoriteProvider,
                                              userId: currentUserId,
                                              movie: movie,
                                              wasFavorite: isFav,
                                            ),
                                icon: const Icon(
                                  Icons.favorite_border_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                label: const Text('Simpan ke Film Favorit'),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
