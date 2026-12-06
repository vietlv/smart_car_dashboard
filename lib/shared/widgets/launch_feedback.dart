import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/core/errors/launch_result.dart';

/// Shows a snackbar explaining a non-clean launch result. Silent on success.
/// [onInstall] adds an "Install" action (Google Play) when the app is missing.
void showLaunchResult(
  BuildContext context,
  LaunchResult result, {
  VoidCallback? onInstall,
}) {
  final key = switch (result.status) {
    LaunchStatus.openedApp => null,
    LaunchStatus.openedFallback => 'res_fallback',
    LaunchStatus.appMissing => 'res_missing',
    LaunchStatus.blockedWhileDriving => 'res_blocked',
    LaunchStatus.invalidInput => 'res_invalid',
    LaunchStatus.failed => 'res_failed',
  };
  if (key == null) return;

  final install = onInstall;
  final action = install != null &&
          (result.status == LaunchStatus.appMissing ||
              result.status == LaunchStatus.openedFallback ||
              result.status == LaunchStatus.failed)
      ? SnackBarAction(label: context.tr('maps_install'), onPressed: install)
      : null;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(context.tr(key)), action: action));
}
