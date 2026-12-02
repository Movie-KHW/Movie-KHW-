// ===== IMPORT LIBRARY =====
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/story_model.dart';
import '../services/firestore_service.dart';
import '../utils/app_constants.dart';
import '../utils/view_state.dart';

// ===== PROVIDER MODERASI ADMIN (ANGGOTA 4 - HANIN FADHILAH) =====
class ModerationProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  // ===== STATE MODERASI =====
  List<StoryModel> _allStories = [];
  List<StoryModel> _pendingStories = [];
  List<StoryModel> _publishedStories = [];
  List<StoryModel> _rejectedStories = [];
  StoryModel? _selectedStory;

  // ===== VIEW STATE =====
  ViewState _queueState = ViewState.initial;
  ViewState _statsState = ViewState.initial;
  ViewState _actionState = ViewState.initial;
  String? _queueErrorMessage;
  String? _statsErrorMessage;
  String? _errorMessage;
  String? _actionSuccessMessage;

  // Subscription stream Firestore untuk dispose subscription (UTS P03)
  StreamSubscription<List<StoryModel>>? _moderationStoriesSubscription;
  StreamSubscription<List<StoryModel>>? _pendingStoriesSubscription;

  ModerationProvider({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService() {
    initModerationStreams();
  }

  // ===== GETTER STATE =====
  List<StoryModel> get allStories => _allStories;
  List<StoryModel> get pendingStories => _pendingStories;
  List<StoryModel> get publishedStories => _publishedStories;
  List<StoryModel> get rejectedStories => _rejectedStories;
  StoryModel? get selectedStory => _selectedStory;

  ViewState get queueState => _queueState;
  ViewState get statsState => _statsState;
  ViewState get actionState => _actionState;
  ViewState get viewState => _queueState;
  bool get isLoading => _queueState.isLoading;
  bool get isLoaded => _queueState.isLoaded;
  bool get isError => _queueState.hasError;
  bool get isEmpty => _queueState.isEmpty;
  bool get isActionLoading => _actionState.isLoading;

  String? get queueErrorMessage => _queueErrorMessage;
  String? get statsErrorMessage => _statsErrorMessage;
  String? get errorMessage => _errorMessage;
  String? get actionSuccessMessage => _actionSuccessMessage;

  // Statistik cerita untuk dashboard admin
  int get pendingCount => _pendingStories.length;
  int get publishedCount => _publishedStories.length;
  int get rejectedCount => _rejectedStories.length;
  int get totalCount => _allStories.length;

  // ===== MEMUAT CERITA PENDING & SEMUA CERITA =====
  // Mendengarkan perubahan Firestore secara realtime menggunakan Stream snapshots
  void initModerationStreams() {
    _queueState = ViewState.loading;
    _statsState = ViewState.loading;
    _errorMessage = null;
    _queueErrorMessage = null;
    _statsErrorMessage = null;
    notifyListeners();

    // Batalkan langganan sebelumnya jika ada
    _moderationStoriesSubscription?.cancel();
    _pendingStoriesSubscription?.cancel();

    // 1. Stream semua cerita untuk menghitung ringkasan statistik
    _moderationStoriesSubscription = _firestoreService
        .getAllStoriesForModeration()
        .listen(
      (stories) {
        _allStories = stories;
        _publishedStories = stories.where((s) => s.isPublished).toList();
        _rejectedStories = stories.where((s) => s.isRejected).toList();

        _statsState = _allStories.isEmpty ? ViewState.empty : ViewState.loaded;
        _statsErrorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _statsState = ViewState.error;
        _statsErrorMessage = 'Gagal memuat statistik cerita moderasi: $error';
        notifyListeners();
      },
    );

    // 2. Stream khusus cerita berstatus pending untuk antrian verifikasi utama
    _pendingStoriesSubscription = _firestoreService
        .getAllPendingStories()
        .listen(
      (stories) {
        _pendingStories = stories;
        _queueState = stories.isEmpty ? ViewState.empty : ViewState.loaded;
        _queueErrorMessage = null;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _queueState = ViewState.error;
        _queueErrorMessage = 'Gagal memuat antrian cerita pending: $error';
        _errorMessage = 'Gagal memuat antrian cerita pending: $error';
        notifyListeners();
      },
    );
  }

  // Coba ulang memuat stream jika terjadi error koneksi
  void retry() {
    initModerationStreams();
  }

  // Memilih cerita untuk pratinjau detail sebelum moderasi
  void selectStory(StoryModel? story) {
    _selectedStory = story;
    notifyListeners();
  }

  // ===== MENYETUJUI CERITA =====
  // Mengubah status menjadi 'published', mencatat UID admin, dan waktu persetujuan
  Future<bool> approveStory({
    required String storyId,
    required String adminUid,
  }) async {
    if (adminUid.trim().isEmpty) {
      _errorMessage = 'Sesi admin tidak valid. Silakan login kembali.';
      notifyListeners();
      return false;
    }

    _setActionLoading(true);
    _clearMessages();

    try {
      await _firestoreService.moderateStory(
        storyId: storyId,
        status: AppConstants.statusPublished,
        moderationNote: null,
        reviewedBy: adminUid,
      );

      _actionSuccessMessage = 'Cerita berhasil disetujui dan diterbitkan untuk publik.';
      _setActionLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _actionState = ViewState.error;
      notifyListeners();
      return false;
    }
  }

  // ===== MENOLAK CERITA =====
  // Mengubah status menjadi 'rejected', mencatat alasan penolakan, UID admin, dan waktu
  Future<bool> rejectStory({
    required String storyId,
    required String adminUid,
    required String rejectionNote,
  }) async {
    final note = rejectionNote.trim();
    if (note.isEmpty) {
      _errorMessage = 'Catatan penolakan wajib diisi untuk memberikan alasan kepada penulis.';
      notifyListeners();
      return false;
    }

    if (adminUid.trim().isEmpty) {
      _errorMessage = 'Sesi admin tidak valid. Silakan login kembali.';
      notifyListeners();
      return false;
    }

    _setActionLoading(true);
    _clearMessages();

    try {
      await _firestoreService.moderateStory(
        storyId: storyId,
        status: AppConstants.statusRejected,
        moderationNote: note,
        reviewedBy: adminUid,
      );

      _actionSuccessMessage = 'Cerita telah ditolak dengan catatan evaluasi.';
      _setActionLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _actionState = ViewState.error;
      notifyListeners();
      return false;
    }
  }

  // ===== HELPER STATE & PESAN =====
  void _setActionLoading(bool value) {
    _actionState = value ? ViewState.loading : ViewState.loaded;
    notifyListeners();
  }

  void _clearMessages() {
    _errorMessage = null;
    _actionSuccessMessage = null;
  }

  void clearErrorMessage() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSuccessMessage() {
    _actionSuccessMessage = null;
    notifyListeners();
  }

  // ===== DISPOSE SUBSCRIPTION =====
  @override
  void dispose() {
    // Membatalkan seluruh stream subscription Firestore agar tidak terjadi memory leak (UTS P03)
    _moderationStoriesSubscription?.cancel();
    _pendingStoriesSubscription?.cancel();
    _allStories.clear();
    _pendingStories.clear();
    _publishedStories.clear();
    _rejectedStories.clear();
    super.dispose();
  }
}
