import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'widgets/error_view.dart';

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
