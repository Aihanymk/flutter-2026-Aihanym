import 'package:flutter/material.dart';

import 'error_view.dart';

class RequestRejected extends StatelessWidget {
  const RequestRejected({super.key});

  @override
  Widget build(BuildContext context) => const ErrorView(
    icon: Icons.block,
    title: 'Request rejected',
    message: 'The server refused the request (not found / not authorised).',
  );
}
