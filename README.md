# Smart Car Dashboard

Trung tâm giải trí và điều hướng cho Android Head Unit, viết bằng Flutter.

- **Google Maps**: mở ứng dụng Google Maps chính thức (tìm kiếm, chỉ đường, dẫn đường, cây xăng, nhà hàng, bãi đỗ, trạm sạc). Không cần API key. Dashboard **không** nhúng bản đồ.
- **YouTube**: mở ứng dụng YouTube chính thức (video, tìm kiếm, danh sách phát). Chỉ dùng khi **Chế độ đỗ xe** đang bật.
- **Giao diện kiểu Android Auto (độc lập, không cần Android Auto)**: màn hình chính dạng ô lớn (Google Maps, Dẫn đường, Nhạc, YouTube Music, Điện thoại, Trợ lý, YouTube, Cài đặt) và thanh điều khiển nhạc luôn hiện ở dưới mọi màn hình. YouTube Music, điện thoại và Google Assistant dùng được khi đang lái.
- **YouTube video khóa khi đang lái** (cố ý, giống Android Auto): tài xế xem video khi xe chạy rất nguy hiểm. Muốn xem, dừng xe rồi bật Chế độ đỗ xe. Nghe nhạc/podcast thì dùng YouTube Music.
- **Car Audio**: phát nhạc cục bộ (mp3/aac/m4a/flac…) với MediaSession, yêu thích, nghe gần đây; chạy nền khi dùng Google Maps.
- **Dashboard**: đồng hồ, tốc độ GPS, trạng thái GPS/mạng, thanh bên, giao diện tối, responsive 7"–12"+.

> **Trạng thái:** source đã viết nhưng **chưa được biên dịch hay chạy** (môi trường tạo code không có Flutter/Android SDK hay thiết bị). Xem `IMPLEMENTATION_PLAN.md` và `TEST_REPORT.md`. Có thể còn lỗi biên dịch cần sửa ở lần chạy đầu.

## Yêu cầu

- Flutter ≥ 3.22 (Dart ≥ 3.3), Android SDK, JDK 17
- Đầu máy Android 5.0+ (minSdk theo mặc định của Flutter, hiện là 21; chưa thử trên phiên bản nào cụ thể)
- Google Maps và YouTube cài sẵn (nếu thiếu, app báo và mở Google Play / trình duyệt)

## Cài đặt và build

```bash
./setup.sh            # sinh scaffolding Android quanh source có sẵn (không ghi đè file đã có)
./scripts/verify.sh   # pub get + analyze + test + build APK debug & release
```

### Build bằng GitHub Actions (không cần cài Flutter)

Đẩy repo lên GitHub (nhánh `main`). Workflow `.github/workflows/build-apk.yml` tự chạy `setup.sh`, `flutter analyze`, `flutter test`, rồi build APK debug + release. Vào tab **Actions** > lần chạy mới nhất > **Artifacts** > `smart-car-dashboard-apk`. Có thể chạy tay bằng **Run workflow**. `analyze` và `test` không chặn việc build APK; xem log của chúng để biết kết quả thật.

APK:

```
build/app/outputs/flutter-apk/app-debug.apk
build/app/outputs/flutter-apk/app-release.apk
```

Mặc định Flutter ký bản release bằng debug key: đủ để cài trực tiếp lên đầu máy, chưa phù hợp để phát hành Play Store (cần keystore riêng).

Cài lên đầu máy:

