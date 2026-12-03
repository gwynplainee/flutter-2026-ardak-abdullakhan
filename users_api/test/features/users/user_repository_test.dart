import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/http_user_repository.dart';

import '../../fakes/fake_secure_store.dart';
import 'package:users_api/features/users/fake_user_repository.dart' show fakeUsers;
import '../../fakes/fake_users_cache.dart';
import '../../fixtures/users_json.dart';

HttpUserRepository _repo(MockClientHandler handler, {FakeUsersCache? cache}) {
  return HttpUserRepository(
    ApiClient(MockClient(handler), FakeSecureStore()),
    cache ?? FakeUsersCache(),
  );
}

void main() {
  group('status codes become exceptions', () {
    test('404 -> NotFoundException', () async {
      final repo = _repo((_) async => http.Response('{"error":"gone"}', 404));

      await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 -> ServerException', () async {
      final repo = _repo((_) async => http.Response('oops', 500));

      await expectLater(repo.getById(1), throwsA(isA<ServerException>()));
    });

    test('SocketException -> NoConnectionException', () async {
      final repo = _repo((_) async => throw const SocketException('down'));

      await expectLater(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });
  });

  group('getAll and the cache', () {
    test('success saves the list and says it is fresh', () async {
      final cache = FakeUsersCache();
      final repo = _repo(
        (_) async => http.Response(jsonEncode([user1()]), 200),
        cache: cache,
      );

      final result = await repo.getAll();

      expect(result.fromCache, isFalse);
      expect(result.items, hasLength(1));
      expect(cache.saved, hasLength(1));
    });

    test('no connection returns the saved list, marked fromCache', () async {
      final repo = _repo(
        (_) async => throw const SocketException('down'),
        cache: FakeUsersCache(fakeUsers),
      );

      final result = await repo.getAll();

      expect(result.fromCache, isTrue);
      expect(result.items, fakeUsers);
    });

    test('no connection and nothing saved rethrows', () async {
      final repo = _repo((_) async => throw const SocketException('down'));

      await expectLater(repo.getAll(), throwsA(isA<NoConnectionException>()));
    });
  });

  group('wrong JSON from the server', () {
    test(
      'a number where a string is expected -> BadResponseException',
      () async {
        final repo = _repo(
          (_) async => http.Response(jsonEncode([user1WithNumericLat()]), 200),
        );

        await expectLater(repo.getAll(), throwsA(isA<BadResponseException>()));
      },
    );
  });
}
