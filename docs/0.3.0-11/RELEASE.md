## 0.3.0 · Bản 11 · Quét video từng móng

Chọn **Quét một móng** để thử hoặc **Quét 10 móng** để đo cả hai tay. Đưa móng vào giữa vòng, giữ yên rồi lăn nhẹ theo mũi tên cong. Khi thấy dấu tích, số đo đã được lưu. Có thể bỏ qua và quét bù ở trang kết quả.

Bản 7 là bản 0.2.0 đã công bố. Bản 10 là bản thử riêng của 0.3.0. Bản 11 giữ cách tính của bản 10 và sửa giao diện.

| Hạng mục | Cách dùng ở bản trước | 0.3.0 · Bản 11 | Lợi ích khi dùng |
|---|---|---|---|
| Quét móng | 0.2.0 (7) · Căn bốn ngón rồi chụp riêng ngón cái | Quét video từng móng, chọn một hoặc cả mười ngón. Vẫn có **Đo bằng ảnh** | Có thể thử ngay một ngón, không cần căn cả bàn tay vào khuôn |
| Hướng dẫn | 0.2.0 (7) · Theo dõi khung tay và khoảng cách | Mũi tên thẳng chỉ hướng dịch máy, mũi tên cong chỉ hướng lăn. Có thể bật giọng Việt | Biết khi nào cần dịch máy, khi nào cần lăn ngón |
| Xác nhận | 0.2.0 (7) · Dấu tích báo khớp vị trí. Xem ảnh rồi lưu | Vòng sáng theo ba góc. Có dấu tích, rung và tự chuyển ngón sau khi lưu | Tránh nhầm bước căn với bước hoàn tất. Có thể đo bù riêng từng ngón |
| Thanh chụp ảnh | 0.3.0 (10) · Nhãn bước bị cắt khi thanh công cụ chật | Nút đóng bên trái, lịch sử bên phải. Bốn bước hiện dưới tiêu đề | Dễ đọc tên bước và tìm nút thoát |
| Xem kết quả | 0.3.0 (10) · Số đo và nút thao tác cùng màu xanh | Số đo màu trắng, có nhãn đọc ngang và dài cho VoiceOver. Nút quét bù màu xanh | Dễ tìm móng còn thiếu, phân biệt hai kích thước |

**Đã kiểm tra**

GitHub Actions đã chạy thành công [133 kiểm tra tự động và kiểm tra mã cho iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51169956557). Đã [dựng IPA arm64](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51169991652), kiểm tra phiên bản, mô hình Core ML và đối chiếu mã SHA-256 sau khi tải lại.

Trên [iOS Simulator](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51169956331), đã thử Core ML, mẫu hình chữ nhật 12 × 14 mm, lưu và mở lại lịch sử, xuất CSV và ngăn ghi đè khi lịch sử bị lỗi. Đã xem [ảnh giao diện bản 11](https://github.com/minhdn-del/NailMeasure-iOS/tree/main/docs/0.3.0-11) ở ba trạng thái quét, bốn bước chụp ảnh, màn hình kết quả và cỡ chữ lớn. Tiêu đề và nút đóng hiển thị đầy đủ ở cả bốn bước. Các ảnh và số đo kiểm thử đều dùng dữ liệu mô phỏng.

**Chưa thử trên iPhone thật**

Cần thử cài sau khi ký, nhận đúng từng ngón, lấy nét, thu độ sâu khi lăn, giọng đọc, VoiceOver, rung và thời gian chuyển ngón. Chưa có số đo đối chứng trên người thật để kết luận sai số giảm.

**Giới hạn và cách đối chiếu**

Ứng dụng cần iPhone có LiDAR mặt sau và iOS 17 trở lên. Video được xử lý trên máy và không lưu lại. Kết quả là trung vị của bốn lần đo chính diện ổn định. Ba khung ở mỗi bên dùng để kiểm tra góc lăn. Móng bóng, nhỏ hoặc bị che có thể khó quét.

Chỉ ước tính **ngang thẳng × chiều dài phần móng lộ ra**. Chưa đo ngang theo mặt cong hay chọn size móng giả. Khi so với thước, đo cùng hai điểm và đặt lại tay ít nhất ba lần cho mỗi cách. Có thể nhập số thước từ trang kết quả và xuất CSV trong lịch sử.

**Cài bản thử riêng**

Tải `NailMeasure-0.3.0-11.ipa` vào Tệp trên iPhone. Đây là IPA chưa ký. Mở AltStore Classic, chọn **My Apps → +** rồi chọn IPA khi AltServer đang chạy. Nếu cần giữ số đo cũ, xuất CSV trước khi xóa ứng dụng hoặc đổi tài khoản ký.
