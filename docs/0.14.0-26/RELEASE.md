## 0.14.0 · Bản 26 · Tự lưu từng ngón, đo kiểm ngón sát ranh, hồ sơ thành dòng số, đo vòm qua ba mốc

**Trạng thái** · Đã dựng trên CI từ `9c5a3f4` bằng Xcode 26.6 và có IPA chưa ký (SHA-256 `c959b80ccd19e984b5e4bd1cb2c32b7a02521b3d2b5f6979c5818a87d2eae3f8`). [Measurement checks](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51390181244) và [gói iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51390749222) đạt. [Simulator full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51390295071) hỏng một bài trong chín, `testPauseAndResume`: mở lại lượt đo dở thì ngón đầu tiên không được AI mở sẵn thước. Lỗi này sửa ở bản 27. Chưa thử trên iPhone thật.

**Cách dùng** · Chọn **Đo cả hai tay**, **Tay trái** hoặc **Tay phải**, đặt ngón và căn hai vạch như bản 25. Muốn chỉnh một mép thì vuốt ở bất kỳ đâu trên nửa kính bên đó, phía trên đầu ngón. Giữ nút −/+ để chạy liên tục. Mỗi ngón bấm xong được ghi ngay. Ngón cuối mở thẳng hồ sơ, bấm **Xong** để về trang chủ.

**Khi có dấu cảnh báo** · Bấm **Đo kiểm**. App chỉ mời lại những ngón đó, mở vạch lệch khỏi số cũ và ẩn số. Căn lại bằng mắt rồi bấm **Ghi lượt kiểm**. Hai lượt cách nhau không quá 0,5 mm được lấy trung bình. Có thể bỏ qua bước này.

**Khi phải dừng giữa chừng** · Cứ thoát. Lần sau bấm **Đo tiếp** ở trang chủ.

**Đo vòm bằng ảnh** · Mở một ngón trên hồ sơ, bấm **Đo vòm**. Đặt bàn tay lên mép bàn, dựng máy thẳng đứng ngang tầm đầu ngón. Thẻ **Nghiêng** phải nằm trong dải sáng thì máy mới tự chụp. Chụp xong, chạm lần lượt mép trái, mép phải rồi một điểm trên mép trên của móng, gần giữa. Kéo mốc cho đường xanh trùng mép móng rồi bấm **Áp dụng cho ngón này**.

![Hồ sơ trước và sau](ban-ve-ho-so.png)

*Ảnh bản 25 lấy từ Simulator. Hình bản 26 là **bản vẽ bố cục** theo mã nguồn với số liệu minh họa, chưa phải ảnh chụp ứng dụng. Sẽ thay bằng ảnh Simulator khi CI chạy xong.*

![Cách tính vòm trước và sau](ban-ve-do-vom.png)

*Hình vẽ theo đúng công thức của hai bản trên cùng ba mốc, không phải ảnh chụp ứng dụng.*

![Màn chụp vòm và đặt mốc](ban-ve-chup-vom.png)

*Bản vẽ bố cục hai màn chụp vòm theo mã nguồn, chưa phải ảnh chụp ứng dụng.*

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
| Đo vòm bằng ảnh: cách tính | Lấy chiều cao của mốc 3 so với đường nối hai mép. Mốc 3 phải đúng đỉnh và ảnh phải thẳng | Tính vòng tròn đi qua cả ba mốc. Mốc 3 chỉ cần nằm trên mép trên, gần giữa | Theo phép tính với vòm 0,23 và cung 12 mm: ảnh xoay 15° hoặc mốc 3 lệch tới 0,65 làm cách cũ hụt khoảng 2% (0,2 đến 0,26 mm), cách mới không hụt. Chưa có số đo đối chứng |
| Đường xanh trên ảnh | Cung có đỉnh ở chính giữa, có thể không đi qua mốc 3 | Đúng vòng tròn dùng để tính, đi qua cả ba mốc | Đường xanh trùng mép móng nghĩa là số khớp với ảnh |
| Máy chúi khi chụp vòm | Không báo | Thẻ **Nghiêng** hiện số độ. Quá 15° thì dừng tự chụp và nhắc **Dựng máy thẳng đứng**. Vẫn bấm **Chụp ngay** được | Nhìn chếch xuống làm vòm thấp đi theo cos của góc: với vòm 0,23, nghiêng 15° hụt 0,8%, nghiêng 30° hụt 2,9% |
| Sau khi chụp vòm | Qua bước phóng ảnh rồi mới đặt mốc | Ảnh từ camera vào thẳng bước đặt mốc với đúng khung lúc ngắm. Ảnh từ thư viện vẫn có bước phóng | Bớt một màn và một lần chạm |
| Chỉnh mốc | Mũi tên mỗi lần 1 điểm. Trên ảnh, ba mốc không có số | Mỗi lần 0,5 điểm, giữ để chạy liên tục. Số 1 · 2 · 3 nằm cạnh từng mốc trên ảnh, khớp với ba nút chọn mốc | Mốc 3 lệch 1 điểm làm cung đổi khoảng 0,5% khi hai mép cách nhau 200 điểm, nên bước nhỏ hơn giúp căn sát hơn |
| Số đo lúc đặt mốc | Một dòng chữ nhỏ | Số cung lớn như trên màn đo kính, kèm tỉ lệ vòm và thanh so với ba hình **Phẳng · Vừa · Cao** | Thấy ngay vòm vừa đo nằm ở đâu so với ba hình |
| Vòm khác xa ba hình | Áp dụng ngay | Lần bấm đầu báo cam và rung cảnh báo, bấm lần nữa mới ghi, giống màn đo kính | Chặn mốc đặt nhầm trước khi đổi mã |
| Ba hình vòm trên hồ sơ | Không liên hệ với ảnh đã chụp | Hình gần ảnh nhất có dấu máy ảnh. Nếu khác hình đang chọn thì có một dòng nhắc | Một ngón có ảnh giúp soát lại lựa chọn bằng mắt cho các ngón còn lại. App không tự đổi |
| Đầu trang, khung ngắm, thẻ số | Mỗi màn một kiểu | Đo trên kính, quét LiDAR, chụp vòm và đặt mốc dùng chung nút tròn kính, hình bàn tay kèm tên ngón, khung sáng xanh khi đủ tín hiệu và thẻ số có vạch | Quen một màn là dùng được các màn còn lại |

