import 'package:flutter_test/flutter_test.dart';
import 'package:users_app/core/env.dart';

void main() {
  group('Env without --dart-define', () {
    test('defaults: local, public host, no fakes', () {
      expect(Env.name, 'local');
      expect(Env.host, 'jsonplaceholder.typicode.com');
      expect(Env.useFakes, isFalse);
    });

    test('effectiveHost falls back to the build host', () {
      expect(Env.effectiveHost(null), Env.host);
      expect(Env.effectiveHost(''), Env.host);
    });

    test('effectiveHost uses the developer host in debug', () {
      expect(Env.effectiveHost('10.0.2.2:8080'), '10.0.2.2:8080');
    });
  });
}
