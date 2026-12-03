import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/profile/avatar_store.dart';
import 'features/settings/settings_model.dart';
import 'features/users/fake_user_repository.dart';
import 'features/users/http_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');

  // Debug builds only: a tester may override the build-time host.
  final devHost = kDebugMode ? await prefs.getString('devHost') : null;
  final host = devHost ?? Env.host;

  const store = SecureStore();
  final signedIn = await store.readToken() != null;

  final UserRepository repo = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(ApiClient.real(store, host: host), UsersCache());

  runApp(
    MultiProvider(
      providers: [
        Provider<SharedPreferencesAsync>.value(value: prefs), // dev host tile
        Provider<SecureStore>.value(value: store),
        Provider<AvatarStore>.value(value: AvatarStore(prefs)),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(prefs, dark: dark, city: city),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthModel(store, signedIn: signedIn),
        ),
        ChangeNotifierProvider(create: (_) => UsersModel(repo)..load()),
      ],
      child: const App(),
    ),
  );
}
