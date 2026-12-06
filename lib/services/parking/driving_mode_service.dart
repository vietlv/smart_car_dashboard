import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:smart_car_dashboard/core/constants/app_config.dart';

enum VehicleMode { driving, parking }

enum ParkingDenial { notConfirmed, movingDetected, gpsUnavailable }

class ParkingRequestResult {
  const ParkingRequestResult.granted()
      : granted = true,
        denial = null;
  const ParkingRequestResult.denied(ParkingDenial reason)
      : granted = false,
        denial = reason;

  final bool granted;
  final ParkingDenial? denial;
}

/// Decides between Driving Mode (safe default) and Parking Mode.
///
/// Rules:
///  * The app always starts in Driving Mode; the mode is never persisted.
///  * Zero GPS speed alone never enables Parking Mode. The driver must explicitly confirm.
///  * With [requireGpsVerification] a *fresh* GPS speed reading at/below
///    [AppConfig.enterParkingMaxSpeedMps] is also required. No reliable signal => stay Driving.
///  * Parking Mode drops back to Driving as soon as a fresh sample exceeds
///    [AppConfig.leaveParkingMinSpeedMps], or when GPS goes silent for too long (only if
///    GPS verification is required).
class DrivingModeService extends ChangeNotifier {
  DrivingModeService({
    this.requireGpsVerification = true,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  bool requireGpsVerification;

  VehicleMode _mode = VehicleMode.driving;
  double? _lastSpeedMps;
  DateTime? _lastSampleAt;
  Timer? _timer;
  bool _autoReverted = false;

  VehicleMode get mode => _mode;
  bool get isParking => _mode == VehicleMode.parking;

  /// True once after an automatic switch back to Driving, so the UI can tell the driver.
  bool takeAutoRevertNotice() {
    final v = _autoReverted;
    _autoReverted = false;
    return v;
  }

  void start() {
    _timer ??= Timer.periodic(const Duration(seconds: 5), (_) => evaluate());
  }

  /// Feed GPS speed in m/s. Pass null when the speed is unknown (sample is then ignored).
  void onGpsSample(double? speedMps, DateTime at) {
    if (speedMps == null) return;
    _lastSpeedMps = speedMps;
    _lastSampleAt = at;
    evaluate();
  }

  bool _isFresh(DateTime now) =>
      _lastSampleAt != null &&
      now.difference(_lastSampleAt!) <= AppConfig.gpsFreshFor;

  ParkingRequestResult requestParking({required bool userConfirmedStopped}) {
    if (!userConfirmedStopped) {
      return const ParkingRequestResult.denied(ParkingDenial.notConfirmed);
    }
    final now = _now();
    final fresh = _isFresh(now);
    if (fresh && (_lastSpeedMps ?? 0) > AppConfig.enterParkingMaxSpeedMps) {
      return const ParkingRequestResult.denied(ParkingDenial.movingDetected);
    }
    if (requireGpsVerification && !fresh) {
      return const ParkingRequestResult.denied(ParkingDenial.gpsUnavailable);
    }
    _setMode(VehicleMode.parking);
    return const ParkingRequestResult.granted();
  }

  void backToDriving() => _setMode(VehicleMode.driving);

  /// Re-checks the current mode. Public so tests (and the periodic timer) can drive it.
  void evaluate() {
    if (_mode != VehicleMode.parking) return;
    final now = _now();
    final fresh = _isFresh(now);
    if (fresh && (_lastSpeedMps ?? 0) > AppConfig.leaveParkingMinSpeedMps) {
      _autoReverted = true;
      _setMode(VehicleMode.driving);
      return;
    }
    if (requireGpsVerification &&
        (_lastSampleAt == null ||
            now.difference(_lastSampleAt!) > AppConfig.gpsStaleRevertAfter)) {
      _autoReverted = true;
      _setMode(VehicleMode.driving);
    }
  }

  void _setMode(VehicleMode m) {
    if (_mode == m) return;
    _mode = m;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
