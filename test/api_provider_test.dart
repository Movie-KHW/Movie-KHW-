// ===== IMPORT PENGUJIAN API PROVIDER =====
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:khw_movie/models/movie_model.dart';
import 'package:khw_movie/providers/api_provider.dart';
import 'package:khw_movie/services/api_service.dart';
import 'package:khw_movie/utils/view_state.dart';

void main() {
  group('Pengujian ViewState ApiProvider', () {
    test('berpindah dari loading ke loaded setelah data diterima', () async {
      final response = Completer<List<MovieModel>>();
      final provider = ApiProvider(
        apiService: _FakeApiService(getMovies: () => response.future),
      );
      addTearDown(provider.dispose);

      expect(provider.catalogState, ViewState.loading);

      response.complete([_movie]);
      await Future<void>.delayed(Duration.zero);

      expect(provider.catalogState, ViewState.loaded);
      expect(provider.movies, [_movie]);
    });

    test('berpindah ke empty saat API mengembalikan daftar kosong', () async {
      final provider = ApiProvider(
        apiService: _FakeApiService(getMovies: () async => []),
      );
      addTearDown(provider.dispose);

      await Future<void>.delayed(Duration.zero);

      expect(provider.catalogState, ViewState.empty);
    });

    test('berpindah ke error saat API gagal', () async {
      final provider = ApiProvider(
        apiService: _FakeApiService(
          getMovies: () async => throw Exception('Koneksi gagal'),
        ),
      );
      addTearDown(provider.dispose);

      await Future<void>.delayed(Duration.zero);

      expect(provider.catalogState, ViewState.error);
      expect(provider.errorMessage, contains('Koneksi gagal'));
    });
  });
}

const _movie = MovieModel(
  id: 1,
  title: 'Film Uji',
  overview: 'Sinopsis uji',
  voteAverage: 7,
  genreIds: [27],
);

class _FakeApiService implements ApiService {
  final Future<List<MovieModel>> Function() getMovies;

  _FakeApiService({required this.getMovies});

  @override
  Future<List<MovieModel>> getHorrorMovies({int page = 1}) => getMovies();

  @override
  Future<MovieModel> getMovieDetail(int movieId) async => _movie;

  @override
  Future<List<MovieModel>> searchMovies(String query, {int page = 1}) async =>
      [];
}
