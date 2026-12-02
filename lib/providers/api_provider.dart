// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';
import '../models/movie_model.dart';
import '../services/api_service.dart';
import '../utils/view_state.dart';

// ===== API PROVIDER =====
class ApiProvider extends ChangeNotifier {
  final ApiService _apiService;

  // ===== DATA DAN VIEW STATE =====
  List<MovieModel> _movies = [];
  List<MovieModel> _searchResults = [];
  MovieModel? _selectedMovie;
  String _searchQuery = '';

  ViewState _catalogState = ViewState.initial;
  ViewState _searchState = ViewState.initial;
  ViewState _detailState = ViewState.initial;

  String? _errorMessage;
  String? _searchErrorMessage;
  String? _detailErrorMessage;

  ApiProvider({ApiService? apiService})
    : _apiService = apiService ?? ApiService() {
    fetchHorrorMovies();
  }

  // ===== GETTER STATE =====
  List<MovieModel> get movies => _movies;
  List<MovieModel> get searchResults => _searchResults;
  MovieModel? get selectedMovie => _selectedMovie;
  String get searchQuery => _searchQuery;

  ViewState get catalogState => _catalogState;
  ViewState get searchState => _searchState;
  ViewState get detailState => _detailState;

  String? get errorMessage => _errorMessage;
  String? get searchErrorMessage => _searchErrorMessage;
  String? get detailErrorMessage => _detailErrorMessage;

  bool get isSearching => _searchQuery.isNotEmpty;

  // ===== MEMUAT KATALOG =====
  Future<void> fetchHorrorMovies({bool isRefresh = false}) async {
    if (!isRefresh && _movies.isNotEmpty) return;

    _catalogState = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _movies = await _apiService.getHorrorMovies();
      _catalogState = _movies.isEmpty ? ViewState.empty : ViewState.loaded;
    } catch (e) {
      _catalogState = ViewState.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      notifyListeners();
    }
  }

  // ===== PENCARIAN FILM =====
  Future<void> searchMovies(String query) async {
    final trimmed = query.trim();
    _searchQuery = trimmed;

    if (trimmed.isEmpty) {
      _searchResults = [];
      _searchState = ViewState.initial;
      _searchErrorMessage = null;
      notifyListeners();
      return;
    }

    _searchState = ViewState.loading;
    _searchErrorMessage = null;
    notifyListeners();

    try {
      _searchResults = await _apiService.searchMovies(trimmed);
      _searchState = _searchResults.isEmpty
          ? ViewState.empty
          : ViewState.loaded;
    } catch (e) {
      _searchState = ViewState.error;
      _searchErrorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    _searchState = ViewState.initial;
    _searchErrorMessage = null;
    notifyListeners();
  }

  // ===== DETAIL FILM =====
  Future<void> fetchMovieDetail(int movieId) async {
    _detailState = ViewState.loading;
    _detailErrorMessage = null;
    notifyListeners();

    try {
      _selectedMovie = await _apiService.getMovieDetail(movieId);
      _detailState = ViewState.loaded;
    } catch (e) {
      _detailState = ViewState.error;
      _detailErrorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      notifyListeners();
    }
  }

  void setSelectedMovie(MovieModel movie) {
    _selectedMovie = movie;
    _detailState = ViewState.loaded;
    _detailErrorMessage = null;
    notifyListeners();
  }

  // ===== RESET ERROR =====
  void clearErrors() {
    _errorMessage = null;
    _searchErrorMessage = null;
    _detailErrorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _movies.clear();
    _searchResults.clear();
    super.dispose();
  }
}
