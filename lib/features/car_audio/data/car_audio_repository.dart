import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_car_dashboard/core/constants/app_config.dart';
import 'package:smart_car_dashboard/features/car_audio/domain/track.dart';

/// Library (the default playlist), favorites and recently played, persisted locally.
class CarAudioRepository extends ChangeNotifier {
  CarAudioRepository(this._prefs) {
    _library = _readTracks('audio.library');
    _recent = _readTracks('audio.recent');
    _favorites = (_prefs.getStringList('audio.favorites') ?? const <String>[]).toSet();
  }

  final SharedPreferences _prefs;
  late List<Track> _library;
  late List<Track> _recent;
  late Set<String> _favorites;

  List<Track> get library => List.unmodifiable(_library);
  List<Track> get recent => List.unmodifiable(_recent);
  List<Track> get favorites =>
      List.unmodifiable(_library.where((t) => _favorites.contains(t.path)));

  bool isFavorite(String path) => _favorites.contains(path);

  Future<void> addTracks(Iterable<Track> tracks) async {
    for (final t in tracks) {
      if (!_library.contains(t)) _library.add(t);
    }
    notifyListeners();
    await _saveLibrary();
  }

  Future<void> removeTrack(String path) async {
    _library.removeWhere((t) => t.path == path);
    _recent.removeWhere((t) => t.path == path);
    _favorites.remove(path);
    notifyListeners();
    await _saveLibrary();
    await _saveRecent();
    await _saveFavorites();
  }

  Future<void> toggleFavorite(String path) async {
    if (!_favorites.remove(path)) _favorites.add(path);
    notifyListeners();
    await _saveFavorites();
  }

  Future<void> markPlayed(String path) async {
    final track = _library.firstWhere(
      (t) => t.path == path,
      orElse: () => Track(path: path, title: path),
    );
    _recent.removeWhere((t) => t.path == path);
    _recent.insert(0, track);
    if (_recent.length > AppConfig.maxRecentTracks) {
      _recent = _recent.sublist(0, AppConfig.maxRecentTracks);
    }
    notifyListeners();
    await _saveRecent();
  }

  List<Track> _readTracks(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return <Track>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Track>[];
      return decoded.map(Track.fromJson).whereType<Track>().toList();
    } on FormatException {
      return <Track>[];
    }
  }

  Future<void> _saveLibrary() => _prefs.setString(
      'audio.library', jsonEncode(_library.map((t) => t.toJson()).toList()));

  Future<void> _saveRecent() => _prefs.setString(
      'audio.recent', jsonEncode(_recent.map((t) => t.toJson()).toList()));

  Future<void> _saveFavorites() =>
      _prefs.setStringList('audio.favorites', _favorites.toList());
}
