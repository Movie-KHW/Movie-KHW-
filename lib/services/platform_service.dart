// ===== PLATFORM CHANNEL =====
import 'package:flutter/services.dart';

class PlatformService {
  static const MethodChannel _channel =
      MethodChannel('com.ta5j.khwmovie/device');

  MethodChannel get channel => _channel;

  Future<int> getBatteryLevel() async {
    try {
      final result = await _channel.invokeMethod<int>('getBatteryLevel');
      if (result == null) return -1;
      return result;
    } on PlatformException {
      return -1;
    } on MissingPluginException {
      return -1;
    }
  }

  Future<bool> vibrate({required int durationMs}) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'vibrate',
        {'durationMs': durationMs},
      );
      return result ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
