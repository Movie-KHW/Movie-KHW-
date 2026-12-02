// ===== PENGUJIAN VIEW STATE BERSAMA =====
import 'package:flutter_test/flutter_test.dart';
import 'package:khw_movie/utils/view_state.dart';

void main() {
  test('extension mengidentifikasi tiap state dengan benar', () {
    expect(ViewState.loading.isLoading, isTrue);
    expect(ViewState.loaded.isLoaded, isTrue);
    expect(ViewState.error.hasError, isTrue);
    expect(ViewState.empty.isEmpty, isTrue);
    expect(ViewState.initial.isLoading, isFalse);
  });

  test('state initial tidak salah dikenali sebagai hasil akhir', () {
    expect(ViewState.initial.isLoaded, isFalse);
    expect(ViewState.initial.hasError, isFalse);
    expect(ViewState.initial.isEmpty, isFalse);
  });
}
