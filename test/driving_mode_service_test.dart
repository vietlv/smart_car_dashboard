import 'package:flutter_test/flutter_test.dart';
import 'package:smart_car_dashboard/services/parking/driving_mode_service.dart';

void main() {
  late DateTime clock;
  late DrivingModeService mode;

  DrivingModeService make({bool requireGps = true}) => DrivingModeService(
        requireGpsVerification: requireGps,
        now: () => clock,
      );

  setUp(() {
    clock = DateTime(2026, 12, 6, 12);
    mode = make();
  });

  test('starts in driving mode (safe default)', () {
    expect(mode.mode, VehicleMode.driving);
    expect(mode.isParking, isFalse);
  });

  test('zero GPS speed alone never enables parking', () {
    mode.onGpsSample(0.0, clock);
    expect(mode.isParking, isFalse);
  });

  test('requires explicit confirmation', () {
    mode.onGpsSample(0.0, clock);
    final r = mode.requestParking(userConfirmedStopped: false);
    expect(r.granted, isFalse);
    expect(r.denial, ParkingDenial.notConfirmed);
  });

  test('no GPS signal + GPS verification required => denied', () {
    final r = mode.requestParking(userConfirmedStopped: true);
    expect(r.granted, isFalse);
    expect(r.denial, ParkingDenial.gpsUnavailable);
    expect(mode.isParking, isFalse);
  });

  test('stale GPS sample is not trusted', () {
    mode.onGpsSample(0.0, clock);
    clock = clock.add(const Duration(seconds: 11));
    final r = mode.requestParking(userConfirmedStopped: true);
    expect(r.denial, ParkingDenial.gpsUnavailable);
  });

  test('moving vehicle => denied', () {
    mode.onGpsSample(5.0, clock);
    final r = mode.requestParking(userConfirmedStopped: true);
    expect(r.denial, ParkingDenial.movingDetected);
  });

  test('enter threshold is 0.5 m/s', () {
    mode.onGpsSample(0.4, clock);
    expect(mode.requestParking(userConfirmedStopped: true).granted, isTrue);
    mode.backToDriving();
    mode.onGpsSample(0.6, clock);
    expect(mode.requestParking(userConfirmedStopped: true).denial,
        ParkingDenial.movingDetected);
  });

  test('stopped + confirmed + fresh GPS => parking', () {
    mode.onGpsSample(0.0, clock);
    final r = mode.requestParking(userConfirmedStopped: true);
    expect(r.granted, isTrue);
    expect(mode.isParking, isTrue);
  });

  test('moving after parking returns to driving and notifies once', () {
    mode.onGpsSample(0.0, clock);
    mode.requestParking(userConfirmedStopped: true);
    clock = clock.add(const Duration(seconds: 1));
    mode.onGpsSample(3.0, clock);
    expect(mode.isParking, isFalse);
    expect(mode.takeAutoRevertNotice(), isTrue);
    expect(mode.takeAutoRevertNotice(), isFalse);
  });

  test('small GPS jitter while parked does not flip the mode', () {
    mode.onGpsSample(0.0, clock);
    mode.requestParking(userConfirmedStopped: true);
    mode.onGpsSample(1.0, clock); // below 1.5 m/s leave threshold
    expect(mode.isParking, isTrue);
  });

  test('GPS silence for >60 s drops parking when verification required', () {
    mode.onGpsSample(0.0, clock);
    mode.requestParking(userConfirmedStopped: true);
    clock = clock.add(const Duration(seconds: 61));
    mode.evaluate();
    expect(mode.isParking, isFalse);
  });

  test('null speed samples are ignored', () {
    mode.onGpsSample(null, clock);
    expect(mode.requestParking(userConfirmedStopped: true).denial,
        ParkingDenial.gpsUnavailable);
  });

  group('GPS verification disabled', () {
    setUp(() => mode = make(requireGps: false));

    test('manual confirmation is enough without GPS', () {
      expect(mode.requestParking(userConfirmedStopped: true).granted, isTrue);
    });

    test('still refuses when GPS says the car is moving', () {
      mode.onGpsSample(8.0, clock);
      expect(mode.requestParking(userConfirmedStopped: true).denial,
          ParkingDenial.movingDetected);
    });

    test('GPS silence does not drop parking', () {
      mode.requestParking(userConfirmedStopped: true);
      clock = clock.add(const Duration(minutes: 10));
      mode.evaluate();
      expect(mode.isParking, isTrue);
    });

    test('moving still drops parking', () {
      mode.requestParking(userConfirmedStopped: true);
      mode.onGpsSample(4.0, clock);
      expect(mode.isParking, isFalse);
    });
  });
}
