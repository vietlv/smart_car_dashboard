/// Builds the Google Maps URLs / intents used by the launcher. Pure functions, no I/O.
///
/// No coordinates are ever invented: "current location" relies on Google Maps itself.
class MapsIntentBuilder {
  const MapsIntentBuilder._();

  static const String _base = 'https://www.google.com/maps';

  /// Plain launch of Google Maps.
  static String open() => '$_base/';

  /// Maps URLs API "map_action=map" without a centre: the Maps app shows its own
  /// notion of the user's location.
  static String currentLocation() => '$_base/@?api=1&map_action=map';

  static String search(String query) =>
      '$_base/search/?api=1&query=${Uri.encodeQueryComponent(query.trim())}';

  static String directions(String destination) =>
      '$_base/dir/?api=1&destination=${Uri.encodeQueryComponent(destination.trim())}&travelmode=driving';

  /// Android-only navigation intent URI (driving mode).
  static String navigation(String destination) =>
      'google.navigation:q=${Uri.encodeQueryComponent(destination.trim())}&mode=d';
}
