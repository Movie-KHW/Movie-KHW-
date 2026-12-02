// ===== IMPORT LIBRARY =====
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/favorite_model.dart';
import '../models/movie_model.dart';
import '../utils/app_constants.dart';
import '../utils/view_state.dart';

// ===== PROVIDER FILM FAVORIT FIRESTORE =====
class FavoriteProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore;

  // ===== STATE DATA =====
  List<FavoriteModel> _favorites = [];
  final Set<int> _favoriteMovieIds = <int>{};
  final Set<int> _pendingMovieIds = <int>{};
  ViewState _listState = ViewState.initial;
  ViewState _actionState = ViewState.initial;
  String? _listErrorMessage;
  String? _actionErrorMessage;
  String? _currentUserId;
  bool _isDisposed = false;

  // Langganan stream Firestore (Dart Async P01: Stream snapshots)
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  _favoritesSubscription;

  FavoriteProvider({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  // Koleksi favorites di Firestore
  CollectionReference<Map<String, dynamic>> get _favoritesCollection =>
      _firestore.collection(AppConstants.favoritesCollection);

  // ===== GETTER STATE =====
  List<FavoriteModel> get favorites => _favorites;
  String? get currentUserId => _currentUserId;
  ViewState get listState => _listState;
  ViewState get actionState => _actionState;
  String? get listErrorMessage => _listErrorMessage;
  String? get actionErrorMessage => _actionErrorMessage;
  bool get isLoading => _listState.isLoading;
  int get favoritesCount => _favorites.length;

  // Pemeriksaan cepat O(1) apakah film berstatus favorit
  bool isFavorite(int movieId) => _favoriteMovieIds.contains(movieId);
  bool isMovieActionPending(int movieId) => _pendingMovieIds.contains(movieId);

  // Sinkronisasi otomatis saat status autentikasi berubah
  void syncUser(String? userId) {
    if (_isDisposed) return;
    final normalizedUid =
        (userId == null || userId.trim().isEmpty) ? null : userId;
    if (normalizedUid == null) {
      if (_currentUserId != null ||
          _favoritesSubscription != null ||
          _favorites.isNotEmpty ||
          _favoriteMovieIds.isNotEmpty) {
        initFavoritesStream(null);
      }
      return;
    }
    if (normalizedUid != _currentUserId ||
        _favoritesSubscription == null ||
        _listState == ViewState.error) {
      initFavoritesStream(normalizedUid);
    }
  }

  // ===== MENDENGARKAN PERUBAHAN FAVORIT (STREAM LISTENER) =====
  // Menginisialisasi stream realtime data favorit milik pengguna yang sedang login
  void initFavoritesStream(String? userId) {
    if (_isDisposed) return;
    final normalizedUid =
        (userId == null || userId.trim().isEmpty) ? null : userId;

    // Jika user sama dan stream sudah aktif, jangan re-subscribe
    if (normalizedUid == _currentUserId &&
        _favoritesSubscription != null &&
        _listState != ViewState.error) {
      return;
    }

    _currentUserId = normalizedUid;
    final previousSubscription = _favoritesSubscription;
    _favoritesSubscription = null;
    unawaited(previousSubscription?.cancel());
    _favorites = [];
    _favoriteMovieIds.clear();

    if (normalizedUid == null) {
      _listState = ViewState.empty;
      _listErrorMessage = null;
      notifyListeners();
      return;
    }

    _listState = ViewState.loading;
    _listErrorMessage = null;
    notifyListeners();

    // Query Firestore hanya dengan filter userId (tanpa orderBy sesuai aturan UTS P05 Poin 7)
    _favoritesSubscription = _favoritesCollection
        .where('userId', isEqualTo: normalizedUid)
        .snapshots()
        .listen(
          (snapshot) {
            if (_isDisposed || _currentUserId != normalizedUid) return;
            final list = snapshot.docs
                .map((doc) => FavoriteModel.fromFirestore(doc))
                .toList();

            // Pengurutan dilakukan di sisi client (Dart) berdasarkan tanggal terbaru
            list.sort((a, b) => b.createdAt.compareTo(a.createdAt));

            _favorites = list;
            _favoriteMovieIds
              ..clear()
              ..addAll(list.map((f) => f.movieId));

            _listState = list.isEmpty ? ViewState.empty : ViewState.loaded;
            _listErrorMessage = null;
            notifyListeners();
          },
          onError: (error) {
            if (_isDisposed || _currentUserId != normalizedUid) return;
            final failedSub = _favoritesSubscription;
            _favoritesSubscription = null;
            unawaited(failedSub?.cancel());
            _listState = ViewState.error;
            _listErrorMessage = 'Gagal memuat film favorit: $error';
            notifyListeners();
          },
        );
  }

  // ===== MENAMBAHKAN FAVORIT =====
  // Menyimpan dokumen dengan ID deterministik: {uid}_{movieId}
  Future<bool> addFavorite({
    required String? userId,
    required MovieModel movie,
  }) async {
    if (userId == null || userId.trim().isEmpty) {
      _actionState = ViewState.error;
      _actionErrorMessage =
          'Silakan masuk ke akun Anda untuk menyimpan film favorit.';
      notifyListeners();
      return false;
    }
    if (_pendingMovieIds.contains(movie.id)) {
      return false;
    }

    _pendingMovieIds.add(movie.id);
    _actionState = ViewState.loading;
    _actionErrorMessage = null;
    notifyListeners();

    try {
      final docId = FavoriteModel.generateDocId(userId, movie.id);
      final newFavorite = FavoriteModel(
        id: docId,
        userId: userId,
        movieId: movie.id,
        title: movie.title,
        posterPath: movie.posterPath,
        createdAt: DateTime.now(),
        overview: movie.overview,
        voteAverage: movie.voteAverage,
        releaseDate: movie.releaseDate,
      );

      // Simpan langsung menggunakan docId deterministik
      await _favoritesCollection.doc(docId).set(newFavorite.toMap());

      _favoriteMovieIds.add(movie.id);
      _favorites = [
        newFavorite,
        ..._favorites.where((f) => f.movieId != movie.id),
      ];
      if (_listState != ViewState.error) {
        _listState = ViewState.loaded;
      }
      _actionState = ViewState.loaded;
      notifyListeners();
      return true;
    } on FirebaseException catch (e) {
      _actionState = ViewState.error;
      _actionErrorMessage =
          'Gagal menyimpan ke favorit: ${e.message ?? e.code}';
      notifyListeners();
      return false;
    } catch (e) {
      _actionState = ViewState.error;
      _actionErrorMessage = 'Terjadi kesalahan: $e';
      notifyListeners();
      return false;
    } finally {
      _pendingMovieIds.remove(movie.id);
    }
  }

  // ===== MENGHAPUS FAVORIT =====
  Future<bool> removeFavorite({
    required String? userId,
    required int movieId,
  }) async {
    if (userId == null || userId.trim().isEmpty) {
      _actionState = ViewState.error;
      _actionErrorMessage = 'Pengguna belum terautentikasi.';
      notifyListeners();
      return false;
    }
    if (_pendingMovieIds.contains(movieId)) {
      return false;
    }

    _pendingMovieIds.add(movieId);
    _actionState = ViewState.loading;
    _actionErrorMessage = null;
    notifyListeners();

    try {
      final docId = FavoriteModel.generateDocId(userId, movieId);
      await _favoritesCollection.doc(docId).delete();

      _favoriteMovieIds.remove(movieId);
      _favorites = _favorites.where((f) => f.movieId != movieId).toList();
      if (_listState != ViewState.error) {
        _listState = _favorites.isEmpty ? ViewState.empty : ViewState.loaded;
      }
      _actionState = ViewState.loaded;
      notifyListeners();
      return true;
    } on FirebaseException catch (e) {
      _actionState = ViewState.error;
      _actionErrorMessage =
          'Gagal menghapus dari favorit: ${e.message ?? e.code}';
      notifyListeners();
      return false;
    } catch (e) {
      _actionState = ViewState.error;
      _actionErrorMessage = 'Terjadi kesalahan: $e';
      notifyListeners();
      return false;
    } finally {
      _pendingMovieIds.remove(movieId);
    }
  }

  // ===== TOGGLE FAVORIT (TAMBAH / HAPUS) =====
  Future<bool> toggleFavorite({
    required String? userId,
    required MovieModel movie,
  }) async {
    if (isFavorite(movie.id)) {
      return await removeFavorite(userId: userId, movieId: movie.id);
    } else {
      return await addFavorite(userId: userId, movie: movie);
    }
  }

  // ===== MENANGANI ERROR =====
  void clearError() {
    _listErrorMessage = null;
    _actionErrorMessage = null;
    notifyListeners();
  }

  // ===== DISPOSE SUBSCRIPTION =====
  @override
  void dispose() {
    // ===== CANCEL STREAM SUBSCRIPTION =====
    _isDisposed = true;
    unawaited(_favoritesSubscription?.cancel());
    _favoritesSubscription = null;
    _favorites.clear();
    _favoriteMovieIds.clear();
    _pendingMovieIds.clear();
    super.dispose();
  }
}
