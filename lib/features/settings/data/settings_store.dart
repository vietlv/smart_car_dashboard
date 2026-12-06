import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_car_dashboard/core/constants/app_language.dart';
import 'package:smart_car_dashboard/core/utils/enum_utils.dart';
import 'package:smart_car_dashboard/core/utils/l10n.dart';
import 'package:smart_car_dashboard/features/settings/domain/app_settings.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore(this._prefs) : _value = _read(_prefs);

  /// Stored by shared_preferences as `flutter.auto_start`; the Kotlin BootReceiver reads
  /// that exact key, so do not rename it without changing BootReceiver.kt.
  static const keyAutoStart = 'auto_start';

  final SharedPreferences _prefs;
  AppSettings _value;

  AppSettings get value => _value;

  String tr(String key) => L10n.t(_value.language, key);

  Future<void> update(AppSettings next) async {
    _value = next;
    notifyListeners();
    await _write(next);
  }

  static AppSettings _read(SharedPreferences p) {
    const d = AppSettings();
    return AppSettings(
      themeMode: enumByName(
          AppThemeMode.values, p.getString('theme_mode'), d.themeMode),
      language:
          enumByName(AppLanguage.values, p.getString('language'), d.language),
      defaultScreen: enumByName(
          AppScreen.values, p.getString('default_screen'), d.defaultScreen),
      sidebarOnRight: p.getBool('sidebar_right') ?? d.sidebarOnRight,
      speedUnit:
          enumByName(SpeedUnit.values, p.getString('speed_unit'), d.speedUnit),
      requireGpsForParking:
          p.getBool('require_gps_parking') ?? d.requireGpsForParking,
      autoStart: p.getBool(keyAutoStart) ?? d.autoStart,
      saveDestinationHistory:
          p.getBool('save_history') ?? d.saveDestinationHistory,
      shuffleByDefault: p.getBool('shuffle_default') ?? d.shuffleByDefault,
      repeatDefault: enumByName(
          RepeatSetting.values, p.getString('repeat_default'), d.repeatDefault),
    );
  }

  Future<void> _write(AppSettings s) async {
    await _prefs.setString('theme_mode', s.themeMode.name);
    await _prefs.setString('language', s.language.name);
    await _prefs.setString('default_screen', s.defaultScreen.name);
    await _prefs.setBool('sidebar_right', s.sidebarOnRight);
    await _prefs.setString('speed_unit', s.speedUnit.name);
    await _prefs.setBool('require_gps_parking', s.requireGpsForParking);
    await _prefs.setBool(keyAutoStart, s.autoStart);
    await _prefs.setBool('save_history', s.saveDestinationHistory);
    await _prefs.setBool('shuffle_default', s.shuffleByDefault);
    await _prefs.setString('repeat_default', s.repeatDefault.name);
  }
}
