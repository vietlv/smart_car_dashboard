import 'package:audio_service/audio_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';
import 'package:smart_car_dashboard/core/utils/formatters.dart';
import 'package:smart_car_dashboard/features/car_audio/domain/track.dart';
import 'package:smart_car_dashboard/shared/widgets/dash_card.dart';

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  int _tab = 0;

  Future<void> _addFiles() async {
    final deps = context.deps;
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['mp3', 'aac', 'm4a', 'flac', 'ogg', 'wav'],
      allowMultiple: true,
    );
    if (result == null) return;
    final tracks = <Track>[
      for (final f in result.files)
        if (f.path != null)
          Track(path: f.path!, title: titleFromFileName(f.name)),
    ];
    await deps.audioRepo.addTracks(tracks);
  }

  Future<void> _play(List<Track> list, int index) async {
    final deps = context.deps;
    final skipped = await deps.audioController.playTracks(list, index);
    if (!mounted || skipped == 0) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.tr('music_missing_files'))));
  }

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final deps = context.deps;
    return Padding(
      padding: EdgeInsets.all(16 * s),
      child: Row(
        children: [
          const Expanded(flex: 5, child: _NowPlaying()),
          SizedBox(width: 16 * s),
          Expanded(
            flex: 6,
            child: DashCard(
              title: context.tr('music_title'),
              icon: Icons.library_music_rounded,
              trailing: FilledButton.icon(
                onPressed: _addFiles,
                icon: const Icon(Icons.add_rounded),
                label: Text(context.tr('music_add')),
              ),
              child: Column(
                children: [
                  SegmentedButton<int>(
                    segments: [
                      ButtonSegment(value: 0, label: Text(context.tr('music_library'))),
                      ButtonSegment(value: 1, label: Text(context.tr('music_favorites'))),
                      ButtonSegment(value: 2, label: Text(context.tr('music_recent'))),
                    ],
                    selected: {_tab},
                    onSelectionChanged: (v) => setState(() => _tab = v.first),
                  ),
                  SizedBox(height: 8 * s),
                  Expanded(
                    child: ListenableBuilder(
                      listenable: deps.audioRepo,
                      builder: (context, _) {
                        final repo = deps.audioRepo;
                        final list = switch (_tab) {
                          1 => repo.favorites,
                          2 => repo.recent,
                          _ => repo.library,
                        };
                        if (list.isEmpty) {
                          return Center(
                            child: Text(context.tr('music_empty'),
                                textAlign: TextAlign.center),
                          );
                        }
                        return ListView.builder(
                          itemCount: list.length,
                          itemBuilder: (context, i) {
                            final t = list[i];
                            final fav = repo.isFavorite(t.path);
                            return ListTile(
                              minVerticalPadding: 12 * s,
                              leading: const Icon(Icons.music_note_rounded),
                              title: Text(t.title,
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                              onTap: () => _play(list, i),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    iconSize: 28 * s,
                                    icon: Icon(fav
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded),
                                    onPressed: () => repo.toggleFavorite(t.path),
                                  ),
                                  if (_tab == 0)
                                    IconButton(
                                      iconSize: 28 * s,
                                      tooltip: context.tr('delete'),
                                      icon: const Icon(Icons.delete_outline_rounded),
                                      onPressed: () => repo.removeTrack(t.path),
                                    ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NowPlaying extends StatelessWidget {
  const _NowPlaying();

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final handler = context.deps.audioHandler;
    return DashCard(
      title: context.tr('nav_music'),
      icon: Icons.graphic_eq_rounded,
      child: StreamBuilder<MediaItem?>(
        stream: handler.mediaItem,
        builder: (context, snap) {
          final item = snap.data;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.album_rounded, size: 96 * s, color: AppTheme.accent),
              SizedBox(height: 12 * s),
              Text(
                item?.title ?? context.tr('music_nothing_playing'),
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 22 * s, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 12 * s),
              _SeekBar(duration: item?.duration),
              SizedBox(height: 8 * s),
              const PlayerControls(large: true),
              SizedBox(height: 8 * s),
              ValueListenableBuilder<String?>(
                valueListenable: handler.lastError,
                builder: (context, err, _) => err == null
                    ? const SizedBox.shrink()
                    : Text(err, style: const TextStyle(color: AppTheme.bad)),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SeekBar extends StatelessWidget {
  const _SeekBar({required this.duration});

  final Duration? duration;

  @override
  Widget build(BuildContext context) {
    final total = duration ?? Duration.zero;
    return StreamBuilder<Duration>(
      stream: AudioService.position,
      builder: (context, snap) {
        final pos = snap.data ?? Duration.zero;
        final maxMs = total.inMilliseconds.toDouble();
        final value = maxMs <= 0
            ? 0.0
            : pos.inMilliseconds.clamp(0, total.inMilliseconds).toDouble();
        return Row(
          children: [
            Text(formatDuration(pos)),
            Expanded(
              child: Slider(
                value: value,
                max: maxMs <= 0 ? 1 : maxMs,
                onChanged: maxMs <= 0
                    ? null
                    : (v) => context.deps.audioHandler
                        .seek(Duration(milliseconds: v.round())),
              ),
            ),
            Text(formatDuration(total)),
          ],
        );
      },
    );
  }
}

/// Previous / play-pause / next (+ shuffle & repeat when [large]).
class PlayerControls extends StatelessWidget {
  const PlayerControls({super.key, this.large = false});

  final bool large;

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final handler = context.deps.audioHandler;
    final size = (large ? 48.0 : 36.0) * s;
    return StreamBuilder<PlaybackState>(
      stream: handler.playbackState,
      builder: (context, snap) {
        final st = snap.data;
        final playing = st?.playing ?? false;
        final shuffle = (st?.shuffleMode ?? AudioServiceShuffleMode.none) !=
            AudioServiceShuffleMode.none;
        final repeat = st?.repeatMode ?? AudioServiceRepeatMode.none;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (large)
              IconButton(
                iconSize: 32 * s,
                color: shuffle ? AppTheme.accent : null,
                icon: const Icon(Icons.shuffle_rounded),
                onPressed: () => handler.setShuffleMode(shuffle
                    ? AudioServiceShuffleMode.none
                    : AudioServiceShuffleMode.all),
              ),
            IconButton(
              iconSize: size,
              icon: const Icon(Icons.skip_previous_rounded),
              onPressed: handler.skipToPrevious,
            ),
            IconButton.filled(
              iconSize: size * 1.2,
              icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
              onPressed: playing ? handler.pause : handler.play,
            ),
            IconButton(
              iconSize: size,
              icon: const Icon(Icons.skip_next_rounded),
              onPressed: handler.skipToNext,
            ),
            if (large)
              IconButton(
                iconSize: 32 * s,
                color: repeat == AudioServiceRepeatMode.none ? null : AppTheme.accent,
                icon: Icon(repeat == AudioServiceRepeatMode.one
                    ? Icons.repeat_one_rounded
                    : Icons.repeat_rounded),
                onPressed: () => handler.setRepeatMode(switch (repeat) {
                  AudioServiceRepeatMode.none => AudioServiceRepeatMode.all,
                  AudioServiceRepeatMode.all => AudioServiceRepeatMode.one,
                  _ => AudioServiceRepeatMode.none,
                }),
              ),
          ],
        );
      },
    );
  }
}
