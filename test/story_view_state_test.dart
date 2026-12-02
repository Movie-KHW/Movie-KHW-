// ===== PENGUJIAN VIEW STATE CERITA =====
import 'package:flutter_test/flutter_test.dart';
import 'package:khw_movie/providers/story_provider.dart';
import 'package:khw_movie/utils/view_state.dart';

void main() {
  test('hasil daftar kosong dipetakan ke state empty', () {
    expect(storyListStateFor<int>([]), ViewState.empty);
  });

  test('hasil daftar berisi data dipetakan ke state loaded', () {
    expect(storyListStateFor([1]), ViewState.loaded);
  });

  test('kegagalan stream dipetakan ke state error', () {
    expect(
      storyListStateFor<int>([], error: Exception('stream error')),
      ViewState.error,
    );
  });
}
