// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_theme.dart';
import '../../widgets/device_info_card.dart';
import 'moderation/moderation_screen.dart';

// ===== TAMPILAN PROFIL PENGGUNA =====
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // ===== DIALOG KONFIRMASI KELUAR =====
  void _showLogoutDialog(BuildContext context) {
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
                  Icons.logout_rounded,
                  color: AppColors.error,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Konfirmasi Keluar',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari akun KHW Movie?',
            style: TextStyle(color: AppColors.textSecondary),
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
                final authProvider = Provider.of<AuthProvider>(
                  context,
                  listen: false,
                );
                await authProvider.logout();
                // AuthGate akan otomatis mengarahkan ke LoginScreen
              },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }

  // Format tanggal sederhana tanpa dependensi eksternal intl
  String _formatDate(DateTime date) {
    final months = [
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
  }

  // ===== MEMBANGUN TAMPILAN =====
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;
    final firebaseUser = authProvider.firebaseUser;

    final displayName =
        user?.displayName ?? firebaseUser?.displayName ?? 'Pengguna KHW';
    final email = user?.email ?? firebaseUser?.email ?? '-';
    final role = user?.role ?? AppConstants.roleUser;
    final isAdmin = user?.isAdmin ?? false;
    final createdAtStr = user != null ? _formatDate(user.createdAt) : '-';

    // Inisial nama pengguna untuk avatar
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U';
    final roleColor = isAdmin ? AppColors.adminAccent : AppColors.primaryLight;
    final isStandalone = ModalRoute.of(context)?.isFirst == false;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: isStandalone
          ? AppBar(
              title: const Text('Profil Pengguna'),
              backgroundColor: AppColors.background,
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: IconButton(
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: AppColors.textSecondary,
                    ),
                    tooltip: 'Segarkan Profil',
                    onPressed: () async {
                      await authProvider.reloadUserProfile();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Profil berhasil diperbarui.'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            )
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          children: [
            // Header Avatar & Nama Mewah
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isAdmin
                      ? const [
                          Color(0xFF1F2235),
                          AppColors.adminSurface,
                        ]
                      : const [
                          Color(0xFF2B1116),
                          AppColors.surface,
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: roleColor.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: roleColor.withValues(alpha: 0.14),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: isAdmin
                                  ? const [
                                      AppColors.adminAccent,
                                      Color(0xFFFDE68A),
                                    ]
                                  : const [
                                      AppColors.primaryLight,
                                      AppColors.accent,
                                    ],
                            ),
                          ),
                          child: CircleAvatar(
                            backgroundColor: AppColors.background,
                            child: Text(
                              initial,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          displayName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Badge Role (User / Admin)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: roleColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: roleColor.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isAdmin
                                    ? Icons.admin_panel_settings_rounded
                                    : Icons.person_rounded,
                                size: 15,
                                color: roleColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'ROLE: ${role.toUpperCase()}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.9,
                                  color: roleColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isStandalone)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: IconButton(
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        tooltip: 'Segarkan Profil',
                        style: IconButton.styleFrom(
                          backgroundColor:
                              AppColors.background.withValues(alpha: 0.5),
                        ),
                        onPressed: () async {
                          await authProvider.reloadUserProfile();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Profil berhasil diperbarui.'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ===== PLATFORM CHANNEL =====
            const DeviceInfoCard(),
            const SizedBox(height: 16),

            // Informasi Detail Akun
            Container(
              decoration: AppTheme.luxuryCard(radius: 18),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 6,
                    ),
                    leading: _buildLeadingIcon(
                      Icons.fingerprint_rounded,
                      AppColors.primaryLight,
                    ),
                    title: const Text(
                      'User ID (UID)',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    subtitle: Text(
                      firebaseUser?.uid ?? '-',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Divider(color: AppColors.divider, height: 1),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 6,
                    ),
                    leading: _buildLeadingIcon(
                      Icons.calendar_today_rounded,
                      AppColors.accent,
                    ),
                    title: const Text(
                      'Bergabung Sejak',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    subtitle: Text(
                      createdAtStr,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Divider(color: AppColors.divider, height: 1),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 6,
                    ),
                    leading: _buildLeadingIcon(
                      Icons.verified_user_rounded,
                      AppColors.success,
                    ),
                    title: const Text(
                      'Status Autentikasi',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    subtitle: const Text(
                      'Terverifikasi via Firebase Auth',
                      style: TextStyle(
                        color: AppColors.success,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (isAdmin) ...[
                    const Divider(color: AppColors.divider, height: 1),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      leading: _buildLeadingIcon(
                        Icons.admin_panel_settings_rounded,
                        AppColors.adminAccent,
                      ),
                      title: const Text(
                        'Panel Moderasi Cerita',
                        style: TextStyle(
                          color: AppColors.adminAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: const Text(
                        'Kelola dan tinjau cerita pending dari komunitas',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 15,
                        color: AppColors.adminAccent,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ModerationScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tombol Logout
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showLogoutDialog(context),
                icon: const Icon(Icons.logout_rounded, size: 19),
                label: const Text('Keluar dari Akun'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.error.withValues(alpha: 0.08),
                  foregroundColor: AppColors.error,
                  side: BorderSide(
                    color: AppColors.error.withValues(alpha: 0.45),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeadingIcon(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, color: color, size: 19),
    );
  }
}
