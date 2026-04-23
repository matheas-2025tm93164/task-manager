/// BITS WILP student sign-in: local-part @ wilp.bits-pilani.ac.in
final class StudentEmail {
  const StudentEmail._(this.value);

  final String value;
  String get localPart {
    return value.split('@').first;
  }

  static const String domain = 'wilp.bits-pilani.ac.in';
  static final RegExp _validLocal = RegExp(r'^[A-Za-z0-9](?:[A-Za-z0-9._-]*[A-Za-z0-9])?$');

  /// [raw] trimmed, domain lowercased; null if format or domain is invalid.
  static StudentEmail? tryParse(String raw) {
    final t = raw.trim();
    if (t.isEmpty) {
      return null;
    }
    const at = '@';
    if (!t.contains(at)) {
      return null;
    }
    final parts = t.split(at);
    if (parts.length != 2) {
      return null;
    }
    final local = parts[0];
    final d = parts[1].toLowerCase();
    if (d != domain) {
      return null;
    }
    if (local.isEmpty) {
      return null;
    }
    if (local.length > 64) {
      return null;
    }
    if (!_validLocal.hasMatch(local)) {
      return null;
    }
    return StudentEmail._('$local@$d');
  }

  @override
  String toString() => value;
}
