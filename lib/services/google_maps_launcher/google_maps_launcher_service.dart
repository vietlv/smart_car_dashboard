import 'package:flutter/foundation.dart';
import 'package:smart_car_dashboard/core/constants/app_config.dart';
import 'package:smart_car_dashboard/core/constants/app_language.dart';
import 'package:smart_car_dashboard/core/errors/launch_result.dart';
import 'package:smart_car_dashboard/features/maps/domain/nearby_category.dart';
import 'package:smart_car_dashboard/services/google_maps_launcher/maps_intent_builder.dart';
import 'package:smart_car_dashboard/services/native/native_launcher.dart';

/// Opens the official Google Maps app through Android intents. No API key, no embedded map.
class GoogleMapsLauncherService extends ChangeNotifier {
  GoogleMapsLauncherService(this._native);

  final NativeLauncher _native;

  bool _installed = false;
  bool _checked = false;

  /// True when the Google Maps package is launchable, or some installed app handles
  /// `google.navigation:` URIs (covers OEM-renamed Maps builds).
  bool get isInstalled => _installed;

  /// False until [refreshAvailability] has completed once.
  bool get hasChecked => _checked;

  Future<void> refreshAvailability() async {
    final pkg = await _native.isAppInstalled(AppConfig.mapsPackage);
    final handler =
        pkg || await _native.canHandleUri('google.navigation:q=test');
    _installed = pkg || handler;
    _checked = true;
    notifyListeners();
  }

  Future<LaunchResult> openMaps() => _launch([MapsIntentBuilder.open()]);

  Future<LaunchResult> openAtCurrentLocation() =>
      _launch([MapsIntentBuilder.currentLocation()]);

  Future<LaunchResult> search(String query) {
    if (!_valid(query)) return _invalid();
    return _launch([MapsIntentBuilder.search(query)]);
  }

  Future<LaunchResult> directions(String destination) {
    if (!_valid(destination)) return _invalid();
    return _launch([MapsIntentBuilder.directions(destination)]);
  }

  /// Turn-by-turn navigation. Falls back to the directions URL when the
  /// `google.navigation:` scheme has no handler.
  Future<LaunchResult> navigate(String destination) {
    if (!_valid(destination)) return _invalid();
    return _launch([
      MapsIntentBuilder.navigation(destination),
      MapsIntentBuilder.directions(destination),
    ]);
  }

  Future<LaunchResult> searchNearby(NearbyCategory category, AppLanguage lang) =>
      _launch([MapsIntentBuilder.search(category.query(lang))]);

  Future<bool> openPlayStore() => _native.openPlayStore(AppConfig.mapsPackage);

  bool _valid(String s) {
    final t = s.trim();
    return t.isNotEmpty && t.length <= AppConfig.maxDestinationLength;
  }

  Future<LaunchResult> _invalid() async =>
      const LaunchResult(LaunchStatus.invalidInput);

  Future<LaunchResult> _launch(List<String> uris) async {
    for (final uri in uris) {
      final outcome =
          await _native.openUri(uri, packageName: AppConfig.mapsPackage);
      switch (outcome) {
        case NativeOpenOutcome.app:
          return const LaunchResult(LaunchStatus.openedApp);
        case NativeOpenOutcome.fallback:
          return const LaunchResult(LaunchStatus.openedFallback);
        case NativeOpenOutcome.failed:
          continue;
      }
    }
    return LaunchResult(
        _installed ? LaunchStatus.failed : LaunchStatus.appMissing);
  }
}
