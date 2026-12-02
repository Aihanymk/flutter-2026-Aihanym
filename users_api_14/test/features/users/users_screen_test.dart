import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:users_api_14/features/settings/settings_model.dart';
import 'package:users_api_14/features/users/users_model.dart';
import 'package:users_api_14/features/users/users_screen.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  setUp(() {
    // SharedPreferencesAsync in memory: the test never touches the disk.
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('shows the offline view and Retry', (tester) async {
    // A small delay so the loading state is visible between tap and result.
    // With Duration.zero the fake fails in the same microtask flush as the
    // tap, and the spinner is never drawn.
    const delay = Duration(milliseconds: 100);
    final model = UsersModel(FakeUserRepository(fail: true, delay: delay));
    final settings = SettingsModel(
      SharedPreferencesAsync(),
      dark: false,
      city: null,
      avatarPath: null,
    );

    unawaited(model.load());
    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: model),
            ChangeNotifierProvider.value(value: settings),
          ],
          child: const UsersScreen(),
        ),
      ),
    );
    await tester.pump(delay); // the fake clock moves; load() fails

    expect(find.text('No connection'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(delay); // let the second load finish: no pending timers
    expect(find.text('No connection'), findsOneWidget);
  });
}
