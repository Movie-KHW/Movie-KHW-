// ===== PLATFORM CHANNEL =====
import 'package:flutter/material.dart';
import '../services/platform_service.dart';
import '../utils/app_constants.dart';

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
    final batteryText =
        _batteryLevel >= 0 ? '$_batteryLevel%' : 'Belum diperiksa';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi Perangkat',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.battery_std, color: AppColors.primaryLight),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Baterai: $batteryText',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
              TextButton(
                onPressed: _isChecking ? null : _loadBattery,
                child: const Text('Periksa'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _vibrate,
              icon: const Icon(Icons.vibration),
              label: const Text('Uji Getar'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryLight,
                side: const BorderSide(color: AppColors.primaryLight),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
