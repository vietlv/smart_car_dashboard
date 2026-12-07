import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Local-file audio engine exposed to Android through MediaSession (audio_service).
/// Audio focus / ducking is handled by just_audio + audio_session. Entirely independent
/// from YouTube.
class CarAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  CarAudioHandler() {
    _init();
  }

  final AudioPlayer _player = AudioPlayer();

  /// Last playback error message, for the UI to surface (null when none).
  final ValueNotifier<String?> lastError = ValueNotifier<String?>(null);

  /// Browse tree for Android Auto / MediaBrowser clients (set by CarAudioController).
  List<MediaItem> Function(String parentMediaId)? browseProvider;

  /// Voice / browse entry points (set by CarAudioController).
  Future<void> Function(String mediaId)? onPlayFromMediaId;
  Future<void> Function(String query)? onPlayFromSearch;

  void _init() {
    _player.playbackEventStream.listen(
      (event) => playbackState.add(_toState(event)),
      onError: (Object e, StackTrace st) {
        lastError.value = e is PlayerException ? (e.message ?? 'Player error') : '$e';
      },
    );

    _player.currentIndexStream.listen((index) {
      final q = queue.value;
      if (index != null && index >= 0 && index < q.length) {
        mediaItem.add(q[index]);
      }
    });

    _player.durationStream.listen((duration) {
      final index = _player.currentIndex;
      final q = queue.value;
      if (index == null || duration == null || index < 0 || index >= q.length) {
        return;
      }
      final updated = q[index].copyWith(duration: duration);
      final next = List<MediaItem>.of(q);
      next[index] = updated;
      queue.add(next);
      mediaItem.add(updated);
    });
  }

  /// Replaces the queue with [items] (MediaItem.id must be an absolute file path)
  /// and optionally starts playing from [startIndex].
  Future<void> loadQueue(
    List<MediaItem> items, {
    int startIndex = 0,
    bool play = true,
  }) async {
    if (items.isEmpty) return;
    final index = startIndex.clamp(0, items.length - 1).toInt();
    lastError.value = null;
    queue.add(items);
    mediaItem.add(items[index]);
    final source = ConcatenatingAudioSource(
      children: [for (final i in items) AudioSource.file(i.id, tag: i)],
    );
    try {
      await _player.setAudioSource(
        source,
        initialIndex: index,
        initialPosition: Duration.zero,
      );
      if (play) unawaited(_player.play());
    } on PlayerException catch (e) {
      lastError.value = e.message ?? 'Player error';
    }
  }

  PlaybackState _toState(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        if (_player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
        MediaControl.stop,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: event.currentIndex,
      repeatMode: const {
        LoopMode.off: AudioServiceRepeatMode.none,
        LoopMode.one: AudioServiceRepeatMode.one,
        LoopMode.all: AudioServiceRepeatMode.all,
      }[_player.loopMode]!,
      shuffleMode: _player.shuffleModeEnabled
          ? AudioServiceShuffleMode.all
          : AudioServiceShuffleMode.none,
    );
  }

  @override
  Future<List<MediaItem>> getChildren(String parentMediaId,
          [Map<String, dynamic>? options]) async =>
      browseProvider?.call(parentMediaId) ?? const <MediaItem>[];

  @override
  Future<void> playFromMediaId(String mediaId,
      [Map<String, dynamic>? extras]) async {
    await onPlayFromMediaId?.call(mediaId);
  }

  @override
  Future<void> playFromSearch(String query,
      [Map<String, dynamic>? extras]) async {
    await onPlayFromSearch?.call(query);
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() => _player.seekToNext();

  @override
  Future<void> skipToPrevious() => _player.seekToPrevious();

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    await _player.seek(Duration.zero, index: index);
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    final enabled = shuffleMode != AudioServiceShuffleMode.none;
    if (enabled) await _player.shuffle();
    await _player.setShuffleModeEnabled(enabled);
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    switch (repeatMode) {
      case AudioServiceRepeatMode.none:
        await _player.setLoopMode(LoopMode.off);
      case AudioServiceRepeatMode.one:
        await _player.setLoopMode(LoopMode.one);
      case AudioServiceRepeatMode.all:
      case AudioServiceRepeatMode.group:
        await _player.setLoopMode(LoopMode.all);
    }
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }
}
