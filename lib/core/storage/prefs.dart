import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Prefs {
  Prefs(this._p);
  final SharedPreferences _p;

  static const _kOnboarded = 'onboarded';
  static const _kLocale = 'locale';

  bool get onboarded => _p.getBool(_kOnboarded) ?? false;
  Future<void> setOnboarded(bool v) => _p.setBool(_kOnboarded, v);

  String? get locale => _p.getString(_kLocale);
  Future<void> setLocale(String code) => _p.setString(_kLocale, code);
}

final prefsProvider = Provider<Prefs>((ref) {
  throw UnimplementedError('Override in main.dart with await SharedPreferences.getInstance()');
});
