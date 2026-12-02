import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import 'generic_error.dart';
import 'offline.dart';
import 'request_rejected.dart';
import 'server_error.dart';

/// One exhaustive switch over the sealed ApiException → the right view.
class UsersErrorView extends StatelessWidget {
  const UsersErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => switch (error) {
    NoConnectionException() => Offline(onRetry: onRetry),
    NotFoundException() || UnauthorizedException() => const RequestRejected(),
    ServerException(:final status) => ServerError(status, onRetry: onRetry),
    BadResponseException(:final detail) => GenericError(detail: detail),
  };
}