Hồ sơ cũ mở được như trước, không bị ghi lại khi xem. Tỉ lệ vòm đã lưu từ ảnh ở bản trước được giữ nguyên, không tính lại. Chọn ngón bằng hình, tùy chọn rung, bảng mã tip và phép đo bằng LiDAR giữ nguyên. Màn quét LiDAR chỉ đổi sang dùng chung đầu trang, khung ngắm và thẻ khoảng cách. **Ngang ước tính** và **cung ước tính** vẫn là hai cột riêng.

### Vì sao đổi

- **Mã nhảy ở ranh.** Mã là tip nhỏ nhất rộng từ cung + 0,25 mm. Tính theo đúng quy tắc của app, với độ mở cách cỡ thường gặp của từng ngón không quá 2,5 mm và vòm vừa, 21% số nấc 0,1 mm nằm sát ranh tới mức lệch một nấc là đổi mã. Ví dụ ngón giữa mở 11,5 mm ra mã 4, trung bình hai lượt 11,5 và 11,7 mm ra mã 3. Vì vậy app chỉ mời đo lại những ngón này, không bắt đo hai lần cả bàn tay.
- **Lượt hai phải độc lập.** Nếu thấy số cũ, mắt dễ dừng đúng số cũ. Vạch mở lệch 0,8 mm sang phía đối diện để lần này căn từ chiều ngược lại. Số được ẩn, và nút ghi chỉ sáng sau khi vạch đã được kéo.
- **Hai lượt lệch quá 0,5 mm thì không lấy trung bình.** App giữ số mới và tiếp tục nhắc, vì khi đó ít nhất một lượt đã căn sai.
- **Hình vòm phải đúng với phép tính.** Hệ số cung dùng tỉ lệ cao trên rộng khoảng 0,18 · 0,23 · 0,29. Hình cũ vẽ 0,06 · 0,22 · 0,36, nên người có móng hơi cong dễ chọn khác với điều app đang tính.
- **Ba mốc xác định đúng một vòng tròn.** Cách cũ chỉ dùng chiều cao của mốc 3, nên đúng khi mốc 3 nằm chính giữa và ảnh không xoay. Tay cầm máy hiếm khi thẳng tuyệt đối. Cách mới cho cùng một kết quả dù mốc 3 nằm ở đâu trên mép trên trong khoảng giữa và dù ảnh xoay bao nhiêu. Mốc 3 vẫn phải nằm trong khoảng 0,32 đến 0,68 giữa hai mép, vì càng ra gần mép thì cùng một độ lệch tay càng đổi kết quả nhiều: ở 0,32 là 1,08 lần, ở 0,10 là 1,9 lần so với ở giữa.
- **Góc nhìn quan trọng hơn vị trí mốc.** Máy nhìn chếch xuống thì vòm trong ảnh thấp đi theo cos của góc. Vì vậy app đọc độ nghiêng của máy và chỉ tự chụp khi máy dựng thẳng trong khoảng 15°, cùng ngưỡng với cảnh báo nghiêng ở màn đo trên kính.
- **Ảnh không tự đổi các ngón khác.** Một ảnh chỉ nói về một móng. App đánh dấu hình vòm gần ảnh nhất để người dùng tự quyết.

