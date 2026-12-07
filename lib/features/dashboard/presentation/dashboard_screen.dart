import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/core/errors/launch_result.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';
import 'package:smart_car_dashboard/core/utils/formatters.dart';
import 'package:smart_car_dashboard/features/settings/domain/app_settings.dart';
import 'package:smart_car_dashboard/services/gps/gps_service.dart';
import 'package:smart_car_dashboard/shared/widgets/clock_text.dart';
import 'package:smart_car_dashboard/shared/widgets/launch_feedback.dart';
import 'package:smart_car_dashboard/shared/widgets/parking_dialog.dart';
import 'package:smart_car_dashboard/shared/widgets/status_chips.dart';

enum _Badge { locked, missing }

class _Tile {
  const _Tile({
    required this.icon,
    required this.labelKey,
    required this.onTap,
    this.accent = false,
    this.badge,
  });

  final IconData icon;
  final String labelKey;
  final VoidCallback onTap;
  final bool accent;
  final _Badge? badge;
}

/// Android-Auto style home: status strip on top, large launcher tiles below. The media
/// controls live in the shell's bottom bar.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigate});

  final ValueChanged<AppScreen> onNavigate;

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final deps = context.deps;

    Future<void> run(Future<LaunchResult> Function() action,
        {Future<bool> Function()? onInstall}) async {
      final result = await action();
      if (!context.mounted) return;
      showLaunchResult(context, result, onInstall: onInstall);
    }

    return Padding(
      padding: EdgeInsets.all(16 * s),
      child: Column(
        children: [
          Row(
            children: [
              const ClockText(),
              SizedBox(width: 28 * s),
              const _SpeedReadout(),
              const Spacer(),
              const GpsStatusChip(),
              SizedBox(width: 10 * s),
              const NetworkStatusChip(),
            ],
          ),
          SizedBox(height: 14 * s),
          Expanded(
            child: ListenableBuilder(
              listenable: Listenable.merge(
                  [deps.maps, deps.youtube, deps.shortcuts, deps.drivingMode]),
              builder: (context, _) {
                final maps = deps.maps;
                final yt = deps.youtube;
                final sc = deps.shortcuts;
                final parking = deps.drivingMode.isParking;

                final tiles = <_Tile>[
                  _Tile(
                    icon: Icons.map_rounded,
                    labelKey: 'nav_maps',
                    accent: true,
                    badge: maps.hasChecked && !maps.isInstalled ? _Badge.missing : null,
                    onTap: () => run(maps.openMaps, onInstall: maps.openPlayStore),
                  ),
                  _Tile(
                    icon: Icons.navigation_rounded,
                    labelKey: 'maps_navigate',
                    onTap: () => onNavigate(AppScreen.maps),
                  ),
                  _Tile(
                    icon: Icons.library_music_rounded,
                    labelKey: 'nav_music',
                    onTap: () => onNavigate(AppScreen.music),
                  ),
                  _Tile(
                    icon: Icons.music_video_rounded,
                    labelKey: 'tile_ytmusic',
                    badge: sc.hasChecked && !sc.youTubeMusicInstalled
                        ? _Badge.missing
                        : null,
                    onTap: () => run(sc.openYouTubeMusic,
                        onInstall: sc.openYouTubeMusicInPlayStore),
                  ),
                  _Tile(
                    icon: Icons.call_rounded,
                    labelKey: 'tile_phone',
                    badge: sc.hasChecked && !sc.phoneAvailable ? _Badge.missing : null,
                    onTap: () => run(sc.openPhone),
                  ),
                  _Tile(
                    icon: Icons.mic_rounded,
                    labelKey: 'tile_assistant',
                    badge: sc.hasChecked && !sc.assistantAvailable
                        ? _Badge.missing
                        : null,
                    onTap: () => run(sc.openAssistant),
                  ),
                  _Tile(
                    icon: Icons.smart_display_rounded,
                    labelKey: 'nav_youtube',
                    badge: parking ? null : _Badge.locked,
                    // While driving this asks for the parked confirmation (GPS-verified);
                    // it never opens YouTube directly.
                    onTap: () => parking
                        ? run(yt.open, onInstall: yt.openPlayStore)
                        : requestParkingMode(context),
                  ),
                  _Tile(
                    icon: Icons.settings_rounded,
                    labelKey: 'nav_settings',
                    onTap: () => onNavigate(AppScreen.settings),
                  ),
                ];
                return _TileGrid(tiles: tiles);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles});

  final List<_Tile> tiles;

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 860 ? 4 : 3;
        final rows = (tiles.length / cols).ceil();
        final gap = 14.0 * s;
        final w = (c.maxWidth - gap * (cols - 1)) / cols;
        final rawH = (c.maxHeight - gap * (rows - 1)) / rows;
        // Never shrink tiles below a comfortable touch size; the grid scrolls instead.
        final h = math.max(rawH, 96.0 * s);
        return GridView.count(
          crossAxisCount: cols,
          mainAxisSpacing: gap,
          crossAxisSpacing: gap,
          childAspectRatio: w / h,
          children: [for (final t in tiles) _TileView(tile: t)],
        );
      },
    );
  }
}

class _TileView extends StatelessWidget {
  const _TileView({required this.tile});

  final _Tile tile;

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final scheme = Theme.of(context).colorScheme;
    final fg = tile.accent ? scheme.onPrimary : scheme.onSurface;
    return Material(
      color: tile.accent ? scheme.primary : scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22 * s),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: tile.onTap,
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    tile.icon,
                    size: 56 * s,
                    color: tile.accent ? fg : AppTheme.accent,
                  ),
                  SizedBox(height: 10 * s),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8 * s),
                    child: Text(
                      context.tr(tile.labelKey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20 * s,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (tile.badge != null)
              Positioned(
                top: 10 * s,
                right: 10 * s,
                child: Icon(
                  tile.badge == _Badge.locked
                      ? Icons.lock_rounded
                      : Icons.warning_amber_rounded,
                  size: 26 * s,
                  color: AppTheme.warn,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SpeedReadout extends StatelessWidget {
  const _SpeedReadout();

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final gps = context.deps.gps;
    final settings = context.settings;
    return ListenableBuilder(
      listenable: gps,
      builder: (context, _) {
        // Only trust the sample while GPS reports a fix; otherwise show "--".
        final sample = gps.status == GpsStatus.fixed ? gps.lastSample : null;
        final v = speedInUnit(sample?.speedMps, settings.speedUnit);
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              v == null ? '--' : v.round().toString(),
              style: TextStyle(fontSize: 44 * s, fontWeight: FontWeight.w300),
            ),
            SizedBox(width: 6 * s),
            Text(speedUnitLabel(settings.speedUnit), style: TextStyle(fontSize: 18 * s)),
          ],
        );
      },
    );
  }
}
