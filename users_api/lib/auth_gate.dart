import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/users/users_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final signedIn = context.select<AuthModel, bool>((a) => a.signedIn);
    final city = context.select<SettingsModel, String?>((s) => s.city);
    return signedIn ? UsersScreen(city: city) : const LoginScreen();
  }
}
