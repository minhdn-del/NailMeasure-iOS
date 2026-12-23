## 0.5.1 · Bản 15 · Đặt ngón khi iPhone nằm xuôi

Bản thử Phase 2.5 dành cho iPhone từ iOS 17. Đặt máy nằm phẳng, cạnh dưới gần người. Đặt nhẹ đệm ngón lên hình mờ, đầu ngón hướng lên trên màn hình. Dùng tay kia căn vạch ở chỗ rộng nhất. Tránh vuốt từ mép dưới vì iOS có cử chỉ về màn hình chính.

| Hạng mục | Cách dùng 0.5.0 (14) | Thay đổi ở 0.5.1 (15) | Lợi ích cụ thể |
|---|---|---|---|
| Tư thế | Đưa ngón từ cạnh trên, chỉnh ở dưới | Đặt ngón từ dưới lên. Nút và số ở phía trên | Máy nằm xuôi, tay đặt ngón không chắn nút |
| Ngón cái | Tìm tùy chọn ngang trong menu | Bấm **Đặt ngang** ngay trên màn đo. Tay trái vào từ trái, tay phải từ phải | Đổi hướng thước mà vẫn đọc chữ xuôi |
| Chuyển ngón | Xem tên và số thứ tự | Sơ đồ đánh dấu ngón hiện tại, nút báo ngón kế tiếp và lúc đổi tay | Biết đặt ngón nào sau mỗi lần xác nhận |
| Kết quả | Cuộn qua chi tiết từng ngón để lưu | Xem cung và mã theo hàng, mở chi tiết khi cần, nút lưu cố định bên dưới | Xem nhanh cả tay và lưu ngay |
| Vòm móng | Chỉnh ba mốc trên ảnh | Thêm kính lúp 2,5× và đường giữa hai mép | Thấy điểm đang chỉnh khi tay che ảnh |
| Khoảng cách mắt | Dùng PD giả định 62 mm | Có thể nhập PD hai mắt đã biết, quay về mặc định và xem nguồn theo ngón | Biết lúc nào camera dùng PD riêng hoặc phải dùng khoảng cách dự phòng |
| Kiểm tra lại | Cảnh báo nghiêng khi căn, chênh lệch luôn màu xanh | Hỏi lại khi xác nhận lúc máy nghiêng. Báo vàng nếu hụt hơn 0,3 mm hoặc dư hơn 0,5 mm so với đối chứng | Dễ tìm ngón cần đo lại |

**Ảnh từ iOS Simulator 26.5**

| Đặt dọc | Ngón cái trái | Ngón cái phải | Kết quả |
|---|---|---|---|
| ![Đặt từ dưới lên](https://github.com/minhdn-del/NailMeasure-iOS/raw/refs/heads/feature/iphone-ergonomics/docs/0.5.1-15/sizer-ruler.png) | ![Đặt từ trái](https://github.com/minhdn-del/NailMeasure-iOS/raw/refs/heads/feature/iphone-ergonomics/docs/0.5.1-15/sizer-thumb-left.png) | ![Đặt từ phải](https://github.com/minhdn-del/NailMeasure-iOS/raw/refs/heads/feature/iphone-ergonomics/docs/0.5.1-15/sizer-thumb-right.png) | ![Đủ năm hàng trên thanh lưu](https://github.com/minhdn-del/NailMeasure-iOS/raw/refs/heads/feature/iphone-ergonomics/docs/0.5.1-15/sizer-results.png) |

**Đã kiểm tra**

[Kiểm tra thuật toán và dữ liệu](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51211775923) gồm 356 kiểm tra Swift, 8 bài kiểm tra Python và kiểm tra biên dịch mã cho iPhone ARM64 từ iOS 17.

[Thử giao diện trên Simulator](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51212114606) gồm đặt ngón từ dưới, chạm vùng đo, đổi hướng hai ngón cái, quay lại, chuyển tay, căn lặp, chỉnh PD, đặt ba mốc vòm, nhập đối chứng, lưu và mở lại hồ sơ. Cả 4 bài đều qua. Với cỡ chữ và màn hình mô phỏng đã thử, cả năm ngón hiện phía trên thanh lưu. Trên ảnh gốc ở 460 ppi mô phỏng, thước 50 mm chiếm 905 pixel, khoảng mở dọc 11 mm chiếm 199 pixel và khoảng mở ngang 14 mm chiếm 253 pixel ở cả hai tay. Đây là số đo trên ảnh mô phỏng.

[IPA cho iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51211770774) được dựng từ [mã ứng dụng d2761b0](https://github.com/minhdn-del/NailMeasure-iOS/commit/d2761b0a65ac18d87b6a0fae4147acc13d18d3ac). Đã tải về và kiểm tra SHA-256, phiên bản, nền tảng, tài nguyên, quyền và cấu hình. Gói chưa ký, bàn giao riêng. SHA-256 là `59c854044c8cf380a69e47947a94ef0b6d8ed3a74f1661bc12782c57ceba7c6c`.

**Chưa thử trên iPhone thật**

Cần kiểm tra vị trí đặt tay, cử chỉ hệ thống ở cạnh dưới, việc chạm đồng thời khi giữ một ngón trên kính, độ sáng, cảnh báo nghiêng, camera trước, lấy nét đầu ngón, kích thước thước vật lý và Thu phóng màn hình. Xem [quy trình thử và đối chứng](https://github.com/minhdn-del/NailMeasure-iOS/blob/feature/iphone-ergonomics/docs/0.5.1-15/KIEM-THU.md).

**Giới hạn**

Camera trước mặc định tắt. Khoảng cách dự phòng là 330 mm. Chỉ nhập PD khi đã biết số đo hai mắt. Ba mốc vòm vẫn do người dùng chọn. Mô hình cung tròn, chiều cao ngón và bảng size mẫu có thể khác móng thật. Chưa có dữ liệu đối chứng của 15–20 người để kết luận sai số giảm. Giữ nguyên hệ số tính size, cần thử phom trước khi đặt móng.
