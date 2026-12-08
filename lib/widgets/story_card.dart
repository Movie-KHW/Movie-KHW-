// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';
import '../models/story_model.dart';
import '../utils/app_constants.dart';
import '../utils/app_theme.dart';

// ===== KARTU TAMPILAN CERITA =====
class StoryCard extends StatelessWidget {
  final StoryModel story;
  final VoidCallback onTap;
  final bool showStatus;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const StoryCard({
    super.key,
    required this.story,
    required this.onTap,
    this.showStatus = false,
    this.onEdit,
    this.onDelete,
  });

  // Format tanggal dalam bahasa Indonesia tanpa dependensi intl
  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.statusPublished:
        return AppColors.success;
      case AppConstants.statusRejected:
        return AppColors.error;
      case AppConstants.statusPending:
      default:
        return AppColors.warning;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case AppConstants.statusPublished:
        return 'DITERBITKAN';
      case AppConstants.statusRejected:
        return 'DITOLAK';
      case AppConstants.statusPending:
      default:
        return 'MENUNGGU';
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case AppConstants.statusPublished:
        return Icons.check_circle_rounded;
      case AppConstants.statusRejected:
        return Icons.cancel_rounded;
      case AppConstants.statusPending:
      default:
        return Icons.hourglass_top_rounded;
    }
  }

  // ===== MEMBANGUN TAMPILAN =====
  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(story.status);
    final hasImage = story.imageUrl != null && story.imageUrl!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: AppTheme.luxuryCard(
        radius: 18,
        borderColor: showStatus && story.isRejected
            ? AppColors.error.withValues(alpha: 0.45)
            : AppColors.borderSubtle,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar sampul cerita jika ada
              if (hasImage)
                Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        story.imageUrl!,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: AppColors.surfaceElevated,
                            child: const Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.accent,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: AppColors.surfaceLight,
                            child: const Center(
                              child: Icon(
                                Icons.broken_image_rounded,
                                color: AppColors.textMuted,
                                size: 40,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    // Subtle vignette
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.35),
                              Colors.transparent,
                              AppColors.surface.withValues(alpha: 0.85),
                            ],
                            stops: const [0.0, 0.55, 1.0],
                          ),
                        ),
                      ),
                    ),
                    // Kategori pill
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _buildCategoryPill(isOverlay: true),
                    ),
                    // Badge status jika ditampilkan
                    if (showStatus)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: _buildStatusPill(statusColor, isOverlay: true),
                      ),
                  ],
                ),

              // Konten kartu
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!hasImage) ...[
                      Row(
                        children: [
                          _buildCategoryPill(isOverlay: false),
                          const Spacer(),
                          if (showStatus)
                            _buildStatusPill(statusColor, isOverlay: false),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Judul cerita
                    Text(
                      story.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 1.35,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Ringkasan isi cerita
                    Text(
                      story.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),

                    // Catatan moderasi jika cerita ditolak (rejected)
                    if (showStatus &&
                        story.isRejected &&
                        story.moderationNote != null &&
                        story.moderationNote!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.32),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Alasan penolakan: ${story.moderationNote}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFFCA5A5),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 14),
                    const Divider(color: AppColors.divider, height: 1),
                    const SizedBox(height: 12),

                    // Baris informasi penulis, tanggal, lokasi
                    Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.22),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  AppColors.primaryLight.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              story.authorName.isNotEmpty
                                  ? story.authorName[0].toUpperCase()
                                  : 'A',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            story.authorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.schedule_rounded,
                          size: 13,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(story.createdAt),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                        if (story.location != null &&
                            story.location!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.location_on_rounded,
                            size: 13,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 2),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 85),
                            child: Text(
                              story.location!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    // Baris tombol aksi Edit & Hapus untuk cerita milik pengguna
                    if (onEdit != null || onDelete != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (onEdit != null)
                            FilledButton.tonalIcon(
                              onPressed: onEdit,
                              icon: const Icon(
                                Icons.edit_rounded,
                                size: 15,
                                color: AppColors.accent,
                              ),
                              label: Text(
                                story.isRejected
                                    ? 'Edit & Ajukan Ulang'
                                    : 'Edit',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    AppColors.accent.withValues(alpha: 0.12),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          if (onDelete != null) ...[
                            const SizedBox(width: 8),
                            FilledButton.tonalIcon(
                              onPressed: onDelete,
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 15,
                                color: AppColors.error,
                              ),
                              label: const Text(
                                'Hapus',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    AppColors.error.withValues(alpha: 0.12),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryPill({required bool isOverlay}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isOverlay
            ? Colors.black.withValues(alpha: 0.7)
            : AppColors.primaryDark.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.primaryLight.withValues(alpha: 0.38),
        ),
      ),
      child: Text(
        story.category,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildStatusPill(Color statusColor, {required bool isOverlay}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isOverlay
            ? Colors.black.withValues(alpha: 0.8)
            : statusColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: statusColor.withValues(alpha: 0.65)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getStatusIcon(story.status), size: 12, color: statusColor),
          const SizedBox(width: 4),
          Text(
            _getStatusLabel(story.status),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: statusColor,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
