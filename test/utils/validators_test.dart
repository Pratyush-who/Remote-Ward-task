import 'package:flutter_test/flutter_test.dart';
import 'package:remoteward/core/utils/validators.dart';

void main() {
  test('email', () {
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('nope'), isNotNull);
    expect(Validators.email('a@b'), isNotNull);
    expect(Validators.email('test@gmail.com'), isNull);
  });
  test('name', () {
    expect(Validators.fullName(' '), isNotNull);
    expect(Validators.fullName('A'), isNotNull);
    expect(Validators.fullName('Jo3'), isNotNull);
    expect(Validators.fullName('Jane Cooper'), isNull);
  });
  test('phone', () {
    expect(Validators.phone(''), isNotNull);
    expect(Validators.phone('12345'), isNotNull);
    expect(Validators.phone('abc1234567'), isNotNull);
    expect(Validators.phone('+1 (555) 010-0199'), isNull);
    expect(Validators.phone('9876543210'), isNull);
  });
}
