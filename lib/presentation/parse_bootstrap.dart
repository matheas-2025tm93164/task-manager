import 'package:flutter/foundation.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import '../core/config/app_env.dart';

/// Initializes the Parse/Back4App client. Call once before any Parse calls.
Future<void> initParseClient(ApplicationEnv env) async {
  await Parse().initialize(
    env.appId,
    env.serverUrl,
    clientKey: env.clientKey,
    debug: kDebugMode,
    liveQueryUrl: env.liveQueryUrl,
    autoSendSessionId: true,
  );
}
