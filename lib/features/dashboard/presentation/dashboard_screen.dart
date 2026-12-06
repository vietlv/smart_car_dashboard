import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/core/errors/launch_result.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';
import 'package:smart_car_dashboard/core/utils/formatters.dart';
import 'package:smart_car_dashboard/services/gps/gps_service.dart';
import 'package:smart_car_dashboard/features/car_audio/presentation/music_screen.dart';
import 'package:smart_car_dashboard/features/maps/domain/nearby_category.dart';
import 'package:smart_car_dashboard/features/settings/domain/app_settings.dart';
import 'package:smart_car_dashboard/shared/widgets/big_button.dart';
import 'package:smart_car_dashboard/shared/widgets/clock_text.dart';
import 'package:smart_car_dashboard/shared/widgets/dash_card.dart';
import 'package:smart_car_dashboard/shared/widgets/launch_feedback.dart';
import 'package:smart_car_dashboard/shared/widgets/parking_dialog.dart';
import 'package:smart_car_dashboard/shared/widgets/status_chips.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigate});

  final ValueChanged<AppScreen> onNavigate;

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    return Padding(
      padding: EdgeInsets.all(16 * s),
      child: Column(
        children: [
          Row(
            children: [
              const ClockText(),
              const Spacer(),
              const GpsStatusChip(),
              SizedBox(width: 10 * s),
              const NetworkStatusChip(),
            ],
          ),
          SizedBox(height: 14 * s),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      Expanded(flex: 6, child: _MapsCard(onNavigate: onNavigate)),
                      SizedBox(height: 14 * s),
                      const Expanded(flex: 4, child: _YouTubeCard()),
                    ],
                  ),
                ),
                SizedBox(width: 14 * s),
                Expanded(
                  flex: 4,
                  child: Column(
                    children: [
                      const Expanded(flex: 5, child: _SpeedCard()),
                      SizedBox(height: 14 * s),
                      Expanded(
                        flex: 5,
                        child: _MusicCard(onOpen: () => onNavigate(AppScreen.music)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapsCard extends StatelessWidget {
  const _MapsCard({required this.onNavigate});

  final ValueChanged<AppScreen> onNavigate;

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final maps = context.deps.maps;
    final lang = context.settings.language;

    Future<void> run(Future<LaunchResult> Function() action) async {
      final result = await action();
      if (!context.mounted) return;
      showLaunchResult(context, result, onInstall: maps.openPlayStore);
    }

    return ListenableBuilder(
      listenable: maps,
      builder: (context, _) => DashCard(
        title: context.tr('maps_title'),
        icon: Icons.map_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              maps.hasChecked && !maps.isInstalled
                  ? context.tr('maps_not_installed')
                  : context.tr('maps_hint_external'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14 * s,
                color: maps.hasChecked && !maps.isInstalled ? AppTheme.warn : null,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: BigButton(
                    icon: Icons.open_in_new_rounded,
                    label: context.tr('maps_open'),
                    onPressed: () => run(maps.openMaps),
                  ),
                ),
                SizedBox(width: 10 * s),
                Expanded(
                  flex: 2,
                  child: BigButton(
                    icon: Icons.navigation_rounded,
                    label: context.tr('maps_navigate'),
                    primary: false,
                    onPressed: () => onNavigate(AppScreen.maps),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10 * s),
            Row(
              children: [
                for (final c in NearbyCategory.values) ...[
                  Expanded(
                    child: Tooltip(
                      message: context.tr(c.labelKey),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size(0, 52 * s),
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () => run(() => maps.searchNearby(c, lang)),
                        child: Icon(_iconFor(c), size: 26 * s),
                      ),
                    ),
                  ),
                  if (c != NearbyCategory.values.last) SizedBox(width: 8 * s),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  static IconData _iconFor(NearbyCategory c) => switch (c) {
        NearbyCategory.fuel => Icons.local_gas_station_rounded,
        NearbyCategory.restaurant => Icons.restaurant_rounded,
        NearbyCategory.parking => Icons.local_parking_rounded,
        NearbyCategory.evCharging => Icons.ev_station_rounded,
      };
}

class _YouTubeCard extends StatelessWidget {
  const _YouTubeCard();

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final deps = context.deps;
    return ListenableBuilder(
      listenable: Listenable.merge([deps.drivingMode, deps.youtube]),
      builder: (context, _) {
        final parking = deps.drivingMode.isParking;
        return DashCard(
          title: context.tr('yt_title'),
          icon: Icons.smart_display_rounded,
          child: parking
              ? Center(
                  child: BigButton(
                    icon: Icons.play_circle_fill_rounded,
                    label: context.tr('yt_open'),
                    onPressed: () async {
                      final r = await deps.youtube.open();
                      if (!context.mounted) return;
                      showLaunchResult(context, r, onInstall: deps.youtube.openPlayStore);
                    },
                  ),
                )
              : Row(
                  children: [
                    Icon(Icons.lock_rounded, size: 34 * s, color: AppTheme.warn),
                    SizedBox(width: 12 * s),
                    Expanded(
                      child: Text(
                        context.tr('yt_locked'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 16 * s),
                      ),
                    ),
                    SizedBox(width: 8 * s),
                    FilledButton(
                      onPressed: () => requestParkingMode(context),
                      child: Text(context.tr('mode_parking')),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _SpeedCard extends StatelessWidget {
  const _SpeedCard();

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
        return DashCard(
          title: context.tr('dash_speed'),
          icon: Icons.speed_rounded,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        v == null ? '--' : v.round().toString(),
                        style: TextStyle(fontSize: 84 * s, fontWeight: FontWeight.w200),
                      ),
                      SizedBox(width: 6 * s),
                      Text(
                        speedUnitLabel(settings.speedUnit),
                        style: TextStyle(fontSize: 22 * s),
                      ),
                    ],
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${context.tr('dash_heading')}: ${compassLabel(sample?.headingDegrees, settings.language)}',
                    style: TextStyle(fontSize: 15 * s),
                  ),
                  SizedBox(height: 6 * s),
                  Text(
                    '${context.tr('dash_accuracy')}: ${sample == null ? '--' : '${sample.accuracyMeters.round()} m'}',
                    style: TextStyle(fontSize: 15 * s),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MusicCard extends StatelessWidget {
  const _MusicCard({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final handler = context.deps.audioHandler;
    return DashCard(
      title: context.tr('music_title'),
      icon: Icons.library_music_rounded,
      onTap: onOpen,
      child: StreamBuilder<MediaItem?>(
        stream: handler.mediaItem,
        builder: (context, snap) => Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              snap.data?.title ?? context.tr('music_nothing_playing'),
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 18 * s, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8 * s),
            const PlayerControls(),
          ],
        ),
      ),
    );
  }
}
