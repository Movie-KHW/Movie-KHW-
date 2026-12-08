// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/story_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/moderation_provider.dart';
import '../../services/platform_service.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_theme.dart';
import '../../utils/view_state.dart';
import '../../widgets/state_view.dart';

// ===== PANEL MODERASI ADMIN (ANGGOTA 4 - HANIN FADHILAH) =====
class ModerationScreen extends StatefulWidget {
  const ModerationScreen({super.key});

  @override
  State<ModerationScreen> createState() => _ModerationScreenState();
}

class _ModerationScreenState extends State<ModerationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Format tanggal dan jam ramah pengguna
  String _formatDateTime(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${months[date.month - 1]} ${date.year}, $hour:$minute WIB';
  }

  // ===== DIALOG PENOLAKAN DENGAN CATATAN =====
  Future<String?> _showRejectionDialog(
    BuildContext context,
    StoryModel story,
  ) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _RejectionDialog(storyTitle: story.title),
    );
  }

  // ===== KONFIRMASI PERSETUJUAN =====
  Future<bool> _showApprovalConfirmDialog(
    BuildContext context,
    StoryModel story,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: AppColors.success.withValues(alpha: 0.45)),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.success,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Setujui & Terbitkan?',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Cerita "${story.title}" karya ${story.authorName} akan diterbitkan secara publik untuk seluruh pengguna KHW Movie.',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            icon: const Icon(Icons.publish_rounded, size: 17),
            label: const Text('Ya, Terbitkan'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  // ===== PRATINJAU FOTO & DETAIL =====
  void _showImageDialog(BuildContext context, String imageUrl, String title) {
    showDialog(
      context: context,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Container(
          decoration: AppTheme.luxuryCard(
            color: AppColors.surface,
            radius: 20,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'Gagal memuat gambar resolusi penuh',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      onPressed: () => Navigator.pop(dialogCtx),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Menampilkan pesan snackbar
  void _showNotification(
    BuildContext context,
    String message, {
    required bool isError,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ===== WIDGET KARTU STATISTIK =====
  Widget _buildStatCard({
    required String title,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 15),
                ),
                Text(
                  '$count',
                  style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== KARTU CERITA PENDING DENGAN AKSI MODERASI =====
  Widget _buildPendingCard(
    BuildContext context,
    StoryModel story,
    ModerationProvider moderationProvider,
    String adminUid,
  ) {
    final authorInitial = story.authorName.isNotEmpty
        ? story.authorName[0].toUpperCase()
        : 'A';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      decoration: AppTheme.luxuryCard(
        color: AppColors.adminSurface,
        borderColor: AppColors.adminBorder,
        radius: 18,
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: const Border(),
          collapsedShape: const Border(),
          iconColor: AppColors.adminAccent,
          collapsedIconColor: AppColors.textSecondary,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.4),
                  ),
                ),
                child: const Text(
                  'PENDING',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AppColors.warning,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.primaryLight.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  story.category,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  story.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15.5,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.adminAccent.withValues(alpha: 0.18),
                      ),
                      child: Center(
                        child: Text(
                          authorInitial,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.adminAccent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        story.authorName,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      Icons.schedule_rounded,
                      size: 12,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDateTime(story.createdAt),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            const Divider(color: AppColors.adminBorder, height: 1),
            const SizedBox(height: 14),

            // Pratinjau Foto Lampiran (jika ada)
            if (story.imageUrl != null && story.imageUrl!.isNotEmpty) ...[
              GestureDetector(
                onTap: () =>
                    _showImageDialog(context, story.imageUrl!, story.title),
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        story.imageUrl!,
                        width: double.infinity,
                        height: 180,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 100,
                          color: AppColors.background,
                          child: const Center(
                            child: Text(
                              'Foto tidak dapat dimuat',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.all(10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.zoom_in_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Perbesar Foto',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Informasi Lokasi Kejadian (jika ada)
            if (story.location != null && story.location!.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.adminAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: AppColors.adminAccent,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Lokasi: ${story.location}',
                        style: const TextStyle(
                          color: AppColors.adminAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Isi Lengkap Cerita Horor
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.adminBorder),
              ),
              child: SelectableText(
                story.content,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13.5,
                  height: 1.65,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tombol Aksi: Tolak & Setujui
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: moderationProvider.isActionLoading
                        ? null
                        : () async {
                            final note = await _showRejectionDialog(
                              context,
                              story,
                            );
                            if (note != null && context.mounted) {
                              final success =
                                  await moderationProvider.rejectStory(
                                storyId: story.id,
                                adminUid: adminUid,
                                rejectionNote: note,
                              );
                              if (context.mounted) {
                                _showNotification(
                                  context,
                                  success
                                      ? (moderationProvider
                                              .actionSuccessMessage ??
                                          'Cerita ditolak.')
                                      : (moderationProvider.errorMessage ??
                                          'Gagal menolak cerita.'),
                                  isError: !success,
                                );
                              }
                              if (success) {
                                await PlatformService().vibrate(durationMs: 100);
                              }
                            }
                          },
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('Tolak'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.error.withValues(alpha: 0.08),
                      foregroundColor: AppColors.error,
                      side: BorderSide(
                        color: AppColors.error.withValues(alpha: 0.5),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LuxuryGradientButton(
                    onPressed: moderationProvider.isActionLoading
                        ? null
                        : () async {
                            final confirm = await _showApprovalConfirmDialog(
                              context,
                              story,
                            );
                            if (confirm && context.mounted) {
                              final success =
                                  await moderationProvider.approveStory(
                                storyId: story.id,
                                adminUid: adminUid,
                              );
                              if (context.mounted) {
                                _showNotification(
                                  context,
                                  success
                                      ? (moderationProvider
                                              .actionSuccessMessage ??
                                          'Cerita disetujui.')
                                      : (moderationProvider.errorMessage ??
                                          'Gagal menyetujui cerita.'),
                                  isError: !success,
                                );
                              }
                              if (success) {
                                await PlatformService().vibrate(durationMs: 180);
                              }
                            }
                          },
                    height: 46,
                    borderRadius: 12,
                    colors: const [Color(0xFF22C55E), Color(0xFF15803D)],
                    icon: const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: const Text('Setujui'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ===== KARTU RIWAYAT CERITA (TERBIT ATAU DITOLAK) =====
  Widget _buildHistoryCard(StoryModel story, {required bool isPublished}) {
    final statusColor = isPublished ? AppColors.success : AppColors.error;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      decoration: AppTheme.luxuryCard(
        color: AppColors.adminSurface,
        borderColor: statusColor.withValues(alpha: 0.28),
        radius: 16,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPublished
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color: statusColor,
                        size: 13,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isPublished ? 'DITERBITKAN' : 'DITOLAK',
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  story.reviewedAt != null
                      ? _formatDateTime(story.reviewedAt!)
                      : '-',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              story.title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Penulis: ${story.authorName} • ${story.category}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
              ),
            ),
            if (!isPublished &&
                story.moderationNote != null &&
                story.moderationNote!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.28),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Catatan Penolakan:',
                      style: TextStyle(
                        color: AppColors.error,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      story.moderationNote!,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (story.reviewedBy != null && story.reviewedBy!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'Admin: ${story.reviewedBy}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ===== MEMERIKSA ROLE ADMIN & MEMBANGUN TAMPILAN ADMIN =====
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;
    final isAdmin = user?.isAdmin ?? false;
    final adminUid = authProvider.firebaseUser?.uid ?? '';

    // ===== VALIDASI AKSES KEAMANAN ROLE =====
    if (!isAdmin) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Akses Dibatasi'),
          backgroundColor: AppColors.background,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: AppTheme.luxuryCard(
                radius: 22,
                borderColor: AppColors.error.withValues(alpha: 0.35),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.gpp_bad_rounded,
                      color: AppColors.error,
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Akses Ditolak',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Panel ini hanya dapat diakses oleh akun dengan role "admin" yang terdaftar dan diverifikasi pada Cloud Firestore.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Kembali ke Menu Utama'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.surfaceElevated,
                      foregroundColor: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Consumer<ModerationProvider>(
      builder: (context, modProvider, _) {
        final pendingList = modProvider.pendingStories;
        final publishedList = modProvider.publishedStories;
        final rejectedList = modProvider.rejectedStories;
        final reviewedCount =
            modProvider.publishedCount + modProvider.rejectedCount;
        final totalCount = reviewedCount + modProvider.pendingCount;
        final completionRatio =
            totalCount == 0 ? 1.0 : reviewedCount / totalCount;
        final isStandalone = ModalRoute.of(context)?.isFirst == false;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: isStandalone
              ? AppBar(
                  backgroundColor: AppColors.adminSurface,
                  title: const Text('Panel Moderasi Cerita'),
                )
              : null,
          body: Column(
            children: [
              // Executive Cockpit Header & KPI Strip
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF1A1E30),
                        AppColors.adminSurface,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.adminAccent.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.adminAccent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.shield_rounded,
                              color: AppColors.adminAccent,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Panel Moderasi Cerita',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Tinjau kiriman komunitas secara realtime',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => modProvider.retry(),
                            tooltip: 'Segarkan Data',
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  AppColors.background.withValues(alpha: 0.55),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(
                              Icons.refresh_rounded,
                              color: AppColors.adminAccent,
                              size: 19,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _buildStatCard(
                            title: 'Menunggu',
                            count: modProvider.pendingCount,
                            color: AppColors.warning,
                            icon: Icons.hourglass_top_rounded,
                          ),
                          const SizedBox(width: 8),
                          _buildStatCard(
                            title: 'Disetujui',
                            count: modProvider.publishedCount,
                            color: AppColors.success,
                            icon: Icons.check_circle_outline_rounded,
                          ),
                          const SizedBox(width: 8),
                          _buildStatCard(
                            title: 'Ditolak',
                            count: modProvider.rejectedCount,
                            color: AppColors.error,
                            icon: Icons.cancel_outlined,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Progress Bar Penyelesaian Moderasi
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Progres Peninjauan',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${(completionRatio * 100).round()}% selesai',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.adminAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: completionRatio,
                          minHeight: 6,
                          backgroundColor:
                              AppColors.background.withValues(alpha: 0.7),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.adminAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Segmented Pill TabBar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.adminSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.adminBorder),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: AppColors.adminAccent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.adminAccent.withValues(alpha: 0.45),
                      ),
                    ),
                    labelColor: AppColors.adminAccent,
                    unselectedLabelColor: AppColors.textSecondary,
                    labelStyle: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: [
                      Tab(text: 'Pending (${pendingList.length})'),
                      Tab(text: 'Terbit (${publishedList.length})'),
                      Tab(text: 'Ditolak (${rejectedList.length})'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // TabBarView dengan status ViewState
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab 1: Antrian Cerita Pending
                    Builder(
                      builder: (context) {
                        if (modProvider.queueState.isLoading &&
                            pendingList.isEmpty) {
                          return const LoadingStateView(
                            message: 'Memuat antrian moderasi...',
                          );
                        }
                        if (modProvider.queueState.hasError &&
                            pendingList.isEmpty) {
                          return ErrorStateView(
                            errorMessage: modProvider.queueErrorMessage ??
                                'Gagal memuat data.',
                            onRetry: () => modProvider.retry(),
                          );
                        }
                        if (pendingList.isEmpty) {
                          return const EmptyStateView(
                            icon: Icons.task_alt_rounded,
                            title: 'Antrian Kosong',
                            message:
                                'Semua cerita dari komunitas telah selesai dimoderasi.',
                          );
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.only(top: 6, bottom: 24),
                          itemCount: pendingList.length,
                          itemBuilder: (context, index) {
                            return _buildPendingCard(
                              context,
                              pendingList[index],
                              modProvider,
                              adminUid,
                            );
                          },
                        );
                      },
                    ),

                    // Tab 2: Riwayat Cerita Diterbitkan
                    Builder(
                      builder: (context) {
                        if (modProvider.statsState.isLoading) {
                          return const LoadingStateView(
                            message: 'Memuat riwayat moderasi...',
                          );
                        }
                        if (modProvider.statsState.hasError) {
                          return ErrorStateView(
                            errorMessage: modProvider.statsErrorMessage ??
                                'Gagal memuat statistik.',
                            onRetry: () => modProvider.retry(),
                          );
                        }
                        if (publishedList.isEmpty) {
                          return const EmptyStateView(
                            icon: Icons.check_circle_outline_rounded,
                            title: 'Belum Ada Cerita Terbit',
                            message:
                                'Belum ada cerita yang disetujui dalam sistem.',
                          );
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.only(top: 6, bottom: 24),
                          itemCount: publishedList.length,
                          itemBuilder: (context, index) {
                            return _buildHistoryCard(
                              publishedList[index],
                              isPublished: true,
                            );
                          },
                        );
                      },
                    ),

                    // Tab 3: Riwayat Cerita Ditolak
                    Builder(
                      builder: (context) {
                        if (modProvider.statsState.isLoading) {
                          return const LoadingStateView(
                            message: 'Memuat riwayat moderasi...',
                          );
                        }
                        if (modProvider.statsState.hasError) {
                          return ErrorStateView(
                            errorMessage: modProvider.statsErrorMessage ??
                                'Gagal memuat statistik.',
                            onRetry: () => modProvider.retry(),
                          );
                        }
                        if (rejectedList.isEmpty) {
                          return const EmptyStateView(
                            icon: Icons.cancel_outlined,
                            title: 'Belum Ada Cerita Ditolak',
                            message:
                                'Tidak ada cerita yang ditolak oleh admin.',
                          );
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.only(top: 6, bottom: 24),
                          itemCount: rejectedList.length,
                          itemBuilder: (context, index) {
                            return _buildHistoryCard(
                              rejectedList[index],
                              isPublished: false,
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RejectionDialog extends StatefulWidget {
  final String storyTitle;

  const _RejectionDialog({required this.storyTitle});

  @override
  State<_RejectionDialog> createState() => _RejectionDialogState();
}

class _RejectionDialogState extends State<_RejectionDialog> {
  final TextEditingController _textController = TextEditingController();
  String? _validationMessage;

  static const List<String> _quickReasons = [
    'Cerita terlalu singkat & kurang detail.',
    'Mengandung unsur plagiarisme.',
    'Melanggar pedoman komunitas.',
    'Tema tidak sesuai kategori horor.',
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: AppColors.error.withValues(alpha: 0.45)),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cancel_outlined,
              color: AppColors.error,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Tolak Cerita Horor',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Judul: "${widget.storyTitle}"',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Pilih template cepat atau tulis catatan:',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _quickReasons.map((reason) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _textController.text = reason;
                      _validationMessage = null;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Text(
                      reason,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            const Text(
              'Catatan Evaluasi Penolakan (Wajib):',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _textController,
              autofocus: true,
              maxLines: 4,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
              decoration: InputDecoration(
                hintText:
                    'Contoh: Cerita mengandung unsur plagiarisme / melanggar norma komunitas...',
                errorText: _validationMessage,
                fillColor: AppColors.background,
              ),
              onChanged: (_) {
                if (_validationMessage != null) {
                  setState(() => _validationMessage = null);
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: const Text(
            'Batal',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () {
            final note = _textController.text.trim();
            if (note.isEmpty) {
              setState(() {
                _validationMessage =
                    'Catatan penolakan wajib diisi untuk penulis!';
              });
            } else {
              Navigator.pop(context, note);
            }
          },
          child: const Text('Tolak Cerita'),
        ),
      ],
    );
  }
}
