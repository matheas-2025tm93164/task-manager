import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/config/app_env.dart';
import 'infrastructure/parse/parse_auth_repository.dart';
import 'infrastructure/parse/parse_session_invalidation.dart';
import 'presentation/app_auth.dart';
import 'presentation/app_widget.dart';
import 'presentation/parse_bootstrap.dart';
import 'presentation/providers.dart' show appAuthStateProvider;
import 'presentation/routing/app_router.dart' show buildAppRouter;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final ApplicationEnv env = await ApplicationEnv.load();
    await initParseClient(env);
  } on FormatException catch (e) {
    runApp(ConfigErrorApp(message: e.message));
    return;
  } catch (e) {
    runApp(ConfigErrorApp(message: e.toString()));
    return;
  }
  final AppAuthState auth = AppAuthState(ParseAuthRepository());
  ParseSessionInvalidation.onSessionInvalid = auth.markLoggedOut;
  await auth.checkSession();
  final GoRouter router = buildAppRouter(auth);
  runApp(
    ProviderScope(
      overrides: <Override>[
        appAuthStateProvider.overrideWithValue(auth),
      ],
      child: TaskManagerApp(router: router),
    ),
  );
}

class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              message,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
