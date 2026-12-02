import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api_13/features/users/user.dart';

import '../../fixtures/user1_json.dart';

Map<String, dynamic> decode(String s) => jsonDecode(s) as Map<String, dynamic>;

void main() {
  group('User.fromJson', () {
    test('parses the real JSON of user 1', () {
      final json = decode(user1Json);

      final user = User.fromJson(json);

      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, isA<double>());
      expect(user.address.geo.lat, -37.3159);
    });

    test('"id" as a string throws TypeError — the cast is a claim', () {
      final json = decode(user1Json)..['id'] = '1';

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });
  });

  group('Geo.fromJson — Level 5, the planted lat bug', () {
    test('lat as a number instead of a string throws TypeError', () {
      final json = <String, dynamic>{'lat': -37.3159, 'lng': '81.1496'};

      expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
    });
  });
}
