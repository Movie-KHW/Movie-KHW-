// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/story_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/story_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/view_state.dart';
import '../../widgets/state_view.dart';
import '../../widgets/story_card.dart';
import 'story_detail_screen.dart';
import 'story_form_screen.dart';

// ===== DAFTAR CERITA SAYA =====
class MyStoriesScreen extends StatefulWidget {
  const MyStoriesScreen({super.key});

  @override
  State<MyStoriesScreen> createState() => _MyStoriesScreenState();
}

class _MyStoriesScreenState extends State<MyStoriesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final uid = auth.firebaseUser?.uid;
      if (uid != null && uid.isNotEmpty) {
        final provider = Provider.of<StoryProvider>(
          context,
          listen: false,
        );
        provider.initUserStoriesStream(uid, restart: true);
      }
    });
  }

  // ===== DIALOG KONFIRMASI HAPUS =====
  void _showDeleteDialog(BuildContext context, StoryModel story) {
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
                  Icons.delete_forever_rounded,
                  color: AppColors.error,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Hapus Cerita?',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          content: Text(
            'Apakah Anda yakin ingin menghapus cerita "${story.title}"? Tindakan ini tidak dapat dibatalkan.',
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
            Consumer<StoryProvider>(
              builder: (consumerContext, provider, _) {
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: provider.actionState.isLoading
                      ? null
                      : () async {
                          final auth = Provider.of<AuthProvider>(
                            context,
                            listen: false,
                          );
                          final success = await provider.deleteStory(
                            storyId: story.id,
                            authorId: auth.firebaseUser?.uid ?? '',
                            imagePath: story.imagePath,
                            isAdmin: auth.isAdmin,
                          );

                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext); // Tutup dialog
                          }
                          if (!context.mounted) return;
                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Cerita berhasil dihapus.'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  provider.actionErrorMessage ??
                                      'Gagal menghapus cerita.',
                                ),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        },
                  child: provider.actionState.isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Hapus'),
                );
              },
            ),
          ],
        );
      },
    );
  }

  // ===== MEMBANGUN FILTER STATUS =====
  Widget _buildStatusFilterChips(StoryProvider provider) {
    final filters = [
      {
        'label': 'Semua',
        'value': 'Semua',
        'count': provider.userStories.length,
        'color': AppColors.accent,
      },
      {
        'label': 'Menunggu',
        'value': AppConstants.statusPending,
        'count': provider.userPendingCount,
        'color': AppColors.warning,
      },
      {
        'label': 'Diterbitkan',
        'value': AppConstants.statusPublished,
        'count': provider.userPublishedCount,
        'color': AppColors.success,
      },
      {
        'label': 'Ditolak',
        'value': AppConstants.statusRejected,
        'count': provider.userRejectedCount,
        'color': AppColors.error,
      },
    ];

    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = filters[index];
          final val = item['value'] as String;
          final count = item['count'] as int;
          final color = item['color'] as Color;
          final isSelected =
              provider.selectedUserStatus.toLowerCase() == val.toLowerCase();

          return GestureDetector(
            onTap: () => provider.setUserStatusFilter(val),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withValues(alpha: 0.16)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isSelected
                      ? color.withValues(alpha: 0.7)
                      : AppColors.borderSubtle,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${item['label']}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? color : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? color.withValues(alpha: 0.22)
                          : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? color : AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ===== TAMPILAN KOSONG =====
  Widget _buildEmptyState(StoryProvider provider) {
    return EmptyStateView(
      icon: Icons.auto_stories_rounded,
      title: provider.selectedUserStatus == 'Semua'
          ? 'Belum Ada Cerita'
          : 'Tidak Ada Cerita Pada Status Ini',
      message: provider.selectedUserStatus == 'Semua'
          ? 'Anda belum pernah mengirim cerita horor. Bagikan kisah mistis pertama Anda sekarang!'
          : 'Tidak ada cerita dengan status "${provider.selectedUserStatus}".',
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
    final authProvider = Provider.of<AuthProvider>(context);
    final stories = storyProvider.filteredUserStories;
    final uid = authProvider.firebaseUser?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Cerita Saya'),
        backgroundColor: AppColors.background,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                color: AppColors.accent,
              ),
              tooltip: 'Tulis Cerita Baru',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StoryFormScreen()),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Status Moderasi
          _buildStatusFilterChips(storyProvider),
          const Divider(color: AppColors.divider, height: 1),

          // Daftar Cerita Milik Pengguna
          Expanded(
            child: RefreshIndicator(
              color: AppColors.accent,
              backgroundColor: AppColors.surface,
              onRefresh: () => storyProvider.refreshUserStories(uid),
              child: Builder(
                builder: (context) {
                  switch (storyProvider.userStoriesState) {
                    case ViewState.initial:
                    case ViewState.loading:
                      return const LoadingStateView(
                        message: 'Memuat cerita Anda...',
                      );
                    case ViewState.error:
                      return ErrorStateView(
                        errorMessage:
                            storyProvider.userStoriesErrorMessage ??
                            'Gagal memuat cerita Anda.',
                        onRetry: () => storyProvider.retryUserStories(uid),
                      );
                    case ViewState.empty:
                      return _buildEmptyState(storyProvider);
                    case ViewState.loaded:
                      if (stories.isEmpty) {
                        return _buildEmptyState(storyProvider);
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 88),
                        itemCount: stories.length,
                        itemBuilder: (context, index) {
                          final story = stories[index];
                          return StoryCard(
                            story: story,
                            showStatus: true,
                            onTap: () {
                              storyProvider.selectStory(story);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      StoryDetailScreen(story: story),
                                ),
                              );
                            },
                            onEdit: story.isPending
                                ? () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => StoryFormScreen(
                                          storyToEdit: story,
                                        ),
                                      ),
                                    );
                                  }
                                : null,
                            onDelete: story.isPending
                                ? () => _showDeleteDialog(context, story)
                                : null,
                          );
                        },
                      );
                  }
                },
              ),
            ),
          ),
        ],
      ),
      // Tombol Tambah Cerita
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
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
        child: FloatingActionButton(
          backgroundColor: Colors.transparent,
          elevation: 0,
          highlightElevation: 0,
          foregroundColor: Colors.white,
          tooltip: 'Tulis Cerita Horor',
          child: const Icon(Icons.edit_note_rounded, size: 26),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StoryFormScreen()),
            );
          },
        ),
      ),
    );
  }
}
