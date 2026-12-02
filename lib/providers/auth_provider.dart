// ===== IMPORT LIBRARY =====
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/view_state.dart';

// ===== PROVIDER AUTENTIKASI =====
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  // State internal
  UserModel? _userModel;
  User? _firebaseUser;
  ViewState _sessionState = ViewState.loading;
  ViewState _actionState = ViewState.initial;
  String? _errorMessage;
  bool _isAuthenticating = false;

  // Subscription untuk mendengarkan stream autentikasi Firebase
  StreamSubscription<User?>? _authSubscription;

  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService() {
    _initAuthStateListener();
  }

  // ===== GETTER STATE =====
  UserModel? get userModel => _userModel;
  User? get firebaseUser => _firebaseUser;
  ViewState get sessionState => _sessionState;
  ViewState get actionState => _actionState;
  bool get isLoading => _sessionState.isLoading || _actionState.isLoading;
  bool get isInitialized =>
      _sessionState != ViewState.initial && !_sessionState.isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _firebaseUser != null;
  bool get isAdmin => _userModel?.isAdmin ?? false;

  // ===== MEMERIKSA STATUS LOGIN (STREAM LISTENER) =====
  void _initAuthStateListener() {
    _authSubscription = _authService.authStateChanges.listen(
      _handleAuthStateChanged,
      onError: (Object error, StackTrace stackTrace) {
        _errorMessage = _formatError(error);
        _sessionState = ViewState.error;
        notifyListeners();
      },
    );
  }

  Future<void> _handleAuthStateChanged(User? user) async {
    // Abaikan emisi stream sementara selama proses login/register/logout berjalan
    // agar tidak membaca dokumen profil sebelum registrasi selesai menulis ke Firestore.
    if (_isAuthenticating) {
      return;
    }

    _sessionState = ViewState.loading;
    _firebaseUser = user;
    notifyListeners();

    try {
      _userModel = user == null
          ? null
          : await _authService.getUserProfile(user.uid);
      _errorMessage = null;
      _sessionState = user == null ? ViewState.empty : ViewState.loaded;
    } catch (error) {
      _userModel = null;
      _errorMessage = _formatError(error);
      _sessionState = ViewState.error;
    }

    notifyListeners();
  }

  // ===== MEMBUAT AKUN =====
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isAuthenticating = true;
    _setActionState(ViewState.loading);
    _clearErrorMessage();

    try {
      final newUser = await _authService.registerWithEmailAndPassword(
        name: name,
        email: email,
        password: password,
      );
      _userModel = newUser;
      _firebaseUser = _authService.currentFirebaseUser;
      _sessionState = ViewState.loaded;
      _setActionState(ViewState.loaded);
      return true;
    } catch (e) {
      _userModel = null;
      _firebaseUser = _authService.currentFirebaseUser;
      _sessionState = _firebaseUser == null ? ViewState.empty : _sessionState;
      _errorMessage = _formatError(e);
      _setActionState(ViewState.error);
      return false;
    } finally {
      _isAuthenticating = false;
    }
  }

  // ===== LOGIN KE APLIKASI =====
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isAuthenticating = true;
    _setActionState(ViewState.loading);
    _clearErrorMessage();

    try {
      final user = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _userModel = user;
      _firebaseUser = _authService.currentFirebaseUser;
      _sessionState = ViewState.loaded;
      _setActionState(ViewState.loaded);
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      _setActionState(ViewState.error);
      return false;
    } finally {
      _isAuthenticating = false;
    }
  }

  // ===== LOGOUT DARI APLIKASI =====
  Future<void> logout() async {
    _isAuthenticating = true;
    _setActionState(ViewState.loading);
    _clearErrorMessage();
    try {
      await _authService.signOut();
      _userModel = null;
      _firebaseUser = null;
      _sessionState = ViewState.empty;
      _setActionState(ViewState.empty);
    } catch (e) {
      _errorMessage = _formatError(e);
      _setActionState(ViewState.error);
    } finally {
      _isAuthenticating = false;
    }
  }

  // ===== MEMPERBARUI DATA PROFIL =====
  Future<void> reloadUserProfile() async {
    if (_firebaseUser == null) return;
    try {
      final updated = await _authService.getUserProfile(_firebaseUser!.uid);
      if (updated != null) {
        _userModel = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error reload profile: $e');
    }
  }

  // ===== PEMBERSIH ERROR & HELPER STATE =====
  void clearError() {
    _clearErrorMessage();
    if (_actionState == ViewState.error) {
      _actionState = ViewState.initial;
    }
    notifyListeners();
  }

  void _clearErrorMessage() {
    _errorMessage = null;
  }

  String _formatError(Object error) =>
      error.toString().replaceAll('Exception: ', '');

  void _setActionState(ViewState state) {
    _actionState = state;
    notifyListeners();
  }

  // ===== DISPOSE SUBSCRIPTION =====
  @override
  void dispose() {
    // Membatalkan langganan stream agar tidak terjadi kebocoran memori (memory leak)
    _authSubscription?.cancel();
    super.dispose();
  }
}
