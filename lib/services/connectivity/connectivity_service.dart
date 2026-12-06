import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Reports whether the device has a network transport. This is link state, not a guarantee
/// that the internet is reachable.
class ConnectivityService extends ChangeNotifier {
  bool? _online;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  /// Null until the first check completes.
  bool? get isOnline => _online;

  Future<void> start() async {
    if (_sub != null) return;
    final connectivity = Connectivity();
    _apply(await connectivity.checkConnectivity());
    _sub = connectivity.onConnectivityChanged.listen(_apply);
  }

  void _apply(List<ConnectivityResult> results) {
    final on = results.any((r) => r != ConnectivityResult.none);
    if (on == _online) return;
    _online = on;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
