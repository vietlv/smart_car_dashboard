import 'package:flutter_test/flutter_test.dart';
import 'package:smart_car_dashboard/features/youtube/domain/youtube_url_parser.dart';

void main() {
  group('videoId', () {
    test('bare id', () {
      expect(YouTubeUrlParser.videoId('dQw4w9WgXcQ'), 'dQw4w9WgXcQ');
    });
    test('watch url, with extra params', () {
      expect(
          YouTubeUrlParser.videoId(
              'https://www.youtube.com/watch?v=dQw4w9WgXcQ&t=10s'),
          'dQw4w9WgXcQ');
      expect(YouTubeUrlParser.videoId('https://m.youtube.com/watch?v=dQw4w9WgXcQ'),
          'dQw4w9WgXcQ');
    });
    test('short, shorts, embed, live', () {
      expect(YouTubeUrlParser.videoId('https://youtu.be/dQw4w9WgXcQ'), 'dQw4w9WgXcQ');
      expect(YouTubeUrlParser.videoId('https://www.youtube.com/shorts/dQw4w9WgXcQ'),
          'dQw4w9WgXcQ');
      expect(YouTubeUrlParser.videoId('https://www.youtube.com/embed/dQw4w9WgXcQ'),
          'dQw4w9WgXcQ');
      expect(YouTubeUrlParser.videoId('https://www.youtube.com/live/dQw4w9WgXcQ'),
          'dQw4w9WgXcQ');
    });
    test('rejects other hosts, schemes and malformed ids', () {
      expect(YouTubeUrlParser.videoId('https://evil.example/watch?v=dQw4w9WgXcQ'), isNull);
      expect(YouTubeUrlParser.videoId('https://notyoutube.com/watch?v=dQw4w9WgXcQ'),
          isNull);
      expect(YouTubeUrlParser.videoId('javascript:alert(1)'), isNull);
      expect(YouTubeUrlParser.videoId('intent://x#Intent;end'), isNull);
      expect(YouTubeUrlParser.videoId('https://www.youtube.com/watch?v=short'), isNull);
      expect(YouTubeUrlParser.videoId(''), isNull);
      expect(YouTubeUrlParser.videoId('   '), isNull);
    });
  });

  group('playlistId', () {
    const id = 'PLrAXtmErZgOeiKm4sgNOknGvNjby9efdf';
    test('bare id and url', () {
      expect(YouTubeUrlParser.playlistId(id), id);
      expect(YouTubeUrlParser.playlistId('https://www.youtube.com/playlist?list=$id'), id);
      expect(
          YouTubeUrlParser.playlistId('https://www.youtube.com/watch?v=dQw4w9WgXcQ&list=$id'),
          id);
    });
    test('rejects other hosts and garbage', () {
      expect(YouTubeUrlParser.playlistId('https://evil.example/playlist?list=$id'), isNull);
      expect(YouTubeUrlParser.playlistId('abc'), isNull);
      expect(YouTubeUrlParser.playlistId('a b c d e f g h i j k'), isNull);
    });
  });

  test('url builders', () {
    expect(YouTubeUrlParser.watchUrl('dQw4w9WgXcQ'),
        'https://www.youtube.com/watch?v=dQw4w9WgXcQ');
    expect(YouTubeUrlParser.searchUrl('lofi beats'),
        'https://www.youtube.com/results?search_query=lofi+beats');
    expect(YouTubeUrlParser.playlistUrl('PL12345678901'),
        'https://www.youtube.com/playlist?list=PL12345678901');
  });
}
