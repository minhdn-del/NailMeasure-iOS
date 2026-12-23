## 0.8.0 · Bản 18 · Căn từng mép móng trên màn hình

Chọn **Tay trái**, **Tay phải** hoặc **Đo cả hai tay**. Đặt iPhone nằm phẳng, mặt móng hướng lên. Giữ nhẹ đệm ngón trên hình móng hồng khoảng 0,38 giây. Khi hiện ổ khóa, nhìn thẳng xuống rồi dùng tay kia kéo hai ô **Mép trái** và **Mép phải** cho sát phần rộng nhất của móng. Bấm nút xanh để ghi nhận. Nếu cần đặt lại ngón, chạm **Đặt lại tâm**.

| Hạng mục | Cách dùng 0.7.0 (17) | Thay đổi ở 0.8.0 (18) | Lợi ích cụ thể |
|---|---|---|---|
| Đặt ngón | Tự dịch ngón hoặc dịch cả hai vạch bằng mũi tên | Giữ yên trên hình móng để lấy tâm theo điểm chạm, giữ nguyên độ mở | Bớt thao tác dịch cả cặp vạch khi đặt hơi lệch |
| Căn mép | Thanh trượt hoặc nút +/− làm hai vạch cùng di chuyển | Kéo từng ô để dịch riêng một vạch theo bước 0,1 mm | Giữ nguyên mép đã căn khi chỉnh bên kia |
| Phản hồi | Hình ngón mờ và vạch tĩnh | Móng hồng, vòng sáng khi giữ, rung nhẹ khi căn tâm, vạch đang chỉnh sáng hơn | Biết khi nào đã lấy tâm và đang dịch mép nào |
| Ngón cái đặt ngang | Dùng nút dịch cặp vạch lên xuống | Kéo riêng ô **Mép trên** và **Mép dưới** ở phía đối diện ngón | Có thể chỉnh bên xa mà không che móng |

**Giới hạn** · Cần iOS 17 trở lên. Không cần mở camera để căn tâm. [Vùng tiếp xúc do iPhone báo](https://developer.apple.com/documentation/uikit/uitouch/majorradius) chỉ phản ánh chỗ da chạm kính. Tâm này có thể lệch so với móng. Không dùng diện tích tiếp xúc để suy ra bề ngang. Ổ khóa báo đã giữ tâm, người dùng vẫn cần kiểm tra hai mép. Bước 0,1 mm là mức điều chỉnh, chưa có số đo đối chứng để kết luận sai số giảm.

**Trên iPhone thật** · Chưa kiểm tra thao tác vừa giữ ngón vừa kéo bằng tay kia, độ rung, độ lệch do góc nhìn và độ khớp với thước thật. Khi bật Giảm chuyển động, vòng giữ hiển thị tĩnh và các ô kéo không phóng lớn. Hai chế độ thử độ lặp A/B giữ cách căn cũ.

**Đã kiểm tra trên [mã e4fef0e](https://github.com/moc-sinh/NailMeasure-iOS/commit/e4fef0ec296ee261c93a60c15a1f55e52025cd79)**

- [Measurement checks · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51253047403) đạt 623 kiểm tra Swift và 13 bài Python. Đã thử lấy tâm từ ba hướng, bỏ qua chạm ngoài vùng đặt ngón, giữ vạch đối diện khi chạm giới hạn và kiểm tra mã với SDK iPhone ARM64. Incredibuild chờ 127 giây, chạy 12 giây. Máy Mac kiểm tra SDK chờ 4 giây, chạy 45 giây.
- [Gói iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51253047440) chờ 6 giây, chạy 144 giây. Đã kiểm tra phiên bản 0.8.0 (18), ARM64, iOS 17, tài nguyên, quyền, loại trừ dữ liệu mô phỏng và đối chiếu SHA-256. IPA bàn giao riêng, cần ký trước khi cài. SHA-256 `eeeb588e8d381240994badf9bc922dc5ce70de8a8ab8f6e800e825f10dfbdb32`.
- [Simulator · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51253054277) chờ 4 giây, chạy 962 giây. Cả 6 bài giao diện đều đạt. Đã đối chiếu ảnh thước 50 mm, ngón trỏ 11 mm và ngón cái hai bên 14 mm. Khi lấy tâm, cả hai vạch dịch 49 pixel và độ mở giữ ở 11,0 mm. Kéo ô trái đến 10,0 mm thì vạch trái dịch 18 pixel, vạch phải đứng yên. Đây là kết quả hiển thị trên Simulator.

| Đặt ngón | Đã lấy tâm | Kéo riêng mép trái |
|---|---|---|
| ![Trước khi căn](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/screen-fit-080/docs/0.8.0-18/sizer-ruler.png) | ![Tâm theo điểm chạm](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/screen-fit-080/docs/0.8.0-18/sizer-centered.png) | ![Đã chỉnh một vạch](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/screen-fit-080/docs/0.8.0-18/sizer-adjusted.png) |
