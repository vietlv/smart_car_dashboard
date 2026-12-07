import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';
import 'package:smart_car_dashboard/features/car_audio/presentation/media_bar.dart';
import 'package:smart_car_dashboard/features/car_audio/presentation/music_screen.dart';
import 'package:smart_car_dashboard/features/dashboard/presentation/dashboard_screen.dart';
import 'package:smart_car_dashboard/features/favorites/presentation/favorites_screen.dart';
import 'package:smart_car_dashboard/features/maps/presentation/maps_screen.dart';
import 'package:smart_car_dashboard/features/settings/domain/app_settings.dart';
import 'package:smart_car_dashboard/features/settings/presentation/settings_screen.dart';
import 'package:smart_car_dashboard/features/youtube/presentation/youtube_screen.dart';
import 'package:smart_car_dashboard/services/parking/driving_mode_service.dart';
import 'package:smart_car_dashboard/shared/widgets/status_chips.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppScreen? _screen;
  DrivingModeService? _mode;

  void _go(AppScreen s) => setState(() => _screen = s);

  /// Tell the driver when Parking Mode was dropped automatically because the car moved.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_mode == null) {
      _mode = context.deps.drivingMode..addListener(_onModeChanged);
    }
  }

  @override
  void dispose() {
    _mode?.removeListener(_onModeChanged);
    super.dispose();
  }

  void _onModeChanged() {
    if (!mounted) return;
    final mode = context.deps.drivingMode;
    if (!mode.isParking && mode.takeAutoRevertNotice()) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.tr('park_auto_reverted'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    final current = _screen ?? settings.defaultScreen;
    final sidebar = _Sidebar(current: current, onSelect: _go);
    final body = Expanded(
      child: Column(
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: KeyedSubtree(
                key: ValueKey(current),
                child: switch (current) {
                  AppScreen.dashboard => DashboardScreen(onNavigate: _go),
                  AppScreen.maps => const MapsScreen(),
                  AppScreen.youtube => const YouTubeScreen(),
                  AppScreen.music => const MusicScreen(),
                  AppScreen.favorites => const FavoritesScreen(),
                  AppScreen.settings => const SettingsScreen(),
                },
              ),
            ),
          ),
          // Always-visible media controls (the Music screen has its own).
          if (current != AppScreen.music)
            MediaBar(onOpenMusic: () => _go(AppScreen.music)),
        ],
      ),
    );
    return Scaffold(
      body: Row(
        children: settings.sidebarOnRight ? [body, sidebar] : [sidebar, body],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.current, required this.onSelect});

  final AppScreen current;
  final ValueChanged<AppScreen> onSelect;

  static const _items = <(AppScreen, IconData, String)>[
    (AppScreen.dashboard, Icons.home_rounded, 'nav_home'),
    (AppScreen.maps, Icons.map_rounded, 'nav_maps'),
    (AppScreen.youtube, Icons.smart_display_rounded, 'nav_youtube'),
    (AppScreen.music, Icons.library_music_rounded, 'nav_music'),
    (AppScreen.favorites, Icons.favorite_rounded, 'nav_favorites'),
    (AppScreen.settings, Icons.settings_rounded, 'nav_settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 104 * s,
      color: scheme.surface,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  for (final (screen, icon, key) in _items)
                    _SidebarItem(
                      icon: icon,
                      label: context.tr(key),
                      selected: screen == current,
                      onTap: () => onSelect(screen),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8 * s),
              // The chip is wider than the sidebar at small scales: shrink instead of overflow.
              child: const FittedBox(fit: BoxFit.scaleDown, child: VehicleModeChip()),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final color = selected ? AppTheme.accent : Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 84 * s,
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: selected ? AppTheme.accent : Colors.transparent,
              width: 4 * s,
            ),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32 * s),
            SizedBox(height: 4 * s),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 13 * s,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
