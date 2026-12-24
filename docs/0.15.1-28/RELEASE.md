## 0.15.1 · Bản 28 · Bộ dò mép không còn bám nhầm mép bàn, bóng đổ và viền sau của móng

**Trạng thái** · Đã dựng trên CI bằng Xcode 26.6 và có IPA chưa ký. Measurement checks và Simulator full đạt tại `24269e9`. Gói iPhone dựng từ `e1310f3`, chỉ khác `24269e9` ở tệp ghi chú (`CHANGELOG.md`, `README.md`, `docs/`). Chưa thử trên iPhone thật. Bộ dò mép mới được kiểm trên ảnh vẽ, chưa có ảnh móng thật.

**Vì sao có bản này** · Sau khi bản 27 có IPA, phần mới được soát mã độc lập và thử trên các ảnh vẽ khó hơn. Kết quả: bốn lỗi thật và ba tình huống mà bộ dò mép cho số sai mà không báo. Bản 28 sửa tất cả những gì sửa được tại chỗ, và ghi rõ phần còn lại.

**Cách dùng** · Không đổi so với bản 27: **Đo kết hợp**, chạm hai mép móng, xem đường xanh, **Áp dụng cho ngón này**. Hai điểm mới cần biết:

- Khi chụp, **hạ ống kính ngang đầu ngón hoặc thấp hơn một chút**, đến khi không còn thấy mặt móng. Nhìn từ dưới lên một chút vẫn đúng. Nhìn chếch xuống thì sai.
- App có thêm lời từ chối **Ảnh có hai đường mép**. Nghĩa là ảnh thấy cả mặt móng. Chụp lại thấp hơn, hoặc bấm **Đường xanh lệch? Tự đặt mốc 3** và đặt mốc 3 lên mép trước của móng.

| Mép bàn phía sau ngón | Ảnh thấy mặt móng |
|---|---|
| ![Đường xanh bám mép móng, không bám mép bàn](sizer-trace.png) | ![App từ chối ảnh có hai đường mép](sizer-double.png) |

*Ảnh Simulator của bản 28. Đầu ngón là hình vẽ dùng cho bài thử, không phải ảnh móng thật.*

### So với 0.15.0 (27)

| Hạng mục | Cách dùng 0.15.0 (27) | Thay đổi ở 0.15.1 (28) | Lợi ích cụ thể |
|---|---|---|---|
| Cách máy tìm mép móng | Trên mỗi tia dò, lấy chỗ đổi màu đầu tiên tính từ nền vào | Ghi lại mọi chỗ đổi màu trên từng tia, rồi chọn đường ít gãy nhất và kết thúc ở hai mốc | Thứ nằm phía sau ngón không còn thay chỗ mép móng |
| Mép bàn phía sau ngón, sát trên hai mốc | Trên ảnh vẽ: cung thiếu 3,1 đến 4,0 %, không báo | Lệch dưới 0,2 % | Chụp trên bàn không cần che nền |
| Mép bàn ngang đỉnh móng | Trên ảnh vẽ: cung thừa tới 17,8 %, không báo | Lệch 0,1 % | Bỏ được sai số lớn nhất tìm thấy |
| Đường ngang phía sau, cao hơn đỉnh móng | Từ chối, phải tự đặt mốc 3 | Dò được, lệch 0,02 % | Ít lần phải đặt tay hơn |
| Bóng ngón đổ lên nền sáng | Cung thiếu 2,6 % không báo, hoặc từ chối | Lệch dưới 0,4 %, hoặc từ chối | Không còn số sai lặng lẽ |
| Mặt bàn cùng màu da | Cung thiếu 1,5 đến 2,9 %, không báo | Từ chối: đường dò lõm vào trong, điều mép móng không bao giờ làm | Sai thì nói, không đưa số |
| Ảnh thấy cả mặt móng, móng khác màu da | Đường xanh bám viền sau của móng. Soát độc lập đo được thừa 3 đến 26 % tùy mặt móng lộ nhiều hay ít, không báo | Từ chối với lời **Ảnh có hai đường mép** | Lỗi chụp phổ biến nhất được gọi đúng tên |
| Lời hướng dẫn khi chụp | Ống kính ngang tầm đầu ngón | Hạ ống kính ngang đầu ngón hoặc thấp hơn một chút, đến khi không thấy mặt móng | Đúng điều kiện hình học của phép đo |
| Lượt chụp vòm sau khi **Đo lại** một ngón | Tự mở lại mỗi lần, đến khi mọi ngón có ảnh | Chỉ mở một lần sau khi đo kính xong | Sửa lỗi của bản 27 |
| iPhone màn 4,7 inch | Nút **Đường xanh lệch? Tự đặt mốc 3** nằm dưới mép màn hình | Ảnh thu nhỏ lại, cả cột nút vừa một màn hình | Lối thoát luôn nhìn thấy |
| Lúc chạm mốc 2 | Máy thu nhỏ ảnh ngay lúc chạm, ảnh lớn có thể khựng | Thu nhỏ sẵn ở luồng phụ khi bắt đầu đặt mốc | Chạm mốc không khựng |
| Kiểm tra bộ dò | Bài "đường phía sau móng" không có tia dò nào đi qua đường đó, nên không kiểm được gì | Thay bằng 61 kiểm tra trên ảnh vẽ cả đầu ngón: mép bàn, bóng, ngón bên cạnh, vệt sáng, mặt móng | Điều ghi trong ghi chú đều có phép thử đứng sau |

