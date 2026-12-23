## 0.9.0 · Bản 19 · AI gợi ý độ mở từ hai ngón mẫu

**Thử ngay trên iPhone từ iOS 17**

1. Chọn **Tay trái**, **Tay phải** hoặc **Đo cả hai tay**. Đặt máy nằm phẳng, mặt móng hướng lên. Giữ nhẹ đệm ngón trên hình móng hồng đến khi vòng sáng khép lại.
2. Với **Mẫu 1/2** và **Mẫu 2/2**, nhìn thẳng xuống, tự căn hai mép tại nơi rộng nhất rồi bấm **Xác nhận mẫu**. Chỉ bấm khi vạch đã khớp. Nhấn +/− trước khi đặt ngón sẽ chuyển sang căn tay. Bấm **Đặt lại tâm** để giữ ngón lại.
3. Khi hiện **AI sẵn sàng**, đặt ngón tiếp theo. Nếu có hai mẫu phù hợp, hai vạch tự dịch đến độ mở gợi ý. Khi hiện **AI gợi ý**, hãy nhìn lại hai mép. Nếu đã khớp, bấm tiếp luôn. Nếu chưa khớp, kéo riêng một mép hoặc dùng +/−. Chạm biểu tượng lấp lánh để xem hướng dẫn.
4. Nếu hiện **Căn tay**, hãy tự căn hoặc thử đặt nhẹ lại. Có thể hoàn thành lượt đo dù không đủ mẫu. Tại kết quả, mở từng ngón để so sánh độ mở AI đề xuất với giá trị đã chọn.

| Hạng mục | Cách dùng 0.8.0 (18) | Thay đổi ở 0.9.0 (19) | Lợi ích cụ thể |
|---|---|---|---|
| Đặt ngón | Giữ trên hình móng để lấy tâm, sau đó tự chỉnh độ mở | Lấy hai ngón mẫu rồi dùng AI gợi ý độ mở khi giữ ngón tiếp theo | Nếu hai mép khớp có thể xác nhận luôn |
| Phản hồi | Vòng sáng, khóa tâm và hai ô kéo | Vòng sáng chuyển màu, hai vạch dịch theo gợi ý, nhãn AI đổi trạng thái | Nhìn thấy khi nào cần căn mẫu, khi nào cần kiểm tra gợi ý |
| Điều chỉnh | Từng ngón có độ mở ban đầu theo bảng | AI học từ độ mở đã căn và các lần sửa gợi ý có tín hiệu hợp lệ | Mẫu riêng có thể hỗ trợ các ngón sau |
| Xem lại | Xem độ mở và kết quả quy đổi | Hiện cả gợi ý ban đầu và độ mở đã chọn nếu có | Biết ngón nào đã phải chỉnh |
| Đo lần sau | Bắt đầu lại theo bảng | Có thể bật **Tùy chọn → Nhớ mẫu của tôi** trước khi đo rồi **Lưu hồ sơ** | Có thể có gợi ý ngay từ ngón đầu nếu đã có đủ mẫu phù hợp |

**Dữ liệu cá nhân** · AI chạy trên iPhone và mặc định học riêng trong lượt đo. Khi bật ghi nhớ và lưu hồ sơ, máy giữ tối đa một mẫu cho mỗi ngón gồm ngón, bán kính vùng chạm đã làm tròn và độ mở xác nhận, kèm cấu hình thước. Tắt **Nhớ mẫu của tôi** để xóa mẫu trước khi đổi người. Việc này giữ nguyên hồ sơ đo. Tắt **AI gợi ý độ mở** để dùng thước thủ công. Không dùng AI này trong bài A/B hay khi bổ sung ngón cái cho ảnh chụp thẻ.

**Giới hạn** · [Bán kính vùng chạm của iOS](https://developer.apple.com/documentation/uikit/uitouch/majorradius) là ước lượng vùng da chạm kính. Mô hình [hồi quy k láng giềng gần nhất](https://scikit-learn.org/stable/modules/neighbors.html#nearest-neighbors-regression) do ứng dụng triển khai bằng Swift, dùng tối đa bốn mẫu theo loại ngón, độ mở ban đầu và bán kính tiếp xúc. Giá trị đầu ra là gợi ý độ mở trên kính. Ứng dụng không nhìn thấy hai mép móng qua màn hình và không tự ghi kết quả. Khi không có bán kính phù hợp, máy nghiêng hoặc mẫu khác biệt quá nhiều, ứng dụng không đưa ra gợi ý. Các gợi ý được chấp nhận nguyên trạng không được dùng làm mẫu mới.

**Chưa thử trên iPhone thật** · Chưa xác minh độ ổn định của vùng chạm theo lực nhấn, độ nghiêng ngón, miếng dán, thao tác hai tay, cảm giác rung và mức phù hợp của gợi ý với người thật. Chưa có đối chứng để kết luận giảm sai số hoặc giảm thời gian đo.

**Đã kiểm tra trên [mã 2ac849f](https://github.com/moc-sinh/NailMeasure-iOS/commit/2ac849ff7ec688247767ed755f307210c0458a5c)**

- [Measurement checks · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51257188583) đạt 645 kiểm tra Swift và 13 bài Python. Có thử thay đổi bán kính để kiểm tra đầu ra, từ chối tín hiệu nhiễu, không tự học lại dự đoán, ghi nhận chỉnh sửa, phục hồi mẫu và loại mẫu khác cấu hình thước. Incredibuild chờ 147 giây, chạy 25 giây. Mac kiểm tra SDK iPhone ARM64 chờ 4 giây, chạy 43 giây.
- [Gói iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51257188539) chờ 5 giây, chạy 85 giây. Đã đối chiếu SHA-256, mã phiên bản 0.9.0 (19), iOS 17, kiến trúc ARM64, quyền, tài nguyên và việc loại mẫu cảm ứng mô phỏng khỏi gói. IPA chưa ký, bàn giao riêng. SHA-256 `485a7bbdde07169652c4ee175b08910ead160f0477ebcc8d8c841a853f07947e`.
- [Simulator · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51257196127) chờ 5 giây, chạy 1.056 giây. Đạt 7 bài giao diện. Với bán kính chạm mô phỏng 4,5 mm, hai độ mở mẫu 14,2 và 11,2 mm, ứng dụng gợi ý 11,7 mm cho ngón giữa. Đặt lại tâm trả về 11,5 mm. Sau khi sửa gợi ý thành 11,9 mm và chuyển ngón, quay lại vẫn hiện 11,9 mm.
- Đã kiểm tra ảnh gợi ý 11,7 mm rộng 212 pixel trên màn hình ảo 460 ppi. Công cụ kiểm tra hướng ngón cái ban đầu đọc trúng chữ trắng trên nhãn AI. Sau khi đổi sang trung vị của cả vùng, kiểm tra đúng hai hướng trên ảnh các bản 15, 18, 19 và từ chối ảnh đảo bên. Bản sửa công cụ đọc ảnh không thay đổi ứng dụng hoặc đầu vào CI.

| Xác nhận mẫu thứ hai | AI gợi ý cho ngón giữa |
|---|---|
| ![Mẫu thứ hai trên Simulator](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/touch-fit-090/docs/0.9.0-19/sizer-learn.png) | ![AI gợi ý trên Simulator](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/touch-fit-090/docs/0.9.0-19/sizer-prediction.png) |
