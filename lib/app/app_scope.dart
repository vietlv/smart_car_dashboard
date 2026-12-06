import 'package:flutter/widgets.dart';
import 'package:smart_car_dashboard/app/app_dependencies.dart';
import 'package:smart_car_dashboard/features/settings/data/settings_store.dart';
import 'package:smart_car_dashboard/features/settings/domain/app_settings.dart';

/// Exposes the long-lived dependencies (never triggers rebuilds itself).
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.deps, required super.child});

  final AppDependencies deps;

  static AppDependencies of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope missing above this context');
    return scope!.deps;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => deps != oldWidget.deps;
}

/// Rebuilds dependents whenever settings (language, units, ...) change.
class SettingsScope extends InheritedNotifier<SettingsStore> {
  const SettingsScope({
    super.key,
    required SettingsStore store,
    required super.child,
  }) : super(notifier: store);

  static SettingsStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SettingsScope>();
    assert(scope != null, 'SettingsScope missing above this context');
    return scope!.notifier!;
  }
}

extension AppContext on BuildContext {
  AppDependencies get deps => AppScope.of(this);

  /// Registers a dependency on settings: the widget rebuilds when they change.
  AppSettings get settings => SettingsScope.of(this).value;

  String tr(String key) => SettingsScope.of(this).tr(key);
}
