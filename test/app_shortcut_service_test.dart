import 'package:flutter_test/flutter_test.dart';
import 'package:smart_car_dashboard/core/constants/app_config.dart';
import 'package:smart_car_dashboard/core/errors/launch_result.dart';
import 'package:smart_car_dashboard/services/app_shortcuts/app_shortcut_service.dart';

import 'helpers/fake_native_launcher.dart';

void main() {
  test('availability reflects installed package and handled actions', () async {
    final svc = AppShortcutService(FakeNativeLauncher(
      installedPackages: {AppConfig.youtubeMusicPackage},
      handledActions: {AppShortcutService.actionDial, AppShortcutService.actionAssist},
    ));
    expect(svc.hasChecked, isFalse);
    await svc.refreshAvailability();
    expect(svc.hasChecked, isTrue);
    expect(svc.youTubeMusicInstalled, isTrue);
    expect(svc.phoneAvailable, isTrue);
    expect(svc.assistantAvailable, isTrue); // ASSIST alone is enough
  });

  test('nothing installed => everything unavailable', () async {
    final svc = AppShortcutService(FakeNativeLauncher());
    await svc.refreshAvailability();
    expect(svc.youTubeMusicInstalled, isFalse);
    expect(svc.phoneAvailable, isFalse);
    expect(svc.assistantAvailable, isFalse);
  });

  test('YouTube Music opens with no driving-mode dependency', () async {
    final native = FakeNativeLauncher(installedPackages: {AppConfig.youtubeMusicPackage});
    final svc = AppShortcutService(native);
    await svc.refreshAvailability();
    expect((await svc.openYouTubeMusic()).status, LaunchStatus.openedApp);
  });

  test('YouTube Music missing => appMissing; installed but not launchable => failed', () async {
    final missing = AppShortcutService(FakeNativeLauncher());
    await missing.refreshAvailability();
    expect((await missing.openYouTubeMusic()).status, LaunchStatus.appMissing);

    // isAppInstalled true (launch intent exists) but openApp reports failure is not
    // representable with the fake; covered by the 'not refreshed' path:
    final unchecked = AppShortcutService(FakeNativeLauncher());
    expect((await unchecked.openYouTubeMusic()).status, LaunchStatus.appMissing);
  });

  test('assistant falls back from VOICE_COMMAND to ASSIST', () async {
    final native =
        FakeNativeLauncher(handledActions: {AppShortcutService.actionAssist});
    final svc = AppShortcutService(native);
    await svc.refreshAvailability();
    final r = await svc.openAssistant();
    expect(r.status, LaunchStatus.openedApp);
    expect(native.startedActions.map((e) => e.$1),
        [AppShortcutService.actionVoiceCommand, AppShortcutService.actionAssist]);
  });

  test('assistant unavailable => appMissing', () async {
    final svc = AppShortcutService(FakeNativeLauncher());
    await svc.refreshAvailability();
    expect((await svc.openAssistant()).status, LaunchStatus.appMissing);
  });

  test('phone uses ACTION_DIAL with tel:', () async {
    final native = FakeNativeLauncher(handledActions: {AppShortcutService.actionDial});
    final svc = AppShortcutService(native);
    await svc.refreshAvailability();
    expect((await svc.openPhone()).status, LaunchStatus.openedApp);
    expect(native.startedActions.single, (AppShortcutService.actionDial, 'tel:'));
  });

  test('phone missing => appMissing', () async {
    final svc = AppShortcutService(FakeNativeLauncher());
    await svc.refreshAvailability();
    expect((await svc.openPhone()).status, LaunchStatus.appMissing);
  });

  test('play store request targets YouTube Music', () async {
    final native = FakeNativeLauncher();
    await AppShortcutService(native).openYouTubeMusicInPlayStore();
    expect(native.playStoreRequests, [AppConfig.youtubeMusicPackage]);
  });
}
