import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  String get _mode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snap) {
          final info = snap.data;
          if (info == null) {
            return Center(
              child: snap.hasError
                  ? const Text('Could not read the build info')
                  : const CircularProgressIndicator(),
            );
          }
          final version = '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '$version · $_mode · ${Env.name} · ${Env.host}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text('Version $version'),
                subtitle: Text(info.appName),
              ),
              ListTile(
                leading: const Icon(Icons.build_outlined),
                title: const Text('Build mode'),
                subtitle: Text(_mode),
              ),
              ListTile(
                leading: const Icon(Icons.layers_outlined),
                title: const Text('Environment'),
                subtitle: Text(Env.name),
              ),
              ListTile(
                leading: const Icon(Icons.dns_outlined),
                title: const Text('API host'),
                subtitle: Text(Env.host),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Licenses'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: info.appName,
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
