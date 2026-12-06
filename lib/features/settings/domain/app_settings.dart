import 'package:smart_car_dashboard/core/constants/app_language.dart';

enum AppThemeMode { dark, amoled, light }

enum AppScreen { dashboard, maps, youtube, music, favorites, settings }

enum SpeedUnit { kmh, mph }

enum RepeatSetting { off, all, one }

class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.dark,
    this.language = AppLanguage.vi,
    this.defaultScreen = AppScreen.dashboard,
    this.sidebarOnRight = false,
    this.speedUnit = SpeedUnit.kmh,
    this.requireGpsForParking = true,
    this.autoStart = false,
    this.saveDestinationHistory = false,
    this.shuffleByDefault = false,
    this.repeatDefault = RepeatSetting.off,
  });

  final AppThemeMode themeMode;
  final AppLanguage language;
  final AppScreen defaultScreen;
  final bool sidebarOnRight;
  final SpeedUnit speedUnit;

  /// When true (default) Parking Mode needs a fresh GPS speed reading near zero
  /// in addition to the driver's confirmation.
  final bool requireGpsForParking;

  /// Launch the dashboard after the device boots (OEM / Android version dependent).
  final bool autoStart;

  /// Opt-in: remember destinations typed into the Maps screen.
  final bool saveDestinationHistory;

  final bool shuffleByDefault;
  final RepeatSetting repeatDefault;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    AppLanguage? language,
    AppScreen? defaultScreen,
    bool? sidebarOnRight,
    SpeedUnit? speedUnit,
    bool? requireGpsForParking,
    bool? autoStart,
    bool? saveDestinationHistory,
    bool? shuffleByDefault,
    RepeatSetting? repeatDefault,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      defaultScreen: defaultScreen ?? this.defaultScreen,
      sidebarOnRight: sidebarOnRight ?? this.sidebarOnRight,
      speedUnit: speedUnit ?? this.speedUnit,
      requireGpsForParking: requireGpsForParking ?? this.requireGpsForParking,
      autoStart: autoStart ?? this.autoStart,
      saveDestinationHistory:
          saveDestinationHistory ?? this.saveDestinationHistory,
      shuffleByDefault: shuffleByDefault ?? this.shuffleByDefault,
      repeatDefault: repeatDefault ?? this.repeatDefault,
    );
  }
}
