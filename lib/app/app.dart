import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_dependencies.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/app/app_shell.dart';
import 'package:smart_car_dashboard/core/constants/app_config.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';
import 'package:smart_car_dashboard/services/gps/gps_service.dart';

class SmartCarApp extends StatefulWidget {
  const SmartCarApp({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<SmartCarApp> createState() => _SmartCarAppState();
}

class _SmartCarAppState extends State<SmartCarApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.deps.startServices();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Coming back from Google Maps / YouTube / the Play Store: the install state may have
  /// changed, and GPS may need a retry.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.deps.refreshExternalApps();
      // The user may have just turned GPS on or granted the permission in system settings.
      final gps = widget.deps.gps;
      if (gps.status == GpsStatus.serviceDisabled ||
          gps.status == GpsStatus.permissionDeniedForever) {
        gps.retry();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.deps;
    return AppScope(
      deps: deps,
      child: SettingsScope(
        store: deps.settings,
        child: ListenableBuilder(
          listenable: deps.settings,
          builder: (context, _) => MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(deps.settings.value.themeMode),
            home: const AppShell(),
          ),
        ),
      ),
    );
  }
}
