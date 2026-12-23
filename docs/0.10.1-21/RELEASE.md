## 0.10.1 · Bản 21 · Giữ yên để quét móng

Vào **Đo bằng camera → Quét một móng**. Chọn ngón trên hình bàn tay. Úp tay, đặt máy cách móng khoảng 25 cm, đưa móng vào khung nét đứt và giữ yên. Áp dụng cả khi chọn **Quét 10 móng**.

| Hạng mục | Cách dùng 0.10.0 (20) | Thay đổi ở 0.10.1 (21) | Lợi ích cụ thể |
|---|---|---|---|
| Cách quét | Giữ thẳng rồi lăn ngón để đủ 3 mẫu mỗi bên, dù số đo chỉ tính từ mặt trước | Giữ yên cho đủ 4 mẫu chính diện hợp lệ và ổn định | Có thể hoàn tất khi ngón đặt yên trên bàn |
| Căn hai mép | Nhìn vòng tròn chia theo góc | Khung camera có nét đứt hình móng, hai chấm lớn đánh dấu mép đo và hai chấm nhỏ ở đầu và gốc | Phân biệt được hình gợi ý với mốc máy đã tìm thấy |
| Nhận đúng ngón | Cần nhận biết bàn tay và ngón trước khi tìm viền | AI có thể tìm móng khi ảnh thiếu bàn tay. Nếu chưa chắc tên ngón, ảnh dừng để bạn xác nhận hoặc quét lại | Không tự lưu dưới tên ngón chưa xác nhận |
| Khi chưa có kết quả | Có thể phải chờ hoặc thoát sang chế độ ảnh | Hiện khoảng cách LiDAR, số mẫu đạt và lý do bị loại. Có nút **Chụp móng này** để kiểm tra bốn mốc ngay trong lượt | Biết nên đổi khoảng cách, sửa góc hay chụp lại |

**Cách đọc phản hồi**

- Con số cm là khoảng cách ở giữa khung hình. Dấu gạch ngang cho biết máy chưa đọc được khoảng cách. Chỉ báo **0/4 mẫu** có nghĩa chưa có mẫu đạt điều kiện để tính số đo.
- Sau 5 giây nếu vẫn chưa có mẫu, ứng dụng gợi ý chụp ngay. Khi camera đã mở nhưng không gửi được cặp ảnh và độ sâu mới trong 4 giây, ứng dụng báo lỗi và cho thử lại. Không tự tạo số đo theo thời gian.
- Khi đã xác định đúng ngón trong cả 4 mẫu, ứng dụng tự lưu. Nếu được hỏi lại, kiểm tra ngón và các mốc trước khi bấm **Đúng ngón, lưu số đo**. Nút **Chụp móng này** lấy một ảnh kèm độ sâu, cho đặt mốc nếu cần và chỉ lưu khi bạn xác nhận.

**Giới hạn** · Cần iPhone có LiDAR phía sau. Camera màu và AI tìm viền. LiDAR cung cấp độ sâu để quy đổi sang mm. Cả quét tự động và chụp ngay đều cần độ sâu hợp lệ. Số đo là chiều ngang thẳng và chiều dài, chưa tính độ cong. Nhóm phát triển chưa trực tiếp kiểm tra quét, lấy nét, đọc LiDAR, giọng nói hay rung trên iPhone thật. Chưa có số đo đối chứng để kết luận sai số giảm.

**Kiểm tra bản 21**

Các lượt sau dùng cùng [mã nguồn 0354628](https://github.com/moc-sinh/NailMeasure-iOS/commit/035462881ff5b9a16f2ad5abf774e01658beb0ed). Không dùng lại kết quả từ bản 20.

| Kiểm tra | Kết quả | Chờ máy | Thực thi |
|---|---|---:|---:|
| [iPhone build](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51272635606) · macos-26 | 471 kiểm tra Swift, 13 bài Python và gói iPhone đạt | 5 giây | 114 giây |
| [SDK iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51272635843) · macos-26 | Đạt | 6 giây | 62 giây |
| [Thuật toán · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51272635843) · Incredibuild Ubuntu x64 | 471 kiểm tra Swift và 13 bài Python đạt | 589 giây | 27 giây |
| [Simulator · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51272642659) · macos-26 | 7 bài UI, 5 trạng thái quét và các kiểm tra thước đạt | 6 giây | 1.078 giây |

Core ML đề xuất được một móng trên ảnh minh họa Studio ghép độ sâu mô phỏng và yêu cầu xác nhận tên ngón. Đây là kiểm tra đường xử lý ảnh. Phản hồi sau khi cài cho thấy ảnh chụp nhanh có thể thiếu điểm LiDAR và hai mốc ngang có thể nằm trên da. Xem bản kế tiếp để biết thay đổi.

**Tệp bàn giao riêng** · `NailMeasure-0.10.1-21.ipa` cho iPhone từ iOS 17. Đã kiểm tra tệp, kiến trúc ARM64, phiên bản, mô hình Core ML và mã SHA-256. Gói chưa ký, cần ký trước khi cài.

`04e8c6ab18145b361df6e5681eee47a722d239b6a9ee476b7f8e524485209c8d`