```bash
adb connect <ip-đầu-máy>:5555     # hoặc dùng USB
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Integration test (cần thiết bị/emulator):

```bash
flutter test integration_test/app_test.dart -d <device-id>
```

## Sử dụng trên đầu máy

1. Lần đầu mở: cấp quyền vị trí để thấy tốc độ GPS. Nếu từ chối, bấm chip GPS để thử lại (hoặc mở cài đặt ứng dụng nếu bị chặn vĩnh viễn).
2. **Bản đồ**: nhập địa điểm → *Tìm địa điểm* / *Chỉ đường* / *Dẫn đường*; hoặc dùng các nút cây xăng, nhà hàng, bãi đỗ, trạm sạc. Google Maps mở toàn màn hình; nhạc vẫn phát.
3. **Nhạc**: *Thêm nhạc* → chọn tệp → chạm bài để phát. Tim = yêu thích. Nút phương tiện của đầu máy/vô-lăng điều khiển được.
4. **YouTube**: bị khóa khi đang lái. Khi xe đã dừng hẳn, bấm chip **Đang lái** (hoặc *Bật Chế độ đỗ xe*) và xác nhận. Nếu GPS cho thấy xe di chuyển, chế độ đỗ bị từ chối hoặc tự tắt.
5. **Cài đặt**: giao diện, ngôn ngữ, màn hình mặc định, vị trí thanh bên, đơn vị tốc độ, GPS xác minh khi đỗ, tự khởi động, lịch sử điểm đến (mặc định tắt), trạng thái Maps/YouTube.
6. **Chia đôi màn hình**: nếu ROM đầu máy hỗ trợ, dùng tính năng chia cửa sổ của hệ thống để đặt Google Maps cạnh Dashboard. App không tự điều khiển cửa sổ của app khác.

## Hiển thị trên màn hình xe qua Android Auto

App khai báo là **ứng dụng Media** của Android Auto. Khi cắm điện thoại vào xe (hoặc kết nối không dây), Car Audio xuất hiện trong mục **Media** trên màn hình xe: duyệt **Thư viện / Yêu thích / Nghe gần đây**, phát, tạm dừng, chuyển bài, và điều khiển bằng giọng nói ("phát <tên bài>"). Giao diện do chính Android Auto vẽ nên luôn tuân thủ quy định chống mất tập trung khi lái.

Cài đặt trên điện thoại (bắt buộc với APK cài ngoài Google Play):
1. Cài APK, mở app một lần và thêm nhạc (Nhạc > Thêm nhạc).
2. Cài đặt > Android Auto > nhấn nhiều lần vào dòng **Phiên bản** để bật chế độ nhà phát triển > menu ⋮ > **Cài đặt nhà phát triển** > bật **Nguồn không xác định** (Unknown sources).
3. Cắm xe, mở Android Auto > Media > chọn **Smart Car Dashboard**.
4. Thêm hoặc xóa bài rồi mà danh sách trên xe chưa đổi: ngắt và kết nối lại Android Auto.

**Android Auto không làm được gì (giới hạn của chính Android Auto, không phải của app):**
- Chỉ hiển thị nhạc/âm thanh. Không hiển thị được giao diện ô lớn của app, không hiển thị video, và YouTube video không có trên Android Auto.
- Google Maps và YouTube Music trên Android Auto là bản dành riêng cho xe của chính Google, bạn dùng trực tiếp trong Android Auto, không cần qua app này.
- Muốn thấy toàn bộ giao diện kiểu Android Auto của app này, hãy cài APK lên **đầu máy Android của xe** (cách chạy chính của dự án).
- Trên hãng xe chỉ có Android Auto/CarPlay, không có cách hợp lệ để chiếu giao diện tùy ý của một app lên màn hình xe.

## Giới hạn kỹ thuật

- Không có bản đồ nhúng: bản đồ luôn ở ứng dụng Google Maps bên ngoài.
- Chế độ đỗ xe dựa trên xác nhận của người lái + GPS; không đọc được phanh tay/số P. Không thể ngăn người dùng mở YouTube trực tiếp ngoài Dashboard.
- Tự khởi động sau khi bật máy có thể bị Android/ROM chặn.
- Tệp nhạc chọn bằng trình chọn tệp có thể bị hệ thống dọn cache; bài không còn tồn tại sẽ bị bỏ qua và báo lại.
- Playlist có tên chưa có (chỉ Thư viện / Yêu thích / Gần đây).
- Chưa kiểm chứng trên thiết bị thật (xem `TEST_REPORT.md`).

## Quyền Android

`INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_FINE/COARSE_LOCATION` (chỉ foreground), `WAKE_LOCK`, `FOREGROUND_SERVICE(_MEDIA_PLAYBACK)` (phát nhạc), `RECEIVE_BOOT_COMPLETED` (tự khởi động tùy chọn). Không dùng Accessibility Service, không dùng quyền vị trí nền.
