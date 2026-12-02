import 'package:flutter/material.dart';

import 'error_view.dart';

class Offline extends StatelessWidget {
  const Offline({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => ErrorView(
    icon: Icons.wifi_off,
    title: 'No connection',
    message: 'The server could not be reached. Check your network.',
    onRetry: onRetry,
  );
}
