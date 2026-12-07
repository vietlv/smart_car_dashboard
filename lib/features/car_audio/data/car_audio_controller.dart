import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:smart_car_dashboard/features/car_audio/data/car_audio_repository.dart';
import 'package:smart_car_dashboard/features/car_audio/domain/browse_tree.dart';
import 'package:smart_car_dashboard/features/car_audio/domain/track.dart';
import 'package:smart_car_dashboard/features/settings/domain/app_settings.dart';
import 'package:smart_car_dashboard/services/audio/car_audio_handler.dart';

/// Glue between the library (repository) and the playback engine (handler).
class CarAudioController {
  CarAudioController(this.handler, this.repository) {
    handler.browseProvider = _browse;
    handler.onPlayFromMediaId = _playFromMediaId;
    handler.onPlayFromSearch = _playFromSearch;
    handler.mediaItem.listen((item) {
      if (item == null || item.id == _lastMarked) return;
      _lastMarked = item.id;
      repository.markPlayed(item.id);
    });
  }

  final CarAudioHandler handler;
  final CarAudioRepository repository;
  String? _lastMarked;

  /// Localises the folder names shown in Android Auto (set from SettingsStore.tr).
  String Function(String key) translate = (key) => key;

  /// Applies the default shuffle / repeat from Settings (call once at start-up).
  Future<void> applyDefaults(AppSettings settings) async {
    await handler.setShuffleMode(settings.shuffleByDefault
        ? AudioServiceShuffleMode.all
        : AudioServiceShuffleMode.none);
    await handler.setRepeatMode(switch (settings.repeatDefault) {
      RepeatSetting.off => AudioServiceRepeatMode.none,
      RepeatSetting.all => AudioServiceRepeatMode.all,
      RepeatSetting.one => AudioServiceRepeatMode.one,
    });
  }

  /// Plays [tracks] starting at [index]. Files that no longer exist are skipped.
  /// Returns how many were skipped.
  Future<int> playTracks(List<Track> tracks, int index) async {
    final playable = <Track>[];
    var start = 0;
    var skipped = 0;
    for (var i = 0; i < tracks.length; i++) {
      if (File(tracks[i].path).existsSync()) {
        if (i == index) start = playable.length;
        playable.add(tracks[i]);
      } else {
        skipped++;
      }
    }
    if (playable.isEmpty) return skipped;
    await handler.loadQueue(
      [for (final t in playable) BrowseTree.toMediaItem(t)],
      startIndex: start,
    );
    return skipped;
  }

  List<MediaItem> _browse(String parentId) => BrowseTree.children(
        parentId,
        library: repository.library,
        favorites: repository.favorites,
        recent: repository.recent,
        title: translate,
      );

  Future<void> _playFromMediaId(String mediaId) async {
    for (final list in [repository.library, repository.recent]) {
      final i = list.indexWhere((t) => t.path == mediaId);
      if (i >= 0) {
        await playTracks(list, i);
        return;
      }
    }
  }

  Future<void> _playFromSearch(String query) async {
    final matches = BrowseTree.search(repository.library, query);
    if (matches.isEmpty) return;
    await playTracks(matches, 0);
  }
}
