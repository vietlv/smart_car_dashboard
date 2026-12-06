import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/services/parking/driving_mode_service.dart';

/// Asks the driver to confirm the car is parked, then asks [DrivingModeService] to decide.
Future<void> requestParkingMode(BuildContext context) async {
  final mode = context.deps.drivingMode;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.local_parking_rounded),
      title: Text(ctx.tr('park_title')),
      content: Text(ctx.tr('park_body')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(ctx.tr('park_cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(ctx.tr('park_confirm')),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  final result = mode.requestParking(userConfirmedStopped: true);
  if (result.granted) return;

  final key = switch (result.denial) {
    ParkingDenial.movingDetected => 'park_denied_moving',
    ParkingDenial.gpsUnavailable => 'park_denied_gps',
    _ => 'park_denied_notconfirmed',
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(context.tr(key))));
}

/// Tap target logic for the Driving/Parking chip: leave Parking immediately, enter it via
/// the confirmation dialog.
Future<void> toggleVehicleMode(BuildContext context) async {
  final mode = context.deps.drivingMode;
  if (mode.isParking) {
    mode.backToDriving();
    return;
  }
  await requestParkingMode(context);
}
