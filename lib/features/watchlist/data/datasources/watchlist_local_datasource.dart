import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class WatchlistLocalDataSource {
  const WatchlistLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  static const _watchlistsKey = 'watchlists.v1';
  static const _selectedIdKey = 'watchlists.selectedId';

  List<Map<String, dynamic>> readWatchlists() {
    final raw = _prefs.getString(_watchlistsKey);
    if (raw == null) return [];

    try {
      final decoded = jsonDecode(raw) as List;
      return decoded
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeWatchlists(List<Map<String, dynamic>> data) =>
      _prefs.setString(_watchlistsKey, jsonEncode(data));

  String? readSelectedId() => _prefs.getString(_selectedIdKey);

  Future<void> writeSelectedId(String? id) => id == null
      ? _prefs.remove(_selectedIdKey)
      : _prefs.setString(_selectedIdKey, id);
}
