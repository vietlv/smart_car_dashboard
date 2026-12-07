import 'package:flutter_test/flutter_test.dart';
import 'package:smart_car_dashboard/features/car_audio/domain/browse_tree.dart';
import 'package:smart_car_dashboard/features/car_audio/domain/track.dart';

void main() {
  const a = Track(path: '/m/a.mp3', title: 'Hello World');
  const b = Track(path: '/m/b.flac', title: 'Sơn Tùng');
  const c = Track(path: '/m/c.m4a', title: 'hello again');

  List<dynamic> kids(String parent) => BrowseTree.children(
        parent,
        library: [a, b, c],
        favorites: [b],
        recent: [c, a],
        title: (k) => 'T:$k',
      );

  test('root exposes three browsable (non-playable) folders', () {
    final root = BrowseTree.children(
      BrowseTree.rootId,
      library: [a],
      favorites: const [],
      recent: const [],
      title: (k) => 'T:$k',
    );
    expect(root.map((e) => e.id), ['library', 'favorites', 'recent']);
    expect(root.map((e) => e.title), ['T:music_library', 'T:music_favorites', 'T:music_recent']);
    expect(root.every((e) => e.playable == false), isTrue);
  });

  test('folders list their tracks as playable items keyed by file path', () {
    final lib = BrowseTree.children('library',
        library: [a, b, c], favorites: [b], recent: [c, a], title: (k) => k);
    expect(lib.map((e) => e.id), [a.path, b.path, c.path]);
    expect(lib.every((e) => e.playable != false), isTrue);
    expect(kids('favorites').map((e) => e.id), [b.path]);
    expect(kids('recent').map((e) => e.id), [c.path, a.path]);
  });

  test('unknown parent returns an empty list', () {
    expect(kids('nope'), isEmpty);
    expect(kids(a.path), isEmpty); // a track is a leaf
  });

  test('search is case-insensitive and empty query matches all', () {
    expect(BrowseTree.search([a, b, c], 'HELLO'), [a, c]);
    expect(BrowseTree.search([a, b, c], 'sơn'), [b]);
    expect(BrowseTree.search([a, b, c], 'zzz'), isEmpty);
    expect(BrowseTree.search([a, b, c], '  '), [a, b, c]);
  });
}
