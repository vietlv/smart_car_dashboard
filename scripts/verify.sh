#!/usr/bin/env bash
# Runs the full verification pipeline required by the project brief and prints the APK paths.
set -euo pipefail
cd "$(dirname "$0")/.."

flutter pub get
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release

echo
echo "Debug  APK: build/app/outputs/flutter-apk/app-debug.apk"
echo "Release APK: build/app/outputs/flutter-apk/app-release.apk"
ls -lh build/app/outputs/flutter-apk/*.apk

echo
echo "Integration test needs a connected device/emulator:"
echo "  flutter test integration_test/app_test.dart -d <device-id>"
