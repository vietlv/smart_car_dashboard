import 'package:flutter/services.dart';

enum NativeOpenOutcome {
  /// Opened by the requested package (e.g. the official Google Maps app).
  app,

  /// Opened by some other handler (typically a browser).
  fallback,

  /// No handler could open it.
  failed,
}

/// Thin boundary to Kotlin (`AppLauncher.kt`). Everything above this interface is pure Dart
/// and unit-testable with a fake.
abstract class NativeLauncher {
  Future<bool> isAppInstalled(String packageName);

  /// Whether any installed app can handle an ACTION_VIEW for [uri].
  Future<bool> canHandleUri(String uri);

  /// ACTION_VIEW [uri]; tries [packageName] first when given, then any handler.
  Future<NativeOpenOutcome> openUri(String uri, {String? packageName});

  Future<bool> openApp(String packageName);

  Future<bool> openPlayStore(String packageName);

  /// Whether this activity is currently shown in Android multi-window mode.
  Future<bool> isInMultiWindowMode();

  /// Whether some installed app can handle this intent [action] (optionally with data [uri]).
  /// Kotlin only accepts a small allowlist of actions (dial, voice command, assist).
  Future<bool> canHandleAction(String action, {String? uri});

  /// Starts an activity for [action] (+ optional data [uri]). Never throws.
  Future<bool> startAction(String action, {String? uri});
}

class MethodChannelNativeLauncher implements NativeLauncher {
  static const MethodChannel _channel = MethodChannel('smartcar/native');

  Future<T?> _invoke<T>(String method, [Map<String, Object?>? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<bool> isAppInstalled(String packageName) async =>
      (await _invoke<bool>('isAppInstalled', {'package': packageName})) ??
      false;

  @override
  Future<bool> canHandleUri(String uri) async =>
      (await _invoke<bool>('canHandleUri', {'uri': uri})) ?? false;

  @override
  Future<NativeOpenOutcome> openUri(String uri, {String? packageName}) async {
    final r = await _invoke<String>(
        'openUri', {'uri': uri, 'package': packageName});
    switch (r) {
      case 'app':
        return NativeOpenOutcome.app;
      case 'fallback':
        return NativeOpenOutcome.fallback;
      default:
        return NativeOpenOutcome.failed;
    }
  }

  @override
  Future<bool> openApp(String packageName) async =>
      (await _invoke<bool>('openApp', {'package': packageName})) ?? false;

  @override
  Future<bool> openPlayStore(String packageName) async =>
      (await _invoke<bool>('openPlayStore', {'package': packageName})) ?? false;

  @override
  Future<bool> isInMultiWindowMode() async =>
      (await _invoke<bool>('isInMultiWindowMode')) ?? false;

  @override
  Future<bool> canHandleAction(String action, {String? uri}) async =>
      (await _invoke<bool>('canHandleAction', {'action': action, 'uri': uri})) ??
      false;

  @override
  Future<bool> startAction(String action, {String? uri}) async =>
      (await _invoke<bool>('startAction', {'action': action, 'uri': uri})) ??
      false;
}
