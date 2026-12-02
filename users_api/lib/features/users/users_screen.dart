import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'new_user_screen.dart';
import 'users_model.dart';
import 'widgets/loading_view.dart';
import 'widgets/offline_banner.dart';
import 'widgets/user_list.dart';
import 'widgets/users_app_bar.dart';
import 'widgets/users_error_view.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key, this.city});

  /// The city filter from Settings (null = all). It arrives as a parameter.
  final String? city;

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();

    final Widget body;
    if (m.loading) {
      body = const LoadingView();
    } else if (m.error case final e?) {
      body = UsersErrorView(e, onRetry: m.load);
    } else {
      body = Column(
        children: [
          if (m.fromCache) OfflineBanner(onRetry: m.load),
          Expanded(
            child: RefreshIndicator(
              onRefresh: m.load,
              child: UserList(m.visibleIn(city)),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: const UsersAppBar(),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NewUserScreen()),
        ),
        icon: const Icon(Icons.person_add),
        label: const Text('New user'),
      ),
    );
  }
}
