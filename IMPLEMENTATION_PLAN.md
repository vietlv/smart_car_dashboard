# Kế hoạch triển khai và trạng thái

Cột **Trạng thái** chỉ ghi những gì đã thực sự làm/kiểm chứng. Môi trường soạn code không có Flutter SDK, Android SDK, mạng cho package và thiết bị thật, nên chưa có bước nào được **chạy**.

| # | Bước (theo brief) | Trạng thái |
|---|---|---|
| 1 | Kiểm tra workspace | Xong: thư mục trống, không có Flutter/Android SDK, chỉ có Java + Gradle |
| 2 | Đọc source có sẵn | Không có project cũ |
| 3 | ARCHITECTURE.md, IMPLEMENTATION_PLAN.md | Xong |
| 4 | Dashboard | Source đã viết, chưa chạy |
| 5 | Google Maps Launcher | Source + unit test đã viết, chưa chạy |
| 6 | YouTube Launcher | Source + unit test đã viết, chưa chạy |
| 7 | Car Audio | Source + unit test cho repository đã viết, chưa chạy; engine phát nhạc chưa thử |
| 8 | GPS | Source đã viết, chưa thử với GPS thật |
| 9 | Tích hợp module | Source đã viết (DI ở `app_dependencies.dart`), chưa biên dịch |
| 10 | Build và kiểm thử APK | **Chưa làm được** – cần máy có Flutter + Android SDK: chạy `scripts/verify.sh` |

## Đã rà soát tĩnh (không phải biên dịch)

Bằng script: mọi `package:smart_car_dashboard/...` đều trỏ tới file có thật; hai bảng dịch vi/en có cùng bộ key; ngoặc `() [] {}` cân bằng ở mọi file `.dart`/`.kt`. Đọc lại code đã sửa các chỗ dễ lỗi (thăng kiểu qua biến bool, `withOpacity` bị deprecate, chip tràn thanh bên). **Không có Dart/Kotlin compiler trong môi trường này, nên các kiểm tra trên không thay được `flutter analyze`.**

## Việc cần làm trên máy có Flutter (thứ tự)

1. `./setup.sh` – sinh phần scaffolding Android (gradle, icon, styles) mà không ghi đè file đã có.
2. `./scripts/verify.sh` – `pub get`, `analyze`, `test`, build APK debug + release.
3. Sửa các lỗi biên dịch/lint (có thể có, vì code chưa từng được compile; phiên bản package trong `pubspec.yaml` cũng chưa được `pub get` xác nhận).
4. Cài `app-release.apk` lên đầu máy và đi qua `TEST_REPORT.md`.
5. `flutter test integration_test/app_test.dart -d <device>`.

## Ngoài phạm vi phiên bản này (trung thực)

- Playlist có tên (hiện chỉ có Thư viện + Yêu thích + Gần đây).
- Nhúng bản đồ / trình phát YouTube trong app (cố ý không làm).
- Đọc tín hiệu phanh tay / số P từ CAN bus (phụ thuộc từng hãng/đầu máy).
- Ký APK release bằng keystore riêng (mặc định Flutter ký bằng debug key; đủ để cài trực tiếp, không đủ để phát hành lên Play Store).
- Widget test cho giao diện.
