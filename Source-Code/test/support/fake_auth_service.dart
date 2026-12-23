import 'dart:async';

import 'package:trackiva/services/auth_service.dart';

class FakeAuthService implements AuthService {
  AuthUser? _currentUser;
  final StreamController<AuthUser?> _authStateController =
      StreamController<AuthUser?>.broadcast(sync: true);

  Object? signInError;
  Object? signUpError;
  Object? signOutError;
  Object? resetPasswordError;
  Completer<void>? signInGate;
  Completer<void>? signUpGate;
  bool signUpCreatesSession = true;

  int signInCalls = 0;
  int signUpCalls = 0;
  int signOutCalls = 0;
  int resetPasswordCalls = 0;
  String? lastEmail;
  String? lastPassword;
  String? lastUsername;

  FakeAuthService({AuthUser? initialUser}) : _currentUser = initialUser;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> get authStateChanges => _authStateController.stream;

  void setUser(AuthUser? user) {
    _currentUser = user;
    _authStateController.add(user);
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    lastEmail = email;
    lastPassword = password;
    if (signInGate != null) await signInGate!.future;
    if (signInError != null) throw signInError!;
    final normalizedEmail = email.trim();
    final user = AuthUser(
      id: 'user-${normalizedEmail.hashCode}',
      email: normalizedEmail,
      username: normalizedEmail.split('@').first,
    );
    setUser(user);
    return user;
  }

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
    String? username,
  }) async {
    signUpCalls++;
    lastEmail = email;
    lastPassword = password;
    lastUsername = username;
    if (signUpGate != null) await signUpGate!.future;
    if (signUpError != null) throw signUpError!;
    final normalizedEmail = email.trim();
    final normalizedUsername = username?.trim();
    final user = AuthUser(
      id: 'user-${normalizedEmail.hashCode}',
      email: normalizedEmail,
      username: normalizedUsername == null || normalizedUsername.isEmpty
          ? null
          : normalizedUsername,
    );
    if (signUpCreatesSession) setUser(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    if (signOutError != null) throw signOutError!;
    setUser(null);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    resetPasswordCalls++;
    lastEmail = email;
    if (resetPasswordError != null) throw resetPasswordError!;
  }

  Future<void> dispose() => _authStateController.close();
}
