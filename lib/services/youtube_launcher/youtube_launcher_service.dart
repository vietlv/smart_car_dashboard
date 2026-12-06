import 'package:flutter/foundation.dart';
import 'package:smart_car_dashboard/core/constants/app_config.dart';
import 'package:smart_car_dashboard/core/errors/launch_result.dart';
import 'package:smart_car_dashboard/features/youtube/domain/youtube_url_parser.dart';
import 'package:smart_car_dashboard/services/native/native_launcher.dart';
import 'package:smart_car_dashboard/services/parking/driving_mode_service.dart';

/// Opens the official YouTube app (or a browser as fallback). Every entry point is refused
/// while the vehicle is in Driving Mode. No API key, no embedded player, no audio extraction.
class YouTubeLauncherService extends ChangeNotifier {
  YouTubeLauncherService(this._native, this._mode);

  final NativeLauncher _native;
  final DrivingModeService _mode;

  bool _installed = false;
  bool _checked = false;

  bool get isInstalled => _installed;
  bool get hasChecked => _checked;

  Future<void> refreshAvailability() async {
    _installed = await _native.isAppInstalled(AppConfig.youtubePackage);
    _checked = true;
    notifyListeners();
  }

  Future<LaunchResult> open() => _launch(YouTubeUrlParser.homeUrl);

  Future<LaunchResult> search(String query) {
    if (query.trim().isEmpty || query.length > AppConfig.maxDestinationLength) {
      return Future.value(const LaunchResult(LaunchStatus.invalidInput));
    }
    return _launch(YouTubeUrlParser.searchUrl(query));
  }

  Future<LaunchResult> openVideo(String urlOrId) {
    final id = YouTubeUrlParser.videoId(urlOrId);
    if (id == null) {
      return Future.value(const LaunchResult(LaunchStatus.invalidInput));
    }
    return _launch(YouTubeUrlParser.watchUrl(id));
  }

  Future<LaunchResult> openPlaylist(String urlOrId) {
    final id = YouTubeUrlParser.playlistId(urlOrId);
    if (id == null) {
      return Future.value(const LaunchResult(LaunchStatus.invalidInput));
    }
    return _launch(YouTubeUrlParser.playlistUrl(id));
  }

  Future<bool> openPlayStore() =>
      _native.openPlayStore(AppConfig.youtubePackage);

  Future<LaunchResult> _launch(String uri) async {
    if (!_mode.isParking) {
      return const LaunchResult(LaunchStatus.blockedWhileDriving);
    }
    final outcome =
        await _native.openUri(uri, packageName: AppConfig.youtubePackage);
    switch (outcome) {
      case NativeOpenOutcome.app:
        return const LaunchResult(LaunchStatus.openedApp);
      case NativeOpenOutcome.fallback:
        return const LaunchResult(LaunchStatus.openedFallback);
      case NativeOpenOutcome.failed:
        return LaunchResult(
            _installed ? LaunchStatus.failed : LaunchStatus.appMissing);
    }
  }
}