### Giới hạn

- **Chưa thử trên iPhone thật và chưa có số đo đối chứng**, nên chưa kết luận được sai số tăng hay giảm so với bản 25.
- Hai lượt của cùng một người có thể lệch cùng một kiểu, ví dụ do nhìn xiên. Đo kiểm chỉ làm bớt phần lệch ngẫu nhiên. Muốn biết sai số vẫn cần **Đối chứng**.
- App chỉ giữ một lượt dở. Bắt đầu lượt khác thì lượt dở cũ bị thay sau ngón đầu tiên được ghi.
- Hồ sơ cũ chỉ đổi được vòm khi bảng mã và quy tắc tính còn giống hôm nay. Hồ sơ ảnh cũ vẫn chỉ xem.
- Vùng vuốt rộng hơn nên lòng bàn tay chạm nhầm có thể kéo vạch. Phần này và tốc độ khi giữ nút −/+ phải thử trên máy thật.
- Vòm vẫn được coi là một cung tròn. Móng vuông hơn có cung thật dài hơn số app đưa ra: cùng bề ngang và vòm 0,23, nửa elip dài hơn cung tròn khoảng 4,5%. Chỉ **Đối chứng** bằng băng dính mới cho biết móng của mình lệch bao nhiêu.
- Thẻ **Nghiêng** đo độ nghiêng của máy, không đo ngón. Nó chỉ đúng khi ngón nằm ngang trên bàn. Mốc trái và mốc phải vẫn do người dùng đặt vào chỗ móng gặp da.
- Ngưỡng báo vòm khác thường lấy từ ba hình vòm của chính app, không phải thống kê trên người. Nó chỉ để hỏi lại một lần.
- Thẻ **Nghiêng** không hiện trong Simulator vì không có cảm biến, nên phần này chưa có bài kiểm tra giao diện.

### Kiểm tra bản 26

| Kiểm tra | Kết quả |
|---|---|
| Thuật toán Swift, chạy bằng Swift 6.2.4 trên Linux, ngoài CI | 729 kiểm tra đạt. Bản 25 có 550 |
| Công cụ Python | 13 bài đạt |
| Cú pháp mọi tệp Swift của app và bài giao diện | Đạt |
| Kiểu dữ liệu của các màn đã sửa, gồm cả màn chụp vòm, đặt mốc và quét LiDAR | Đạt với một bản khai báo SwiftUI rút gọn tự viết. Năm lỗi cố ý cài vào đều bị bắt. Chỉ để lọc lỗi sớm, không thay cho SDK của Apple |
| Công cụ đo khoảng cách hai vạch trên ảnh | Đạt trên ảnh gốc bản 25: 201 điểm ảnh, đúng 11,1 mm |
| SDK iPhone · gói iPhone | Đạt trên CI tại `9c5a3f4`, Xcode 26.6 |
| Simulator full | **Hỏng một bài trong chín**: `testPauseAndResume`. Tám bài còn lại đạt |

### Thử nhanh trên iPhone khi có IPA

1. Đo **Tay trái**. Thử vuốt chỉnh mép ở sát cạnh màn hình và ở gần giữa, xem lòng bàn tay có vô tình kéo vạch không.
2. Giữ nút + khoảng một giây. Kiểm tra vạch chạy đều và dừng ngay khi thả.
3. Đo hai ngón rồi thoát hẳn app. Mở lại, bấm **Đo tiếp**. Hai ngón cũ phải còn nguyên và app mở ngón thứ ba.
4. Đo xong, chọn hình vòm giống móng mình. Mã và số cung phải đổi ngay. Lượt sau app không hỏi lại.
5. Nếu có nút **Đo kiểm**, làm hết một vòng. Ghi lại hai lượt của từng ngón để biết tay mình thường lệch bao nhiêu.
6. Dán băng dính trong ngang chỗ rộng nhất của một móng, đánh dấu hai mép, gỡ ra đo trên thước rồi nhập ở **Đối chứng**. Có số này mới tính được sai số thật.
7. Mở ngón đó, bấm **Đo vòm**. Cố ý chúi máy khoảng 30°: thẻ **Nghiêng** phải chuyển cam, máy không tự chụp và nhắc dựng thẳng. Dựng máy lại, máy phải tự chụp.
8. Đặt ba mốc rồi kéo mốc 3 dọc theo mép trên của móng sang trái và sang phải. Số cung phải gần như đứng yên và đường xanh vẫn trùng mép. Nếu số nhảy nhiều, ghi lại ảnh đó.
9. So **Cung ước tính** sau khi áp dụng ảnh với số băng dính ở bước 6. Làm với một móng cong đều và một móng vuông hơn để biết mô hình cung tròn lệch bao nhiêu trên móng thật.
