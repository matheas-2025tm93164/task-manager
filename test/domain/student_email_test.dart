import 'package:flutter_test/flutter_test.dart';

import 'package:task_manager/domain/value_objects/student_email.dart';

void main() {
  test('tryParse_accepts_example_from_assignment', () {
    // Arrange
    const raw = '2025tm93164@wilp.bits-pilani.ac.in';
    // Act
    final result = StudentEmail.tryParse(raw);
    // Assert
    expect(result, isNotNull);
    expect(result!.value, '2025tm93164@wilp.bits-pilani.ac.in');
  });

  test('tryParse_rejects_wrong_domain', () {
    // Arrange
    const raw = 'user@example.com';
    // Act
    final result = StudentEmail.tryParse(raw);
    // Assert
    expect(result, isNull);
  });

  test('tryParse_rejects_empty', () {
    // Act
    final result = StudentEmail.tryParse('  ');
    // Assert
    expect(result, isNull);
  });

  test('tryParse_rejects_gmail', () {
    // Act
    final result = StudentEmail.tryParse('a@gmail.com');
    // Assert
    expect(result, isNull);
  });

  test('tryParse_accepts_minimal_valid_local', () {
    // Act
    final result = StudentEmail.tryParse('a@wilp.bits-pilani.ac.in');
    // Assert
    expect(result, isNotNull);
  });
}
