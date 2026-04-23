import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Loads [ApplicationEnv] from the bundled [config/app.env.example] and optional
/// `--dart-define=KEY=value` overrides (so secrets are not committed).
@immutable
class ApplicationEnv {
  const ApplicationEnv({
    required this.appId,
    required this.clientKey,
    required this.serverUrl,
    required this.liveQueryUrl,
  });

  final String appId;
  final String clientKey;
  final String serverUrl;
  final String liveQueryUrl;

  static const String kAppId = 'BACK4APP_APP_ID';
  static const String kClientKey = 'BACK4APP_CLIENT_KEY';
  static const String kServerUrl = 'BACK4APP_SERVER_URL';
  static const String kLiveQueryUrl = 'BACK4APP_LIVE_QUERY_URL';

  static const String kAssetEnvFile = 'config/app.env.example';

  static bool _isUnset(String? value) {
    if (value == null) {
      return true;
    }
    return value.trim().isEmpty;
  }

  /// [fromEnvironment] overrides [dotenv] (use in CI/CLI without a local file).
  static String _resolve(String k, {required String d}) {
    final override = _fromDefine(k);
    if (!_isUnset(override)) {
      return override.trim();
    }
    return d.trim();
  }

  static String _fromDefine(String k) {
    if (k == kAppId) {
      return const String.fromEnvironment(kAppId, defaultValue: '');
    }
    if (k == kClientKey) {
      return const String.fromEnvironment(kClientKey, defaultValue: '');
    }
    if (k == kServerUrl) {
      return const String.fromEnvironment(kServerUrl, defaultValue: '');
    }
    if (k == kLiveQueryUrl) {
      return const String.fromEnvironment(kLiveQueryUrl, defaultValue: '');
    }
    return '';
  }

  static Future<ApplicationEnv> load() async {
    await dotenv.load(fileName: kAssetEnvFile);
    var id = _resolve(
      kAppId,
      d: dotenv.get(kAppId, fallback: ''),
    );
    var key = _resolve(
      kClientKey,
      d: dotenv.get(kClientKey, fallback: ''),
    );
    var server = _resolve(
      kServerUrl,
      d: dotenv.get(kServerUrl, fallback: ''),
    );
    var wss = _resolve(
      kLiveQueryUrl,
      d: dotenv.get(kLiveQueryUrl, fallback: ''),
    );

    if (_isUnset(id) ||
        _isUnset(key) ||
        _isUnset(server) ||
        _isUnset(wss)) {
      throw const FormatException(
        'Set the four Back4App keys, for example: '
        'flutter run --dart-define=BACK4APP_APP_ID=... (see README).',
      );
    }
    return ApplicationEnv(
      appId: id,
      clientKey: key,
      serverUrl: server,
      liveQueryUrl: wss,
    );
  }
}
