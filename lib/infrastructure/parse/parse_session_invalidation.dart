import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart'
    as p;

/// Clears stored Parse user/session when the server returns [Invalid session token].
/// Wires [onSessionInvalid] from [main] to route the user to sign in again.
class ParseSessionInvalidation {
  static void Function()? onSessionInvalid;

  static bool isInvalidSessionToken(p.ParseResponse? r) {
    if (r == null) {
      return false;
    }
    return r.error?.code == p.ParseError.invalidSessionToken;
  }

  static Future<void> clearLocalUser() async {
    final u = await p.ParseUser.currentUser() as p.ParseUser?;
    u?.forgetLocalSession();
    if (u != null) {
      await u.deleteLocalUserData();
    }
  }

  /// If [r] is a failed response with a 209 invalid session, clears the local
  /// session. Calls [onSessionInvalid] when [notifyListeners] is true
  /// (e.g. user was already in the app); avoid notifying during [main] preflight.
  static Future<void> onInvalidIfNeeded(
    p.ParseResponse? r, {
    bool notifyListeners = true,
  }) async {
    if (r == null || r.success == true) {
      return;
    }
    if (!isInvalidSessionToken(r)) {
      return;
    }
    await clearLocalUser();
    if (notifyListeners) {
      onSessionInvalid?.call();
    }
  }
}
