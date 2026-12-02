import 'package:flutter/material.dart';

/// "10 users" / "1 user in Gwenborough".
class UsersHeader extends StatelessWidget {
  const UsersHeader({super.key, required this.count, this.city});

  final int count;
  final String? city;

  @override
  Widget build(BuildContext context) {
    final noun = count == 1 ? 'user' : 'users';
    final where = city == null ? '' : ' in $city';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '$count $noun$where',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
