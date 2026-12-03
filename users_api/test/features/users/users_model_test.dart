import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/users_model.dart';

import 'package:users_api/features/users/fake_user_repository.dart';

void main() {
  group('UsersModel.load', () {
    test('puts the repository items into items', () async {
      final model = UsersModel(FakeUserRepository()); // arrange

      await model.load(); // act

      expect(model.items, hasLength(2)); // assert
      expect(model.loading, isFalse);
      expect(model.error, isNull);
    });

    test('NoConnection sets error', () async {
      final model = UsersModel(FakeUserRepository(fail: true)); // arrange

      await model.load(); // act

      expect(model.error, isA<NoConnectionException>()); // assert
      expect(model.loading, isFalse);
    });
  });

  group('UsersModel.visibleIn', () {
    test('keeps only the chosen city; null means all', () async {
      final model = UsersModel(FakeUserRepository());
      await model.load();

      expect(model.visibleIn(null), hasLength(2));
      expect(model.visibleIn('Gwenborough').map((u) => u.name), [
        'Leanne Graham',
      ]);
      expect(model.visibleIn('Nowhere'), isEmpty);
    });
  });
}
