import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:smart_car_dashboard/core/constants/app_config.dart';

enum GpsStatus {
  unknown,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  searching,
  fixed,
}

class GpsSample {
  const GpsSample({
    required this.latitude,
    required this.longitude,
    required this.speedMps,
    required this.headingDegrees,
    required this.accuracyMeters,
    required this.timestamp,
  });

  final double latitude;
  final double longitude;

  /// Null when the receiver did not report a usable speed. Never fabricated.
  final double? speedMps;
  final double? headingDegrees;
  final double accuracyMeters;
  final DateTime timestamp;
}

/// Foreground-only GPS (no background location permission requested).
class GpsService extends ChangeNotifier {
  GpsService({this.onSample});

  /// Called for every real sample, e.g. to feed [DrivingModeService].
  final void Function(GpsSample sample)? onSample;

  GpsStatus _status = GpsStatus.unknown;
  GpsSample? _last;
  DateTime? _lastReceivedAt;
  StreamSubscription<Position>? _sub;
  Timer? _watchdog;

  GpsStatus get status => _status;
  GpsSample? get lastSample => _last;

  Future<void> start() async {
    if (_sub != null) return;

    if (!await Geolocator.isLocationServiceEnabled()) {
      _setStatus(GpsStatus.serviceDisabled);
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      _setStatus(GpsStatus.permissionDenied);
      return;
    }
    if (permission == LocationPermission.deniedForever) {
      _setStatus(GpsStatus.permissionDeniedForever);
      return;
    }

    _setStatus(GpsStatus.searching);
    _sub = Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0,
        intervalDuration: const Duration(seconds: 1),
      ),
    ).listen(_onPosition, onError: (Object _) {
      _setStatus(GpsStatus.searching);
    });

    _watchdog ??= Timer.periodic(const Duration(seconds: 2), (_) {
      final at = _lastReceivedAt;
      if (at != null &&
          DateTime.now().difference(at) > AppConfig.gpsFreshFor &&
          _status == GpsStatus.fixed) {
        _setStatus(GpsStatus.searching);
      }
    });
  }

  /// Re-run permission / service checks (e.g. after the user changed settings).
  Future<void> retry() async {
    await _sub?.cancel();
    _sub = null;
    await start();
  }

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  void _onPosition(Position p) {
    final speed = (p.speed.isNaN || p.speed < 0) ? null : p.speed;
    final heading = (p.heading.isNaN || p.heading < 0) ? null : p.heading;
    final sample = GpsSample(
      latitude: p.latitude,
      longitude: p.longitude,
      speedMps: speed,
      headingDegrees: heading,
      accuracyMeters: p.accuracy,
      timestamp: DateTime.now(),
    );
    _last = sample;
    _lastReceivedAt = sample.timestamp;
    _status = GpsStatus.fixed;
    onSample?.call(sample);
    notifyListeners();
  }

  void _setStatus(GpsStatus s) {
    if (_status == s) return;
    _status = s;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _watchdog?.cancel();
    super.dispose();
  }
}
