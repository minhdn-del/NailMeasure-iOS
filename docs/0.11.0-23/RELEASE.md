## 0.11.0 · Bản 23 · Sổ móng và tự chụp theo khung

**Tự chụp** · Căn ngón vào khung, giữ yên và theo dõi thanh tiến độ. Khi mất viền hoặc thay đổi vị trí quá nhiều, máy cần lấy lại mẫu. Vẫn có nút chụp ngay. Tự chụp giúp lấy ảnh, còn kết quả mm phụ thuộc vào độ sâu hợp lệ.

**Sổ móng** · Mở biểu tượng đồng hồ ở trang chủ rồi chọn một hồ sơ đo trên kính. Với hồ sơ hai tay, chạm tên tay hoặc vuốt ngang để lật trang. Chạm từng ngón để xem chi tiết. **Chia sẻ trang** tạo ảnh riêng cho tay đang xem. **Bảng mã tip** giải thích cỡ móng giả. Trong bảng mẫu của ứng dụng, mã 1 tương ứng với tip rộng 16 mm. Cỡ này có thể khác giữa các hãng.

| Hạng mục | Cách dùng 0.10.2 (22) | Thay đổi ở 0.11.0 (23) | Lợi ích cụ thể |
|---|---|---|---|
| Quét một móng hoặc 10 móng | Máy lấy 4 mẫu chính diện. Nếu video thiếu điểm, cần bấm chụp | Vẫn lấy 4 mẫu. Khi viền rõ và giữ ổn định khoảng 0,85 giây nhưng chưa đủ mẫu, máy tự chụp ảnh LiDAR để kiểm tra | Bớt phải bấm chụp khi đang giữ ngón |
| Ảnh bốn ngón và ngón cái | Giữ tay khớp các ô, nhìn vòng tiến độ trên nút chụp | Thêm thanh phần trăm trên khung hình. Kiểm tra tối và lóa từng vùng móng. Lọc sâu bật sẵn, có thể tắt trong Cách đo | Dễ nhận ra lúc cần điều chỉnh ánh sáng trước khi chụp |
| Ảnh vòm từ đầu ngón | Căn rồi bấm máy ảnh hệ thống | Căn đường cong theo nét đứt, giữ ổn định khoảng 0,85 giây để tự chụp. Có nút chụp tay và tùy chọn tắt tự chụp | Rảnh tay khi đặt đầu ngón, sau đó vẫn kiểm tra và đặt ba mốc |
| Nhận diện màu và viền | Tìm móng trên ảnh gốc | Khi chưa tìm thấy viền, thử lại trên bản phối nhẹ sáng tối, tương phản và độ bão hòa nếu điều kiện cho phép | Có thêm cơ hội nhận viền tương phản thấp, giữ ảnh gốc để kiểm tra |
| Hồ sơ trên kính | Danh sách ngày và các dòng số đo | Bìa sổ, trang từng tay, hình tip theo chiều rộng danh nghĩa, mã và chiều rộng cạnh số đo cung | Nhìn riêng số đo của mình và cỡ tip gợi ý |
| Bảng mã và chia sẻ | Xem mã, sao chép chữ hoặc gửi CSV | Tra 10 cỡ bằng hình, lưu bảng cỡ cùng hồ sơ mới, chia sẻ trang đang mở dưới dạng ảnh | Gửi riêng một tay mà không cần kèm trường dữ liệu thiết bị trong CSV |

**Giới hạn** · Hình tip là minh họa tương đối. Bảng mẫu cộng đệm 0,25 mm vào cung ước tính trước khi chọn tip. Số đo LiDAR vẫn là ngang thẳng và chiều dài, không tự quy đổi sang cung. Khi thiếu độ sâu, không tự tạo số mm. [Bộ lọc của Apple](https://developer.apple.com/documentation/avfoundation/avcapturedepthdataoutput/isfilteringenabled) có thể nội suy điểm khuyết và ảnh hưởng kết quả. Chụp vòm dùng hình dạng đường biên, có thể nhầm nền cong. Ảnh đã cháy sáng hoặc mất nét vẫn cần chụp lại.

Chưa trực tiếp thử bản 23 trên iPhone thật về lấy nét, ghi ảnh LiDAR, nhận vòm, phản hồi rung, chia sẻ ảnh hay lưu khi cài đè. Chưa có số đo đối chứng để kết luận sai số giảm.

**Kiểm tra bản 23** · Các lượt dưới đây dùng cùng [mã nguồn fe07c44](https://github.com/moc-sinh/NailMeasure-iOS/commit/fe07c44997d7eeedb45ca0231c393b4d5f8b9151). Không dùng lại lượt của bản 22.

| Kiểm tra | Kết quả | Chờ máy | Thực thi |
|---|---|---:|---:|
| [Thuật toán · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51278119979) · Incredibuild Ubuntu x64 | 495 kiểm tra Swift và 13 bài Python đạt | 162 giây | 11 giây |
| [SDK iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51278119979) · macos-26 | Đạt | 5 giây | 38 giây |
| [iPhone build](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51278119830) · macos-26 | Đạt | 5 giây | 103 giây |
| [Simulator · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51278127528) · macos-26 | 7 bài UI đạt, đã kiểm tra mã 1 và 9, hồ sơ, 5 trạng thái quét và thước | 4 giây | 960 giây |

Core ML tìm được một móng trên hình minh họa Studio ghép với độ sâu mô phỏng và yêu cầu xác nhận tên ngón. Trên Simulator, khi chỉnh mép trái, mép phải giữ nguyên. Các ảnh giao diện và số đo trong hướng dẫn dùng dữ liệu mô phỏng.

**Tệp bàn giao riêng** · `NailMeasure-0.11.0-23.ipa` cho iPhone từ iOS 17, ARM64, chưa ký. Đã kiểm tra cấu trúc gói, phiên bản, tài nguyên và mã SHA-256.

`e1ca2192afc702727b3ddb93ed6b8f2a60408f50b822f7bda06a82970ee4a089`
