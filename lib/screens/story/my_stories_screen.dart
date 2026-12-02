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
          title: const Row(
            children: [
              Icon(Icons.delete_forever, color: AppColors.error),
              SizedBox(width: 8),
              Text(
                'Hapus Cerita?',
                style: TextStyle(color: AppColors.textPrimary),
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
                    foregroundColor: AppColors.textPrimary,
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
      },
      {
        'label': 'Menunggu',
        'value': AppConstants.statusPending,
        'count': provider.userPendingCount,
      },
      {
        'label': 'Diterbitkan',
        'value': AppConstants.statusPublished,
        'count': provider.userPublishedCount,
      },
      {
        'label': 'Ditolak',
        'value': AppConstants.statusRejected,
        'count': provider.userRejectedCount,
      },
    ];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = filters[index];
          final val = item['value'] as String;
          final count = item['count'] as int;
          final isSelected =
              provider.selectedUserStatus.toLowerCase() == val.toLowerCase();

          return ChoiceChip(
            label: Text('${item['label']} ($count)'),
            selected: isSelected,
            onSelected: (selected) {
              if (selected) {
                provider.setUserStatusFilter(val);
              }
            },
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.surface,
            labelStyle: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: isSelected ? AppColors.primaryLight : AppColors.divider,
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
      icon: Icons.auto_stories,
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
        backgroundColor: AppColors.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppColors.textPrimary),
            tooltip: 'Tulis Cerita Baru',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StoryFormScreen()),
              );
            },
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
              color: AppColors.primaryLight,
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
                      if (stories.isEmpty) return _buildEmptyState(storyProvider);
                      return ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 24),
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
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textPrimary,
        tooltip: 'Tulis Cerita Horor',
        child: const Icon(Icons.edit_note, size: 28),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const StoryFormScreen()),
          );
        },
      ),
    );
  }
}
