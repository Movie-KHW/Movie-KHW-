// ===== PENGUJIAN LOGO BERDENYUT =====
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khw_movie/widgets/pulsing_logo.dart';

void main() {
  testWidgets('logo tetap terbangun selama animasi berulang', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Center(child: PulsingLogo()))),
    );
    expect(find.byType(PulsingLogo), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byIcon(Icons.movie_filter_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
