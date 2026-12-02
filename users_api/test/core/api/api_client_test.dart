import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';

import '../../fakes/fake_secure_store.dart';

void main() {
  group('ApiClient headers', () {
    test('adds Authorization when a token is stored', () async {
      late http.BaseRequest seen;
      final client = MockClient((request) async {
        seen = request;
        return http.Response('[]', 200);
      });
      final api = ApiClient(client, FakeSecureStore('tok_1'));

      await api.get(Uri.https(api.host, '/users'));

      expect(seen.headers['Authorization'], 'Bearer tok_1');
    });

    test('sends no Authorization header without a token', () async {
      late http.BaseRequest seen;
      final client = MockClient((request) async {
        seen = request;
        return http.Response('[]', 200);
      });
      final api = ApiClient(client, FakeSecureStore());

      await api.get(Uri.https(api.host, '/users'));

      expect(seen.headers.containsKey('Authorization'), isFalse);
    });
  });
}
