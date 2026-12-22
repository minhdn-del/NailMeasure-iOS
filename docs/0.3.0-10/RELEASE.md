## 0.3.0 · Bản 10 · Quét video từng móng

Chọn **Quét một móng** để thử trước. Đặt tay trên nền mờ, đủ sáng. Giữ máy cách tay khoảng 25–35 cm. Đưa móng vào giữa vòng, giữ yên rồi lăn nhẹ sang hai bên theo mũi tên. Khi có dấu tích, số đo đã được lưu trên iPhone.

| Hạng mục | 0.2.0 · Bản 7 | 0.3.0 · Bản 10 | Lợi ích khi dùng |
|---|---|---|---|
| Bắt đầu | Căn bốn ngón theo hình rồi chụp riêng ngón cái | Chọn quét một móng hoặc cả 10 móng. Vẫn có **Đo bằng ảnh** | Có thể thử một ngón hoặc dùng lại cách đo quen thuộc |
| Căn máy | Theo viền bàn tay và khoảng cách trên màn hình | Nhìn dấu ngắm và một lời nhắc. Mũi tên thẳng chỉ hướng dịch máy, mũi tên cong chỉ hướng lăn | Biết nên dịch máy hay lăn tay. Có thể bật giọng Việt |
| Kiểm tra | Dấu tích cho biết đầu ngón khớp khung | Vòng sáng theo dữ liệu chính diện và hai bên. Dấu tích và rung chỉ xuất hiện sau khi lưu | Phân biệt lúc đang căn với lúc đã xong |
| Lấy số đo | Kiểm tra và chỉnh mốc trên từng ảnh | Lấy trung vị từ bốn khung chính diện ổn định. Kiểm tra thêm ba khung ở mỗi bên | Không phải tự đặt mốc trong lúc quét |
| Chuyển ngón | Xác nhận rồi chuyển bước chụp | Tự chuyển ngón sau khi lưu. Có thể bỏ qua và quét bù ở trang kết quả | Giữ lại các móng đã đo khi một ngón khó nhận |
| Đối chiếu | Nhập số thước lúc chỉnh ảnh | Chạm số đo để nhập số thước. Vào lịch sử để xuất CSV | Có thể so từng lần quét với cùng một phép đo thẳng |

**Đã kiểm tra**

Đạt [133 kiểm tra dữ liệu mô phỏng và kiểm tra mã cho iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51168108322). Đã [dựng IPA arm64](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51168123571), kiểm tra phiên bản, mô hình Core ML và mã SHA-256 sau khi tải lại. [iOS Simulator](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51168108190) đã chạy mẫu 12 × 14 mm, ba trạng thái vòng quét, bốn khung ảnh, cỡ chữ lớn, lưu và đọc lịch sử, bảo vệ lịch sử lỗi và xuất CSV. Khi xem lại ảnh chụp màn hình, phát hiện nhãn bước bị cắt ở chế độ ảnh.

**Chưa thử trên iPhone thật**

Cần thử nhận đúng từng ngón, lấy nét, độ sâu khi lăn, giọng đọc, rung, tốc độ chuyển ngón và cài đặt sau khi ký. Cần đo cùng vị trí bằng thước và đặt tay lại ít nhất ba lần mỗi cách để đối chiếu.

**Giới hạn**

Cần iPhone có LiDAR mặt sau và iOS 17 trở lên. Ứng dụng xử lý video trên máy, không lưu video. Hai số đo là chiều ngang thẳng và chiều dài phần móng lộ ra. Góc lăn được ước tính từ độ sâu cục bộ. Móng nhỏ, bóng hoặc bị che có thể khó quét. Chưa đo ngang theo mặt cong, chưa xác định size móng giả và chưa có dữ liệu đối chứng để kết luận sai số giảm.

**Cài bản thử**

IPA chưa ký. Lưu vào Tệp trên iPhone rồi dùng AltStore Classic khi AltServer đang chạy. Có thể dùng phương thức ký cá nhân đang dùng cho bản 7. Bản 10 được bàn giao riêng.
