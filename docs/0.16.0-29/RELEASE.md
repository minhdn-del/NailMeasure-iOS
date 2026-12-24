## 0.16.0 · Bản 29 · Một nền tối, một nút sáng, mốc 3 chọn đường mép và nhật ký thử thực tế

**Trạng thái** · Đã dựng trên CI bằng Xcode 26.6 và có IPA chưa ký. Measurement checks và Simulator full đạt tại `fe92c8c`. Gói iPhone dựng từ `5ece93f`, chỉ khác `fe92c8c` ở tệp ghi chú (`CHANGELOG.md`, `README.md`, `docs/`). Chưa thử trên iPhone thật. Mọi con số về bộ dò mép đo trên ảnh vẽ, chưa có ảnh móng thật.

**Vì sao có bản này** · Bản 28 chặn được số sai trên ảnh vẽ, nhưng chưa có số đo nào trên móng thật. Bản 29 làm hai việc. Một là dọn giao diện: mọi màn hình dùng chung một nền tối, một nút sáng và một màu tín hiệu, ít chữ hơn, không còn ảnh trang trí và cách gọi "AI". Hai là chuẩn bị cho đợt thử thực tế: mỗi ảnh vòm để lại đủ dữ liệu để biết vì sao số đo lệch thước, và gửi được trong một lần bấm.

**Cách dùng** · Luồng đo không đổi. Ba điểm mới:

- Khi app báo **Ảnh có hai đường mép**, có hai nút: **Chụp ảnh khác**, hoặc **Tự đặt mốc 3**. Chọn mốc 3 thì chạm lên **mép trước** của móng, là đường nằm dưới. Đường xanh bám theo mép đi qua mốc đó.
- **Thử thực tế**: ở trang chủ mở **Tùy chọn** (nút thanh trượt góc trên bên phải), bật **Ghi nhật ký thử**. Đo xong, quay lại đó bấm **Gửi nhật ký thử**.
- Khi nhật ký thử đang bật, trang hồ sơ có thêm ô **Đối chứng** để nhập số đo bằng thước của cả bàn tay trong một lượt.

![Bản 28 và bản 29: trang chủ và màn đo trên kính](so-sanh-giao-dien.png)

![Bản 28 và bản 29: hướng dẫn chụp vòm và ảnh có hai đường mép](so-sanh-chup-vom.png)

![Mốc 3, mục Thử thực tế, bảng nhập đối chứng và sai lệch trong hồ sơ](thu-thuc-te.png)

*Ảnh Simulator. Đầu ngón là hình vẽ dùng cho bài thử, không phải ảnh móng thật. Ba dòng **Mẫu mô phỏng**, **Ảnh mô phỏng** và **Ảnh thấy mặt móng** chỉ có trong bài thử Simulator.*

### So với 0.15.1 (28)

