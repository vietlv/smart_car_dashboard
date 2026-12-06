import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:smart_car_dashboard/app/app.dart';
import 'package:smart_car_dashboard/app/app_dependencies.dart';

/// Needs a connected Android device / emulator:
///   flutter test integration_test/app_test.dart -d <device-id>
///
/// pumpAndSettle is deliberately avoided: the clock timer and GPS stream never settle.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('boots in Driving Mode and keeps YouTube locked', (tester) async {
    final deps = await AppDependencies.create();
    await tester.pumpWidget(SmartCarApp(deps: deps));
    await tester.pump(const Duration(seconds: 2));

    // default language is Vietnamese
    expect(find.text('Trang chủ'), findsWidgets);
    expect(find.text('Đang lái'), findsWidgets);
    expect(deps.drivingMode.isParking, isFalse);

    await tester.tap(find.text('YouTube').first);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('YouTube bị khóa khi đang lái xe'), findsOneWidget);

    await tester.tap(find.text('Cài đặt'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Giao diện'), findsOneWidget);

    await tester.tap(find.text('Bản đồ'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Google Maps'), findsWidgets);
  });
}
