// ===== PENGUJIAN VIEW STATE AUTENTIKASI =====
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:khw_movie/models/user_model.dart';
import 'package:khw_movie/providers/auth_provider.dart';
import 'package:khw_movie/services/auth_service.dart';
import 'package:khw_movie/utils/view_state.dart';

void main() {
  final userModel = UserModel(
    uid: 'user-test',
    displayName: 'Pengguna Tes',
    email: 'test@example.com',
    role: 'user',
    createdAt: DateTime(2026),
  );

  test('sesi anonim dan login sukses berpindah ke state loaded', () async {
    final provider = AuthProvider(authService: FakeAuthService(userModel));
    addTearDown(provider.dispose);

    expect(provider.actionState, ViewState.initial);
    await Future<void>.delayed(Duration.zero);
    expect(provider.sessionState, ViewState.empty);

    final success = await provider.login(
      email: userModel.email,
      password: 'password',
    );

    expect(success, isTrue);
    expect(provider.actionState, ViewState.loaded);
    expect(provider.sessionState, ViewState.loaded);
    expect(provider.userModel, userModel);
  });

  test('aksi login gagal berpindah ke state error', () async {
    final provider = AuthProvider(
      authService: FakeAuthService(
        userModel,
        loginError: Exception('Kredensial tidak valid'),
      ),
    );
    addTearDown(provider.dispose);
    await Future<void>.delayed(Duration.zero);

    final success = await provider.login(
      email: userModel.email,
      password: 'salah',
    );

    expect(success, isFalse);
    expect(provider.actionState, ViewState.error);
    expect(provider.errorMessage, 'Kredensial tidak valid');
  });

  test('registrasi mempertahankan userModel meski stream auth emit di tengah proses', () async {
    final authController = StreamController<User?>.broadcast();
    addTearDown(authController.close);

    final provider = AuthProvider(
      authService: FakeAuthService(
        userModel,
        authStream: authController.stream,
        onRegisterEmit: () => authController.add(null),
      ),
    );
    addTearDown(provider.dispose);

    authController.add(null);
    await Future<void>.delayed(Duration.zero);

    final success = await provider.register(
      name: userModel.displayName,
      email: userModel.email,
      password: 'password123',
    );

    expect(success, isTrue);
    expect(provider.sessionState, ViewState.loaded);
    expect(provider.actionState, ViewState.loaded);
    expect(provider.userModel, userModel);
  });

  test('logout mengosongkan sesi dan userModel ke state empty', () async {
    final provider = AuthProvider(authService: FakeAuthService(userModel));
    addTearDown(provider.dispose);
    await Future<void>.delayed(Duration.zero);

    await provider.login(email: userModel.email, password: 'password');
    expect(provider.sessionState, ViewState.loaded);

    await provider.logout();
    expect(provider.sessionState, ViewState.empty);
    expect(provider.actionState, ViewState.empty);
    expect(provider.userModel, isNull);
  });
}

// ===== FAKE AUTH SERVICE TANPA FIREBASE =====
class FakeAuthService implements AuthService {
  FakeAuthService(
    this.userModel, {
    this.loginError,
    Stream<User?>? authStream,
    this.onRegisterEmit,
  }) : _authStream = authStream;

  final UserModel userModel;
  final Object? loginError;
  final Stream<User?>? _authStream;
  final void Function()? onRegisterEmit;

  @override
  Stream<User?> get authStateChanges =>
      _authStream ?? Stream<User?>.value(null);

  @override
  User? get currentFirebaseUser => null;

  @override
  Future<UserModel> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    onRegisterEmit?.call();
    await Future<void>.delayed(Duration.zero);
    return userModel;
  }

  @override
  Future<UserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final error = loginError;
    if (error != null) {
      throw error;
    }
    return userModel;
  }

  @override
  Future<UserModel?> getUserProfile(String uid) async => userModel;

  @override
  Future<void> signOut() async {}
}
