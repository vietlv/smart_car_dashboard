import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';
import 'package:smart_car_dashboard/services/gps/gps_service.dart';
import 'package:smart_car_dashboard/services/parking/driving_mode_service.dart';
import 'package:smart_car_dashboard/shared/widgets/parking_dialog.dart';
import 'package:smart_car_dashboard/shared/widgets/status_chip.dart';

class GpsStatusChip extends StatelessWidget {
  const GpsStatusChip({super.key});

  @override
  Widget build(BuildContext context) {
    final gps = context.deps.gps;
    return ListenableBuilder(
      listenable: gps,
      builder: (context, _) {
        final (key, color, icon) = switch (gps.status) {
          GpsStatus.fixed => ('gps_fixed', AppTheme.good, Icons.gps_fixed_rounded),
          GpsStatus.searching =>
            ('gps_searching', AppTheme.warn, Icons.gps_not_fixed_rounded),
          GpsStatus.permissionDenied =>
            ('gps_denied', AppTheme.bad, Icons.gps_off_rounded),
          GpsStatus.permissionDeniedForever =>
            ('gps_denied_forever', AppTheme.bad, Icons.gps_off_rounded),
          GpsStatus.serviceDisabled =>
            ('gps_disabled', AppTheme.bad, Icons.gps_off_rounded),
          GpsStatus.unknown =>
            ('gps_unknown', AppTheme.warn, Icons.gps_not_fixed_rounded),
        };
        return StatusChip(
          icon: icon,
          label: context.tr(key),
          color: color,
          onTap: () => gps.status == GpsStatus.permissionDeniedForever
              ? gps.openAppSettings()
              : gps.retry(),
        );
      },
    );
  }
}

class NetworkStatusChip extends StatelessWidget {
  const NetworkStatusChip({super.key});

  @override
  Widget build(BuildContext context) {
    final net = context.deps.connectivity;
    return ListenableBuilder(
      listenable: net,
      builder: (context, _) {
        final online = net.isOnline;
        return StatusChip(
          icon: online == false ? Icons.wifi_off_rounded : Icons.wifi_rounded,
          label: context.tr(online == false ? 'net_offline' : 'net_online'),
          color: online == false ? AppTheme.bad : AppTheme.good,
        );
      },
    );
  }
}

class VehicleModeChip extends StatelessWidget {
  const VehicleModeChip({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.deps.drivingMode;
    return ListenableBuilder(
      listenable: mode,
      builder: (context, _) {
        final parking = mode.mode == VehicleMode.parking;
        return StatusChip(
          icon: parking ? Icons.local_parking_rounded : Icons.directions_car_rounded,
          label: context.tr(parking ? 'mode_parking' : 'mode_driving'),
          color: parking ? AppTheme.accent : AppTheme.warn,
          onTap: () => toggleVehicleMode(context),
        );
      },
    );
  }
}
