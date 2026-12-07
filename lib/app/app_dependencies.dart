import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_car_dashboard/features/car_audio/data/car_audio_controller.dart';
import 'package:smart_car_dashboard/features/car_audio/data/car_audio_repository.dart';
import 'package:smart_car_dashboard/features/maps/data/destination_repository.dart';
import 'package:smart_car_dashboard/features/settings/data/settings_store.dart';
import 'package:smart_car_dashboard/services/app_shortcuts/app_shortcut_service.dart';
import 'package:smart_car_dashboard/services/audio/car_audio_handler.dart';
import 'package:smart_car_dashboard/services/connectivity/connectivity_service.dart';
import 'package:smart_car_dashboard/services/google_maps_launcher/google_maps_launcher_service.dart';
import 'package:smart_car_dashboard/services/gps/gps_service.dart';
import 'package:smart_car_dashboard/services/native/native_launcher.dart';
import 'package:smart_car_dashboard/services/parking/driving_mode_service.dart';
import 'package:smart_car_dashboard/services/youtube_launcher/youtube_launcher_service.dart';

/// Composition root: every long-lived object of the app lives here.
class AppDependencies {
  AppDependencies({
    required this.settings,
    required this.native,
    required this.drivingMode,
    required this.gps,
    required this.connectivity,
    required this.maps,
    required this.youtube,
    required this.shortcuts,
    required this.audioHandler,
    required this.audioRepo,
    required this.audioController,
    required this.destinations,
  });

  final SettingsStore settings;
  final NativeLauncher native;
  final DrivingModeService drivingMode;
  final GpsService gps;
  final ConnectivityService connectivity;
  final GoogleMapsLauncherService maps;
  final YouTubeLauncherService youtube;
  final AppShortcutService shortcuts;
  final CarAudioHandler audioHandler;
  final CarAudioRepository audioRepo;
  final CarAudioController audioController;
  final DestinationRepository destinations;

  static Future<AppDependencies> create() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsStore(prefs);
    final native = MethodChannelNativeLauncher();

    final driving = DrivingModeService(
      requireGpsVerification: settings.value.requireGpsForParking,
    );
    settings.addListener(() {
      driving.requireGpsVerification = settings.value.requireGpsForParking;
    });

    final gps = GpsService(
      onSample: (s) => driving.onGpsSample(s.speedMps, s.timestamp),
    );

    final audioHandler = await AudioService.init(
      builder: () => CarAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.smartcar.dashboard.audio',
        androidNotificationChannelName: 'Car Audio',
        androidNotificationOngoing: true,
      ),
    );
    final audioRepo = CarAudioRepository(prefs);
    final audioController = CarAudioController(audioHandler, audioRepo)
      ..translate = settings.tr;
    unawaited(audioController.applyDefaults(settings.value));

    return AppDependencies(
      settings: settings,
      native: native,
      drivingMode: driving,
      gps: gps,
      connectivity: ConnectivityService(),
      maps: GoogleMapsLauncherService(native),
      youtube: YouTubeLauncherService(native, driving),
      shortcuts: AppShortcutService(native),
      audioHandler: audioHandler,
      audioRepo: audioRepo,
      audioController: audioController,
      destinations: DestinationRepository(prefs),
    );
  }

  /// Starts the background-ish services (permission prompts, availability checks).
  void startServices() {
    drivingMode.start();
    unawaited(connectivity.start());
    unawaited(maps.refreshAvailability());
    unawaited(youtube.refreshAvailability());
    unawaited(shortcuts.refreshAvailability());
    unawaited(gps.start());
  }

  /// Re-checks the external apps (call when the dashboard returns to the foreground).
  Future<void> refreshExternalApps() async {
    await maps.refreshAvailability();
    await youtube.refreshAvailability();
    await shortcuts.refreshAvailability();
  }
}
