import 'package:smart_car_dashboard/core/constants/app_language.dart';
import 'package:smart_car_dashboard/features/settings/domain/app_settings.dart';

String two(int n) => n.toString().padLeft(2, '0');

String formatClock(DateTime t) => '${two(t.hour)}:${two(t.minute)}';

String formatDate(DateTime t, AppLanguage lang) {
  const vi = [
    'Thứ Hai',
    'Thứ Ba',
    'Thứ Tư',
    'Thứ Năm',
    'Thứ Sáu',
    'Thứ Bảy',
    'Chủ Nhật',
  ];
  const en = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  final names = lang == AppLanguage.vi ? vi : en;
  return '${names[t.weekday - 1]}, ${two(t.day)}/${two(t.month)}/${t.year}';
}

String formatDuration(Duration d) {
  final total = d.inSeconds < 0 ? 0 : d.inSeconds;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

/// Converts m/s to the chosen unit. Returns null when the speed is unknown.
double? speedInUnit(double? metersPerSecond, SpeedUnit unit) {
  if (metersPerSecond == null) return null;
  return unit == SpeedUnit.kmh
      ? metersPerSecond * 3.6
      : metersPerSecond * 2.2369362921;
}

String speedUnitLabel(SpeedUnit unit) => unit == SpeedUnit.kmh ? 'km/h' : 'mph';

String compassLabel(double? degrees, AppLanguage lang) {
  if (degrees == null || degrees.isNaN || degrees < 0) return '--';
  const en = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
  const vi = ['B', 'ĐB', 'Đ', 'ĐN', 'N', 'TN', 'T', 'TB'];
  final i = ((degrees + 22.5) ~/ 45) % 8;
  return (lang == AppLanguage.vi ? vi : en)[i];
}

/// "Song name.mp3" -> "Song name"
String titleFromFileName(String fileName) {
  final dot = fileName.lastIndexOf('.');
  final base = dot > 0 ? fileName.substring(0, dot) : fileName;
  return base.trim().isEmpty ? fileName : base.trim();
}
