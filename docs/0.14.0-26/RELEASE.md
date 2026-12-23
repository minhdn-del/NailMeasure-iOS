## 0.14.0 · Bản 26 · Tự lưu từng ngón, đo kiểm ngón sát ranh, hồ sơ thành dòng số

**Trạng thái** · Bản thử ở dạng mã nguồn. Chưa dịch bằng Xcode, chưa chạy Simulator, chưa thử trên iPhone thật và **chưa có IPA**. Bản cài được mới nhất vẫn là 0.13.0 (25).

**Cách dùng** · Chọn **Đo cả hai tay**, **Tay trái** hoặc **Tay phải**, đặt ngón và căn hai vạch như bản 25. Muốn chỉnh một mép thì vuốt ở bất kỳ đâu trên nửa kính bên đó, phía trên đầu ngón. Giữ nút −/+ để chạy liên tục. Mỗi ngón bấm xong được ghi ngay. Ngón cuối mở thẳng hồ sơ, bấm **Xong** để về trang chủ.

**Khi có dấu cảnh báo** · Bấm **Đo kiểm**. App chỉ mời lại những ngón đó, mở vạch lệch khỏi số cũ và ẩn số. Căn lại bằng mắt rồi bấm **Ghi lượt kiểm**. Hai lượt cách nhau không quá 0,5 mm được lấy trung bình. Có thể bỏ qua bước này.

**Khi phải dừng giữa chừng** · Cứ thoát. Lần sau bấm **Đo tiếp** ở trang chủ.

![Hồ sơ trước và sau](ban-ve-ho-so.jpg)

*Ảnh bản 25 lấy từ Simulator. Hình bản 26 là **bản vẽ bố cục** theo mã nguồn với số liệu minh họa, chưa phải ảnh chụp ứng dụng. Sẽ thay bằng ảnh Simulator khi CI chạy xong.*

| Hạng mục | Cách dùng 0.13.0 (25) | Thay đổi ở 0.14.0 (26) | Lợi ích cụ thể |
|---|---|---|---|
| Số lần chạm khi đo hai tay, không tính chỉnh vạch | 14: bắt đầu, mười ngón, trang chọn vòm, **Lưu hồ sơ**, về trang chủ | 12: bắt đầu, mười ngón, **Xong** | Bớt hai lần chạm và một trang mỗi lượt |
| Lưu | Bấm **Lưu hồ sơ** ở cuối. Thoát giữa chừng thì mất hết | Ghi ngay sau mỗi ngón. Lượt dở nằm ở nút **Đo tiếp**, kèm số ngón và giờ bắt đầu | Cuộc gọi hay lỡ tay thoát không làm mất ngón đã đo |
| Chọn vòm | Một trang riêng sau mỗi lượt. Ba hình vẽ có độ cong 0,06 · 0,22 · 0,36, khác tỉ lệ dùng để tính | Hỏi một lần ngay trên hồ sơ, nhớ cho lần sau. Hình vẽ đúng tỉ lệ dùng để tính 0,18 · 0,23 · 0,29 | Đổi vòm thấy mã đổi theo ngay. Hình chọn khớp với cách tính |
| Chỉnh một mép | Kéo đúng ô **Mép** | Vuốt ở bất kỳ đâu trên nửa kính bên đó | Mắt giữ ở mép móng, không phải tìm ô kéo |
| Nút −/+ | Mỗi lần chạm 0,1 mm | Thêm giữ để chạy liên tục | Đi quãng xa bằng một lần giữ |
| Ngón cái đặt ngang | Chọn lại mỗi lần | App nhớ cách đặt gần nhất | Bớt một lần chạm mỗi ngón cái |
| Ngón nằm sát ranh hai mã | Chỉ có dấu cảnh báo | Nút **Đo kiểm** gom đúng những ngón cần xem lại. Vạch mở lệch 0,8 mm và số được ẩn. Hai lượt khớp thì lấy trung bình | Khoảng một phần năm số độ mở nằm cách ranh không quá 0,1 mm, nên lệch một nấc là đổi mã. Lượt hai không bị số cũ kéo theo |
| Vòm đã đo từ ảnh | Mất khi đo lại ngón đó | Giữ nguyên khi đổi độ mở | Không phải chụp lại |
| Hồ sơ một tay | Mỗi ngón hai dòng chữ và số. Muốn xem bề ngang phải mở từng ngón | Mỗi ngón một dòng số theo cột **Ngang · Cung · Tip · Mã** | So năm ngón theo cột, thấy đủ bốn số cùng lúc |
| Hồ sơ hai tay | Xem lần lượt từng tay | Thêm trang **Hai tay**. Trái và phải đối xứng, thanh cung nằm trong khung tip theo cùng tỉ lệ | Thấy ngay hai tay lệch nhau ở đâu và tip dư bao nhiêu |
| Chi tiết một ngón | Các câu diễn giải | Năm thanh cùng tỉ lệ: Trên kính, Ngang, Cung, Cung + đệm, Tip. Dưới đó là từng cặp tên và số | Nhìn là hiểu vì sao ra mã đó |
| Sổ móng | Mỗi thẻ một hàng mã tip và một câu chú thích | Mỗi tay một hàng gồm mã và cung của năm ngón | Đọc được số mà không cần mở hồ sơ |
| Hồ sơ đã lưu | Chỉ xem | Đổi vòm, thêm đối chứng, xóa từng hồ sơ sau khi hỏi lại | Chọn nhầm vòm thì sửa tại chỗ, không phải đo lại |
| Lịch sử và kết quả quét camera | Câu dạng **Ngang … · Dài …** hoặc **rộng × dài** | Cột **Ngang · Dài**, lịch sử gom theo ngày. Có đối chứng thì thêm dòng **Thước** và **Lệch** có dấu | Biết camera đo rộng hơn hay hẹp hơn thước |
| CSV đo trên kính | 36 cột | Thêm `check` và `readings` ở cuối | Lọc được lượt đo kiểm và số lượt đã lấy trung bình |

