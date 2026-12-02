import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/env.dart';
import '../settings_model.dart';
import 'dev_host_dialog.dart';

class DevHostTile extends StatelessWidget {
  const DevHostTile({super.key});

  Future<void> _edit(BuildContext context, SettingsModel settings) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => DevHostDialog(initial: settings.devHost ?? Env.host),
    );
    if (result == null) return;
    await settings.setDevHost(result.isEmpty ? null : result);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'API host: ${Env.effectiveHost(settings.devHost)}. '
          'Pull to refresh the list.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return ListTile(
      leading: const Icon(Icons.developer_mode),
      title: const Text('Developer: API host'),
      subtitle: Text(settings.devHost ?? '${Env.host} (from the build)'),
      onTap: () => _edit(context, settings),
    );
  }
}
