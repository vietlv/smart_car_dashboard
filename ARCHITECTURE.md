# Smart Car Dashboard – Kiến trúc

Ứng dụng Flutter (landscape) cho Android Head Unit. Dashboard **không nhúng bản đồ và không nhúng YouTube**; nó mở các ứng dụng chính thức đã cài trên thiết bị bằng Android Intent, và có bộ phát nhạc cục bộ riêng.

## 1. Quyết định chính

| Chủ đề | Quyết định | Lý do |
|---|---|---|
| Google Maps | Mở ứng dụng Google Maps bằng `ACTION_VIEW` (Maps URLs + `google.navigation:`) | Không cần API key, không vi phạm điều khoản (không WebView, không nhúng) |
| YouTube | Mở ứng dụng YouTube chính thức (URL hợp lệ), trình duyệt là phương án dự phòng | Không tách audio, không chặn quảng cáo, không cần API key |
| An toàn | Mặc định **Driving Mode**; YouTube bị khóa | GPS speed = 0 không đủ để kết luận xe đang đỗ |
| Nhạc | `just_audio` + `audio_service` (MediaSession) | Nhạc tiếp tục khi Google Maps ở phía trước |
| Intent | Kotlin `AppLauncher` qua `MethodChannel("smartcar/native")` | Package Manager + Intent chuẩn, không dùng Accessibility |
| State | `ChangeNotifier` + `InheritedWidget`, không thêm package state | Ít phụ thuộc, dễ kiểm thử |

## 2. Cấu trúc thư mục

```
lib/
  main.dart                      khởi tạo (orientation, AudioSession, dependencies)
  app/                           app.dart, app_shell.dart (sidebar), app_scope.dart, app_dependencies.dart (DI)
  core/
    constants/                   AppConfig (package name, ngưỡng tốc độ), AppLanguage
    errors/                      LaunchResult / LaunchStatus
    theme/                       AppTheme (dark / amoled / light) + Responsive.scale
    utils/                       formatters, l10n (vi/en), enum_utils
  features/
    dashboard/presentation/      màn hình chính
    maps/                        domain (NearbyCategory) · data (DestinationRepository) · presentation
    youtube/                     domain (YouTubeUrlParser) · presentation
    car_audio/                   domain (Track) · data (repository, controller) · presentation (MusicScreen)
    favorites/presentation/
    settings/                    domain (AppSettings) · data (SettingsStore) · presentation
    vehicle_status/              (gộp vào services/parking + services/gps; chip hiển thị ở shared/widgets/status_chips.dart)
  services/
    native/                      NativeLauncher (interface) + MethodChannel impl
    google_maps_launcher/        MapsIntentBuilder (thuần), GoogleMapsLauncherService
    youtube_launcher/            YouTubeLauncherService
    gps/                         GpsService (Geolocator, chỉ foreground)
    audio/                       CarAudioHandler (BaseAudioHandler)
    parking/                     DrivingModeService
    connectivity/                ConnectivityService
  shared/widgets/                DashCard, BigButton, StatusChip(s), ClockText, ParkingDialog, LaunchFeedback
android/app/src/main/
  AndroidManifest.xml            quyền, <queries>, audio_service, BootReceiver
  kotlin/com/smartcar/dashboard/ MainActivity (AudioServiceActivity), AppLauncher, BootReceiver
```

Sai khác so với bản mô tả ban đầu: không có thư mục `data/domain/presentation` rỗng cho `vehicle_status`; thư mục `services/media_session` không tạo riêng vì MediaSession do `audio_service` quản lý bên trong `CarAudioHandler`.

## 2b. Giao diện kiểu Android Auto và shortcut

- `DashboardScreen`: dải trạng thái (đồng hồ, tốc độ GPS, chip GPS/mạng) + lưới ô lớn 4x2 (3 cột nếu màn hẹp). Ô có huy hiệu: khóa (YouTube khi đang lái) hoặc cảnh báo (app chưa cài).
- `MediaBar` (trong `AppShell`): thanh nhạc + nút điều khiển luôn hiện, ẩn ở màn hình Nhạc.
- `AppShortcutService`: YouTube Music (`openApp`), Điện thoại (`ACTION_DIAL`, `tel:`), Trợ lý (`VOICE_COMMAND`, dự phòng `ASSIST`). **Không phụ thuộc `DrivingModeService`**, nên dùng được khi đang lái. Kotlin `AppLauncher.startAction` chỉ chấp nhận 3 action trong allowlist.
- YouTube video vẫn đi qua `YouTubeLauncherService` và bị khóa khi đang lái; ô YouTube khi đang lái chỉ mở hộp thoại xác nhận đỗ xe (có kiểm tra GPS), không mở YouTube trực tiếp.

## 2c. Android Auto (media app)

