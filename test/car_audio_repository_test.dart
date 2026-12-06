import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_car_dashboard/features/car_audio/data/car_audio_repository.dart';
import 'package:smart_car_dashboard/features/car_audio/domain/track.dart';

void main() {
  late SharedPreferences prefs;

  const a = Track(path: '/music/a.mp3', title: 'A');
  const b = Track(path: '/music/b.flac', title: 'B');
  const c = Track(path: '/music/c.m4a', title: 'C');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('add tracks without duplicates', () async {
    final repo = CarAudioRepository(prefs);
    await repo.addTracks([a, b]);
    await repo.addTracks([b, c]);
    expect(repo.library.map((t) => t.title), ['A', 'B', 'C']);
  });

  test('favorites and persistence', () async {
    final repo = CarAudioRepository(prefs);
    await repo.addTracks([a, b]);
    await repo.toggleFavorite(b.path);
    expect(repo.isFavorite(b.path), isTrue);
    expect(repo.favorites.single, b);

    final reloaded = CarAudioRepository(prefs);
    expect(reloaded.library.length, 2);
    expect(reloaded.favorites.single, b);

    await repo.toggleFavorite(b.path);
    expect(repo.favorites, isEmpty);
  });

  test('recently played is most-recent-first and deduplicated', () async {
    final repo = CarAudioRepository(prefs);
    await repo.addTracks([a, b, c]);
    await repo.markPlayed(a.path);
    await repo.markPlayed(b.path);
    await repo.markPlayed(a.path);
    expect(repo.recent.map((t) => t.title), ['A', 'B']);
    expect(CarAudioRepository(prefs).recent.map((t) => t.title), ['A', 'B']);
  });

  test('removing a track removes it everywhere', () async {
    final repo = CarAudioRepository(prefs);
    await repo.addTracks([a, b]);
    await repo.toggleFavorite(a.path);
    await repo.markPlayed(a.path);
    await repo.removeTrack(a.path);
    expect(repo.library.map((t) => t.title), ['B']);
    expect(repo.favorites, isEmpty);
    expect(repo.recent, isEmpty);
  });

  test('corrupt stored JSON is ignored instead of crashing', () async {
    SharedPreferences.setMockInitialValues({'audio.library': '{not json'});
    prefs = await SharedPreferences.getInstance();
    expect(CarAudioRepository(prefs).library, isEmpty);
  });
}
