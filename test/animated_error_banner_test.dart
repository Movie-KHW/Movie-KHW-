// ===== PENGUJIAN BANNER ERROR ANIMASI =====
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khw_movie/widgets/animated_error_banner.dart';

void main() {
  testWidgets('banner menampilkan dan menyembunyikan pesan secara halus', (
    tester,
  ) async {
    String? message;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                AnimatedErrorBanner(message: message),
                TextButton(
                  onPressed: () => setState(() => message = 'Kredensial salah'),
                  child: const Text('Tampilkan'),
                ),
                TextButton(
                  onPressed: () => setState(() => message = null),
                  child: const Text('Sembunyikan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Kredensial salah'), findsNothing);
    await tester.tap(find.text('Tampilkan'));
    await tester.pumpAndSettle();
    expect(find.text('Kredensial salah'), findsOneWidget);

    await tester.tap(find.text('Sembunyikan'));
    await tester.pumpAndSettle();
    expect(find.text('Kredensial salah'), findsNothing);
  });
}
