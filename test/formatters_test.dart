import 'package:flutter_test/flutter_test.dart';
import 'package:smart_car_dashboard/core/constants/app_language.dart';
import 'package:smart_car_dashboard/core/utils/formatters.dart';
import 'package:smart_car_dashboard/features/settings/domain/app_settings.dart';

void main() {
  test('speed conversion', () {
    expect(speedInUnit(10, SpeedUnit.kmh), closeTo(36.0, 1e-9));
    expect(speedInUnit(10, SpeedUnit.mph), closeTo(22.369, 1e-3));
    expect(speedInUnit(null, SpeedUnit.kmh), isNull);
    expect(speedUnitLabel(SpeedUnit.kmh), 'km/h');
    expect(speedUnitLabel(SpeedUnit.mph), 'mph');
  });

  test('compass labels', () {
    expect(compassLabel(0, AppLanguage.en), 'N');
    expect(compassLabel(44, AppLanguage.en), 'NE');
    expect(compassLabel(350, AppLanguage.en), 'N');
    expect(compassLabel(180, AppLanguage.vi), 'N'); // South in Vietnamese is "N" (Nam)
    expect(compassLabel(90, AppLanguage.vi), 'Đ');
    expect(compassLabel(null, AppLanguage.en), '--');
    expect(compassLabel(-1, AppLanguage.en), '--');
  });

  test('duration', () {
    expect(formatDuration(const Duration(seconds: 65)), '01:05');
    expect(formatDuration(const Duration(seconds: 3661)), '1:01:01');
    expect(formatDuration(const Duration(seconds: -5)), '00:00');
  });

  test('clock and date', () {
    final t = DateTime(2026, 12, 6, 9, 5); // a Sunday
    expect(formatClock(t), '09:05');
    expect(formatDate(t, AppLanguage.vi), 'Chủ Nhật, 06/12/2026');
    expect(formatDate(t, AppLanguage.en), 'Sunday, 06/12/2026');
  });

  test('titleFromFileName', () {
    expect(titleFromFileName('Song name.mp3'), 'Song name');
    expect(titleFromFileName('a.b.flac'), 'a.b');
    expect(titleFromFileName('noext'), 'noext');
    expect(titleFromFileName('.hidden'), '.hidden');
  });
}
