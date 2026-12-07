import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';
import 'package:smart_car_dashboard/features/car_audio/presentation/music_screen.dart';

/// Always-visible now-playing strip with transport controls (like Android Auto's bottom
/// bar). Tapping the title opens the Music screen.
class MediaBar extends StatelessWidget {
  const MediaBar({super.key, required this.onOpenMusic});

  final VoidCallback onOpenMusic;

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final scheme = Theme.of(context).colorScheme;
    final handler = context.deps.audioHandler;
    return Container(
      height: 76 * s,
      padding: EdgeInsets.symmetric(horizontal: 16 * s),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Icon(Icons.music_note_rounded, color: AppTheme.accent, size: 30 * s),
          SizedBox(width: 12 * s),
          Expanded(
            child: InkWell(
              onTap: onOpenMusic,
              child: StreamBuilder<MediaItem?>(
                stream: handler.mediaItem,
                builder: (context, snap) => Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    snap.data?.title ?? context.tr('music_nothing_playing'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 18 * s, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ),
          const PlayerControls(),
        ],
      ),
    );
  }
}
