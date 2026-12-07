import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/core/constants/app_config.dart';
import 'package:smart_car_dashboard/core/constants/app_language.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';
import 'package:smart_car_dashboard/features/settings/domain/app_settings.dart';
import 'package:smart_car_dashboard/shared/widgets/dash_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool? _multiWindow;

  @override
  void initState() {
    super.initState();
    // context.deps registers an inherited dependency, which is not allowed in initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshWindowMode();
    });
  }

  Future<void> _refreshWindowMode() async {
    final native = context.deps.native;
    final v = await native.isInMultiWindowMode();
    if (mounted) setState(() => _multiWindow = v);
  }

  Future<void> _recheckApps() async {
    await context.deps.refreshExternalApps();
    await _refreshWindowMode();
  }

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final store = SettingsScope.of(context);
    final cfg = store.value;
    final deps = context.deps;

    void update(AppSettings next) => store.update(next);

    return Padding(
      padding: EdgeInsets.all(16 * s),
      child: DashCard(
        title: context.tr('set_title'),
        icon: Icons.settings_rounded,
        child: ListView(
          children: [
            _Row(
              label: context.tr('set_theme'),
              child: SegmentedButton<AppThemeMode>(
                segments: [
                  ButtonSegment(
                      value: AppThemeMode.dark, label: Text(context.tr('theme_dark'))),
                  ButtonSegment(
                      value: AppThemeMode.amoled,
                      label: Text(context.tr('theme_amoled'))),
                  ButtonSegment(
                      value: AppThemeMode.light,
                      label: Text(context.tr('theme_light'))),
                ],
                selected: {cfg.themeMode},
                onSelectionChanged: (v) => update(cfg.copyWith(themeMode: v.first)),
              ),
            ),
            _Row(
              label: context.tr('set_language'),
              child: SegmentedButton<AppLanguage>(
                segments: [
                  ButtonSegment(
                      value: AppLanguage.vi, label: Text(context.tr('lang_vi'))),
                  ButtonSegment(
                      value: AppLanguage.en, label: Text(context.tr('lang_en'))),
                ],
                selected: {cfg.language},
                onSelectionChanged: (v) => update(cfg.copyWith(language: v.first)),
              ),
            ),
            _Row(
              label: context.tr('set_default_screen'),
              child: DropdownButton<AppScreen>(
                value: cfg.defaultScreen,
                items: [
                  for (final sc in AppScreen.values)
                    DropdownMenuItem(
                      value: sc,
                      child: Text(context.tr(_navKey(sc))),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) update(cfg.copyWith(defaultScreen: v));
                },
              ),
            ),
            SwitchListTile(
              title: Text(context.tr('set_sidebar_right')),
              value: cfg.sidebarOnRight,
              onChanged: (v) => update(cfg.copyWith(sidebarOnRight: v)),
            ),
            _Row(
              label: context.tr('set_speed_unit'),
              child: SegmentedButton<SpeedUnit>(
                segments: [
                  ButtonSegment(
                      value: SpeedUnit.kmh, label: Text(context.tr('unit_kmh'))),
                  ButtonSegment(
                      value: SpeedUnit.mph, label: Text(context.tr('unit_mph'))),
                ],
                selected: {cfg.speedUnit},
                onSelectionChanged: (v) => update(cfg.copyWith(speedUnit: v.first)),
              ),
            ),
            const Divider(),
            SwitchListTile(
              title: Text(context.tr('set_require_gps')),
              subtitle: Text(context.tr('set_require_gps_desc')),
              value: cfg.requireGpsForParking,
              onChanged: (v) => update(cfg.copyWith(requireGpsForParking: v)),
            ),
            SwitchListTile(
              title: Text(context.tr('set_auto_start')),
              subtitle: Text(context.tr('set_auto_start_desc')),
              value: cfg.autoStart,
              onChanged: (v) => update(cfg.copyWith(autoStart: v)),
            ),
            SwitchListTile(
              title: Text(context.tr('set_history')),
              value: cfg.saveDestinationHistory,
              onChanged: (v) => update(cfg.copyWith(saveDestinationHistory: v)),
            ),
            const Divider(),
            SwitchListTile(
              title: Text(context.tr('set_shuffle')),
              value: cfg.shuffleByDefault,
              onChanged: (v) => update(cfg.copyWith(shuffleByDefault: v)),
            ),
            _Row(
              label: context.tr('set_repeat'),
              child: SegmentedButton<RepeatSetting>(
                segments: [
                  ButtonSegment(
                      value: RepeatSetting.off, label: Text(context.tr('repeat_off'))),
                  ButtonSegment(
                      value: RepeatSetting.all, label: Text(context.tr('repeat_all'))),
                  ButtonSegment(
                      value: RepeatSetting.one, label: Text(context.tr('repeat_one'))),
                ],
                selected: {cfg.repeatDefault},
                onSelectionChanged: (v) => update(cfg.copyWith(repeatDefault: v.first)),
              ),
            ),
            const Divider(),
            ListenableBuilder(
              listenable: Listenable.merge(
                  [deps.maps, deps.youtube, deps.shortcuts, deps.drivingMode]),
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Row(
                    label: context.tr('set_apps'),
                    child: OutlinedButton.icon(
                      onPressed: _recheckApps,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(context.tr('refresh')),
                    ),
                  ),
                  _StatusLine(
                    name: 'Google Maps',
                    installed: deps.maps.isInstalled,
                    checked: deps.maps.hasChecked,
                    onInstall: deps.maps.openPlayStore,
                  ),
                  _StatusLine(
                    name: 'YouTube',
                    installed: deps.youtube.isInstalled,
                    checked: deps.youtube.hasChecked,
                    onInstall: deps.youtube.openPlayStore,
                  ),
                  _StatusLine(
                    name: 'YouTube Music',
                    installed: deps.shortcuts.youTubeMusicInstalled,
                    checked: deps.shortcuts.hasChecked,
                    onInstall: deps.shortcuts.openYouTubeMusicInPlayStore,
                  ),
                  ListTile(
                    title: Text(context.tr('set_vehicle_mode')),
                    trailing: Text(context.tr(
                        deps.drivingMode.isParking ? 'mode_parking' : 'mode_driving')),
                  ),
                  ListTile(
                    title: Text(context.tr('set_multiwindow')),
                    subtitle: Text(context.tr('mw_note')),
                    trailing: Text(_multiWindow == null
                        ? '...'
                        : context.tr(_multiWindow! ? 'mw_yes' : 'mw_no')),
                  ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              title: Text(context.tr('set_version')),
              trailing: const Text('${AppConfig.appName} ${AppConfig.version}'),
            ),
          ],
        ),
      ),
    );
  }

  static String _navKey(AppScreen s) => switch (s) {
        AppScreen.dashboard => 'nav_home',
        AppScreen.maps => 'nav_maps',
        AppScreen.youtube => 'nav_youtube',
        AppScreen.music => 'nav_music',
        AppScreen.favorites => 'nav_favorites',
        AppScreen.settings => 'nav_settings',
      };
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
          child,
        ],
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.name,
    required this.installed,
    required this.checked,
    required this.onInstall,
  });

  final String name;
  final bool installed;
  final bool checked;
  final VoidCallback onInstall;

  @override
  Widget build(BuildContext context) {
    final color = !checked
        ? Colors.grey
        : installed
            ? AppTheme.good
            : AppTheme.warn;
    return ListTile(
      leading: Icon(installed ? Icons.check_circle_rounded : Icons.error_outline_rounded,
          color: color),
      title: Text(name),
      trailing: installed || !checked
          ? Text(checked ? context.tr('installed') : '...')
          : TextButton(onPressed: onInstall, child: Text(context.tr('maps_install'))),
      subtitle: installed || !checked ? null : Text(context.tr('not_installed')),
    );
  }
}
