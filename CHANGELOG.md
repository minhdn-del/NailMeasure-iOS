# Theo dõi các bản Đo móng

## [0.2.0 · Bản 7](https://github.com/minhdn-del/NailMeasure-iOS/releases/tag/v0.2.0-beta.2)

Bản này giúp người chụp biết cần đặt tay ở đâu, dịch máy theo hướng nào và còn thiếu ngón nào.

[Xem bốn khung chụp trên giả lập](README.md#đo-theo-hình-hướng-dẫn)

| Hạng mục | 0.1 · Bản 4 | 0.2 · Bản 7 | Lợi ích khi dùng |
|---|---|---|---|
| Căn tay | Dấu cộng ở giữa ảnh | Viền đỏ theo tay trái, tay phải và khung riêng cho ngón cái | Nhìn thấy vị trí cần đặt từng ngón |
| Di chuyển máy | Chủ yếu nhắc gần hoặc xa | Hiện hướng dịch trái, phải, về đầu ngón hoặc cổ tay. Nhắc khi máy nghiêng | Biết nên dịch điện thoại theo hướng nào |
| Nhận biết đã khớp | Tự nhìn và ước lượng | Ô từng móng chuyển xanh, có dấu tích và bộ đếm số ngón khớp | Thấy ngón nào còn lệch |
| Chụp một tay | Bấm nút hoặc hẹn 3 giây | Thêm tự chụp sau khoảng 1,2 giây giữ yên khi đủ điều kiện | Giảm thao tác bấm khi đang căn |
| Thứ tự chụp | Tự chọn tay và nhớ ngón | 4 lượt có hướng dẫn và màn hình đếm số móng đã lưu trên 10 | Biết bước nào cần chụp bổ sung |
| Lưu kết quả | Lưu từng móng | Có thể lưu chung khi app xác định đủ số đo và tên ngón | Giảm số lần bấm lưu |
| Độ chính xác | Chưa kiểm chứng bằng thước trên tay thật | Giữ cách đo ngang thẳng và chiều dài. Chưa đo mặt cong | Chưa có bằng chứng sai số giảm |

**Đã kiểm tra.** [39 kiểm tra tính toán và hướng dẫn](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51126320849) đạt, gồm nhận đúng hướng, phát hiện thiếu ngón, đổi tay và ngắt tự chụp khi tay lệch. [Kiểm tra giao diện trên giả lập](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51133096548) đã chạy Core ML và tính đúng mẫu 12 × 14 mm từ các mốc nhập sẵn. Đã xem cả bốn khung chụp với vị trí ngón mô phỏng. [Gói iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51126654801) được dựng trên GitHub.

**Giao diện trên iOS 26.5.** [Lần kiểm tra bổ sung](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51137628919) xác nhận có đường viền đúng màu ở cả 4 lượt trên giả lập. Chữ “Bước” ở góc trái bị rút gọn khi dựng bằng bộ công cụ mới. Tên ngón và thanh chọn bốn lượt vẫn hiện rõ. Ảnh trong hướng dẫn lấy từ giả lập iOS 18.5. Chưa kiểm tra cách hiển thị trên iPhone thật.

**Cần thử thực tế.** Đối chiếu vị trí các ô với bàn tay, đặc biệt khi chụp riêng ngón cái. So với thước ở cùng vị trí sau 3 lần đặt lại tay. Dấu tích xanh chỉ xác nhận vị trí ước tính của đầu ngón. Nếu máy khó nhận tay, bấm chụp và chỉnh mốc trên ảnh.

## [0.1.0 · Bản 4](https://github.com/minhdn-del/NailMeasure-iOS/releases/tag/v0.1.0-beta.1)

Bản đầu dùng làm mốc so sánh. Đã [dựng IPA và chạy giả lập](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51119956744).

| Hạng mục | Trước bản thử | 0.1 · Bản 4 | Lợi ích khi dùng |
|---|---|---|---|
| Đo kích thước | Chưa có ứng dụng | Đề xuất mép móng từ ảnh và dùng LiDAR ước tính ngang thẳng, dài theo mm | Có số đo để thử đối chiếu |
| Sửa nhận diện | Chưa có | Kéo bốn mốc trực tiếp trên hình phóng to | Có thể sửa khi nhận sai viền |
| Kiểm tra sai số | Chưa có | Nhập số thước, lưu và xuất CSV | Đối chiếu số tự động, số đã chỉnh và số trên thước |

**Giới hạn.** Chưa có số đo đối chứng trên iPhone thật. Ảnh mẫu hình chữ nhật 12 × 14 mm chỉ kiểm tra cách tính và hiển thị.
