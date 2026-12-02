import 'package:flutter/material.dart';

import '../user.dart';
import 'empty_users_view.dart';
import 'user_tile.dart';

class UserList extends StatelessWidget {
  const UserList(this.users, {super.key});

  final List<User> users;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) return const EmptyUsersView();
    return ListView.separated(
      // must always scroll, otherwise pull-to-refresh does not work
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: users.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) => UserTile(users[i]),
    );
  }
}