| Hạng mục | Cách dùng 0.15.1 (28) | Thay đổi ở 0.16.0 (29) | Lợi ích cụ thể |
|---|---|---|---|
| Nền, màu và chữ | Nền chuyển màu mận, nút chuyển màu hồng, nhãn chuyển màu xanh, tiêu đề chữ có chân, viền phát sáng | Một nền tối, một nút sáng màu kem, xanh bạc hà là màu tín hiệu duy nhất, một kiểu chữ, không viền phát sáng | Nút chính luôn là thứ sáng nhất trên màn hình. Màu xanh chỉ còn một nghĩa: đây là số đo hoặc thứ đang đo |
| Trang chủ | Ảnh bàn tay trang trí chiếm nửa trên, nhãn **AI cá nhân**, đoạn giới thiệu ba dòng | Hình vẽ phép đo, tên cách đo, một dòng chỉ dẫn. Hồ sơ gần nhất nằm ngay trên trang chủ, các nút ở nửa dưới | Mở app là thấy số đo lần trước và nút đo trong tầm ngón cái |
| Cách gọi phần gợi ý | **AI gợi ý**, **AI cá nhân**, **AI đã mở sẵn**, mục **AI trên màn hình** | **Gợi ý**, **Vạch đã mở sẵn**, mục **Gợi ý theo bàn tay** | Gọi đúng việc máy làm: mở sẵn hai vạch theo các ngón đã xác nhận |
| Màn đo trên kính | Hàng chấm tiến độ, nhãn gợi ý nổi màu, hai dòng chỉ dẫn, hình bàn tay màu da | Bỏ hàng chấm vì đã có **Ngón 2 / 5**, nhãn gợi ý chìm, một dòng chỉ dẫn, hình bàn tay một màu | Ít thứ tranh chỗ với con số đang đo |
| Hướng dẫn chụp vòm | Ba câu dài | Hai hình vẽ: tay và máy đặt ở đâu, ống kính phải thấy gì | Xem hình là làm được |
| Ảnh có hai đường mép | Lối đi tiếp là một dòng chữ nhỏ **Đường xanh lệch? Tự đặt mốc 3** | Hai nút **Chụp ảnh khác** và **Tự đặt mốc 3** | Bị từ chối vẫn biết bấm gì |
| Mốc 3 trên ảnh thấy mặt móng | Vòng tròn qua ba mốc, số đo đổi theo chỗ chạm mốc 3 | Máy dò đường mép đi qua mốc 3. Không dò được, hoặc đường dò lệch vòng tròn quá 4 %, thì dùng vòng tròn như trước | Trên ảnh vẽ móng nhìn từ trên xuống, mặt móng lộ 2 đến 9 % bề ngang: cung qua mốc 3 lệch dưới 0,5 % |
| Chiều nghiêng của máy khi chụp | Chỉ báo **Dựng máy thẳng đứng** | Nói rõ **Ống kính đang chúi xuống N°** hoặc **đang ngửa lên N°** | Biết phải xoay máy về phía nào |
| Dữ liệu của mỗi ảnh vòm | Chỉ lưu tỉ lệ vòm | Lưu thêm cách đọc (máy dò, mốc 3 hay vòng tròn), độ phủ, độ nhiễu, vòm theo vòng tròn, lời từ chối, độ nghiêng có chiều, mức phóng, thời gian thao tác, vị trí các mốc và số bản app. Có trong CSV | Khi số đo lệch thước, có dữ liệu để biết lệch do đâu |
| Nhật ký thử thực tế | Không có | Tùy chọn **Ghi nhật ký thử**: mỗi ảnh đã đặt mốc ghi một dòng, kể cả ảnh không áp dụng, kèm phần ảnh 320 × 320 quanh mốc. **Gửi nhật ký thử** chia sẻ hai bảng CSV và các ảnh | Một lần gửi là đủ dữ liệu để chỉnh bộ dò trên móng thật |
| Nhập số đối chứng | Mở từng ngón, bấm **Đối chứng**, nhập, đóng | Khi đang ghi nhật ký thử: một bảng cho cả hồ sơ, không hiện số của app | Nhập mười ngón trong một lượt, người đo không bị số của app dẫn |
| Đo bằng ảnh và quét LiDAR | Màn duyệt ảnh nền trắng với nút xanh đậm, màn quét có viền phát sáng và nút hồng | Cùng nền tối, cùng nút sáng và nút phụ như mọi màn hình khác | Thao tác giống nhau ở mọi cách đo |
| Cỡ chữ lớn nhất | Hàng **Tự chụp** ở màn quét bị ngắt thành nhiều dòng | Nhãn nhường chỗ cho con số, không ngắt dòng | Người dùng chữ lớn đọc được tiến độ |
| Dung lượng | Hai ảnh trang trí nặng 4,4 MB nằm trong gói | Không màn hình nào còn dùng ảnh. Một ảnh 2,3 MB được giữ nguyên điểm ảnh cho bước thử mô hình trên Simulator | IPA 11,07 MB, nhẹ hơn bản 28 khoảng 1,5 MB |
| Kiểm tra thuật toán | 839 kiểm tra | 923 kiểm tra | Mốc 3, nhật ký thử và các cột CSV mới đều có phép thử |

### Thử thực tế: ghi gì và gửi gì

1. Trang chủ → **Tùy chọn** → bật **Ghi nhật ký thử**.
2. Bấm **Đo kết hợp**: đo mười ngón trên kính, rồi chụp vòm từng móng. Mỗi ảnh đã đặt mốc được ghi lại, kể cả ảnh bạn bỏ hoặc bị app từ chối.
3. Đo cung từng móng bằng băng mỏng và thước. Cách đo ghi ngay trong bảng nhập. Mở hồ sơ → **Đối chứng** → nhập cả bàn tay → **Ghi**.
4. **Tùy chọn** → **Gửi nhật ký thử**. Gói gửi gồm:
   - `Do-mong-ho-so.csv`: mọi hồ sơ, mỗi ngón một dòng, có số đối chứng, sai lệch và các cột `arch_*` của ảnh vòm.
   - `Do-mong-anh-vom.csv`: mỗi ảnh vòm một dòng, cả ảnh không áp dụng.
   - `vom-*.png`: phần ảnh quanh mốc của từng ảnh vòm.
5. Ảnh trong nhật ký là ảnh đầu ngón tay của người đo. Gửi riêng cho người phân tích. Đừng đưa lên kho mã nguồn công khai.
6. **Xóa N ảnh vòm đã giữ** xóa ảnh và nhật ký ảnh. Hồ sơ đo vẫn còn.

Nên thử những tình huống này, vì bộ dò chưa gặp chúng ngoài ảnh vẽ: móng sơn và móng để trần, da sáng và da sẫm, nền bàn sáng và tối, đèn trần và đèn bàn, móng ngắn bằng đầu ngón và móng dài, chụp ngang đầu ngón và chụp hơi cao cho thấy mặt móng.

### Tự soát sau khi làm

Những điểm nhìn thấy trên ảnh Simulator và đã sửa trong bản này:

