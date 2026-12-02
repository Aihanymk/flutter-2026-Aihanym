import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    required this._city,
    required this._avatarPath,
    String? devHost,
  }) : _devHost = devHost;

  final SharedPreferencesAsync _prefs;
  bool _dark;
  String? _city;
  String? _avatarPath;
  String? _devHost;

  bool get dark => _dark;
  String? get city => _city;
  String? get avatarPath => _avatarPath;
  String? get devHost => _devHost;

  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setCity(String? c) async {
    _city = c;
    notifyListeners();
    if (c == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', c);
    }
  }

  Future<void> setAvatarPath(String? p) async {
    _avatarPath = p;
    notifyListeners();
    if (p == null) {
      await _prefs.remove('avatarPath');
    } else {
      await _prefs.setString('avatarPath', p);
    }
  }

  Future<void> setDevHost(String? host) async {
    _devHost = host;
    notifyListeners();
    if (host == null) {
      await _prefs.remove('devApiHost');
    } else {
      await _prefs.setString('devApiHost', host);
    }
  }
}
