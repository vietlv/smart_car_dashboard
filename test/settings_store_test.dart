import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_car_dashboard/core/constants/app_language.dart';
import 'package:smart_car_dashboard/features/settings/data/settings_store.dart';
import 'package:smart_car_dashboard/features/settings/domain/app_settings.dart';

void main() {
  Future<SharedPreferences> prefs([Map<String, Object> initial = const {}]) async {
    SharedPreferences.setMockInitialValues(initial);
    return SharedPreferences.getInstance();
  }

  test('defaults are the safe ones', () async {
    final s = SettingsStore(await prefs()).value;
    expect(s.themeMode, AppThemeMode.dark);
    expect(s.language, AppLanguage.vi);
    expect(s.requireGpsForParking, isTrue);
    expect(s.saveDestinationHistory, isFalse);
    expect(s.autoStart, isFalse);
  });

  test('updates persist across store instances', () async {
    final p = await prefs();
    final store = SettingsStore(p);
    await store.update(store.value.copyWith(
      language: AppLanguage.en,
      themeMode: AppThemeMode.amoled,
      speedUnit: SpeedUnit.mph,
      sidebarOnRight: true,
      saveDestinationHistory: true,
      defaultScreen: AppScreen.music,
      repeatDefault: RepeatSetting.all,
    ));
    final reloaded = SettingsStore(p).value;
    expect(reloaded.language, AppLanguage.en);
    expect(reloaded.themeMode, AppThemeMode.amoled);
    expect(reloaded.speedUnit, SpeedUnit.mph);
    expect(reloaded.sidebarOnRight, isTrue);
    expect(reloaded.saveDestinationHistory, isTrue);
    expect(reloaded.defaultScreen, AppScreen.music);
    expect(reloaded.repeatDefault, RepeatSetting.all);
  });

  test('notifies listeners on update', () async {
    final store = SettingsStore(await prefs());
    var calls = 0;
    store.addListener(() => calls++);
    await store.update(store.value.copyWith(sidebarOnRight: true));
    expect(calls, 1);
  });

  test('corrupt stored enum values fall back to defaults', () async {
    final s = SettingsStore(await prefs({
      'flutter.theme_mode': 'neon',
      'flutter.default_screen': 'nope',
    })).value;
    expect(s.themeMode, AppThemeMode.dark);
    expect(s.defaultScreen, AppScreen.dashboard);
  });

  test('auto start flag uses the key BootReceiver.kt reads', () async {
    final p = await prefs();
    final store = SettingsStore(p);
    await store.update(store.value.copyWith(autoStart: true));
    expect(p.getBool(SettingsStore.keyAutoStart), isTrue);
    expect(SettingsStore.keyAutoStart, 'auto_start');
  });

  test('tr follows the language and never throws on unknown keys', () async {
    final store = SettingsStore(await prefs());
    expect(store.tr('nav_home'), 'Trang chủ');
    await store.update(store.value.copyWith(language: AppLanguage.en));
    expect(store.tr('nav_home'), 'Home');
    expect(store.tr('definitely_missing_key'), 'definitely_missing_key');
  });
}
