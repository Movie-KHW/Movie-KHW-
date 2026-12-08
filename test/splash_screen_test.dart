// ===== PENGUJIAN SPLASH SCREEN =====
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khw_movie/screens/splash_screen.dart';

void main() {
  testWidgets('SplashScreen menampilkan gambar dan memanggil onCompleted setelah durasi', (
    tester,
  ) async {
    var completed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(
          duration: const Duration(milliseconds: 3000),
          onCompleted: () => completed = true,
        ),
      ),
    );

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('KHW MOVIE'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(completed, isFalse);

    await tester.pump(const Duration(milliseconds: 3000));
    expect(completed, isTrue);
    expect(tester.takeException(), isNull);
  });
}
