import 'package:flutter/material.dart';

import 'error_view.dart';

class ServerError extends StatelessWidget {
  const ServerError(this.status, {super.key, required this.onRetry});

  final int status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => ErrorView(
    icon: Icons.cloud_off,
    title: 'Server error ($status)',
    message: 'Something is wrong on their side. Try again in a moment.',
    onRetry: onRetry,
  );
}
