import 'package:flutter_test/flutter_test.dart';
import 'package:smart_car_dashboard/core/constants/app_config.dart';
import 'package:smart_car_dashboard/core/constants/app_language.dart';
import 'package:smart_car_dashboard/core/errors/launch_result.dart';
import 'package:smart_car_dashboard/features/maps/domain/nearby_category.dart';
import 'package:smart_car_dashboard/services/google_maps_launcher/google_maps_launcher_service.dart';
import 'package:smart_car_dashboard/services/native/native_launcher.dart';

import 'helpers/fake_native_launcher.dart';

void main() {
  test('availability: package installed', () async {
    final native = FakeNativeLauncher(installedPackages: {AppConfig.mapsPackage});
    final svc = GoogleMapsLauncherService(native);
    expect(svc.hasChecked, isFalse);
    await svc.refreshAvailability();
    expect(svc.hasChecked, isTrue);
    expect(svc.isInstalled, isTrue);
  });

  test('availability: renamed Maps build detected via intent handler', () async {
    final native = FakeNativeLauncher(handledUriPrefixes: {'google.navigation:'});
    final svc = GoogleMapsLauncherService(native);
    await svc.refreshAvailability();
    expect(svc.isInstalled, isTrue);
  });

  test('availability: nothing installed', () async {
    final svc = GoogleMapsLauncherService(FakeNativeLauncher());
    await svc.refreshAvailability();
    expect(svc.hasChecked, isTrue);
    expect(svc.isInstalled, isFalse);
  });

  test('openMaps via official app', () async {
    final native = FakeNativeLauncher(
      installedPackages: {AppConfig.mapsPackage},
      onOpen: (uri, pkg) => pkg == AppConfig.mapsPackage
          ? NativeOpenOutcome.app
          : NativeOpenOutcome.failed,
    );
    final svc = GoogleMapsLauncherService(native);
    await svc.refreshAvailability();
    final r = await svc.openMaps();
    expect(r.status, LaunchStatus.openedApp);
    expect(native.opened.single, ('https://www.google.com/maps/', AppConfig.mapsPackage));
  });

  test('Maps missing but a browser handles the URL => fallback', () async {
    final native = FakeNativeLauncher(onOpen: (uri, pkg) =>
        uri.startsWith('https:') ? NativeOpenOutcome.fallback : NativeOpenOutcome.failed);
    final svc = GoogleMapsLauncherService(native);
    await svc.refreshAvailability();
    final r = await svc.search('restaurant');
    expect(r.status, LaunchStatus.openedFallback);
    expect(r.isSuccess, isTrue);
  });

  test('navigate falls back from google.navigation to directions URL', () async {
    final native = FakeNativeLauncher(
      installedPackages: {AppConfig.mapsPackage},
      onOpen: (uri, pkg) => uri.startsWith('google.navigation:')
          ? NativeOpenOutcome.failed
          : (pkg != null ? NativeOpenOutcome.app : NativeOpenOutcome.fallback),
    );
    final svc = GoogleMapsLauncherService(native);
    await svc.refreshAvailability();
    final r = await svc.navigate('Ha Noi');
    expect(r.status, LaunchStatus.openedApp);
    expect(native.opened.length, 2);
    expect(native.opened.first.$1, 'google.navigation:q=Ha+Noi&mode=d');
    expect(native.opened.last.$1, contains('/maps/dir/'));
  });

  test('nothing can handle it: appMissing when Maps absent, failed when present', () async {
    final missing = GoogleMapsLauncherService(FakeNativeLauncher());
    await missing.refreshAvailability();
    expect((await missing.openMaps()).status, LaunchStatus.appMissing);

    final present = GoogleMapsLauncherService(
        FakeNativeLauncher(installedPackages: {AppConfig.mapsPackage}));
    await present.refreshAvailability();
    expect((await present.openMaps()).status, LaunchStatus.failed);
  });

  test('blank or oversized destinations never reach the platform', () async {
    final native = FakeNativeLauncher();
    final svc = GoogleMapsLauncherService(native);
    expect((await svc.search('   ')).status, LaunchStatus.invalidInput);
    expect((await svc.directions('')).status, LaunchStatus.invalidInput);
    expect((await svc.navigate('x' * 500)).status, LaunchStatus.invalidInput);
    expect(native.opened, isEmpty);
  });

  test('nearby search uses the language specific query', () async {
    final native = FakeNativeLauncher(onOpen: (_, __) => NativeOpenOutcome.app);
    final svc = GoogleMapsLauncherService(native);
    await svc.searchNearby(NearbyCategory.fuel, AppLanguage.en);
    await svc.searchNearby(NearbyCategory.fuel, AppLanguage.vi);
    expect(native.opened[0].$1, contains('query=gas+station'));
    expect(native.opened[1].$1, contains('query=c%C3%A2y+x%C4%83ng'));
  });

  test('play store request targets the Maps package', () async {
    final native = FakeNativeLauncher();
    await GoogleMapsLauncherService(native).openPlayStore();
    expect(native.playStoreRequests, [AppConfig.mapsPackage]);
  });
}
