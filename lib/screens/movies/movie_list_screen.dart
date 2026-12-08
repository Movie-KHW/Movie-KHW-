// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/movie_model.dart';
import '../../providers/api_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/view_state.dart';
import '../../widgets/movie_card.dart';
import '../../widgets/state_view.dart';
import 'favorites_screen.dart';
import 'movie_detail_screen.dart';

// ===== DAFTAR KATALOG FILM HOROR =====
class MovieListScreen extends StatefulWidget {
  const MovieListScreen({super.key});

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Inisialisasi stream favorit pengguna saat layar pertama kali dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final uid = auth.firebaseUser?.uid;
      Provider.of<FavoriteProvider>(
        context,
        listen: false,
      ).initFavoritesStream(uid);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ===== MEMBANGUN KOTAK PENCARIAN =====
  Widget _buildSearchBar(ApiProvider movieProvider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        textInputAction: TextInputAction.search,
        onChanged: (_) => setState(() {}),
        onSubmitted: (query) {
          movieProvider.searchMovies(query);
        },
        decoration: InputDecoration(
          hintText: 'Cari judul film horor (misal: The Conjuring)...',
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.accent,
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                    size: 18,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                    movieProvider.clearSearch();
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: 16,
          ),
        ),
      ),
    );
  }

  // ===== HEADER NAVIGASI KE FAVORIT =====
  Widget _buildHeaderBar(FavoriteProvider favoriteProvider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Katalog Film Horor',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Eksplorasi sinema horor dunia via TMDB API',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Tombol Layar Favorit
          FilledButton.tonalIcon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
            icon: const Icon(
              Icons.favorite_rounded,
              size: 16,
              color: AppColors.primaryLight,
            ),
            label: Text(
              favoriteProvider.favoritesCount > 0
                  ? 'Favorit (${favoriteProvider.favoritesCount})'
                  : 'Favorit',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryLight,
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryLight.withValues(alpha: 0.12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: AppColors.primaryLight.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== TOGGLE FAVORIT DENGAN FEEDBACK =====
  Future<void> _handleToggleFavorite({
    required FavoriteProvider favoriteProvider,
    required String? userId,
    required MovieModel movie,
  }) async {
    if (favoriteProvider.isMovieActionPending(movie.id)) return;

    final wasFavorite = favoriteProvider.isFavorite(movie.id);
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
                ? '"${movie.title}" dihapus dari favorit.'
                : '"${movie.title}" ditambahkan ke film favorit!',
          ),
          backgroundColor: wasFavorite
              ? AppColors.surfaceLight
              : AppColors.success,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            favoriteProvider.actionErrorMessage ??
                'Gagal memperbarui film favorit.',
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ===== DAFTAR KARTU FILM =====
  Widget _buildMovieList({
    required List<MovieModel> movies,
    required FavoriteProvider favoriteProvider,
    required ApiProvider apiProvider,
    required String? userId,
  }) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 28),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return MovieCard(
          movie: movie,
          isFavorite: favoriteProvider.isFavorite(movie.id),
          onTap: () {
            apiProvider.setSelectedMovie(movie);
            Navigator.push(
              context,
              movieDetailRoute(movieId: movie.id, initialMovie: movie),
            );
          },
          onFavoriteToggle: () {
            _handleToggleFavorite(
              favoriteProvider: favoriteProvider,
              userId: userId,
              movie: movie,
            );
          },
        );
      },
    );
  }

  // ===== MEMBANGUN TAMPILAN =====
  @override
  Widget build(BuildContext context) {
    final movieProvider = Provider.of<ApiProvider>(context);
    final favoriteProvider = Provider.of<FavoriteProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUserId = authProvider.firebaseUser?.uid;

    final isSearching = movieProvider.isSearching;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderBar(favoriteProvider),
                  _buildSearchBar(movieProvider),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ];
        },
        body: RefreshIndicator(
          color: AppColors.accent,
          backgroundColor: AppColors.surface,
          onRefresh: () async {
            if (isSearching) {
              await movieProvider.searchMovies(movieProvider.searchQuery);
            } else {
              await movieProvider.fetchHorrorMovies(isRefresh: true);
            }
          },
          child: Builder(
            builder: (context) {
              // KONDISI 1: PENCARIAN AKTIF
              if (isSearching) {
                return switch (movieProvider.searchState) {
                  ViewState.initial || ViewState.loading =>
                    const LoadingStateView(message: 'Mencari film di TMDB...'),
                  ViewState.error => ErrorStateView(
                    errorMessage:
                        movieProvider.searchErrorMessage ??
                        'Pencarian film gagal.',
                    onRetry: () =>
                        movieProvider.searchMovies(movieProvider.searchQuery),
                  ),
                  ViewState.empty => EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'Film Tidak Ditemukan',
                    message:
                        'Tidak ditemukan judul film yang cocok dengan "${movieProvider.searchQuery}". Coba gunakan kata kunci lainnya.',
                    buttonText: 'Hapus Pencarian',
                    onButtonPressed: () {
                      _searchController.clear();
                      setState(() {});
                      movieProvider.clearSearch();
                    },
                  ),
                  ViewState.loaded => _buildMovieList(
                    movies: movieProvider.searchResults,
                    favoriteProvider: favoriteProvider,
                    apiProvider: movieProvider,
                    userId: currentUserId,
                  ),
                };
              }

              // KONDISI 2: KATALOG UTAMA FILM HOROR
              return switch (movieProvider.catalogState) {
                ViewState.initial ||
                ViewState.loading => const LoadingStateView(
                  message: 'Menghubungkan ke TMDB API...',
                ),
                ViewState.error => ErrorStateView(
                  title: 'Gagal Memuat Film',
                  errorMessage:
                      movieProvider.errorMessage ??
                      'Tidak dapat terhubung ke TMDB.',
                  onRetry: () =>
                      movieProvider.fetchHorrorMovies(isRefresh: true),
                ),
                ViewState.empty => EmptyStateView(
                  icon: Icons.movie_outlined,
                  title: 'Katalog Belum Tersedia',
                  message:
                      'Tidak ada daftar film yang dapat ditampilkan saat ini.',
                  buttonText: 'Muat Ulang',
                  onButtonPressed: () =>
                      movieProvider.fetchHorrorMovies(isRefresh: true),
                ),
                ViewState.loaded => _buildMovieList(
                  movies: movieProvider.movies,
                  favoriteProvider: favoriteProvider,
                  apiProvider: movieProvider,
                  userId: currentUserId,
                ),
              };
            },
          ),
        ),
      ),
    );
  }
}