- `res/xml/automotive_app_desc.xml` (`<uses name="media"/>`) + meta-data `com.google.android.gms.car.application` trong manifest.
- Service `AudioService` của `audio_service` đã là `MediaBrowserService`; `CarAudioHandler` bổ sung `getChildren`, `playFromMediaId`, `playFromSearch`, ủy quyền cho `CarAudioController`.
- Cây duyệt (`BrowseTree`, thuần Dart, có test): `root` → `library` / `favorites` / `recent`. MediaItem id = đường dẫn file.
- Chỉ là kênh âm thanh. Không có video, không có UI tùy ý trên màn hình xe; việc đó nằm ngoài phạm vi Android Auto.

## 3. Luồng mở Google Maps

```
UI → GoogleMapsLauncherService.navigate("Ha Noi")
      ├─ validate (không rỗng, ≤ 200 ký tự) → invalidInput
      ├─ thử  google.navigation:q=Ha+Noi&mode=d      (setPackage com.google.android.apps.maps)
      │     └─ không có handler → bỏ setPackage, thử handler bất kỳ
      ├─ thử  https://www.google.com/maps/dir/?api=1&destination=Ha+Noi&travelmode=driving
      └─ LaunchResult: openedApp | openedFallback (trình duyệt) | appMissing | failed
```

Kotlin bắt `ActivityNotFoundException` / `SecurityException`, không bao giờ làm crash. `appMissing` / `openedFallback` → snackbar có nút **Cài đặt** mở Google Play (`market://` rồi `https://play.google.com`).

Phát hiện ứng dụng: `getLaunchIntentForPackage(com.google.android.apps.maps)`; nếu không thấy thì kiểm tra có app nào xử lý `google.navigation:` (phòng trường hợp bản Maps đổi package). Cần khối `<queries>` trong manifest (Android 11+).

## 4. Driving / Parking

`DrivingModeService` (thuần Dart, có kiểm thử):

- Luôn khởi động ở **Driving**; trạng thái không được lưu.
- Vào Parking cần **xác nhận thủ công** của người lái. Thêm vào đó, nếu bật "Yêu cầu GPS xác minh" (mặc định bật): cần mẫu GPS mới (≤ 10 s) với tốc độ ≤ 0,5 m/s. Không có tín hiệu tin cậy → ở lại Driving.
- Tự về Driving khi mẫu GPS mới > 1,5 m/s, hoặc khi GPS im > 60 s (nếu yêu cầu GPS).
- Driving: Google Maps + Car Audio dùng bình thường; mọi hàm của `YouTubeLauncherService` trả `blockedWhileDriving`.

Giới hạn trung thực: Android không có tín hiệu "xe đã đỗ" chuẩn (phanh tay, số P là tín hiệu riêng của từng hãng/CAN bus). Vì vậy cơ chế này là **xác nhận của người lái + kiểm tra GPS**, không phải khóa cứng. Không có cơ chế nào ngăn người dùng mở YouTube trực tiếp từ launcher của hệ điều hành.

## 5. Car Audio

`CarAudioHandler extends BaseAudioHandler` bọc `AudioPlayer` (`ConcatenatingAudioSource` của `just_audio` 0.9.x). `AudioServiceActivity` + service/receiver trong manifest cung cấp MediaSession, notification và nút media của vô-lăng/đầu máy.

- Audio focus/ducking: do `audio_session` (`AudioSessionConfiguration.music()`) xử lý: lời nhắc của Google Maps làm nhỏ tiếng nhạc thay vì dừng hẳn (cần xác nhận trên thiết bị thật).
- Thư viện nhạc = danh sách phát mặc định (lưu JSON trong SharedPreferences), Favorites, Recently Played (30 bài). Chọn tệp bằng `file_picker` (SAF, không cần quyền đọc bộ nhớ).
- Độc lập hoàn toàn với YouTube.

## 6. GPS

`GpsService` dùng `Geolocator.getPositionStream` (AndroidSettings, 1 s). Chỉ quyền foreground (`ACCESS_FINE/COARSE_LOCATION`). Tốc độ âm/NaN → `null` (hiển thị `--`), không bao giờ tự tạo số. Watchdog đổi trạng thái sang "đang tìm" nếu im > 10 s.

## 7. Split screen / Multi-window

Manifest đặt `resizeableActivity="true"`. Dashboard không điều khiển cửa sổ của app khác.

- Phương án A (đã làm): Maps mở toàn màn hình, nhạc chạy nền qua MediaSession.
- Phương án B: nếu ROM đầu máy hỗ trợ chia đôi màn hình, người dùng tự kéo Google Maps cạnh Dashboard. Settings hiển thị trạng thái `isInMultiWindowMode` hiện tại. **Chưa kiểm chứng trên thiết bị thật nên không tuyên bố hoàn thành.**

## 8. Auto start

`BootReceiver` đọc `flutter.auto_start` trong `FlutterSharedPreferences`. Từ Android 10, hệ thống có thể chặn mở Activity từ nền; kết quả phụ thuộc ROM.
