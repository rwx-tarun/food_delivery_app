import 'dart:async';

import '../models/user_model.dart';

/// Abstraction over authentication. The UI/Bloc only depends on this
/// interface, so you can swap [MockAuthRepository] for a Firebase or
/// REST-backed implementation without touching anything else.
abstract class AuthRepository {
  /// Emits the current user (or null when signed out) on app start and
  /// whenever auth state changes.
  Stream<AppUser?> get authStateChanges;

  Future<AppUser> login({required String email, required String password});

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<AppUser> loginWithGoogle();

  Future<AppUser> loginWithApple();

  Future<void> logout();
}

/// In-memory stub for development/CI. Swap for FirebaseAuthRepository in main.dart.
class MockAuthRepository implements AuthRepository {
  AppUser? _current;
  final _controller = StreamController<AppUser?>.broadcast();

  @override
  Stream<AppUser?> get authStateChanges async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!email.contains('@') || password.length < 6) {
      throw const AuthException('Invalid email or password.');
    }
    _current = AppUser(
      id: 'u_1',
      name: email.split('@').first,
      email: email,
    );
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (name.trim().isEmpty) {
      throw const AuthException('Please enter your name.');
    }
    if (!email.contains('@') || password.length < 6) {
      throw const AuthException('Enter a valid email and a 6+ char password.');
    }
    _current = AppUser(id: 'u_1', name: name, email: email);
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<AppUser> loginWithGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    _current = const AppUser(
        id: 'google_1', name: 'Google User', email: 'user@gmail.com');
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<AppUser> loginWithApple() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    _current = const AppUser(
        id: 'apple_1',
        name: 'Apple User',
        email: 'user@privaterelay.appleid.com');
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _current = null;
    _controller.add(null);
  }
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
  @override
  String toString() => message;
}
