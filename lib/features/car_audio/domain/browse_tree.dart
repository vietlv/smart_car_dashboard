import 'package:audio_service/audio_service.dart';
import 'package:smart_car_dashboard/features/car_audio/domain/track.dart';

/// The media browse tree exposed to Android Auto (and any other MediaBrowser client):
///
///   root
///   ├─ library   (all tracks)
///   ├─ favorites
///   └─ recent
///
/// Pure functions, no platform calls.
class BrowseTree {
  const BrowseTree._();

  /// audio_service's default browsable root id.
  static const rootId = 'root';
  static const libraryId = 'library';
  static const favoritesId = 'favorites';
  static const recentId = 'recent';

  static List<MediaItem> children(
    String parentId, {
    required List<Track> library,
    required List<Track> favorites,
    required List<Track> recent,
    required String Function(String key) title,
  }) {
    switch (parentId) {
      case rootId:
        return [
          _folder(libraryId, title('music_library')),
          _folder(favoritesId, title('music_favorites')),
          _folder(recentId, title('music_recent')),
        ];
      case libraryId:
        return library.map(toMediaItem).toList();
      case favoritesId:
        return favorites.map(toMediaItem).toList();
      case recentId:
        return recent.map(toMediaItem).toList();
      default:
        return const <MediaItem>[];
    }
  }

  static MediaItem toMediaItem(Track t) =>
      MediaItem(id: t.path, title: t.title, album: 'Smart Car Dashboard');

  static MediaItem _folder(String id, String title) =>
      MediaItem(id: id, title: title, playable: false);

  /// Case-insensitive title match for voice requests ("play <query>"). An empty query
  /// matches everything.
  static List<Track> search(List<Track> library, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List<Track>.of(library);
    return library.where((t) => t.title.toLowerCase().contains(q)).toList();
  }
}
