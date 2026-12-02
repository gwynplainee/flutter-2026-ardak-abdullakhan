import 'package:flutter/material.dart';

import 'message_view.dart';

class RequestErrorView extends StatelessWidget {
  const RequestErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    return const MessageView(
      icon: Icons.block,
      title: 'Request refused',
      detail: 'The server refused this request.',
    );
  }
}
