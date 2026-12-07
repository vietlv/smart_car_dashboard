import 'package:flutter/foundation.dart';
import 'package:smart_car_dashboard/core/constants/app_config.dart';
import 'package:smart_car_dashboard/core/errors/launch_result.dart';
import 'package:smart_car_dashboard/services/native/native_launcher.dart';

/// Hands-free friendly shortcuts that stay available while driving: YouTube Music (audio),
/// the phone dialer and the voice assistant. These deliberately do NOT depend on
/// [DrivingModeService]; YouTube *video* is a separate service and stays locked while driving.
class AppShortcutService extends ChangeNotifier {
  AppShortcutService(this._native);

  static const actionDial = 'android.intent.action.DIAL';
  static const actionVoiceCommand = 'android.intent.action.VOICE_COMMAND';
  static const actionAssist = 'android.intent.action.ASSIST';
  static const dialUri = 'tel:';

  final NativeLauncher _native;

  bool _youTubeMusic = false;
  bool _assistant = false;
  bool _phone = false;
  bool _checked = false;

  bool get youTubeMusicInstalled => _youTubeMusic;
  bool get assistantAvailable => _assistant;
  bool get phoneAvailable => _phone;

  /// False until [refreshAvailability] has completed once.
  bool get hasChecked => _checked;

  Future<void> refreshAvailability() async {
    _youTubeMusic = await _native.isAppInstalled(AppConfig.youtubeMusicPackage);
    _assistant = await _native.canHandleAction(actionVoiceCommand) ||
        await _native.canHandleAction(actionAssist);
    _phone = await _native.canHandleAction(actionDial, uri: dialUri);
    _checked = true;
    notifyListeners();
  }

  Future<LaunchResult> openYouTubeMusic() async {
    final ok = await _native.openApp(AppConfig.youtubeMusicPackage);
    return LaunchResult(ok
        ? LaunchStatus.openedApp
        : (_youTubeMusic ? LaunchStatus.failed : LaunchStatus.appMissing));
  }

  /// Opens the voice assistant (VOICE_COMMAND first, then ASSIST).
  Future<LaunchResult> openAssistant() async {
    for (final action in const [actionVoiceCommand, actionAssist]) {
      if (await _native.startAction(action)) {
        return const LaunchResult(LaunchStatus.openedApp);
      }
    }
    return LaunchResult(
        _assistant ? LaunchStatus.failed : LaunchStatus.appMissing);
  }

  /// Opens the system dialer (the call itself is placed in the dialer app).
  Future<LaunchResult> openPhone() async {
    if (await _native.startAction(actionDial, uri: dialUri)) {
      return const LaunchResult(LaunchStatus.openedApp);
    }
    return LaunchResult(_phone ? LaunchStatus.failed : LaunchStatus.appMissing);
  }

  Future<bool> openYouTubeMusicInPlayStore() =>
      _native.openPlayStore(AppConfig.youtubeMusicPackage);
}