Hồ sơ cũ mở được như trước, không bị ghi lại khi xem. Chọn ngón bằng hình, tùy chọn rung, bảng mã tip, đo vòm bằng ảnh và cách đo bằng LiDAR giữ nguyên. **Ngang ước tính** và **cung ước tính** vẫn là hai cột riêng.

### Vì sao đổi

- **Mã nhảy ở ranh.** Mã là tip nhỏ nhất rộng từ cung + 0,25 mm. Tính theo đúng quy tắc của app, với độ mở cách cỡ thường gặp của từng ngón không quá 2,5 mm và vòm vừa, 21% số nấc 0,1 mm nằm sát ranh tới mức lệch một nấc là đổi mã. Ví dụ ngón giữa mở 11,5 mm ra mã 4, trung bình hai lượt 11,5 và 11,7 mm ra mã 3. Vì vậy app chỉ mời đo lại những ngón này, không bắt đo hai lần cả bàn tay.
- **Lượt hai phải độc lập.** Nếu thấy số cũ, mắt dễ dừng đúng số cũ. Vạch mở lệch 0,8 mm sang phía đối diện để lần này căn từ chiều ngược lại. Số được ẩn, và nút ghi chỉ sáng sau khi vạch đã được kéo.
- **Hai lượt lệch quá 0,5 mm thì không lấy trung bình.** App giữ số mới và tiếp tục nhắc, vì khi đó ít nhất một lượt đã căn sai.
- **Hình vòm phải đúng với phép tính.** Hệ số cung dùng tỉ lệ cao trên rộng khoảng 0,18 · 0,23 · 0,29. Hình cũ vẽ 0,06 · 0,22 · 0,36, nên người có móng hơi cong dễ chọn khác với điều app đang tính.

### Giới hạn

- **Chưa thử trên iPhone thật và chưa có số đo đối chứng**, nên chưa kết luận được sai số tăng hay giảm so với bản 25.
- Hai lượt của cùng một người có thể lệch cùng một kiểu, ví dụ do nhìn xiên. Đo kiểm chỉ làm bớt phần lệch ngẫu nhiên. Muốn biết sai số vẫn cần **Đối chứng**.
- App chỉ giữ một lượt dở. Bắt đầu lượt khác thì lượt dở cũ bị thay sau ngón đầu tiên được ghi.
- Hồ sơ cũ chỉ đổi được vòm khi bảng mã và quy tắc tính còn giống hôm nay. Hồ sơ ảnh cũ vẫn chỉ xem.
- Vùng vuốt rộng hơn nên lòng bàn tay chạm nhầm có thể kéo vạch. Phần này và tốc độ khi giữ nút −/+ phải thử trên máy thật.

### Kiểm tra bản 26

| Kiểm tra | Kết quả |
|---|---|
| Thuật toán Swift, chạy bằng Swift 6.2.4 trên Linux, ngoài CI | 645 kiểm tra đạt. Bản 25 có 550 |
| Công cụ Python | 13 bài đạt |
| Cú pháp mọi tệp Swift của app và bài giao diện | Đạt |
| Kiểu dữ liệu của các màn đã sửa | Đạt với một bản khai báo SwiftUI rút gọn tự viết. Chỉ để lọc lỗi sớm, không thay cho SDK của Apple |
| Công cụ đo khoảng cách hai vạch trên ảnh | Đạt trên ảnh gốc bản 25: 201 điểm ảnh, đúng 11,1 mm |
| SDK iPhone · Simulator full · gói iPhone | **Chưa chạy** ở thời điểm viết ghi chú này |

### Thử nhanh trên iPhone khi có IPA

1. Đo **Tay trái**. Thử vuốt chỉnh mép ở sát cạnh màn hình và ở gần giữa, xem lòng bàn tay có vô tình kéo vạch không.
2. Giữ nút + khoảng một giây. Kiểm tra vạch chạy đều và dừng ngay khi thả.
3. Đo hai ngón rồi thoát hẳn app. Mở lại, bấm **Đo tiếp**. Hai ngón cũ phải còn nguyên và app mở ngón thứ ba.
4. Đo xong, chọn hình vòm giống móng mình. Mã và số cung phải đổi ngay. Lượt sau app không hỏi lại.
5. Nếu có nút **Đo kiểm**, làm hết một vòng. Ghi lại hai lượt của từng ngón để biết tay mình thường lệch bao nhiêu.
6. Dán băng dính trong ngang chỗ rộng nhất của một móng, đánh dấu hai mép, gỡ ra đo trên thước rồi nhập ở **Đối chứng**. Có số này mới tính được sai số thật.
