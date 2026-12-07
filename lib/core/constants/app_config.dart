class AppConfig {
  const AppConfig._();

  static const appName = 'Smart Car Dashboard';
  static const version = '1.0.0';

  static const mapsPackage = 'com.google.android.apps.maps';
  static const youtubePackage = 'com.google.android.youtube';

  /// YouTube Music is an audio-first app with its own driving-safe UX, so (unlike YouTube
  /// video) it stays available while driving.
  static const youtubeMusicPackage = 'com.google.android.apps.youtube.music';

  /// A GPS sample older than this is not considered reliable for granting Parking Mode.
  static const gpsFreshFor = Duration(seconds: 10);

  /// While in Parking Mode, GPS silence longer than this drops back to Driving Mode
  /// (when GPS verification is required).
  static const gpsStaleRevertAfter = Duration(seconds: 60);

  /// Parking Mode can only be entered at or below this speed (m/s). ~1.8 km/h.
  static const enterParkingMaxSpeedMps = 0.5;

  /// Parking Mode is dropped as soon as a fresh sample exceeds this speed (m/s). ~5.4 km/h.
  static const leaveParkingMinSpeedMps = 1.5;

  static const maxDestinationLength = 200;
  static const maxHistoryEntries = 20;
  static const maxRecentTracks = 30;
}
