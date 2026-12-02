import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../settings/settings_model.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  static const mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    final host = Env.effectiveHost(context.watch<SettingsModel>().devHost);
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(
                title: Text('$version · $mode · ${Env.name} · $host'),
                subtitle: const Text('This build'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.tag),
                title: const Text('Version'),
                subtitle: Text(version),
              ),
              const ListTile(
                leading: Icon(Icons.build_outlined),
                title: Text('Build mode'),
                subtitle: Text(mode),
              ),
              const ListTile(
                leading: Icon(Icons.layers_outlined),
                title: Text('Environment'),
                subtitle: Text(Env.name),
              ),
              ListTile(
                leading: const Icon(Icons.dns_outlined),
                title: const Text('API host'),
                subtitle: Text(host),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Users',
                  applicationVersion: version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
