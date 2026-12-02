import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/storage/secure_store.dart';

class CopyTokenButton extends StatelessWidget {
  const CopyTokenButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: OutlinedButton.icon(
        icon: const Icon(Icons.copy),
        label: const Text('Copy token to clipboard'),
        onPressed: () async {
          final store = context.read<SecureStore>();
          final messenger = ScaffoldMessenger.of(context);
          final token = await store.readToken();
          if (token == null) return;
          await Clipboard.setData(ClipboardData(text: token));
          messenger.showSnackBar(const SnackBar(content: Text('Token copied')));
        },
      ),
    );
  }
}
