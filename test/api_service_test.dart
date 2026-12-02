// ===== IMPORT PENGUJIAN API SERVICE =====
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khw_movie/services/api_service.dart';

void main() {
  group('Pengujian ApiService dengan adapter HTTP palsu', () {
    test('mem-parsing hasil TMDB yang valid', () async {
      final service = _createService(
        body: {
          'results': [
            {
              'id': 42,
              'title': 'Film Uji',
              'overview': 'Sinopsis uji',
              'vote_average': 7.5,
              'genre_ids': [27],
            },
          ],
        },
      );

      final movies = await service.getHorrorMovies();

      expect(movies, hasLength(1));
      expect(movies.single.id, 42);
      expect(movies.single.title, 'Film Uji');
    });

    test('menghasilkan daftar kosong jika hasil TMDB kosong', () async {
      final service = _createService(body: {'results': []});

      expect(await service.getHorrorMovies(), isEmpty);
    });

    test('memetakan timeout ke pesan yang mudah dipahami', () async {
      final service = _createService(timeout: true);

      await expectLater(
        service.getHorrorMovies(),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('timeout'),
          ),
        ),
      );
    });

    for (final statusCode in [401, 404]) {
      test('memetakan HTTP $statusCode ke pesan yang sesuai', () async {
        final service = _createService(statusCode: statusCode);
        final expectedMessage = statusCode == 401
            ? 'Kunci API TMDB'
            : 'Data film tidak ditemukan';

        await expectLater(
          service.getHorrorMovies(),
          throwsA(
            isA<Exception>().having(
              (error) => error.toString(),
              'message',
              contains(expectedMessage),
            ),
          ),
        );
      });
    }
  });
}

ApiService _createService({
  dynamic body = const {'results': []},
  int statusCode = 200,
  bool timeout = false,
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.themoviedb.org/3'));
  dio.httpClientAdapter = _FakeHttpClientAdapter(
    body: body,
    statusCode: statusCode,
    timeout: timeout,
  );
  return ApiService(dio: dio, apiKey: 'test-key');
}

class _FakeHttpClientAdapter implements HttpClientAdapter {
  final dynamic body;
  final int statusCode;
  final bool timeout;

  _FakeHttpClientAdapter({
    required this.body,
    required this.statusCode,
    required this.timeout,
  });

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (timeout) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionTimeout,
      );
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
