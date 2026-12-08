// ===== PLATFORM CHANNEL =====
import 'package:flutter/material.dart';
import '../services/platform_service.dart';
import '../utils/app_constants.dart';
import '../utils/app_theme.dart';

class DeviceInfoCard extends StatefulWidget {
  const DeviceInfoCard({super.key});

  @override
  State<DeviceInfoCard> createState() => _DeviceInfoCardState();
}

class _DeviceInfoCardState extends State<DeviceInfoCard> {
  final PlatformService _platformService = PlatformService();
  int _batteryLevel = -1;
  bool _isChecking = false;

  Future<void> _loadBattery() async {
    setState(() => _isChecking = true);
    final level = await _platformService.getBatteryLevel();
    if (!mounted) return;
    setState(() {
      _batteryLevel = level;
      _isChecking = false;
    });
  }

  Future<void> _vibrate() async {
    await _platformService.vibrate(durationMs: 120);
  }

  @override
  Widget build(BuildContext context) {
    final hasBattery = _batteryLevel >= 0;
    final batteryText = hasBattery ? '$_batteryLevel%' : 'Belum diperiksa';
    final batteryColor = !hasBattery
        ? AppColors.textSecondary
        : _batteryLevel > 50
            ? AppColors.success
            : _batteryLevel > 20
                ? AppColors.warning
                : AppColors.error;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.luxuryCard(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.devices_other_rounded,
                  color: AppColors.accent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Diagnostik Perangkat',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Status baterai & respons haptik',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              children: [
                Icon(
                  hasBattery
                      ? Icons.battery_charging_full_rounded
                      : Icons.battery_std_rounded,
                  color: batteryColor,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kapasitas Baterai',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        batteryText,
                        style: TextStyle(
                          color: hasBattery
                              ? batteryColor
                              : AppColors.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonal(
                  onPressed: _isChecking ? null : _loadBattery,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.surfaceLight,
                    foregroundColor: AppColors.accent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isChecking
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accent,
                          ),
                        )
                      : const Text(
                          'Periksa',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _vibrate,
              icon: const Icon(Icons.vibration_rounded, size: 18),
              label: const Text('Uji Getar Perangkat'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                backgroundColor: AppColors.surfaceElevated,
                side: BorderSide(
                  color: AppColors.accent.withValues(alpha: 0.35),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
