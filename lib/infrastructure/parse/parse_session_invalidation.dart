import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart' as p;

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
