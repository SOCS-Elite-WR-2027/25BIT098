import 'package:supabase_flutter/supabase_flutter.dart';

enum AuthFailureCode {
  invalidCredentials,
  emailInUse,
  usernameTaken,
  weakPassword,
  invalidEmail,
  emailNotConfirmed,
  rateLimited,
  signUpDisabled,
  network,
  unknown,
}

class AuthFailure implements Exception {
  final String message;
  final AuthFailureCode code;

  const AuthFailure(this.message, {this.code = AuthFailureCode.unknown});

  @override
  String toString() => message;
}

class AuthUser {
  final String id;
  final String email;
  final String? username;

  const AuthUser({required this.id, required this.email, this.username});

  String get displayName {
    final name = username?.trim() ?? '';
    return name.isEmpty ? email : name;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthUser &&
          other.id == id &&
          other.email == email &&
          other.username == username;

  @override
  int get hashCode => Object.hash(id, email, username);
}

abstract class AuthService {
  AuthUser? get currentUser;

  Stream<AuthUser?> get authStateChanges;

  Future<AuthUser> signUp({
    required String email,
    required String password,
    String? username,
  });

  Future<AuthUser> signIn({required String email, required String password});

  Future<void> signOut();

  Future<void> sendPasswordResetEmail(String email);
}

class SupabaseAuthService implements AuthService {
  SupabaseClient get _client => Supabase.instance.client;

  @override
  AuthUser? get currentUser {
    final user = _client.auth.currentUser;
    return user == null ? null : _toAuthUser(user);
  }

  @override
  Stream<AuthUser?> get authStateChanges => _client.auth.onAuthStateChange
      .map(
        (state) => state.session?.user == null
            ? null
            : _toAuthUser(state.session!.user),
      )
      .distinct();

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
    String? username,
  }) async {
    try {
      final trimmedUsername = username?.trim();
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: trimmedUsername == null || trimmedUsername.isEmpty
            ? null
            : {'username': trimmedUsername},
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure(
          'Could not create your account. Please try again.',
        );
      }
      return _toAuthUser(user);
    } catch (error) {
      throw mapAuthError(error);
    }
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure(
          'Could not sign in. Please try again.',
          code: AuthFailureCode.unknown,
        );
      }
      return _toAuthUser(user);
    } catch (error) {
      throw mapAuthError(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (error) {
      // GoTrue clears the local session before revoking it remotely. If the
      // revocation request fails offline, the user is still signed out locally.
      if (_client.auth.currentUser == null) return;
      throw mapAuthError(error);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
    } catch (error) {
      throw mapAuthError(error);
    }
  }

  static AuthUser _toAuthUser(User user) {
    final rawUsername = user.userMetadata?['username'];
    final username = rawUsername is String && rawUsername.trim().isNotEmpty
        ? rawUsername.trim()
        : null;
    return AuthUser(id: user.id, email: user.email ?? '', username: username);
  }
}

AuthFailure mapAuthError(Object error) {
  if (error is AuthFailure) return error;

  if (error is AuthWeakPasswordException) {
    return const AuthFailure(
      'Password is too weak. Use at least 6 characters with letters and numbers.',
      code: AuthFailureCode.weakPassword,
    );
  }

  if (error is AuthRetryableFetchException) {
    return const AuthFailure(
      'Unable to reach the server. Check your internet connection and try again.',
      code: AuthFailureCode.network,
    );
  }

  if (error is AuthException) {
    final code = error.code?.toLowerCase() ?? '';
    final message = error.message.toLowerCase();

    if (code == 'invalid_credentials' ||
        message.contains('invalid login credentials') ||
        message.contains('invalid credentials')) {
      return const AuthFailure(
        'Incorrect email or password. Please try again.',
        code: AuthFailureCode.invalidCredentials,
      );
    }

    if (code == 'user_already_exists' ||
        code == 'email_exists' ||
        message.contains('already registered') ||
        message.contains('already been registered') ||
        message.contains('already exists')) {
      return const AuthFailure(
        'An account with this email already exists. Try signing in instead.',
        code: AuthFailureCode.emailInUse,
      );
    }

    if (message.contains('duplicate key') ||
        message.contains('profiles_username_key') ||
        message.contains('database error saving new user')) {
      return const AuthFailure(
        'That username or email is already in use. Please choose another.',
        code: AuthFailureCode.usernameTaken,
      );
    }

    if (code == 'weak_password' ||
        message.contains('weak password') ||
        message.contains('password should be') ||
        message.contains('password is too weak')) {
      return const AuthFailure(
        'Password is too weak. Use at least 6 characters with letters and numbers.',
        code: AuthFailureCode.weakPassword,
      );
    }

    if (code == 'email_not_confirmed' ||
        message.contains('email not confirmed')) {
      return const AuthFailure(
        'Please confirm your email address before signing in.',
        code: AuthFailureCode.emailNotConfirmed,
      );
    }

    if (code == 'validation_failed' ||
        message.contains('invalid email') ||
        message.contains('unable to validate email')) {
      return const AuthFailure(
        'Please enter a valid email address.',
        code: AuthFailureCode.invalidEmail,
      );
    }

    if (code == 'over_email_send_rate_limit' ||
        code == 'over_request_rate_limit' ||
        message.contains('rate limit') ||
        message.contains('too many requests')) {
      return const AuthFailure(
        'Too many attempts. Please wait a moment and try again.',
        code: AuthFailureCode.rateLimited,
      );
    }

    if (code == 'signup_disabled' ||
        code == 'email_provider_disabled' ||
        message.contains('signups not allowed') ||
        message.contains('signup is disabled')) {
      return const AuthFailure(
        'Email sign-up is currently disabled for this project.',
        code: AuthFailureCode.signUpDisabled,
      );
    }

    if (_looksLikeNetworkFailure(error)) {
      return const AuthFailure(
        'Unable to reach the server. Check your internet connection and try again.',
        code: AuthFailureCode.network,
      );
    }

    return const AuthFailure('Authentication failed. Please try again.');
  }

  if (_looksLikeNetworkFailure(error)) {
    return const AuthFailure(
      'Unable to reach the server. Check your internet connection and try again.',
      code: AuthFailureCode.network,
    );
  }

  return const AuthFailure('Something went wrong. Please try again.');
}

bool _looksLikeNetworkFailure(Object error) {
  final text = error.toString().toLowerCase();
  return text.contains('socketexception') ||
      text.contains('failed host lookup') ||
      text.contains('clientexception') ||
      text.contains('timeoutexception') ||
      text.contains('xmlhttprequest error') ||
      text.contains('network') ||
      (text.contains('connection') &&
          (text.contains('refused') ||
              text.contains('closed') ||
              text.contains('failed') ||
              text.contains('error')));
}
