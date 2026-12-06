import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_car_dashboard/core/constants/app_config.dart';

/// Favorite places and (opt-in) destination history. Only text typed by the user is stored;
/// no coordinates, nothing leaves the device.
class DestinationRepository extends ChangeNotifier {
  DestinationRepository(this._prefs) {
    _favorites = _read('maps.favorites');
    _history = _read('maps.history');
  }

  final SharedPreferences _prefs;
  late List<String> _favorites;
  late List<String> _history;

  List<String> get favorites => List.unmodifiable(_favorites);
  List<String> get history => List.unmodifiable(_history);

  Future<void> addFavorite(String place) async {
    final p = place.trim();
    if (p.isEmpty || _favorites.contains(p)) return;
    _favorites.insert(0, p);
    notifyListeners();
    await _save('maps.favorites', _favorites);
  }

  Future<void> removeFavorite(String place) async {
    _favorites.remove(place);
    notifyListeners();
    await _save('maps.favorites', _favorites);
  }

  /// The caller decides whether history is allowed (Settings > save history).
  Future<void> addHistory(String place) async {
    final p = place.trim();
    if (p.isEmpty) return;
    _history.remove(p);
    _history.insert(0, p);
    if (_history.length > AppConfig.maxHistoryEntries) {
      _history = _history.sublist(0, AppConfig.maxHistoryEntries);
    }
    notifyListeners();
    await _save('maps.history', _history);
  }

  Future<void> clearHistory() async {
    _history = <String>[];
    notifyListeners();
    await _save('maps.history', _history);
  }

  List<String> _read(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return <String>[];
    try {
      final decoded = jsonDecode(raw);
      return decoded is List ? decoded.whereType<String>().toList() : <String>[];
    } on FormatException {
      return <String>[];
    }
  }

  Future<void> _save(String key, List<String> value) =>
      _prefs.setString(key, jsonEncode(value));
}