- Trang chủ bản nháp đầu dồn hình và tiêu đề lên trên, nút nằm ngoài tầm ngón cái, tên cách đo lặp hai lần. Đã xếp lại.
- Luồng đo bằng ảnh có nút xanh chữ trắng khó đọc sau khi đổi màu. Đã chuyển sang nút sáng chung.
- Ảnh bị từ chối chỉ có một dòng chữ nhỏ làm lối đi tiếp. Đã thành hai nút.
- Ở cỡ chữ lớn nhất, hàng tiến độ tự chụp ngắt thành nhiều dòng. Đã sửa.
- Chú thích trong **Tùy chọn** dài. Đã rút còn một đến hai câu.
- Chữ cảnh báo có chỗ vàng, có chỗ cam. Đã thống nhất một màu cam.
- Bỏ ảnh trang trí đã vô tình làm tắt bước thử chạy mô hình nhận dạng trên Simulator: log ghi **Studio unavailable** mà lượt chạy vẫn đạt. Đã trả lại ảnh, nguyên điểm ảnh, cho riêng bước thử. `Tools/simulator.sh` giờ dừng nếu bước thử không cho kết quả, và chính kiểm tra này đã bắt được lần sửa đầu chưa vào kho.

Những điểm còn yếu, chưa sửa vì cần dữ liệu thật hoặc đổi luồng:

- Vòng tròn đen trên màn đo, nơi soi mắt để nhìn thẳng xuống, chưa có lời giải thích tại chỗ.
- **Tùy chọn** vẫn có ba nhóm thử nghiệm. Nên gom lại sau khi biết nhóm nào còn dùng.
- Ở hồ sơ hai tay, hàng công cụ nằm dưới thanh lưu, phải cuộn mới thấy.
- Luồng chụp vòm vẫn cần hai đến ba lần chạm cho mỗi móng. Chỉ bỏ được khi bộ dò đã được chỉnh trên ảnh thật.

### Giới hạn

- Mọi con số về bộ dò mép đo trên **ảnh vẽ**. Chưa có ảnh móng thật và chưa có số đo đối chứng, nên chưa kết luận được sai số trên móng thật.
- Trên hình vẽ dùng cho bài thử Simulator, mép trước của móng vòm 0,11. Mốc 3 cho 0,101 đến 0,110 tùy chỗ chạm, vòng tròn cho 0,097 đến 0,123. Ở một số chỗ chạm, máy không dò được và quay về vòng tròn.
- Mốc 3 chỉ dẫn đường dò khi đường dò khớp vòng tròn qua ba mốc trong 4 %. Ngưỡng này chọn trên ảnh vẽ.
- **Mặt móng cùng màu với da bên dưới** vẫn là giới hạn của bản 28. Trên ảnh vẽ kiểu mới, hai mốc đọc thừa dưới 2 % hoặc bị từ chối.
- Góc nhìn và mép móng bo tròn làm vòm trên ảnh khác vòm thật. Chưa có số liệu để hiệu chỉnh. Nhật ký thử ghi độ nghiêng có chiều để làm việc này.
- Giới hạn nghiêng vẫn là 15° cả hai chiều.
- Simulator xác nhận hai ảnh vòm được giữ sau hai lần đặt mốc và nút **Gửi nhật ký thử** có mặt. Nội dung bảng chia sẻ của iOS và chất lượng ảnh PNG chưa được xem.
- Camera thật, rung, thẻ **Nghiêng** và giọng nói không thử được trên Simulator.
- VoiceOver chưa đặt được mốc trên ảnh. Có từ trước bản 27.

### Kiểm tra bản 29

| Kiểm tra | Kết quả |
|---|---|
| Thuật toán Swift, chạy bằng Swift 6.2 trên Linux, ngoài CI | 923 kiểm tra đạt. Bản 28 có 839 |
| Measurement checks trên CI, gồm kiểm kiểu bằng SDK iPhone | [Đạt](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51505822970) tại `fe92c8c` |
| Simulator full | [Đạt](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51505826410) tại `fe92c8c`: 10 bài thao tác giao diện, bước đo khoảng cách hai vạch trên ảnh và bước thử mô hình nhận dạng. Các bước thử mới đều đạt: mốc 3 đặt trên ảnh thường vẫn đọc vòm 0,19, ảnh thấy mặt móng bị từ chối và có hai nút, mốc 3 đặt trên mép trước đọc vòm 0,10, nhật ký thử giữ 2 ảnh và xóa nhật ký không đụng tới hồ sơ, bảng nhập đối chứng ghi được số cho ngón thứ hai |
| Gói iPhone | [Đạt](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51509319775) tại `5ece93f`. `NailMeasure-0.16.0-29.ipa`, 11.071.279 byte, ARM64, iOS 17+, chưa ký, SHA-256 `1bdce7b351c65789a841671e726970197c91cec40af982fda88b881d12086380` |
| iPhone thật | **Chưa thử** |
