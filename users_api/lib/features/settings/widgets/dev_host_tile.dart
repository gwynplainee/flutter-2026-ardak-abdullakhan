import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DevHostTile extends StatelessWidget {
  const DevHostTile({super.key});

  Future<void> _edit(BuildContext context) async {
    final prefs = context.read<SharedPreferencesAsync>();
    final messenger = ScaffoldMessenger.of(context);
    var value = await prefs.getString('devHost') ?? '';
    if (!context.mounted) return;

    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Developer: API host'),
        content: TextFormField(
          initialValue: value,
          decoration: const InputDecoration(
            hintText: 'example.com (empty = build default)',
          ),
          onChanged: (v) => value = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, value.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == null) return; // Cancel
    if (saved.isEmpty) {
      await prefs.remove('devHost');
    } else {
      await prefs.setString('devHost', saved);
    }
    messenger.showSnackBar(
      const SnackBar(content: Text('Restart the app to use the new host')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.developer_mode),
      title: const Text('Developer: API host'),
      subtitle: const Text('Debug builds only · applies after restart'),
      onTap: () => _edit(context),
    );
  }
}
