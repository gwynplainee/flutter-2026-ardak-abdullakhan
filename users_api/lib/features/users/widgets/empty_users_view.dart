import 'package:flutter/material.dart';

class EmptyUsersView extends StatelessWidget {
  const EmptyUsersView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('No users in this city')),
        ),
      ],
    );
  }
}
