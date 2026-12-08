// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/favorite_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_theme.dart';
import '../../utils/view_state.dart';
import '../../widgets/state_view.dart';
import 'movie_detail_screen.dart';

// ===== DAFTAR FILM FAVORIT PENGGUNA =====
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  // ===== DIALOG KONFIRMASI HAPUS FAVORIT =====
  void _showRemoveFavoriteDialog(
    BuildContext context,
    FavoriteProvider favoriteProvider,
    String? userId,
    FavoriteModel favorite,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Hapus Favorit?',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          content: Text(
            'Apakah Anda yakin ingin menghapus "${favorite.title}" dari daftar favorit?',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Batal',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Navigator.pop(dialogContext); // Tutup dialog
                final success = await favoriteProvider.removeFavorite(
                  userId: userId,
                  movieId: favorite.movieId,
                );

                if (context.mounted) {
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '"${favorite.title}" dihapus dari favorit.',
                        ),
                        backgroundColor: AppColors.surfaceLight,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          favoriteProvider.actionErrorMessage ??
                              'Gagal menghapus favorit.',
                        ),
                        backgroundColor: AppColors.error,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  // ===== MEMBANGUN KARTU FAVORIT =====
  Widget _buildFavoriteItem({
    required BuildContext context,
    required FavoriteModel favorite,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: AppTheme.luxuryCard(radius: 18),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                // ===== ANIMATION HERO POSTER =====
                Hero(
                  tag: 'poster_${favorite.movieId}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 72,
                      height: 104,
                      child: favorite.posterUrl != null
                          ? Image.network(
                              favorite.posterUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    color: AppColors.surfaceLight,
                                    child: const Icon(
                                      Icons.local_movies_rounded,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                            )
                          : Container(
                              color: AppColors.surfaceLight,
                              child: const Icon(
                                Icons.local_movies_rounded,
                                color: AppColors.textMuted,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // 2. Info Judul dan Rating
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        favorite.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: AppColors.accent,
                                  size: 13,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  favorite.formattedVote,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Tahun ${favorite.releaseYear}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.cloud_done_outlined,
                            size: 13,
                            color:
                                AppColors.primaryLight.withValues(alpha: 0.85),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Tersinkronisasi di Cloud',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.primaryLight
                                  .withValues(alpha: 0.85),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 3. Tombol Hapus Favorit
                Material(
                  color: AppColors.error.withValues(alpha: 0.1),
                  shape: const CircleBorder(),
                  child: IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.error,
                      size: 20,
                    ),
                    tooltip: 'Hapus dari Favorit',
                    onPressed: onRemove,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===== MEMBANGUN TAMPILAN =====
  @override
  Widget build(BuildContext context) {
    final favoriteProvider = Provider.of<FavoriteProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUserId = authProvider.firebaseUser?.uid;

    final favorites = favoriteProvider.favorites;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(
              Icons.favorite_rounded,
              color: AppColors.primaryLight,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              favorites.isNotEmpty
                  ? 'Film Favorit (${favorites.length})'
                  : 'Film Favorit',
            ),
          ],
        ),
        backgroundColor: AppColors.background,
      ),
      body: Builder(
        builder: (context) {
          return switch (favoriteProvider.listState) {
            ViewState.initial || ViewState.loading => const LoadingStateView(
              message: 'Memuat daftar film favorit...',
            ),
            ViewState.error => ErrorStateView(
              errorMessage:
                  favoriteProvider.listErrorMessage ??
                  'Gagal memuat film favorit.',
              onRetry: () =>
                  favoriteProvider.initFavoritesStream(currentUserId),
            ),
            ViewState.empty => EmptyStateView(
              icon: Icons.favorite_border_rounded,
              title: 'Belum Ada Film Favorit',
              message:
                  'Anda belum menandai film horor sebagai favorit. Jelajahi katalog dan tekan ikon hati pada film yang Anda sukai!',
              buttonText: 'Jelajahi Katalog',
              onButtonPressed: () => Navigator.pop(context),
            ),
            ViewState.loaded => ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final item = favorites[index];
                return _buildFavoriteItem(
                  context: context,
                  favorite: item,
                  onTap: () {
                    Navigator.push(
                      context,
                      movieDetailRoute(
                        movieId: item.movieId,
                        initialMovie: item.toMovieModel(),
                      ),
                    );
                  },
                  onRemove: () {
                    _showRemoveFavoriteDialog(
                      context,
                      favoriteProvider,
                      currentUserId,
                      item,
                    );
                  },
                );
              },
            ),
          };
        },
      ),
    );
  }
}
