import 'package:flutter_test/flutter_test.dart';
import 'package:smart_car_dashboard/services/google_maps_launcher/maps_intent_builder.dart';

void main() {
  group('MapsIntentBuilder', () {
    test('open', () {
      expect(MapsIntentBuilder.open(), 'https://www.google.com/maps/');
    });

    test('search encodes spaces and unicode', () {
      expect(MapsIntentBuilder.search('restaurant'),
          'https://www.google.com/maps/search/?api=1&query=restaurant');
      expect(MapsIntentBuilder.search(' Ha Noi '),
          'https://www.google.com/maps/search/?api=1&query=Ha+Noi');
      expect(MapsIntentBuilder.search('cây xăng'), contains('query=c%C3%A2y+x%C4%83ng'));
    });

    test('directions are driving mode', () {
      expect(MapsIntentBuilder.directions('Ha Noi'),
          'https://www.google.com/maps/dir/?api=1&destination=Ha+Noi&travelmode=driving');
    });

    test('navigation intent', () {
      expect(MapsIntentBuilder.navigation('Ha Noi'),
          'google.navigation:q=Ha+Noi&mode=d');
    });

    test('reserved characters cannot inject extra parameters', () {
      final url = MapsIntentBuilder.search('a&travelmode=walking#x');
      expect(url, isNot(contains('&travelmode=walking')));
      expect(Uri.parse(url).queryParameters['query'], 'a&travelmode=walking#x');
    });

    test('current location contains no coordinates', () {
      expect(MapsIntentBuilder.currentLocation(),
          'https://www.google.com/maps/@?api=1&map_action=map');
    });
  });
}
