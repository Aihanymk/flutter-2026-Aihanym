import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'widgets/error_view.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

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

class RequestRejected extends StatelessWidget {
  const RequestRejected({super.key});

  @override
  Widget build(BuildContext context) => const ErrorView(
    icon: Icons.block,
    title: 'Request rejected',
    message: 'The server refused the request (not found / not authorised).',
  );
}

class GenericError extends StatelessWidget {
  const GenericError({super.key, this.detail});

  final String? detail;

  @override
  Widget build(BuildContext context) => ErrorView(
    icon: Icons.error_outline,
    title: 'Unexpected data',
    message:
        'The server sent something the app could not read.'
        '${kDebugMode && detail != null ? '\n\n$detail' : ''}',
  );
}
