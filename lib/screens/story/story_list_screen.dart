// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/story_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_theme.dart';
import '../../utils/view_state.dart';
import '../../widgets/state_view.dart';
import '../../widgets/story_card.dart';
import 'my_stories_screen.dart';
import 'story_detail_screen.dart';
import 'story_form_screen.dart';

// ===== DAFTAR CERITA PUBLIK =====
class StoryListScreen extends StatefulWidget {
  const StoryListScreen({super.key});

  @override
  State<StoryListScreen> createState() => _StoryListScreenState();
}

class _StoryListScreenState extends State<StoryListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Daftar kategori cerita horor
  final List<String> _categories = [
    'Semua',
    'Pengalaman Pribadi',
    'Legenda Urban',
    'Tempat Angker',
    'Misteri',
    'Mitos Daerah',
    'Lainnya',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ===== MEMBANGUN FILTER KATEGORI =====
  Widget _buildCategoryFilters(StoryProvider provider) {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = provider.selectedCategory == cat;
          return GestureDetector(
            onTap: () => provider.setCategory(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
                      )
                    : null,
                color: isSelected ? null : AppColors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryLight.withValues(alpha: 0.6)
                      : AppColors.borderSubtle,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  cat,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? Colors.white
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ===== MEMBANGUN KOTAK PENCARIAN =====
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Cari cerita, penulis, atau lokasi mistis...',
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.accent,
            size: 20,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                    size: 18,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: 16,
          ),
        ),
        onChanged: (val) {
          setState(() {
            _searchQuery = val.trim().toLowerCase();
          });
        },
      ),
    );
  }

  // ===== TAMPILAN KOSONG =====
  Widget _buildEmptyState() {
    final hasSearchQuery = _searchQuery.isNotEmpty;
    return EmptyStateView(
      icon: Icons.nightlight_round,
      title: hasSearchQuery ? 'Cerita Tidak Ditemukan' : 'Belum Ada Cerita Terbit',
      message: hasSearchQuery
          ? 'Tidak ada kisah horor yang cocok dengan kata kunci "$_searchQuery".'
          : 'Belum ada kisah horor yang dipublikasikan dalam kategori ini. Jadilah yang pertama membagikan cerita!',
      buttonText: 'Tulis Cerita Baru',
      onButtonPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const StoryFormScreen()),
        );
      },
    );
  }

  // ===== MEMBANGUN TAMPILAN =====
  @override
  Widget build(BuildContext context) {
    final storyProvider = Provider.of<StoryProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Filter berdasarkan kategori yang dipilih
    var stories = storyProvider.filteredPublicStories;

    // Filter tambahan berdasarkan kata kunci pencarian
    if (_searchQuery.isNotEmpty) {
      stories = stories.where((s) {
        final title = s.title.toLowerCase();
        final content = s.content.toLowerCase();
        final location = s.location?.toLowerCase() ?? '';
        final author = s.authorName.toLowerCase();
        return title.contains(_searchQuery) ||
            content.contains(_searchQuery) ||
            location.contains(_searchQuery) ||
            author.contains(_searchQuery);
      }).toList();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Banner Navigasi ke Cerita Saya
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kisah Horor Komunitas',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Cerita mistis nyata kurasi komunitas',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Tombol Cepat Cerita Saya
                        FilledButton.tonalIcon(
                          onPressed: () {
                            final uid = authProvider.firebaseUser?.uid ?? '';
                            storyProvider.initUserStoriesStream(uid);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MyStoriesScreen(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.bookmarks_rounded,
                            size: 16,
                            color: AppColors.accent,
                          ),
                          label: const Text(
                            'Cerita Saya',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent,
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                AppColors.accent.withValues(alpha: 0.12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: AppColors.accent.withValues(alpha: 0.3),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Kotak Pencarian
                  _buildSearchBar(),

                  // Filter Kategori
                  _buildCategoryFilters(storyProvider),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ];
        },
        body: RefreshIndicator(
          color: AppColors.accent,
          backgroundColor: AppColors.surface,
          onRefresh: () => storyProvider.refreshPublicStories(),
          child: Builder(
            builder: (context) {
              switch (storyProvider.publicState) {
                case ViewState.initial:
                case ViewState.loading:
                  return const LoadingStateView(
                    message: 'Memuat kisah horor...',
                  );
                case ViewState.error:
                  return ErrorStateView(
                    errorMessage:
                        storyProvider.publicErrorMessage ??
                        'Gagal memuat cerita publik.',
                    onRetry: storyProvider.retryPublicStories,
                  );
                case ViewState.empty:
                  return _buildEmptyState();
                case ViewState.loaded:
                  if (stories.isEmpty) return _buildEmptyState();
                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 2, bottom: 88),
                    itemCount: stories.length,
                    itemBuilder: (context, index) {
                      final story = stories[index];
                      return StoryCard(
                        story: story,
                        showStatus: false,
                        onTap: () {
                          storyProvider.selectStory(story);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => StoryDetailScreen(story: story),
                            ),
                          );
                        },
                      );
                    },
                  );
              }
            },
          ),
        ),
      ),
      // Floating Action Button Mewah untuk membuat cerita baru
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          backgroundColor: Colors.transparent,
          elevation: 0,
          highlightElevation: 0,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.edit_note_rounded, size: 22),
          label: const Text(
            'Tulis Cerita',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
              letterSpacing: 0.2,
            ),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const StoryFormScreen(),
              ),
            );
          },
        ),
      ),
    );
  }
}
