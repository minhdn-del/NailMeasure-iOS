## 0.5.0 · Bản 14 · Khoảng cách mắt và vòm móng trên iPhone

Bản thử Phase 2 chạy trên iPhone từ iOS 17. Ước tính khoảng cách mắt mặc định tắt. Vào **Tùy chọn** để bật, hoặc dùng trực tiếp thước của bản 13. Sau khi căn các ngón và chọn mức vòm chung, nhấn **Đo vòm** hoặc **Đối chứng** tại ngón cần thử.

| Hạng mục | Cách dùng 0.4.0 (13) | Thay đổi ở 0.5.0 (14) | Lợi ích cụ thể |
|---|---|---|---|
| Khoảng cách mắt | Dùng 330 mm cho mọi ngón | Tùy chọn camera trước ước tính khi mặt đủ thẳng và tín hiệu ổn định. Khi thiếu tín hiệu, dùng lại 330 mm | Thấy nguồn khoảng cách đã dùng cho từng ngón, vẫn đo được khi từ chối quyền |
| Vòm móng | Chọn một trong ba mức | Có thể chụp hoặc chọn ảnh đầu móng, phóng ảnh và chỉnh ba mốc. Hệ số từ ảnh thay cả hai hệ số vòm cũ | Thử riêng từng ngón và có thể quay về mức chọn tay |
| Đối chứng | Ghi kết quả ngoài ứng dụng để đối chiếu | Nhập cung thực đo bằng băng mỏng, xem phần dư hoặc thiếu. Khi dùng cảm biến hoặc ảnh, xem thêm kết quả tính theo cách cũ | So sánh hai công thức trên cùng độ mở, không phải căn lại |
| Hồ sơ và CSV | Lưu số đo màn hình và mã mẫu | Đọc được hồ sơ bản 13, ghi thêm nguồn khoảng cách, tỉ lệ vòm, cung đối chứng và chênh lệch | Phân tích theo ngón và thiết bị, không cần lưu ảnh trong hồ sơ |

**Đã kiểm tra**

[GitHub Actions](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51201981037) đã chạy đạt 204 phép kiểm tra Swift và 7 bài kiểm tra Python. Các bài thử gồm lọc tín hiệu mắt không ổn định, số đo quá hạn, đổi góc và tỉ lệ ảnh tổng hợp, bảo toàn hồ sơ bản 13 theo cấu trúc dữ liệu cũ và đọc CSV do Swift xuất.

[Ba bài kiểm thử trên Simulator iOS 26.5](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51201477590) đã đạt. Đã thử đo một tay, căn lặp, sửa ngón, hiển thị khoảng cách 300 mm giả lập, đặt ba điểm trên hình vòm minh họa, chỉnh đỉnh, nhập đối chứng 14 mm, lưu và mở lại hồ sơ. [Ảnh giao diện](https://github.com/minhdn-del/NailMeasure-iOS/tree/feature/iphone-phase2/docs/0.5.0-14) dùng số liệu mô phỏng. Giá trị dư 0,92 mm trong ảnh minh họa chỉ là kết quả của ca kiểm thử.

[IPA arm64](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51201483600) được dựng từ [mã ứng dụng e42c790](https://github.com/minhdn-del/NailMeasure-iOS/commit/e42c790febb78813526a204ab88636324536187a), tải về và kiểm tra phiên bản, quyền camera, dữ liệu cấu hình và SHA-256. Các thay đổi sau đó chỉ liên quan tới công cụ kiểm thử, phân tích và tài liệu.

**Chưa thử trên iPhone thật**

Chưa xác minh kích thước vật lý của thước, Display Zoom, cảm ứng khi giữ ngón trên kính, quyền camera, góc mặt, độ ổn định khi tay che camera, lấy nét đầu móng, chọn ảnh thật, độ sáng, thời gian thao tác và độ vừa khi đeo. [Quy trình đối chứng trên iPhone](https://github.com/minhdn-del/NailMeasure-iOS/blob/feature/iphone-phase2/docs/0.5.0-14/KIEM-THU.md) gồm cách kiểm tra cả khi tắt hoặc từ chối quyền.

**Giới hạn**

Khoảng cách hai đồng tử 62 mm, chiều cao ngón và hình vòm tròn là giả định. Khi ngoài 200–500 mm, ứng dụng dùng giá trị dự phòng thay vì ép vào biên. Vòm tại đầu móng có thể khác vòm tại chỗ rộng nhất. Cách cũ hiển thị trong cùng phiên là số tính lại với 330 mm và mức vòm chọn tay. Bảng size và đệm 0,25 mm vẫn là mẫu. Chưa có dữ liệu thực địa 15–20 người để kết luận sai số giảm, đạt ±0,25–0,35 mm hay đủ điều kiện dùng để chốt đơn. Bản này tập trung iPhone, chưa triển khai Android.

Gói IPA chưa ký, bàn giao riêng. SHA-256 là `bc9095c0d2f7bc117e3bdf67121c661a2d50731a1a4e4a29c448521fb6772d4b`.
