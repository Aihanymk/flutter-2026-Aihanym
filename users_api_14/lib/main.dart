import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/settings/settings_model.dart';
import 'features/users/fake_user_repository.dart';
import 'features/users/http_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';

/// Composition root: the only place that chooses implementations.
/// Everything else receives its dependencies through constructors.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');
  final avatarPath = await prefs.getString('avatarPath');
  final devHost = await prefs.getString('devApiHost');

  final store = SecureStore();
  final token = await store.readToken();

  final settings = SettingsModel(
    prefs,
    dark: dark,
    city: city,
    avatarPath: avatarPath,
    devHost: devHost,
  );

  final api = ApiClient(store, host: Env.effectiveHost(devHost));
  settings.addListener(() => api.host = Env.effectiveHost(settings.devHost));
  final UserRepository repo = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(api, UsersCache());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token: token)),
        ChangeNotifierProvider(
          create: (_) {
            final model = UsersModel(repo);
            if (token != null) unawaited(model.load());
            return model;
          },
        ),
      ],
      child: const App(),
    ),
  );
}
