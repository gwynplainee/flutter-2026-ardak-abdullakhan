import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

import '../../fixtures/users_json.dart';

void main() {
  group('User.fromJson', () {
    test('parses the real JSON of user 1', () {
      final user = User.fromJson(user1());

      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, -37.3159); // a double, parsed from a string
    });

    test('a string id throws a TypeError: the cast is a claim', () {
      final json = user1()..['id'] = '1';

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });
  });
}
