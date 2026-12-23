## 0.15.0 · Bản 27 · Đo kết hợp, máy tự dò mép vòm trên ảnh

**Trạng thái** · Đã dựng trên CI từ `c30c039` bằng Xcode 26.6 và có IPA chưa ký. Measurement checks, Simulator full và gói iPhone đều đạt trên cùng mã đó. Chưa thử trên iPhone thật. Phần dò mép mới được kiểm trên ảnh vẽ, chưa có ảnh móng thật.

**Lỗi đã biết của IPA bản 27** · Tìm thấy sau khi bàn giao, sửa ở bản 28. Lượt chụp vòm tự mở lại sau mỗi lần **Đo lại**. Đường mép bàn hoặc bóng đổ phía sau ngón có thể kéo lệch đường dò: trên ảnh vẽ, cung thiếu 2,6 đến 4,0 % hoặc thừa tới 17,8 %, không báo. Ảnh thấy cả mặt móng làm đường dò bám viền sau, cung thừa 3 % trở lên, không báo. Trên iPhone màn 4,7 inch, nút **Đường xanh lệch? Tự đặt mốc 3** nằm dưới mép màn hình. Khi dùng bản 27, hãy so đường xanh với mép trước của móng trước khi áp dụng.

**Cách dùng** · Trang chủ có thêm **Đo kết hợp**. Đo bề ngang mười ngón trên kính như cũ. Xong ngón cuối, app tự chuyển sang chụp vòm từng ngón: đặt tay lên mép bàn, đầu ngón hướng vào camera sau, dựng máy thẳng đứng và giữ yên để máy tự chụp. Trên ảnh, chạm **hai mép móng**, chỗ móng gặp da. Máy tự vẽ đường xanh theo mép trên. Đường xanh trùng mép thì bấm **Áp dụng cho ngón này**, app sang ngón kế. Đầu trang ghi **Vòm · 2/10**.

| Trang chủ | Lượt chụp vòm nối tiếp | Đường dò mép |
|---|---|---|
| ![Trang chủ có Đo kết hợp](sizer-home.png) | ![Vòm 1/10](sizer-combined.png) | ![Đường xanh bám mép móng vẽ](sizer-trace.png) |

*Ảnh Simulator của bản 27. Đầu ngón ở ảnh thứ ba là hình vẽ dùng cho bài thử, không phải ảnh móng thật.*

**Khi đường xanh lệch** · Kéo mốc 1, mốc 2 về đúng chỗ móng gặp da. Vẫn lệch thì bấm **Đường xanh lệch? Tự đặt mốc 3** để dùng cách ba mốc của bản 26. Ảnh không đủ rõ thì app nói lý do và mời tự đặt mốc 3.

**Khi không muốn chụp một ngón** · Bấm **Bỏ qua ngón này**. Ngón đó giữ hình vòm đã chọn cho bàn tay. Hồ sơ đang đo nào cũng có nút **Chụp vòm N móng · máy tự dò mép** để chụp nốt.

### So với 0.14.0 (26)

| Hạng mục | Cách dùng 0.14.0 (26) | Thay đổi ở 0.15.0 (27) | Lợi ích cụ thể |
|---|---|---|---|
| Lựa chọn đo ở trang chủ | Đo trên kính, và **Đo bằng camera** cần LiDAR | Thêm **Đo kết hợp**: kính cho bề ngang, ảnh cho vòm của từng móng, nối liền một lượt | Mọi iPhone chạy iOS 17 đều dùng được. Vòm của từng móng được đo, không chọn bằng mắt |
| Chụp vòm nhiều ngón | Mở từng ngón trong hồ sơ, bấm **Đo vòm**, **Chụp đầu móng**, đặt ba mốc, áp dụng, rồi quay lại mở ngón kế | Một lượt nối tiếp. Từ ngón thứ hai camera mở ngay | Mười ngón: khoảng 70 lần chạm còn 31, không tính kéo mốc |
| Số mốc trên ảnh | Ba: hai mép và mép trên | Hai mép. Mép trên do máy dò | Bớt mốc khó đặt nhất |
| Cách tính cung từ ảnh | Vòng tròn qua ba mốc | Đo độ dài đường mép dò được giữa hai mốc rồi chia cho khoảng cách hai đầu. 64 tia dò, đường làm trơn qua các điểm tìm được | Không giả định móng tròn. Trên ảnh vẽ: móng vuông hơn bị cách cũ đọc thiếu 2,0 %, móng nhọn hơn bị đọc thừa 2,1 %, cách mới lệch dưới 0,1 % |
| Hai mốc đầu đặt lệch 2 % bề ngang | Số cung lệch khoảng ±2 % | Lệch −0,65 % đến +1,2 % | Trên ảnh vẽ, cùng một lần trượt tay tốn khoảng một nửa |
| Ảnh mờ, nhiễu, sáng lệch | Người dùng tự căn mốc | Trên ảnh vẽ, đường dò lệch khoảng 0,13 % | Không phụ thuộc mắt nhìn điểm cao nhất |
| Ảnh không đủ rõ | Không có kiểm tra | App từ chối dò, nêu lý do và mời tự đặt mốc 3 | Không đưa ra số từ một đường dò sai |
| Ngón cái gần như phẳng | Áp dụng ngay, không hỏi lại | Hỏi lại như các ngón khác khi vòm thấp hơn nửa hình **Phẳng** | Ba mốc đặt nhầm trên ngón cái không lọt qua |
| Sau cảnh báo vòm khác thường | Kéo mốc về vùng bình thường, nút vẫn ghi **Vẫn áp dụng** | Nút trở lại **Áp dụng cho ngón này** | Chữ trên nút đúng với tình trạng |
| Máy nghiêng quanh 15° khi chụp vòm | Tự chụp dừng rồi chạy lại liên tục | Quá 15° thì dừng, về tới 13° mới chạy lại | Thanh tự chụp không giật |
| Lời nhắc bằng giọng nói | Chỉ có ở màn quét LiDAR | Màn chụp vòm cũng đọc lời nhắc, có nút loa ở cùng chỗ | Giữ tay và máy mà không cần nhìn màn hình |
| Mở lại lượt đo dở | Ngón đầu tiên không được AI mở sẵn thước | Có gợi ý ngay từ ngón đầu | Sửa lỗi của bản 26 mà bộ Simulator bắt được |
| Hàng nút mốc trên máy rộng 375 điểm | Tràn khoảng 11 điểm | Vừa màn hình | Dùng được trên iPhone SE và mini |

