## 0.10.0 · Bản 20 · Chọn móng trên hình bàn tay

**Đo trên màn hình** · Đặt iPhone nằm phẳng, chọn tay và đặt đệm ngón lên hình móng. Nhìn hình bàn tay cạnh tên ngón. Móng xanh có dấu tích là ngón cần đo. Căn và xác nhận hai ngón mẫu để AI có thể gợi ý độ mở cho ngón sau. Kiểm tra mép thật trước khi xác nhận.

**Quét một móng** · Vào **Đo bằng camera → Quét một móng**. Chọn tay trái hoặc phải. Úp tay như hình, chạm vào móng hoặc tên ngón. Kiểm tra tên trên nút quét rồi bấm để bắt đầu. Đưa đúng ngón vào giữa vòng, lăn nhẹ theo hướng dẫn. Khi quét 10 móng, hình bàn tay thay đổi theo từng ngón. Các chế độ trong mục này cần camera LiDAR.

**Chụp vòm** · Trong kết quả đo trên kính, chọn ngón rồi nhấn **Đo vòm**. Hình bàn tay đánh dấu đúng ngón. Hình nhìn từ đầu móng minh họa hướng quay mặt móng. Có thể chụp bằng camera sau hoặc chọn ảnh có sẵn.

| Hạng mục | Cách dùng 0.9.0 (19) | Thay đổi ở 0.10.0 (20) | Lợi ích cụ thể |
|---|---|---|---|
| Trang chủ | Hình thước chuyển động và nhiều lựa chọn đo | Ảnh nail hồng ánh ngọc, nền màu mận, nút đo một tay hoặc hai tay và mục camera riêng | Nhìn thấy ngay cách đo trên màn hình |
| Chụp với thẻ | Cần đặt thẻ, kiểm tra bốn góc và căn mép trên ảnh | Đã gỡ chụp thẻ, nhập ảnh kèm thẻ và thử màu trong luồng đó | Không cần tìm thẻ hay kiểm tra các góc thẻ |
| Chọn một móng | Đọc danh sách tên 10 ngón | Chạm trực tiếp vào móng trên hình bàn tay trái hoặc phải, hoặc chọn theo tên | Người chưa quen tên ngón có thể đối chiếu hình trước khi quét |
| Đặt và chụp ngón | Chủ yếu nhìn tên hoặc các vạch tượng trưng | Hình bàn tay có móng được đánh dấu ở thước, vòng quét, phần chụp ảnh và đo vòm | Kiểm tra được cả bên tay và vị trí ngón |
| Phản hồi | Rung khi căn tâm, đổi độ mở và lưu lượt quét | Thêm ánh sáng trên ảnh bìa, phản hồi khi chạm, rung theo mốc quét và dấu tích khi hoàn tất. Có công tắc **Tùy chọn → Rung khi thao tác** | Biết ứng dụng đã nhận thao tác và có thể tắt rung |
| Lịch sử | Hồ sơ ảnh nằm riêng trong mục chụp thẻ | Mở biểu tượng đồng hồ ở trang chủ để xem số đo ảnh cũ nếu còn trên máy | Đọc lại được hồ sơ trước đây mà không ghi đè tệp cũ |

**Giới hạn** · Bản thử nghiệm cho iPhone từ iOS 17. Đo trên màn hình và chụp vòm không cần LiDAR. Máy không có LiDAR đã mất cách đo bốn móng từ ảnh có thẻ. Hình bàn tay minh họa ngón cần đặt. Dấu tích trên móng được chọn không xác nhận camera đã nhận đúng ngón. Chưa thử trên iPhone thật các mức rung, lấy nét, lớp minh họa khi mở camera hệ thống, thao tác bằng hai tay và dữ liệu sau khi cài đè. Chưa có số đo đối chứng để kết luận sai số giảm.

**Kiểm tra bản 20**

- [Measurement checks · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51266748628) chạy trên [8f8b710](https://github.com/moc-sinh/NailMeasure-iOS/commit/8f8b710cd82f9eb09a715b255b42e7a582001cb7). Đạt 438 kiểm tra Swift, 13 bài Python và kiểm tra với SDK iPhone ARM64. Tệp hồ sơ ảnh mẫu giữ nguyên từng byte sau khi đọc. Số kiểm tra Swift thay đổi vì đã bỏ bộ kiểm tra của tính năng chụp thẻ. Incredibuild chờ 247 giây, chạy 38 giây. Kiểm tra SDK chờ 6 giây, chạy 50 giây.
- [IPA cho iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51266938685) dựng trên [292dacc](https://github.com/moc-sinh/NailMeasure-iOS/commit/292dacc5b244e0e437678ba7359e5c21730b6bce), chờ 4 giây, chạy 113 giây. So với 8f8b710, chỉ bổ sung khai báo CoreGraphics cho bài kiểm tra thước trên macOS sau khi gỡ bài kiểm tra thẻ. Mã ứng dụng, tài nguyên và Simulator giữ nguyên. Gói đã qua 438 kiểm tra Swift và 13 bài Python trên Mac. Đã đối chiếu phiên bản, nền tảng, tài nguyên, mô tả quyền camera và SHA-256. IPA chưa ký, bàn giao riêng. SHA-256 `18a9f1b857aef078d7cf4d9e0d30f6fb5f1350f51b96accafb19be85d80d6f91`.
- [Simulator · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51266757032) chạy trên mã 8f8b710, chờ 4 giây, chạy 1.117 giây. Đạt cả 7 bài giao diện, gồm đổi tay, chọn móng bằng hình và theo tên, bật tắt rung, gợi ý AI, lưu và mở lại hồ sơ. Đã đối chiếu ảnh thước 50 mm, độ mở 11 mm, hai ngón cái 14 mm và kiểm tra vạch đối diện đứng yên khi chỉnh riêng một mép. Ảnh dưới đây lấy từ Simulator. Ảnh bìa trong ứng dụng là ảnh minh họa tạo bằng AI.

| Trang chủ | Chọn ngón áp út trái | Chọn ngón cái phải |
|---|---|---|
| ![Trang chủ](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/nail-studio-0100/docs/0.10.0-20/sizer-studio.png) | ![Bàn tay trái](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/nail-studio-0100/docs/0.10.0-20/sizer-choose-left.png) | ![Bàn tay phải](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/nail-studio-0100/docs/0.10.0-20/sizer-choose-right.png) |

| Căn trên kính | Quét một móng | Chụp vòm |
|---|---|---|
| ![Gợi ý AI](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/nail-studio-0100/docs/0.10.0-20/sizer-prediction.png) | ![Vòng quét](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/nail-studio-0100/docs/0.10.0-20/scan-1.png) | ![Chụp vòm](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/nail-studio-0100/docs/0.10.0-20/sizer-profile-start.png) |
