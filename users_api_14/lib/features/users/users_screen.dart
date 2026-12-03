import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'users_model.dart';
import 'widgets/city_filter_row.dart';
import 'widgets/loading_view.dart';
import 'widgets/stale_banner.dart';
import 'widgets/user_list.dart';
import 'widgets/users_empty_view.dart';
import 'widgets/users_error_view.dart';
import 'widgets/users_header.dart';

/// Watches the models and picks which piece to show.
/// Every piece is its own widget, so build() stays short.
class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final settings = context.watch<SettingsModel>();
    final city = m.cities.contains(settings.city) ? settings.city : null;
    final shown = m.visibleIn(city);

    final Widget body;
    if (m.loading && m.items.isEmpty) {
      body = const LoadingView();
    } else if (m.error case final error?) {
      body = UsersErrorView(error: error, onRetry: m.load);
    } else {
      body = Column(
        children: [
          if (m.fromCache) StaleBanner(onRetry: m.load),
          UsersHeader(count: shown.length, city: city),
          CityFilterRow(
            cities: m.cities,
            selected: city,
            onSelected: settings.setCity,
          ),
          Expanded(
            child: shown.isEmpty ? const UsersEmptyView() : UserList(shown),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle),
            onPressed: () => _push(context, const ProfileScreen()),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => _push(context, const SettingsScreen()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New user',
        onPressed: () => _push(context, const NewUserScreen()),
        child: const Icon(Icons.person_add),
      ),
      body: body,
    );
  }

  static void _push(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));
}
