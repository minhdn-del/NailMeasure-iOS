# Kiểm tra iPhone khi phát triển NailMeasure

Dùng các lệnh sau từ thư mục dự án trên nhánh đã đẩy lên GitHub. Máy Windows cần Python 3, Git và GitHub CLI đã đăng nhập. Có thể thay `python` bằng `py`.

## Chọn bài theo phần đang sửa

| Phần cần xem | Lệnh | Nội dung |
|---|---|---|
| Thuật toán Swift và Python | Kiểm tra tự chạy khi đẩy thay đổi liên quan lên `feature/iphone-phase*` | Incredibuild Linux khi đã cấu hình. Xem [Measurement checks](https://github.com/moc-sinh/NailMeasure-iOS/actions/workflows/geometry.yml) |
| Mở app và dữ liệu | `python Tools/simulator_ci.py smoke` | Mẫu đo, Core ML, ghép ảnh và độ sâu mô phỏng, thiếu điểm đo, lưu và mở lại lịch sử, CSV, màn hình chính |
| Khung tay trên ảnh | `python Tools/simulator_ci.py photo` | Bốn khung chụp, màu viền và nút đóng |
| Quét video | `python Tools/simulator_ci.py scan` | Năm trạng thái gồm căn móng, nhận mẫu, đã lưu, xác nhận ngón, thiếu độ sâu. Kiểm tra thêm kết quả và cỡ chữ lớn |
| Giao diện và chọn ngón | `python Tools/simulator_ci.py studio` | Trang chủ, chọn từng móng trên hình hai bàn tay và phản hồi rung |
| Thước và hướng đặt tay | `python Tools/simulator_ci.py ruler` | Ba bài đo, sổ móng, bảng mã tip, lưu, mở lại, hướng hai tay và gợi ý AI bằng tín hiệu chạm mô phỏng |
| Hiệu chuẩn và đối chiếu | `python Tools/simulator_ci.py optics` | Hai bài về hiệu chuẩn, độ mở, khoảng cách mắt, ảnh nghiêng và đối chiếu |
| Bàn giao hoặc thay đổi liên quan nhiều phần | `python Tools/simulator_ci.py full` | Toàn bộ ảnh kiểm tra và tất cả bài thao tác giao diện |

- Bài riêng giúp có phản hồi trong lúc phát triển. Bản bàn giao giữ đủ `full`, Measurement checks với `scope=full` và iPhone build trên cùng mã. Các việc độc lập chạy song song. Kiểm tra mô phỏng không xác nhận độ chính xác của LiDAR trên tay thật.
- Lệnh trả về liên kết GitHub. Trạng thái `queued` hoặc `in_progress` vẫn đang chờ kết quả. Chỉ `success` mới là đạt. Trong trang lượt chạy, bảng **Simulator** tách thời gian khởi động và biên dịch khỏi thời gian từng nhóm. Thời gian xếp hàng tính riêng từ khi gửi đến khi bắt đầu bước đầu tiên trên máy.
- Công cụ tìm trong 30 lượt gần nhất cùng nhánh. Có thể dùng lại lượt đang chạy hoặc đã đạt trên cùng mã, hoặc trên mã trước đó nếu chỉ đổi tài liệu, công cụ gọi CI hay bài kiểm tra công cụ đó. Khi dùng lại cần ghi đúng mã đã chạy. Sau khi thay mã ứng dụng, dữ liệu, Xcode, kịch bản giả lập hoặc bài giao diện trong kho, phải chạy mới. Để đo lại dù mã giống nhau, dùng Run workflow ở [Simulator checks](https://github.com/moc-sinh/NailMeasure-iOS/actions/workflows/simulator.yml).
- Lệnh ưu tiên Apple silicon. Nếu chờ hơn 120 giây, công cụ chỉ chuyển qua Intel sau khi xác nhận lượt chính nó tạo đã hủy trước khi được cấp máy. Tránh tự chạy thêm lượt khi máy đang thực thi. Có thể tăng `--queue-seconds` nếu muốn chờ Apple silicon lâu hơn.

## So sánh cách chạy trên Phase 4

| Hạng mục | Trước | Sau | Lợi ích |
|---|---|---|---|
| Phạm vi | Toàn bộ hoặc thẻ | Toàn bộ hoặc 6 nhóm riêng | Chỉ đợi phần đang sửa trong quá trình phát triển |
| Mở ứng dụng | Ba bài giao diện mở app rồi đóng và mở lại với dữ liệu mẫu | Mở thẳng với đúng dữ liệu mẫu | Bỏ 3 lần khởi động. Giữ thao tác đóng, mở lại để kiểm tra lịch sử |
| Kiểm tra ảnh | Biên dịch công cụ sau khi khởi động ứng dụng | Biên dịch tối ưu song song với ứng dụng | Công cụ sẵn sàng khi cần kiểm tra ảnh |
| Đổi tài liệu | Mã commit mới khiến chạy lại | Đối chiếu tệp đầu vào trước khi chạy | Hạn chế chờ lại sau khi sửa hướng dẫn |
| Theo dõi | Chỉ biết tổng thời gian | Có bảng thời gian từng nhóm ở GitHub | Biết phần nào cần tối ưu tiếp |
