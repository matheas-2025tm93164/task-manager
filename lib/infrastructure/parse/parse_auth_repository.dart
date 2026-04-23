import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart'
    as parse_sdk;

import '../../domain/repositories/auth_repository.dart'
    show AuthException, AuthRepository;
import '../../domain/value_objects/student_email.dart' show StudentEmail;
import 'parse_session_invalidation.dart';

class ParseAuthRepository implements AuthRepository {
  @override
  Future<bool> hasSession() async {
    final u = await parse_sdk.ParseUser.currentUser() as parse_sdk.ParseUser?;
    if (u == null) {
      return false;
    }
    try {
      final res = await u.getUpdatedUser();
      if (res.success == true) {
        return true;
      }
      if (ParseSessionInvalidation.isInvalidSessionToken(res)) {
        await ParseSessionInvalidation.onInvalidIfNeeded(
          res,
          notifyListeners: false,
        );
        return false;
      }
    } on Exception {
      // Keep optimistic session; list load will error if the network is still down.
    }
    return true;
  }

  @override
  Future<void> signIn(StudentEmail email, String password) async {
    final u = _userFrom(email, password);
    final res = await u.login();
    if (res.success != true) {
      throw AuthException(
        'Invalid user or password',
        cause: res.error,
      );
    }
  }

  @override
  Future<void> signOut() async {
    final current =
        await parse_sdk.ParseUser.currentUser() as parse_sdk.ParseUser?;
    if (current == null) {
      return;
    }
    final res = await current.logout();
    if (res.success != true) {
      throw AuthException('Could not sign out. Try again.', cause: res.error);
    }
  }

  @override
  Future<void> signUp(StudentEmail email, String password) async {
    _validatePassword(password);
    final u = _userFrom(email, password);
    final res = await u.signUp();
    if (res.success != true) {
      throw AuthException(
        'Registration did not complete. The account may already exist.',
        cause: res.error,
      );
    }
  }

  parse_sdk.ParseUser _userFrom(StudentEmail email, String password) {
    return parse_sdk.ParseUser(
      email.value,
      password,
      email.value,
    )..username = email.value;
  }

  void _validatePassword(String password) {
    const min = 6;
    if (password.length < min) {
      throw const AuthException('Use a password of at least $min characters.');
    }
  }
}
