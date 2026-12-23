import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
import 'package:trackiva/services/auth_service.dart';

void main() {
  test('maps invalid credentials to a friendly sign-in error', () {
    final failure = mapAuthError(
      const AuthException(
        'Invalid login credentials',
        code: 'invalid_credentials',
      ),
    );
    expect(failure.code, AuthFailureCode.invalidCredentials);
    expect(failure.message, 'Incorrect email or password. Please try again.');
  });

  test('maps duplicate email sign-ups to a clear message', () {
    final failure = mapAuthError(
      const AuthException('User already registered'),
    );
    expect(failure.code, AuthFailureCode.emailInUse);
    expect(failure.message, contains('already exists'));
  });

  test('maps weak password exceptions to a friendly message', () {
    final failure = mapAuthError(
      AuthWeakPasswordException(
        message: 'Password is too weak',
        statusCode: '422',
        reasons: const ['length'],
      ),
    );
    expect(failure.code, AuthFailureCode.weakPassword);
    expect(failure.message, contains('Password is too weak'));
  });

  test('maps network failures to a connection error', () {
    final failure = mapAuthError(AuthRetryableFetchException());
    expect(failure.code, AuthFailureCode.network);
    expect(failure.message, contains('internet connection'));
  });

  test('maps unconfirmed email and rate limits', () {
    expect(
      mapAuthError(
        const AuthException('Email not confirmed', code: 'email_not_confirmed'),
      ).code,
      AuthFailureCode.emailNotConfirmed,
    );
    expect(
      mapAuthError(
        const AuthException(
          'Email rate limit exceeded',
          code: 'over_email_send_rate_limit',
        ),
      ).code,
      AuthFailureCode.rateLimited,
    );
  });

  test('preserves existing AuthFailure instances', () {
    const original = AuthFailure(
      'Already mapped',
      code: AuthFailureCode.usernameTaken,
    );
    expect(mapAuthError(original), same(original));
  });

  test('AuthUser exposes username as display name with email fallback', () {
    const named = AuthUser(
      id: '1',
      email: 'named@example.com',
      username: 'named',
    );
    const fallback = AuthUser(id: '2', email: 'fallback@example.com');
    expect(named.displayName, 'named');
    expect(fallback.displayName, 'fallback@example.com');
  });
}
