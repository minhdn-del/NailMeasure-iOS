## 0.4.0 · Bản 13 · Đo trên màn hình

Bản thử Phase 1 cho iPhone chạy iOS 17 trở lên. Chọn một hoặc cả hai tay, đặt máy phẳng, đưa đệm ngón từ cạnh trên vào vùng tối và chỉnh hai vạch theo mép móng. Ở ngón cái, nút ba chấm có thêm cách đặt ngang. Chạm **Lưu hồ sơ** để giữ kết quả.

| Hạng mục | Cách dùng 0.3.0 (11) | Thay đổi ở 0.4.0 (13) | Lợi ích cụ thể |
|---|---|---|---|
| Đo móng | Đưa ngón vào khung camera LiDAR và lăn hai bên | Đặt ngón lên kính, chỉnh độ mở từng 0,1 mm, có thể dịch cả hai vạch | Đo trực tiếp trên iPhone thiếu LiDAR, không cần cấp quyền camera cho luồng mới |
| Tỉ lệ | Dựa vào thông tin độ sâu khi quét | Tra mật độ điểm ảnh theo mã máy, có thước 10 và 50 mm, lưu hiệu chỉnh từng cấu hình | Có thể đối chiếu thước độc lập khi đổi Display Zoom |
| Độ cong và size | Xem bề ngang thẳng và chiều dài | Chọn một trong ba vòm, sửa riêng từng ngón, xem cung ước tính và cảnh báo khi một nấc 0,1 mm có thể đổi mã | Phân biệt số đọc trên kính với gợi ý chọn móng úp |
| Kiểm tra thao tác | Quét lại để so các lần lưu | Thử ba lượt ẩn số trên ngón cái, trỏ, út với tâm cố định hoặc dịch được | Xem độ dao động, nhận biết lượt bỏ qua trước khi đánh giá độ chính xác |
| Hồ sơ | Lịch sử camera và CSV | Lưu riêng từng phiên đo màn hình, đo lại từng ngón, sao chép hoặc xuất CSV | Giữ nguyên lịch sử cũ và các lần căn trước khi sửa |

**Đã kiểm tra**

Trên [mã nguồn 6061812](https://github.com/minhdn-del/NailMeasure-iOS/commit/606181296ff8969a72496035d5bd7ecd0bbbc153), GitHub Actions đã chạy đạt [177 phép kiểm tra Swift, bài kiểm tra CSV và kiểm tra mã cho iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51193406785). [Gói IPA arm64](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51193401780) đã được tải về, kiểm tra phiên bản, hai bảng JSON và mã SHA-256.

[Hai bài kiểm thử giao diện trên iOS Simulator](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51193394884) đạt. Đã thử mở thước, chạm vùng đặt ngón, căn lặp 9 lượt theo cách A, đo một tay, chọn vòm, sửa ngón cái, lưu, về trang chính và mở lại số đo 14,4 mm. Các bài thử camera bằng dữ liệu mẫu vẫn đạt. Trong [ảnh mô phỏng](https://github.com/minhdn-del/NailMeasure-iOS/tree/feature/screen-sizer-040/docs/0.4.0-13), năm đoạn thước 10 mm đều dài 181 pixel ở cấu hình giả lập 460 ppi. Thời gian và số đo trên ảnh do phần mềm tạo ra.

SHA-256 của IPA cuối cùng là `b1fd6123a1c68c39f8e2078b2da8515f69549b3bd7640dff7a2c9badae4dc465`.

**Chưa thử trên iPhone thật**

Chưa xác minh cài đặt sau khi ký, thước vật lý, Display Zoom, cỡ chữ, giữ hai ngón trên kính, thao tác với ngón cái, rung, cảnh báo nghiêng, khôi phục độ sáng, thời gian mỗi tay và độ vừa của móng úp. Cần thử trên máy thật theo [hướng dẫn](https://github.com/minhdn-del/NailMeasure-iOS/blob/feature/screen-sizer-040/docs/0.4.0-13/KIEM-THU.md).

**Giới hạn**

Thước tra 41 mã iPhone, một số đời cũ không chạy được iOS 17. Máy chưa nhận diện cần thước thật để hiệu chuẩn. Mức chỉnh 0,1 mm là bước điều khiển. Khoảng cách mắt 330 mm, chiều cao ngón và hệ số vòm là giả định thử nghiệm. Bảng mẫu lấy mã 0 là 17 mm, mã 9 là 8 mm, cộng 0,25 mm khi chọn mã. Chưa dùng thay bảng phom của shop. Không có dữ liệu đối chứng để kết luận sai số giảm hay đạt ±0,25–0,35 mm. Chưa triển khai Android, đo mắt bằng camera hoặc quét mặt cắt.

Gói thử được bàn giao riêng, chưa ký. Mục camera và LiDAR vẫn dùng cách đo của bản 11.
