// ===== WIDGET TEST =====
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khw_movie/widgets/state_view.dart';

void main() {
  testWidgets('LoadingStateView ditampilkan dengan indikator', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LoadingStateView())),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('EmptyStateView tombol retry memicu callback', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateView(
            title: 'Kosong',
            message: 'Tidak ada data',
            buttonText: 'Muat Ulang',
            onButtonPressed: () => retried = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Muat Ulang'));
    await tester.pump();
    expect(retried, isTrue);
  });

  testWidgets('ErrorStateView tombol retry memicu callback', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorStateView(
            errorMessage: 'Gagal memuat',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Coba Lagi'));
    await tester.pump();
    expect(retried, isTrue);
  });
}