### Vì sao đổi

Sau bản 26, phần sai lớn nhất còn lại của cách đo trên kính là vòm. Ba hình vòm cách nhau 5 đến 6 % độ dài cung. Chọn đúng hình vẫn còn lệch tới 3,3 %, chọn nhầm một hình thì lệch 0,6 đến 0,7 mm trên móng 12 mm, tức gần một cỡ tip. Ảnh chụp ngang đầu ngón đo được vòm của chính móng đó, nhưng ở bản 26 phải mở từng ngón và đặt ba mốc, nên ít ai chụp đủ mười ngón.

Bản 27 làm hai việc. Một là nối phần đo kính và phần chụp vòm thành một lượt. Hai là để máy dò mép trên của móng, người dùng chỉ đánh dấu hai chỗ móng gặp da và xem đường xanh có trùng mép không.

Các hướng khác đã cân nhắc và chưa làm: quét bằng camera trước có cảm biến độ sâu, và dùng một móng đã đo trên kính làm thước cho ảnh cả bàn tay. Cả hai chưa có số liệu công bố về sai số cỡ milimét trên vật nhỏ, và không kiểm chứng được nếu thiếu iPhone thật.

### Giới hạn

- Phần dò mép mới được kiểm trên **ảnh vẽ**. Chưa có ảnh móng thật nào và chưa có số đo đối chứng, nên chưa kết luận được sai số trên móng thật giảm bao nhiêu.
- Bóng đổ sát ngón, nền có họa tiết hoặc nền gần màu da có thể làm đường dò lệch. Người dùng cần so đường xanh với mép móng trước khi áp dụng.
- Hai mốc vẫn do người đặt. Chỗ móng gặp da đặt lệch thì số cung lệch theo.
- **Đo kết hợp** lâu hơn đo riêng trên kính vì thêm mười ảnh.
- Hồ sơ lưu vòm dò được dưới dạng tỉ lệ vòm của vòng tròn có cùng độ dài cung, cùng trường với bản 26, nên bản cũ vẫn đọc được.
- Thẻ **Nghiêng** và giọng nói không thử được trên Simulator.
- Còn hai bộ đọc cảm biến chuyển động chạy cùng lúc ở màn chụp vòm. Chưa gộp.

### Kiểm tra bản 27

| Kiểm tra | Kết quả |
|---|---|
| Thuật toán Swift, chạy bằng Swift 6.2 trên Linux, ngoài CI | 778 kiểm tra đạt. Bản 26 có 729 |
| Measurement checks trên CI, gồm kiểm kiểu bằng SDK iPhone | [Đạt](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51431553096) tại `c30c039` |
| Simulator full | [Đạt](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51431557081) tại `c30c039`: 10 bài thao tác giao diện, các ảnh kiểm tra và bước đo khoảng cách hai vạch trên ảnh |
| Gói iPhone | [Đạt](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51431560839) tại `c30c039`. `NailMeasure-0.15.0-27.ipa`, 12.589.812 byte, ARM64, iOS 17+, chưa ký, SHA-256 `b3f9566344723e70a553d7e9b55f53b3d26ccae54890afac9f0a456aaf9393b0` |
| iPhone thật | **Chưa thử** |

Bản 26 tại `9c5a3f4`: Measurement checks và gói iPhone đạt, [Simulator full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51390295071) hỏng một bài, `testPauseAndResume`. Lỗi đó là dòng "Mở lại lượt đo dở" ở bảng trên.

### Thử nhanh trên iPhone

1. Trang chủ, bấm **Đo kết hợp**. Đo mười ngón trên kính.
2. Màn chụp vòm phải tự mở với **Vòm · 1/10**. Bấm **Chụp đầu móng**, để nền trơn khác màu ngón sau đầu ngón.
3. Nghiêng máy quá 15°: thanh tự chụp dừng, máy đọc **Dựng máy thẳng đứng**. Dựng lại: tự chụp.
4. Chạm hai mép móng. Đường xanh phải bám mép trên. Chụp lại màn hình này nếu đường xanh lệch, kèm ảnh gốc.
5. Bấm **Áp dụng cho ngón này**: camera của ngón kế mở ngay.
6. Thử **Đường xanh lệch? Tự đặt mốc 3**, rồi **Để máy dò lại mép móng**.
7. Bấm **Bỏ qua ngón này** ở một ngón, đóng lượt chụp. Hồ sơ phải còn nút **Chụp vòm N móng**.
8. So cung của vài ngón với thước dây hoặc tip thật, ghi vào **Đối chứng**.
