import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_car_dashboard/app/app.dart';
import 'package:smart_car_dashboard/app/app_dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Music focus: other apps' short prompts (e.g. Maps voice guidance) duck or pause us,
  // and we resume afterwards. Handled by audio_session / just_audio.
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());

  final deps = await AppDependencies.create();
  runApp(SmartCarApp(deps: deps));
}
