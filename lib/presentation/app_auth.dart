import 'package:flutter/foundation.dart';

import '../domain/repositories/auth_repository.dart';

/// Drives [GoRouter] `refreshListenable` from auth lifecycle (session + sign in/out).
class AppAuthState extends ChangeNotifier {
  AppAuthState(this._repository);

  final AuthRepository _repository;
  bool _isReady = false;
  bool _isLoggedIn = false;

  bool get isReady => _isReady;
  bool get isLoggedIn => _isLoggedIn;

  Future<void> checkSession() async {
    _isLoggedIn = await _repository.hasSession();
    _isReady = true;
    notifyListeners();
  }

  void markLoggedIn() {
    if (!_isReady) {
      _isReady = true;
    }
    _isLoggedIn = true;
    notifyListeners();
  }

  void markLoggedOut() {
    _isLoggedIn = false;
    notifyListeners();
  }
}
