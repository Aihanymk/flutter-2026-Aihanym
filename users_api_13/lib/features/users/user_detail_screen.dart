import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../auth/auth_model.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(uri);
    } on PlatformException {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No app can open this')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = user.address;
    final site = user.website;
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          _Tile(Icons.person, 'Username', user.username),
          _Tile(
            Icons.email,
            'Email',
            user.email,
            onTap: () =>
                _open(context, Uri(scheme: 'mailto', path: user.email)),
          ),
          _Tile(
            Icons.phone,
            'Phone',
            user.phone,
            onTap: () =>
                _open(context, Uri(scheme: 'tel', path: user.phoneDigits)),
          ),
          _Tile(
            Icons.public,
            'Website',
            site ?? '—',
            onTap: site == null
                ? null
                : () => _open(context, Uri.parse('https://$site')),
          ),
          _Tile(
            Icons.home,
            'Address',
            '${a.street}, ${a.suite}\n${a.city}, ${a.zipcode}',
          ),
          _Tile(Icons.place, 'Geo', '${a.geo.lat}, ${a.geo.lng}'),
          _Tile(
            Icons.business,
            'Company',
            '${user.company.name}\n${user.company.catchPhrase}',
          ),
          if (kDebugMode)
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                onPressed: () async {
                  final token = context.read<AuthModel>().token;
                  if (token == null) return;
                  await Clipboard.setData(ClipboardData(text: token));
                },
                icon: const Icon(Icons.copy),
                label: const Text('Copy token to clipboard'),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.label, this.value, {this.onTap});

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    subtitle: Text(value),
    onTap: onTap,
  );
}
