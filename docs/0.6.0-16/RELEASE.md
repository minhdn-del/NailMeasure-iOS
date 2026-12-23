## 0.6.0 · Bản 16 · Chụp bốn ngón với thẻ và thử màu

Phase 3 thử nghiệm cho iPhone từ iOS 17. Tại màn hình chính, chọn **Chụp 4 ngón với thẻ**, chọn tay rồi chụp hoặc chọn ảnh. Dùng thẻ trống [ID-1 cỡ 85,60 × 53,98 mm](https://www.iso.org/standard/31432.html). Đặt thẻ nằm ngang phía trên các đầu ngón, kê ngang tầm mặt móng. Tránh thẻ có thông tin cá nhân.

| Hạng mục | Cách dùng 0.5.1 (15) | Thay đổi ở 0.6.0 (16) | Lợi ích cụ thể |
|---|---|---|---|
| Căn bốn ngón | Đặt từng ngón lên màn hình | Chụp bốn ngón từ trỏ tới út cùng thẻ chuẩn hoặc dùng ảnh có sẵn | Một ảnh cho bốn móng, vẫn có thể dùng cách đo trên kính |
| Thước chuẩn | Hai vạch trên kính theo mật độ màn hình | Kiểm tra bốn góc thẻ ID-1 rồi xác nhận hai mép mỗi móng | Chế độ ảnh hoạt động trên iPhone không có LiDAR |
| Chỉnh mốc | Dịch cặp vạch trên kính | Kéo mốc trên ảnh với kính lúp, dịch từng điểm hoặc đặt lại bằng tay | Sửa được gợi ý sai và bổ sung móng bị bỏ sót |
| Thử màu | Chưa có | Xem năm màu trên ảnh tĩnh, chỉnh độ đậm và chiều dài vùng tô, chọn Mộc để so | Thử nhiều màu trên cùng bàn tay, giữ nguyên số đo |
| Ngón cái | Căn trên kính trong lượt đo từng tay | Bổ sung ngón cái trên kính sau khi chụp bốn ngón | Có thể hoàn thành cả bàn tay và kiểm tra mã bộ theo bảng mẫu |
| Hồ sơ | Lưu lượt đo trên kính | Có lịch sử riêng trong mục chụp với thẻ. Sao chép hoặc chia sẻ phần chữ | Lưu kết quả và tên màu mà không phải gửi ảnh bàn tay hay thẻ |

**Ảnh từ Simulator**

| Kiểm tra thẻ | Căn mép | Thử màu | Kết quả |
|---|---|---|---|
| ![Bốn góc](https://github.com/minhdn-del/NailMeasure-iOS/raw/refs/heads/feature/iphone-phase3/docs/0.6.0-16/sizer-card-corners.png) | ![Viền móng](https://github.com/minhdn-del/NailMeasure-iOS/raw/refs/heads/feature/iphone-phase3/docs/0.6.0-16/sizer-card-edges.png) | ![Màu trên ảnh](https://github.com/minhdn-del/NailMeasure-iOS/raw/refs/heads/feature/iphone-phase3/docs/0.6.0-16/sizer-card-color.png) | ![Bảng năm ngón](https://github.com/minhdn-del/NailMeasure-iOS/raw/refs/heads/feature/iphone-phase3/docs/0.6.0-16/sizer-card-five.png) |

**Đã kiểm tra**

[Kiểm tra phép đo và dữ liệu](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51220891772) gồm 430 kiểm tra Swift, 8 bài Python và kiểm tra kiểu dữ liệu khi biên dịch cho iPhone ARM64. Các phép thử gồm hình học thẻ, sai tỉ lệ, thiếu hoặc trùng mốc, thứ tự ngón của cả hai tay, tính cung, thêm ngón cái và lưu hồ sơ riêng.

[Thử giao diện](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51221144311) • Cả 5 bài đều qua trên iOS Simulator 26.5. Đã kiểm tra nhập ảnh, xoay ảnh, từ chối dữ liệu hỏng và phát hiện đủ bốn góc trên thẻ tổng hợp. Bài thử giao diện dùng ảnh bàn tay minh họa và mốc mô phỏng, có xóa và đặt lại các góc thẻ cùng hai mép ngón út, thử màu đỏ rượu, đo thêm ngón cái, lưu và mở lại. Bốn số đo ban đầu giữ nguyên sau khi thêm ngón cái. Kiểm tra ảnh gốc cho thấy độ mở của thước trên kính vẫn là 199 pixel ở 11 mm dọc và 253 pixel ở 14 mm ngang cho cả hai tay tại mật độ 460 ppi mô phỏng.

[Bản dựng iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51220885460) từ [mã ứng dụng b7657d4](https://github.com/minhdn-del/NailMeasure-iOS/commit/b7657d403032e1246a9097060fad6af68c8d9079). Đã kiểm tra phiên bản, nền tảng, quyền, tài nguyên, loại trừ mẫu Simulator và đối chiếu SHA-256. IPA chưa ký, bàn giao riêng. SHA-256 là `d2c427f21e34bfd70dcfca98aaffc9e856c312948cf952c08f182efb8c64c2bd`.

**Chưa thử trên iPhone thật**

Chưa kiểm tra quyền camera, độ nét khi cầm máy một tay, độ ổn định của nhận diện trên ảnh tay thật, màu sơn theo ánh sáng, cỡ chữ lớn hoặc độ vừa của móng thật. Xem [hướng dẫn thử và bảng ghi đối chứng](https://github.com/minhdn-del/NailMeasure-iOS/blob/feature/iphone-phase3/docs/0.6.0-16/KIEM-THU.md).

**Giới hạn**

Bản iPhone dùng Apple Vision và mô hình NailMask Core ML có sẵn. Chưa tích hợp MediaPipe hay YOLOv8. Mốc tự động chỉ là gợi ý. Người đo cần xác nhận đúng cỡ thẻ, góc thẻ, tên ngón và từng mép móng. Mặt thẻ thấp hơn mặt móng, góc chụp xiên hoặc ngón bị lăn đều có thể làm lệch kết quả. Cung theo mức vòm chung và mã theo bảng mẫu. Chưa có dữ liệu đối chứng trên tay thật để kết luận sai số giảm.

Thử màu dùng ảnh tĩnh. Khi thiếu viền, ứng dụng dùng hình bo tròn. Phần chia sẻ là văn bản, không tự gửi đơn vào shop. Cách đo trên kính và các hồ sơ cũ vẫn được giữ lại.
