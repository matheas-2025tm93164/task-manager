import '../value_objects/student_email.dart';

abstract class AuthRepository {
  Future<void> signUp(StudentEmail email, String password);

  Future<void> signIn(StudentEmail email, String password);

  Future<void> signOut();

  /// Whether a local session (token) is present; does not call the network.
  Future<bool> hasSession();
}

class AuthException implements Exception {
  const AuthException(this.userMessage, {this.cause});
  final String userMessage;
  final Object? cause;
  @override
  String toString() => 'AuthException: $userMessage';
}
