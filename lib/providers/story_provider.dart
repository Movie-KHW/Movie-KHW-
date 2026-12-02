// ===== IMPORT LIBRARY =====
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/story_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../utils/app_constants.dart';
import '../utils/view_state.dart';

// ===== STATE CERITA =====
ViewState storyListStateFor<T>(List<T> stories, {Object? error}) {
  if (error != null) return ViewState.error;
  return stories.isEmpty ? ViewState.empty : ViewState.loaded;
}

// ===== PROVIDER CERITA =====
class StoryProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;
  final StorageService _storageService;

  // ===== DATA CERITA =====
  List<StoryModel> _publicStories = [];
  List<StoryModel> _userStories = [];
  StoryModel? _selectedStory;
  String? _userStoriesUid;
  String _selectedCategory = 'Semua';
  String _selectedUserStatus = 'Semua';

  // ===== VIEW STATE =====
  ViewState _publicState = ViewState.initial;
  ViewState _userStoriesState = ViewState.initial;
  ViewState _detailState = ViewState.initial;
  ViewState _actionState = ViewState.initial;
  String? _publicErrorMessage;
  String? _userStoriesErrorMessage;
  String? _detailErrorMessage;
  String? _actionErrorMessage;
  String? _actionSuccessMessage;
  int _publicStreamGeneration = 0;
  int _userStoriesStreamGeneration = 0;
  bool _isDisposed = false;

  // ===== STREAM SUBSCRIPTION =====
  StreamSubscription<List<StoryModel>>? _publicStoriesSubscription;
  StreamSubscription<List<StoryModel>>? _userStoriesSubscription;

  StoryProvider({
    FirestoreService? firestoreService,
    StorageService? storageService,
  }) : _firestoreService = firestoreService ?? FirestoreService(),
       _storageService = storageService ?? StorageService() {
    initPublicStoriesStream();
  }

  // ===== GETTER STATE =====
  List<StoryModel> get publicStories => _publicStories;
  List<StoryModel> get userStories => _userStories;
  StoryModel? get selectedStory => _selectedStory;
  String get selectedCategory => _selectedCategory;
  String get selectedUserStatus => _selectedUserStatus;
  ViewState get publicState => _publicState;
  ViewState get userStoriesState => _userStoriesState;
  ViewState get detailState => _detailState;
  ViewState get actionState => _actionState;
  String? get publicErrorMessage => _publicErrorMessage;
  String? get userStoriesErrorMessage => _userStoriesErrorMessage;
  String? get detailErrorMessage => _detailErrorMessage;
  String? get actionErrorMessage => _actionErrorMessage;
  String? get actionSuccessMessage => _actionSuccessMessage;

  // Getter kompatibilitas untuk pemanggil lama; state tetap menjadi sumber utama.
  bool get isLoading => _publicState.isLoading;
  bool get isLoadingUserStories => _userStoriesState.isLoading;
  bool get isActionLoading => _actionState.isLoading;

  // ===== FILTER CERITA =====
  List<StoryModel> get filteredPublicStories {
    if (_selectedCategory == 'Semua') return _publicStories;
    return _publicStories
        .where(
          (story) =>
              story.category.toLowerCase() == _selectedCategory.toLowerCase(),
        )
        .toList();
  }

  List<StoryModel> get filteredUserStories {
    if (_selectedUserStatus == 'Semua') return _userStories;
    return _userStories
        .where(
          (story) =>
              story.status.toLowerCase() == _selectedUserStatus.toLowerCase(),
        )
        .toList();
  }

  // ===== JUMLAH CERITA PENGGUNA =====
  int get userPendingCount =>
      _userStories.where((s) => s.status == AppConstants.statusPending).length;
  int get userPublishedCount => _userStories
      .where((s) => s.status == AppConstants.statusPublished)
      .length;
  int get userRejectedCount =>
      _userStories.where((s) => s.status == AppConstants.statusRejected).length;

  // ===== STREAM CERITA PUBLIK =====
  void initPublicStoriesStream() {
    final generation = ++_publicStreamGeneration;
    unawaited(_publicStoriesSubscription?.cancel());
    _publicStoriesSubscription = null;
    _publicState = ViewState.loading;
    _publicErrorMessage = null;
    notifyListeners();

    _publicStoriesSubscription = _firestoreService
        .getPublishedStoriesStream()
        .listen(
          (stories) {
            if (_publicStreamGeneration != generation) return;
            _publicStories = stories;
            _publicState = storyListStateFor(stories);
            _publicErrorMessage = null;
            notifyListeners();
          },
          onError: (Object error) {
            if (_publicStreamGeneration != generation) return;
            unawaited(_publicStoriesSubscription?.cancel());
            _publicStoriesSubscription = null;
            _publicState = storyListStateFor(_publicStories, error: error);
            _publicErrorMessage = 'Gagal memuat cerita publik: $error';
            notifyListeners();
          },
        );
  }

  void retryPublicStories() => initPublicStoriesStream();

  // ===== STREAM CERITA PENGGUNA =====
  void initUserStoriesStream(String uid, {bool restart = false}) {
    if (uid.isEmpty) return;
    if (!restart &&
        _userStoriesUid == uid &&
        _userStoriesSubscription != null) {
      return;
    }

    final generation = ++_userStoriesStreamGeneration;
    if (_userStoriesUid != uid) _userStories = [];
    _userStoriesUid = uid;
    _userStoriesState = ViewState.loading;
    _userStoriesErrorMessage = null;
    unawaited(_userStoriesSubscription?.cancel());
    _userStoriesSubscription = null;
    notifyListeners();

    _userStoriesSubscription = _firestoreService
        .getUserStoriesStream(uid)
        .listen(
          (stories) {
            if (_userStoriesStreamGeneration != generation) return;
            _userStories = stories;
            _userStoriesState = storyListStateFor(stories);
            _userStoriesErrorMessage = null;
            notifyListeners();
          },
          onError: (Object error) {
            if (_userStoriesStreamGeneration != generation) return;
            unawaited(_userStoriesSubscription?.cancel());
            _userStoriesSubscription = null;
            _userStoriesUid = null;
            _userStoriesState = storyListStateFor(_userStories, error: error);
            _userStoriesErrorMessage = 'Gagal memuat cerita Anda: $error';
            notifyListeners();
          },
        );
  }

  void retryUserStories(String uid) {
    initUserStoriesStream(uid, restart: true);
  }

  // ===== REFRESH DAN DETAIL CERITA =====
  Future<void> refreshPublicStories() async {
    _publicState = ViewState.loading;
    _publicErrorMessage = null;
    notifyListeners();

    try {
      final stories = await _firestoreService.getPublishedStories();
      _publicStories = stories;
      _publicState = storyListStateFor(stories);
    } catch (error) {
      _publicState = storyListStateFor(_publicStories, error: error);
      _publicErrorMessage =
          error.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> refreshUserStories(String uid) async {
    if (uid.isEmpty) return;
    if (_userStoriesUid != uid) {
      initUserStoriesStream(uid);
      return;
    }

    _userStoriesState = ViewState.loading;
    _userStoriesErrorMessage = null;
    notifyListeners();

    try {
      final stories = await _firestoreService.getUserStories(uid);
      if (_userStoriesUid == uid) {
        _userStories = stories;
        _userStoriesState = storyListStateFor(stories);
        _userStoriesErrorMessage = null;
      }
    } catch (error) {
      if (_userStoriesUid == uid) {
        _userStoriesState = storyListStateFor(_userStories, error: error);
        _userStoriesErrorMessage =
            error.toString().replaceFirst('Exception: ', '');
      }
    }
    notifyListeners();
  }

  void selectStory(StoryModel story) {
    _selectedStory = story;
    _detailState = ViewState.loaded;
    _detailErrorMessage = null;
    notifyListeners();
  }

  Future<void> fetchStoryById(String storyId) async {
    _detailState = ViewState.loading;
    _detailErrorMessage = null;
    notifyListeners();

    try {
      _selectedStory = await _firestoreService.getStoryById(storyId);
      _detailState =
          _selectedStory == null ? ViewState.empty : ViewState.loaded;
    } catch (error) {
      _detailState = ViewState.error;
      _detailErrorMessage = error.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  // ===== FILTER CERITA =====
  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setUserStatusFilter(String status) {
    _selectedUserStatus = status;
    notifyListeners();
  }

  // ===== CREATE, UPDATE, DELETE =====
  Future<bool> createStory({
    required String title,
    required String content,
    required String category,
    String? location,
    required String authorId,
    required String authorName,
  }) {
    return _runAction(
      () async {
        final storyId = _firestoreService.generateStoryId();
        await _firestoreService.createStory(
          storyId: storyId,
          title: title,
          content: content,
          category: category,
          location: location,
          authorId: authorId,
          authorName: authorName,
        );
      },
      'Cerita berhasil dikirim! Menunggu pemeriksaan dari admin (pending).',
    );
  }

  Future<bool> updateStory({
    required String storyId,
    required String authorId,
    required String title,
    required String content,
    required String category,
    String? location,
  }) {
    return _runAction(
      () => _firestoreService.updateStory(
        storyId: storyId,
        authorId: authorId,
        title: title,
        content: content,
        category: category,
        location: location,
      ),
      'Perubahan cerita berhasil disimpan dan menunggu moderasi admin.',
    );
  }

  Future<bool> deleteStory({
    required String storyId,
    required String authorId,
    String? imagePath,
    bool isAdmin = false,
  }) {
    return _runAction(() async {
      await _firestoreService.deleteStory(
        storyId: storyId,
        authorId: authorId,
        isAdmin: isAdmin,
      );
      if (imagePath != null && imagePath.isNotEmpty) {
        await _storageService.deleteStoryImage(imagePath);
      }
    }, 'Cerita berhasil dihapus.');
  }

  // ===== AKSI DAN ERROR =====
  Future<bool> _runAction(
    Future<void> Function() action,
    String successMessage,
  ) async {
    _actionState = ViewState.loading;
    _actionErrorMessage = null;
    _actionSuccessMessage = null;
    notifyListeners();

    try {
      await action();
      _actionState = ViewState.loaded;
      _actionSuccessMessage = successMessage;
      return true;
    } catch (error) {
      _actionState = ViewState.error;
      _actionErrorMessage = error.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      notifyListeners();
    }
  }

  void clearActionError() {
    _actionErrorMessage = null;
    if (_actionState == ViewState.error) _actionState = ViewState.initial;
    notifyListeners();
  }

  void clearSuccessMessage() {
    _actionSuccessMessage = null;
    notifyListeners();
  }

  // ===== SINKRONISASI AUTH PENGGUNA =====
  String? get userStoriesUid => _userStoriesUid;

  void syncUser(String? uid) {
    if (_isDisposed) return;
    final normalizedUid = (uid == null || uid.trim().isEmpty) ? null : uid;
    if (normalizedUid == null) {
      if (_userStoriesSubscription != null ||
          _userStoriesUid != null ||
          _userStories.isNotEmpty) {
        ++_userStoriesStreamGeneration;
        unawaited(_userStoriesSubscription?.cancel());
        _userStoriesSubscription = null;
        _userStoriesUid = null;
        _userStories = [];
        _userStoriesState = ViewState.initial;
        _userStoriesErrorMessage = null;
        notifyListeners();
      }
      return;
    }

    if (_userStoriesUid != null && _userStoriesUid != normalizedUid) {
      initUserStoriesStream(normalizedUid, restart: true);
    }
  }

  // ===== DISPOSE SUBSCRIPTION =====
  @override
  void dispose() {
    _isDisposed = true;
    ++_publicStreamGeneration;
    ++_userStoriesStreamGeneration;
    unawaited(_publicStoriesSubscription?.cancel());
    unawaited(_userStoriesSubscription?.cancel());
    super.dispose();
  }
}
