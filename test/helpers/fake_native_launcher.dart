import 'package:smart_car_dashboard/services/native/native_launcher.dart';

typedef OpenHandler = NativeOpenOutcome Function(String uri, String? package);

class FakeNativeLauncher implements NativeLauncher {
  FakeNativeLauncher({
    Set<String>? installedPackages,
    this.handledUriPrefixes = const <String>{},
    this.handledActions = const <String>{},
    OpenHandler? onOpen,
  })  : installedPackages = installedPackages ?? <String>{},
        _onOpen = onOpen;

  final Set<String> installedPackages;
  final Set<String> handledUriPrefixes;

  /// Intent actions (e.g. android.intent.action.DIAL) this fake device can handle.
  final Set<String> handledActions;

  /// Every startAction call as (action, uri).
  final List<(String, String?)> startedActions = [];
  final OpenHandler? _onOpen;

  /// Every openUri call as (uri, package).
  final List<(String, String?)> opened = [];
  final List<String> playStoreRequests = [];

  @override
  Future<bool> isAppInstalled(String packageName) async =>
      installedPackages.contains(packageName);

  @override
  Future<bool> canHandleUri(String uri) async =>
      handledUriPrefixes.any(uri.startsWith);

  @override
  Future<NativeOpenOutcome> openUri(String uri, {String? packageName}) async {
    opened.add((uri, packageName));
    final handler = _onOpen;
    if (handler != null) return handler(uri, packageName);
    return NativeOpenOutcome.failed;
  }

  @override
  Future<bool> openApp(String packageName) async =>
      installedPackages.contains(packageName);

  @override
  Future<bool> openPlayStore(String packageName) async {
    playStoreRequests.add(packageName);
    return true;
  }

  @override
  Future<bool> isInMultiWindowMode() async => false;

  @override
  Future<bool> canHandleAction(String action, {String? uri}) async =>
      handledActions.contains(action);

  @override
  Future<bool> startAction(String action, {String? uri}) async {
    startedActions.add((action, uri));
    return handledActions.contains(action);
  }
}
