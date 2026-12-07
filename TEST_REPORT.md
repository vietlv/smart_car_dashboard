# Báo cáo kiểm thử

**Trạng thái chung: CHƯA CHẠY BẤT KỲ BÀI KIỂM THỬ NÀO.** Môi trường tạo code không có Flutter/Android SDK và không có thiết bị. Cột "Cách kiểm" cho biết cần làm gì; hãy điền kết quả thật vào cột cuối sau khi chạy.

Các unit test đã được viết và đối chiếu bằng cách đọc code, nhưng chưa được biên dịch hay chạy.

## Danh sách theo brief (mục 12)

| # | Hạng mục | Cách kiểm | Kết quả |
|---|---|---|---|
| 1 | Dashboard khởi động | integration_test `app_test.dart` + quan sát | ☐ |
| 2 | Phát hiện Google Maps đã cài | Settings > Trạng thái ứng dụng; `google_maps_launcher_service_test` (giả lập) | ☐ |
| 3 | Mở Google Maps | Nhấn "Mở Google Maps" trên đầu máy | ☐ |
| 4 | Tìm kiếm địa điểm | Maps > nhập "restaurant" > Tìm địa điểm | ☐ |
| 5 | Chỉ đường / dẫn đường | Maps > nhập địa chỉ > Chỉ đường / Dẫn đường | ☐ |
| 6 | Google Maps chưa cài | Gỡ/ẩn Maps, kiểm tra thông báo + nút Cài đặt + mở bằng trình duyệt | ☐ |
| 7 | Phát hiện YouTube | Settings > Trạng thái ứng dụng | ☐ |
| 8 | Mở YouTube | Bật Parking Mode (xe đứng yên, GPS tốt) > Mở YouTube | ☐ |
| 9 | Phát nhạc local | Nhạc > Thêm nhạc (mp3, aac, m4a, flac) > phát | ☐ |
| 10 | Chuyển màn hình / sang Maps, nhạc không ngắt; lời Maps làm nhỏ tiếng nhạc | Phát nhạc, mở Maps, dẫn đường | ☐ |
| 11 | GPS hoạt động | Dashboard hiển thị tốc độ khi xe chạy, so với đồng hồ xe | ☐ |
| 12 | Mất GPS | Tắt GPS / vào hầm: chip chuyển "Đang tìm GPS", tốc độ `--`, Parking bị từ chối nếu cần GPS | ☐ |
| 13 | Mất Internet | Tắt mạng: chip "Mất mạng"; Maps/YouTube hiển thị lỗi của chính app đó | ☐ |
| 14 | Parking Mode | Xe đứng yên: xác nhận > YouTube mở khóa. Xe chạy > tự khóa lại + thông báo | ☐ |
| 15 | Driving Mode | Mặc định: YouTube khóa, Maps + nhạc dùng được | ☐ |
| 16 | Android Lifecycle | Xoay/đổi cửa sổ, Home rồi quay lại, kill app, nhạc còn chạy | ☐ |
| 17 | Khởi động lại thiết bị | Bật "Tự khởi động" > reboot > app có mở không (phụ thuộc ROM) | ☐ |
| 18 | Chia đôi màn hình (mục 7 brief) | Thử kéo Google Maps cạnh Dashboard bằng tính năng của ROM; xem Settings hiển thị `mw_yes` | ☐ |

## Hạng mục thêm cho giao diện kiểu Android Auto

| # | Hạng mục | Cách kiểm | Kết quả |
|---|---|---|---|
| 19 | Lưới ô lớn hiển thị vừa màn hình 7"/10"/12" | Quan sát; thử chia đôi màn hình | ☐ |
| 20 | Thanh nhạc luôn hiện, điều khiển được khi ở màn hình khác | Phát nhạc, chuyển Maps/Cài đặt | ☐ |
| 21 | YouTube Music mở được khi đang lái | Xe chạy, bấm ô YouTube Music | ☐ |
| 22 | Điện thoại mở trình quay số | Bấm ô Điện thoại | ☐ |
| 23 | Trợ lý mở Google Assistant / trợ lý của đầu máy | Bấm ô Trợ lý | ☐ |
| 24 | Ô YouTube khi đang lái chỉ hiện xác nhận đỗ xe, không mở YouTube | Xe chạy > bấm ô YouTube > xác nhận | ☐ |

## Hạng mục thêm cho Android Auto (cần xe thật hoặc Desktop Head Unit)

| # | Hạng mục | Cách kiểm | Kết quả |
|---|---|---|---|
| 25 | App xuất hiện trong Media của Android Auto | Bật Unknown sources, cắm xe / dùng Desktop Head Unit | ☐ |
| 26 | Duyệt Thư viện / Yêu thích / Gần đây | Trên màn hình xe | ☐ |
| 27 | Chạm bài trên xe thì phát, nút trước/sau/tạm dừng hoạt động | Trên màn hình xe | ☐ |
| 28 | Giọng nói "phát <tên bài>" | Nói với Google Assistant trên xe | ☐ |
| 29 | Thêm bài mới rồi kết nối lại, danh sách cập nhật | Thêm nhạc trên điện thoại, ngắt/nối lại | ☐ |

## Unit test đã viết (chạy bằng `flutter test`)

| File | Nội dung |
|---|---|
| `maps_intent_builder_test.dart` | URL tìm kiếm / chỉ đường / `google.navigation`, mã hóa ký tự, chống chèn tham số |
| `google_maps_launcher_service_test.dart` | Phát hiện app, dự phòng trình duyệt, dự phòng navigation → directions, appMissing/failed, validate input |
| `youtube_url_parser_test.dart` | Trích ID video/playlist, từ chối host/scheme lạ |
| `youtube_launcher_service_test.dart` | Khóa khi đang lái, mở khi đỗ, khóa lại khi xe chạy, input sai |
| `driving_mode_service_test.dart` | Mặc định an toàn, xác nhận, GPS mới/cũ, ngưỡng 0,5 / 1,5 m/s, tự về Driving |
| `settings_store_test.dart` | Mặc định, lưu/đọc lại, giá trị hỏng, khóa `auto_start`, i18n |
| `browse_tree_test.dart` | Cây duyệt Android Auto: folder gốc, danh sách bài, tìm theo giọng nói |
| `app_shortcut_service_test.dart` | YouTube Music / điện thoại / trợ lý: phát hiện, mở, dự phòng ASSIST, thiếu app |
| `car_audio_repository_test.dart` | Thư viện, yêu thích, gần đây, JSON hỏng |
| `formatters_test.dart` | Đổi đơn vị tốc độ, la bàn, thời gian, ngày |

## Chưa có test tự động

Engine phát nhạc (`CarAudioHandler`), `GpsService`, Kotlin `AppLauncher`, `BootReceiver`, widget/UI. Các phần này chỉ kiểm chứng được trên thiết bị.
