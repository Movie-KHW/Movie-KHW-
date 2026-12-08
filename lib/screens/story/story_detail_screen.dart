// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/story_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/story_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_theme.dart';
import '../../utils/view_state.dart';
import 'story_form_screen.dart';

// ===== DETAIL CERITA HOROR =====
class StoryDetailScreen extends StatelessWidget {
  final StoryModel story;

  const StoryDetailScreen({super.key, required this.story});

  // Format tanggal dalam bahasa Indonesia
  String _formatDate(DateTime date) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // ===== DIALOG KONFIRMASI HAPUS =====
  void _showDeleteDialog(BuildContext context, StoryModel currentStory) {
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
            'Apakah Anda yakin ingin menghapus cerita "${currentStory.title}"? Tindakan ini tidak dapat dibatalkan.',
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
                            storyId: currentStory.id,
                            authorId: auth.firebaseUser?.uid ?? '',
                            imagePath: currentStory.imagePath,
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
                            Navigator.pop(context); // Kembali ke halaman sebelumnya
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

  // ===== MEMBANGUN BANNER STATUS MODERASI =====
  Widget _buildModerationStatusBanner(
    BuildContext context,
    StoryModel currentStory,
    bool isAuthor,
  ) {
    if (!isAuthor && currentStory.isPublished) return const SizedBox.shrink();

    Color bgColor;
    Color borderColor;
    IconData icon;
    String title;
    String desc;

    if (currentStory.isPending) {
      bgColor = AppColors.warning.withValues(alpha: 0.1);
      borderColor = AppColors.warning;
      icon = Icons.hourglass_top_rounded;
      title = 'Status: Menunggu Moderasi';
      desc =
          'Cerita ini telah dikirim dan sedang menunggu peninjauan oleh admin sebelum dipublikasikan.';
    } else if (currentStory.isRejected) {
      bgColor = AppColors.error.withValues(alpha: 0.1);
      borderColor = AppColors.error;
      icon = Icons.cancel_outlined;
      title = 'Status: Cerita Ditolak';
      desc = currentStory.moderationNote != null &&
              currentStory.moderationNote!.isNotEmpty
          ? 'Alasan penolakan: ${currentStory.moderationNote}\nCerita yang sudah ditinjau tidak dapat diedit atau diajukan ulang.'
          : 'Cerita ini belum memenuhi pedoman komunitas dan tidak dapat diedit atau diajukan ulang.';
    } else {
      bgColor = AppColors.success.withValues(alpha: 0.1);
      borderColor = AppColors.success;
      icon = Icons.check_circle_outline_rounded;
      title = 'Status: Telah Diterbitkan';
      desc = 'Cerita ini dapat dibaca oleh seluruh komunitas KHW Movie.';
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: borderColor.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: borderColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: borderColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 12,
                    color: borderColor.withValues(alpha: 0.92),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  StoryModel _resolveLatestStory(StoryProvider storyProvider) {
    for (final item in storyProvider.userStories) {
      if (item.id == story.id) return item;
    }
    for (final item in storyProvider.publicStories) {
      if (item.id == story.id) return item;
    }
    return story;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final storyProvider = Provider.of<StoryProvider>(context);
    final currentStory = _resolveLatestStory(storyProvider);
    final currentUserId = authProvider.firebaseUser?.uid;
    final bool isAuthor =
        currentUserId != null && currentUserId == currentStory.authorId;
    final canEditOrDelete = isAuthor && currentStory.isPending;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Cerita'),
        backgroundColor: AppColors.background,
        actions: [
          if (canEditOrDelete)
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert_rounded,
                color: AppColors.textPrimary,
              ),
              color: AppColors.surfaceElevated,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.borderSubtle),
              ),
              onSelected: (value) {
                if (value == 'edit') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          StoryFormScreen(storyToEdit: currentStory),
                    ),
                  );
                } else if (value == 'delete') {
                  _showDeleteDialog(context, currentStory);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(
                        Icons.edit_rounded,
                        size: 18,
                        color: AppColors.accent,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Edit Cerita',
                        style: TextStyle(color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: AppColors.error,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Hapus Cerita',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Status Moderasi (jika pengguna adalah penulis atau admin)
            if (isAuthor || authProvider.isAdmin)
              _buildModerationStatusBanner(context, currentStory, isAuthor),

            // Foto Sampul Cerita (jika tersedia)
            if (currentStory.imageUrl != null &&
                currentStory.imageUrl!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: AppTheme.luxuryCard(radius: 18),
                  clipBehavior: Clip.antiAlias,
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      currentStory.imageUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: AppColors.surface,
                          child: const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.accent,
                              ),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: AppColors.surface,
                        child: const Center(
                          child: Icon(
                            Icons.broken_image_rounded,
                            size: 48,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kategori & Lokasi
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.primaryLight.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          currentStory.category,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (currentStory.location != null &&
                          currentStory.location!.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.accent.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                size: 14,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                currentStory.location!,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Judul Cerita
                  Text(
                    currentStory.title,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.3,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Informasi Penulis & Tanggal
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: AppTheme.luxuryCard(radius: 16),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.primaryLight,
                                AppColors.primaryDark,
                              ],
                            ),
                          ),
                          child: Center(
                            child: Text(
                              currentStory.authorName.isNotEmpty
                                  ? currentStory.authorName[0].toUpperCase()
                                  : 'A',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentStory.authorName,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Ditulis pada ${_formatDate(currentStory.createdAt)}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (currentStory.updatedAt != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Diedit',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: AppColors.textMuted,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Isi Cerita Horor dalam wadah baca yang nyaman
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: AppTheme.luxuryCard(
                      color: AppColors.surface.withValues(alpha: 0.75),
                      radius: 18,
                    ),
                    child: SelectableText(
                      currentStory.content,
                      style: const TextStyle(
                        fontSize: 14.8,
                        color: AppColors.textPrimary,
                        height: 1.85,
                        letterSpacing: 0.15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Tombol Tindakan untuk Penulis
                  if (canEditOrDelete) ...[
                    Row(
                      children: [
                        Expanded(
                          child: LuxuryGradientButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => StoryFormScreen(
                                    storyToEdit: currentStory,
                                  ),
                                ),
                              );
                            },
                            height: 48,
                            icon: const Icon(
                              Icons.edit_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                            label: const Text('Edit Cerita'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          onPressed: () =>
                              _showDeleteDialog(context, currentStory),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: AppColors.error,
                          ),
                          label: const Text(
                            'Hapus',
                            style: TextStyle(color: AppColors.error),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor:
                                AppColors.error.withValues(alpha: 0.08),
                            side: BorderSide(
                              color: AppColors.error.withValues(alpha: 0.45),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
