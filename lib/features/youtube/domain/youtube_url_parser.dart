/// Strict YouTube link parsing: only YouTube hosts and well-formed ids are accepted, so the
/// launcher can never be used to open arbitrary URLs.
class YouTubeUrlParser {
  const YouTubeUrlParser._();

  static final RegExp _videoId = RegExp(r'^[A-Za-z0-9_-]{11}$');
  static final RegExp _playlistId = RegExp(r'^[A-Za-z0-9_-]{10,64}$');

  static String? videoId(String input) {
    final s = input.trim();
    if (s.isEmpty) return null;
    if (_videoId.hasMatch(s)) return s;

    final uri = _parseWebUri(s);
    if (uri == null) return null;
    final host = uri.host.toLowerCase();

    String? candidate;
    if (host == 'youtu.be') {
      if (uri.pathSegments.isNotEmpty) candidate = uri.pathSegments.first;
    } else if (_isYouTubeHost(host)) {
      final seg = uri.pathSegments;
      if (uri.path == '/watch') {
        candidate = uri.queryParameters['v'];
      } else if (seg.length >= 2 &&
          (seg[0] == 'shorts' || seg[0] == 'embed' || seg[0] == 'live')) {
        candidate = seg[1];
      }
    }
    return candidate != null && _videoId.hasMatch(candidate) ? candidate : null;
  }

  static String? playlistId(String input) {
    final s = input.trim();
    if (s.isEmpty) return null;
    if (_playlistId.hasMatch(s)) return s;

    final uri = _parseWebUri(s);
    if (uri == null || !_isYouTubeHost(uri.host.toLowerCase())) return null;
    final list = uri.queryParameters['list'];
    return list != null && _playlistId.hasMatch(list) ? list : null;
  }

  static String watchUrl(String videoId) =>
      'https://www.youtube.com/watch?v=$videoId';

  static String playlistUrl(String playlistId) =>
      'https://www.youtube.com/playlist?list=$playlistId';

  static String searchUrl(String query) =>
      'https://www.youtube.com/results?search_query=${Uri.encodeQueryComponent(query.trim())}';

  static const String homeUrl = 'https://www.youtube.com/';

  static Uri? _parseWebUri(String s) {
    final uri = Uri.tryParse(s);
    if (uri == null) return null;
    if (uri.scheme != 'https' && uri.scheme != 'http') return null;
    return uri;
  }

  static bool _isYouTubeHost(String h) =>
      h == 'youtube.com' || h.endsWith('.youtube.com');
}
