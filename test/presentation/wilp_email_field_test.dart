import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:task_manager/infrastructure/parse/parse_auth_repository.dart';
import 'package:task_manager/presentation/app_auth.dart';
import 'package:task_manager/presentation/auth/login_page.dart';
import 'package:task_manager/presentation/providers.dart'
    show appAuthStateProvider;
import 'package:task_manager/presentation/routing/app_router.dart'
    show kRouteLogin;

void main() {
  testWidgets('Login shows validation error for non WILP email', (
    WidgetTester tester,
  ) async {
    // Arrange: minimal router; sign-in is not called while email is invalid
    final auth = AppAuthState(ParseAuthRepository());
    final GoRouter router = GoRouter(
      initialLocation: kRouteLogin,
      routes: <RouteBase>[
        GoRoute(
          path: kRouteLogin,
          builder: (c, s) => const LoginPage(),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          appAuthStateProvider.overrideWithValue(auth),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    // Act: invalid email and valid password length, then submit
    await tester.enterText(
      find.byKey(const Key('email')),
      'x@gmail.com',
    );
    await tester.enterText(
      find.byKey(const Key('password')),
      '1234567',
    );
    await tester.tap(find.byKey(const Key('signIn')));
    await tester.pumpAndSettle();

    // Assert: WILP domain error from email field validator
    expect(find.textContaining('wilp'), findsWidgets);
  });
}
