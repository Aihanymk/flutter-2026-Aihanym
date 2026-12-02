import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'users_model.dart';
import 'widgets/loading_view.dart';
import 'widgets/stale_banner.dart';
import 'widgets/user_list.dart';
import 'widgets/users_error_view.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().city;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New user',
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const NewUserScreen())),
        child: const Icon(Icons.person_add),
      ),
      body: _body(m, city),
    );
  }

  Widget _body(UsersModel m, String? city) {
    if (m.loading && m.items.isEmpty) return const LoadingView();

    if (m.error case final error?) {
      return UsersErrorView(error: error, onRetry: m.load);
    }
    return _content(m, city);
  }

  Widget _content(UsersModel m, String? city) {
    final shown = m.visibleIn(city);
    return Column(
      children: [
        if (m.fromCache) StaleBanner(onRetry: m.load),
        Expanded(child: UserList(shown)),
      ],
    );
  }
}
