import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:task_manager/presentation/app_auth.dart';
import 'package:task_manager/presentation/auth/login_page.dart';
import 'package:task_manager/presentation/auth/register_page.dart';
import 'package:task_manager/presentation/tasks/task_list_page.dart';

const String kRouteLogin = '/login';
const String kRouteRegister = '/register';
const String kRouteTasks = '/tasks';

GoRouter buildAppRouter(AppAuthState auth) {
  return GoRouter(
    initialLocation: kRouteLogin,
    refreshListenable: auth,
    redirect: (BuildContext context, GoRouterState state) {
      if (!auth.isReady) {
        return null;
      }
      final p = state.matchedLocation;
      if (!_routeIsAuth(p) && !auth.isLoggedIn) {
        return kRouteLogin;
      }
      if (auth.isLoggedIn && (p == kRouteLogin || p == kRouteRegister)) {
        return kRouteTasks;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: kRouteLogin,
        builder: (c, s) => const LoginPage(),
      ),
      GoRoute(
        path: kRouteRegister,
        builder: (c, s) => const RegisterPage(),
      ),
      GoRoute(
        path: kRouteTasks,
        builder: (c, s) => const TaskListPage(),
      ),
    ],
  );
}

bool _routeIsAuth(String path) {
  return path == kRouteLogin || path == kRouteRegister;
}
