import 'package:flutter_test/flutter_test.dart';
import 'package:smart_car_dashboard/core/constants/app_config.dart';
import 'package:smart_car_dashboard/core/errors/launch_result.dart';
import 'package:smart_car_dashboard/services/native/native_launcher.dart';
import 'package:smart_car_dashboard/services/parking/driving_mode_service.dart';
import 'package:smart_car_dashboard/services/youtube_launcher/youtube_launcher_service.dart';

import 'helpers/fake_native_launcher.dart';

void main() {
  late DateTime clock;
  late DrivingModeService mode;
  late FakeNativeLauncher native;
  late YouTubeLauncherService yt;

  void park() {
    mode.onGpsSample(0.0, clock);
    expect(mode.requestParking(userConfirmedStopped: true).granted, isTrue);
  }

  setUp(() {
    clock = DateTime(2026, 12, 6, 12);
    mode = DrivingModeService(now: () => clock);
    native = FakeNativeLauncher(
      installedPackages: {AppConfig.youtubePackage},
      onOpen: (uri, pkg) =>
          pkg == AppConfig.youtubePackage ? NativeOpenOutcome.app : NativeOpenOutcome.failed,
    );
    yt = YouTubeLauncherService(native, mode);
  });

  test('every entry point is blocked while driving and never reaches the platform', () async {
    expect((await yt.open()).status, LaunchStatus.blockedWhileDriving);
    expect((await yt.search('lofi')).status, LaunchStatus.blockedWhileDriving);
    expect((await yt.openVideo('dQw4w9WgXcQ')).status, LaunchStatus.blockedWhileDriving);
    expect((await yt.openPlaylist('PLrAXtmErZgOeiKm4sgNOknGvNjby9efdf')).status,
        LaunchStatus.blockedWhileDriving);
    expect(native.opened, isEmpty);
  });

  test('parking mode allows opening through the official app', () async {
    park();
    final r = await yt.openVideo('https://youtu.be/dQw4w9WgXcQ');
    expect(r.status, LaunchStatus.openedApp);
    expect(native.opened.single,
        ('https://www.youtube.com/watch?v=dQw4w9WgXcQ', AppConfig.youtubePackage));
  });

  test('moving again re-locks YouTube', () async {
    park();
    expect((await yt.open()).isSuccess, isTrue);
    mode.onGpsSample(6.0, clock);
    expect((await yt.open()).status, LaunchStatus.blockedWhileDriving);
  });

  test('invalid input is rejected without launching', () async {
    park();
    expect((await yt.openVideo('https://evil.example/x')).status, LaunchStatus.invalidInput);
    expect((await yt.openPlaylist('nope')).status, LaunchStatus.invalidInput);
    expect((await yt.search('  ')).status, LaunchStatus.invalidInput);
    expect(native.opened, isEmpty);
  });

  test('YouTube app missing: appMissing; installed but unhandled: failed', () async {
    park();
    final missing = YouTubeLauncherService(FakeNativeLauncher(), mode);
    await missing.refreshAvailability();
    expect((await missing.open()).status, LaunchStatus.appMissing);

    final broken = YouTubeLauncherService(
        FakeNativeLauncher(installedPackages: {AppConfig.youtubePackage}), mode);
    await broken.refreshAvailability();
    expect((await broken.open()).status, LaunchStatus.failed);
  });

  test('browser fallback is reported as such', () async {
    park();
    final svc = YouTubeLauncherService(
        FakeNativeLauncher(onOpen: (_, __) => NativeOpenOutcome.fallback), mode);
    expect((await svc.open()).status, LaunchStatus.openedFallback);
  });
}
