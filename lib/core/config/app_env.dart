import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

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

  static const String kAssetEnvFile = 'config/app.env';

  static bool _isUnset(String? value) => value == null || value.trim().isEmpty;

  static String _resolve(String k, {required String d}) {
    final override = _fromDefine(k);
    if (!_isUnset(override)) {
      return override.trim();
    }
    return d.trim();
  }

  static String _fromDefine(String k) {
    return switch (k) {
      kAppId => const String.fromEnvironment(kAppId, defaultValue: ''),
      kClientKey => const String.fromEnvironment(kClientKey, defaultValue: ''),
      kServerUrl => const String.fromEnvironment(kServerUrl, defaultValue: ''),
      kLiveQueryUrl =>
        const String.fromEnvironment(kLiveQueryUrl, defaultValue: ''),
      _ => '',
    };
  }

  static Future<ApplicationEnv> load() async {
    await dotenv.load(fileName: kAssetEnvFile);
    final id = _resolve(kAppId, d: dotenv.get(kAppId, fallback: ''));
    final key = _resolve(kClientKey, d: dotenv.get(kClientKey, fallback: ''));
    final server =
        _resolve(kServerUrl, d: dotenv.get(kServerUrl, fallback: ''));
    final wss =
        _resolve(kLiveQueryUrl, d: dotenv.get(kLiveQueryUrl, fallback: ''));

    if (_isUnset(id) || _isUnset(key) || _isUnset(server) || _isUnset(wss)) {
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
