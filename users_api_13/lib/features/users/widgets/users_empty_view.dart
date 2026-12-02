import 'package:flutter/material.dart';

class UsersEmptyView extends StatelessWidget {
  const UsersEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person_search, size: 48),
          SizedBox(height: 12),
          Text('No users here'),
        ],
      ),
    );
  }
}
