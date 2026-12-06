enum LaunchStatus {
  /// Opened in the official app (Google Maps / YouTube).
  openedApp,

  /// The official app was not used; another handler (usually a browser) opened the link.
  openedFallback,

  /// App not installed and nothing else could handle the request.
  appMissing,

  /// Refused because the vehicle is in Driving Mode.
  blockedWhileDriving,

  /// The user input could not be turned into a valid request.
  invalidInput,

  /// Any other failure (no handler, platform error).
  failed,
}

class LaunchResult {
  const LaunchResult(this.status);

  final LaunchStatus status;

  bool get isSuccess =>
      status == LaunchStatus.openedApp || status == LaunchStatus.openedFallback;

  @override
  String toString() => 'LaunchResult($status)';
}
