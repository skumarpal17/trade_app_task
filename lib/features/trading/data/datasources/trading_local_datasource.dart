import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class TradingLocalDataSource {
  const TradingLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  static const _accountKey = 'trading.account.v1';

  Map<String, dynamic>? readAccount() {
    final raw = _prefs.getString(_accountKey);
    if (raw == null) return null;

    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeAccount(Map<String, dynamic> json) =>
      _prefs.setString(_accountKey, jsonEncode(json));
}