### Vì sao mặt móng là vấn đề

Phép đo vòm bằng ảnh đo đường viền trên của đầu ngón. Đường đó chỉ là mép trước của móng khi máy nhìn dọc theo mặt móng, hoặc từ dưới lên. Khi máy nhìn chếch xuống, mặt móng lộ ra phía trên mép trước, và đường viền trên trở thành phần sau của móng hoặc da phía sau.

Mặt móng lộ rất sớm. Móng dài bằng bề ngang thì chỉ cần nhìn chếch xuống khoảng 1° là mặt móng đã lộ sâu 2 % bề ngang. Vì thế lời hướng dẫn đổi thành hạ ống kính thấp hơn đầu ngón một chút. Nhìn từ dưới lên 15° chỉ làm vòm thấp đi 3,4 %, tức cung của móng vòm vừa ngắn đi khoảng 0,7 %.

### Giới hạn

- **Mặt móng cùng màu với da bên dưới.** Máy không thấy đường thứ hai nên vẫn bám viền sau. Trên ảnh vẽ, cung thừa 1,3 đến 7,4 % tùy mặt móng lộ nhiều hay ít. Chỉ mắt người kiểm được: đường xanh phải nằm trên **mép trước** của móng.
- Vệt sáng rộng hoặc mép móng trắng dày cũng tạo đường thứ hai. App từ chối những ảnh đó dù đường dò có thể đúng. Khi ấy dùng ba mốc.
- Mọi con số ở bảng trên đo trên **ảnh vẽ**. Chưa có ảnh móng thật và chưa có số đo đối chứng, nên chưa kết luận được sai số trên móng thật.
- Hai mốc vẫn do người đặt. Đặt cả hai thấp xuống thân ngón thì cung dài ra, app không phát hiện được.
- Giới hạn nghiêng 15° vẫn tính cả hai chiều. Chưa siết riêng chiều nhìn xuống, vì chưa thử được trên máy thật.
- VoiceOver chưa đặt được mốc trên ảnh. Có từ trước bản 27.
- Thẻ **Nghiêng** và giọng nói không thử được trên Simulator.

### Kiểm tra bản 28

| Kiểm tra | Kết quả |
|---|---|
| Thuật toán Swift, chạy bằng Swift 6.2 trên Linux, ngoài CI | 839 kiểm tra đạt. Bản 27 có 778 |
| Soát mã độc lập phần mới của bản 27 | 4 lỗi, 5 rủi ro trên ảnh thật, 5 điểm nhỏ. Đã sửa 4 lỗi, 3 rủi ro và 3 điểm nhỏ. Phần còn lại nằm ở mục Giới hạn |
| Measurement checks trên CI, gồm kiểm kiểu bằng SDK iPhone | [Đạt](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51442636044) tại `24269e9` |
| Simulator full | [Đạt](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51442641268) tại `24269e9`: 10 bài thao tác giao diện và bước đo khoảng cách hai vạch trên ảnh. Ba bước thử mới đều đạt: vòm đọc 0,19 khi có mép bàn phía sau, ảnh thấy mặt móng bị từ chối với lời **Ảnh có hai đường mép**, và lượt chụp không mở lại sau **Đo lại** |
| Gói iPhone | [Đạt](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51479280704) tại `e1310f3`. `NailMeasure-0.15.1-28.ipa`, 12.604.237 byte, ARM64, iOS 17+, chưa ký, SHA-256 `dd71f79dafa1e8eb2e6cef7b2abe2607aec290362a7dd65c70e199aaf0971e44` |
| iPhone thật | **Chưa thử** |

### Thử nhanh trên iPhone

1. **Đo kết hợp**, đo mười ngón trên kính, vào lượt chụp vòm.
2. Chụp trên mặt bàn, để mép bàn hoặc đồ vật nằm phía sau ngón. Đường xanh phải bám mép móng, không bám mép bàn.
3. Cố ý nâng máy cho thấy mặt móng. App nên báo **Ảnh có hai đường mép**. Nếu app không báo mà đường xanh nằm trên viền sau của móng, chụp lại màn hình đó: đây là giới hạn cần số liệu thật.
4. Hạ máy đến khi không thấy mặt móng. Đường xanh phải trùng mép trước.
5. Xong lượt chụp, mở một ngón, bấm **Đo lại**, xác nhận. Phải quay về bảng số, lượt chụp không mở lại.
6. Trên iPhone SE hoặc iPhone 8: nút **Đường xanh lệch? Tự đặt mốc 3** phải thấy ngay dưới nút áp dụng.
7. So cung vài ngón với thước dây hoặc tip thật, ghi vào **Đối chứng**.
