import 'package:flutter/material.dart';

import 'message_view.dart';

class GenericErrorView extends StatelessWidget {
  const GenericErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    return const MessageView(
      icon: Icons.bug_report,
      title: 'Something went wrong',
      detail: 'We could not read the server response.',
    );
  }
}
