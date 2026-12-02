// ===== PLATFORM CHANNEL =====
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khw_movie/services/platform_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.ta5j.khwmovie/device');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('getBatteryLevel mengembalikan nilai baterai berhasil', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getBatteryLevel') return 72;
      return null;
    });

    final level = await PlatformService().getBatteryLevel();
    expect(level, 72);
  });

  test('vibrate mengembalikan sukses untuk durasi getar', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'vibrate') {
        expect(call.arguments['durationMs'], 120);
        return true;
      }
      return null;
    });

    final success = await PlatformService().vibrate(durationMs: 120);
    expect(success, isTrue);
  });

  test('PlatformException fallback ke nilai aman', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'UNAVAILABLE');
    });

    expect(await PlatformService().getBatteryLevel(), -1);
    expect(await PlatformService().vibrate(durationMs: 100), isFalse);
  });
}
