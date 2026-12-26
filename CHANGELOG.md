# Theo dõi các bản Đo móng

## 0.17.0 · Bản 30 · Quét LiDAR theo ba khâu, hướng dẫn bằng popup nhỏ ngay trên hình camera

**Trạng thái** · Đã dựng trên CI bằng Xcode 26.6 và có IPA chưa ký. Measurement checks, Simulator full và gói iPhone đều đạt tại `e2a5969`. Các commit sau đó chỉ thêm ghi chú và ảnh (`README.md`, `CHANGELOG.md`, `CLAUDE.md`, `docs/`). Chưa thử trên iPhone thật.

**Vì sao có bản này** · Video quay một lượt quét thật trên iPhone cho thấy người không rành kĩ thuật khó chụp được. Trong 8 giây, dòng chỉ dẫn đổi 7 lần, mỗi lần kèm một câu phụ. Màn hình có năm chỗ chữ cùng lúc, trong đó có **LiDAR · Chưa đọc được**, **Tự chụp 0%** và **0/4 mẫu**. Khoảng cách 30 cm chỉ được nói bằng chữ. Máy tự chụp trong lúc người dùng còn đang căn, chụp hỏng thì hiện hộp thoại năm dòng rồi tắt mở lại camera. iOS còn báo app đứng hình hơn nửa giây mỗi lần mở camera. Bản 30 làm lại màn quét theo hai yêu cầu của người dùng: hướng dẫn phải là popup nhỏ hiện đúng lúc đang làm, không phải trang để đọc trước, và máy phải đi chậm theo từng khâu để người dùng làm xong khâu này mới sang khâu sau. Bản này cũng sửa ba điểm yếu bản 29 tự ghi nhận.

**Cách dùng** · Mở **Đo bằng camera**, chọn ngón, bấm quét. Camera mở ngay, không có trang nào phải đọc trước. Làm theo popup nhỏ ở đáy hình camera, mỗi lúc một việc:

1. **Khoảng cách** · Nhìn thước dọc ở mép phải hình. Chấm chạy lên xuống theo khoảng cách thật, kèm số cm. Nâng hoặc hạ máy cho chấm vào đoạn sáng, khoảng 30 cm trên bàn tay.
2. **Căn móng** · Soi thẳng từ trên xuống, đưa móng vào khung nét đứt. Mũi tên lớn trên hình chỉ hướng dịch máy. Khung ngắm thu dần lại khi đã thấy móng.
3. **Đo** · Giữ yên. Vòng tròn khép dần quanh móng, máy tự lưu.

Khâu trước đạt thì có dấu tích rồi mới mở khâu sau. Máy chỉ đo ở khâu 3. Nút **Chụp tay** chỉ hiện khi máy chưa tự chụp được sau 9 giây hoặc sau một lần chụp hỏng. Ai muốn xem cả ba khâu bằng hình thì chạm **Hướng dẫn**.

![Ba khâu của bản 30 và lúc đã lưu](docs/0.17.0-30/ba-khau.png)

![Bản 29 và bản 30: căn móng, giữ yên và khi có trở ngại](docs/0.17.0-30/so-sanh-quet.png)

![Duyệt ảnh chụp, và ba điểm yếu của bản 29 đã sửa](docs/0.17.0-30/duyet-va-diem-yeu.png)

*Ảnh Simulator. Đầu ngón là hình vẽ dùng cho bài thử, không phải ảnh móng thật.*

### So với 0.16.0 (29)

| Hạng mục | Cách dùng 0.16.0 (29) | Thay đổi ở 0.17.0 (30) | Lợi ích cụ thể |
|---|---|---|---|
| Hướng dẫn khi quét | Một tiêu đề và một câu phụ nằm dưới khung camera | Một popup nhỏ nằm ngay trên hình camera, gồm một biểu tượng và một dòng chữ cho việc cần làm lúc đó | Mắt không phải rời hình camera. Không có trang nào phải đọc trước |
| Trình tự quét | 25 lí do của khung hình có thể hiện bất kì lúc nào | Ba khâu cố định: khoảng cách, căn móng, đo. Khâu sau chỉ mở khi khâu trước đạt, có dấu tích | Luôn biết mình đang ở khâu nào và còn mấy khâu |
| Nhịp của máy | Máy đo và tự chụp ngay khi có thể, kể cả lúc người dùng còn đang căn | Hai khâu đầu chỉ để đặt máy và đặt móng. Máy chỉ đo ở khâu cuối, sau 0,35 giây cho tay dừng hẳn | Mỗi khâu diễn ra trước mắt người dùng, không có gì chạy ngầm |
| Nhịp đổi chỉ dẫn | Đổi theo từng khung hình, tới khoảng 8 lần mỗi giây | Một khung hình xấu không đổi gì. Trở ngại kéo dài gần 1 giây mới được nêu, lời khuyên ở lại ít nhất 1,2 giây. Mỗi khâu hiện ít nhất 0,7 giây | Kịp đọc trước khi chữ đổi. Riêng mũi tên vẫn đổi hướng trong nửa giây để không chỉ sai |
| Khoảng cách | Nhãn **LiDAR · 30 cm** và câu **Cách máy khoảng 30 cm** | Thước dọc ở mép phải hình camera. Chấm chạy theo khoảng cách thật kèm số cm, đoạn sáng là vùng đo được | Nhìn chấm là biết đang gần hay xa, không phải ước lượng |
| Căn móng | Tiêu đề **Dịch máy sang trái** dưới khung | Mũi tên lớn vẽ ngay trên hình camera, chỉ hướng dịch máy | Thấy hướng ngay tại chỗ đang nhìn |
| Khung ngắm | Luôn phóng sát, thấy khoảng 7 cm quanh móng | Khâu 1 thấy khoảng 12 cm, khâu 2 khoảng 9 cm, khâu 3 phóng sát như cũ | Dễ tìm thấy ngón tay trong khung rồi mới căn kĩ |
| Đo | Thanh phần trăm, bốn chấm và **0/4 mẫu** dưới khung | Một vòng tròn khép dần quanh móng, ngay trên hình | Một thứ để nhìn thay cho ba, ở đúng chỗ đang nhìn |
| Chữ trên màn quét | Nhãn LiDAR, hàng **Tự chụp 62% · 1/4 mẫu**, tiêu đề, câu phụ, ba nút | Popup một dòng, thêm một dòng mẹo khi có trở ngại. Dưới hình chỉ còn thanh ba khâu và hai nút nhỏ | Không còn từ LiDAR, độ sâu, mẫu trên màn quét. Dòng chính dài nhất 27 kí tự |
| Chụp hỏng | Hộp thoại năm dòng, bấm **Thử lại**, camera tắt rồi mở lại khoảng 2 giây | Popup **Chưa chụp được · Giữ yên tới khi máy chụp xong** trong 2,6 giây, camera vẫn mở và quét tiếp. Từ lần hỏng thứ hai gợi ý **Đo trên kính** | Không phải bấm gì và không chờ camera mở lại |
| Nút chụp | **Chụp móng này** là nút sáng nhất ngay từ đầu | **Chụp tay** hiện sau 9 giây chưa chụp được, sau một lần hỏng, hoặc khi máy xử lý chậm | Người mới không bấm chụp khi chưa căn xong |
| Quét 10 móng | Mỗi ngón làm lại từ đầu | Từ ngón thứ hai mở thẳng khâu căn móng, vì máy đã ở đúng khoảng cách. Ra khỏi khoảng đo thì trong 1 giây máy quay về khâu khoảng cách | Bớt một khâu cho chín ngón sau |
| Giọng nói | Đọc theo từng lí do, đổi liên tục | Đọc đúng dòng chữ của popup, nên chỉ đổi khi popup đổi | Lời nói và hình khớp nhau |
| Trang hướng dẫn | **Cách quét** gồm bốn mục chữ, có giải thích về tia LiDAR | Ba hình vẽ cho ba khâu, nằm sau nút **Hướng dẫn**. Báo cáo lượt quét nằm trong mục gập | Ai cần thì xem. Không ai bị buộc đọc |
| Mở camera | Khung xem trước gắn vào camera sau khi camera đã chạy, mỗi lần mở lại gắn lại | Gắn một lần trước khi camera chạy, giữ nguyên qua mọi lần thử lại | Nhằm bỏ lần đứng hình hơn nửa giây mà iOS báo trong video. Chưa đo lại trên iPhone |
| Duyệt ảnh chụp | Nút **Lưu** nhỏ ở góc, dòng **LiDAR · 36 điểm · cách 29,39 cm**, hai ô đối chiếu thước | Nút **Lưu số đo** lớn ngay dưới hai con số. Dòng LiDAR và ô đối chiếu nằm trong **Chi tiết và đối chiếu với thước** | Kéo chấm xong là thấy nút lưu |
| Vòng tròn đen trên màn đo trên kính | Không có chữ nào tại chỗ | Hai dòng chữ nhỏ **Soi mắt vào đây** ngay trên vòng tròn, nằm gọn giữa hai vạch | Biết ngay vòng tròn dùng để nhìn thẳng xuống |
| Tùy chọn | Ba nhóm thử nghiệm, mỗi nhóm một tiêu đề và một chú thích | Một nhóm **Thử nghiệm** gồm đủ các công tắc và hai nút **Thử độ lặp lại**. Nhóm **Thử thực tế** giữ riêng vì có việc gửi ảnh ra khỏi máy | Trang Tùy chọn ngắn hơn, không mất chức năng nào |
| Hồ sơ hai tay | Hàng công cụ nằm dưới bảng số và dưới thanh lưu, phải cuộn mới thấy | Hàng công cụ nằm ngay dưới ngày giờ, trên bảng số. Ở cỡ chữ lớn nhất vẫn nằm dưới bảng số | Thấy **Bảng mã**, **Ảnh**, **Sao chép**, **CSV** mà không cần cuộn |
| Kiểm tra thuật toán | 923 kiểm tra | 1041 kiểm tra | Bộ dẫn khâu có phép thử cho thứ tự khâu, nhịp đổi chữ, mũi tên, lúc được phép đo và độ dài câu chữ |

### Máy dẫn từng khâu thế nào

- Mỗi khung hình của camera vẫn nêu một lí do như bản 29. Bộ dẫn khâu gom các lí do đó thành một khâu và một việc cần làm.
- Tiến lên cần 0,3 giây tín hiệu liên tục, sau đó popup hiện dấu tích 0,45 giây rồi mới mở khâu sau. Lùi lại cần 0,9 giây, nên một khung hình xấu không kéo người dùng về khâu trước.
- Ở hai khâu đầu, máy không nhận mẫu đo và không tự chụp. Sang khâu **Đo**, máy chờ 0,35 giây rồi mới nhận mẫu. Điều kiện để một mẫu được nhận và để các mẫu khớp nhau giữ nguyên như bản 29.
- Một khâu mở ra bằng chỉ dẫn của chính nó. Lóa, thiếu sáng, ảnh mờ chỉ được nêu khi đã kéo dài, và hiện ngay trên khâu đang làm.
- Khi chưa đọc được khoảng cách mà đã thấy bàn tay, máy cho sang khâu căn móng nhưng không báo **Đúng khoảng cách**. Khi chưa thấy gì, khâu 1 chờ 4 giây rồi cũng cho đi tiếp để không giữ chân người dùng. Trong video, mấy giây đầu máy chưa có số khoảng cách.

### Giới hạn

- **Chưa thử trên iPhone thật.** Mọi thay đổi mới chỉ được biên dịch, kiểm bằng phép thử và xem trên Simulator, nơi không có camera và LiDAR.
- Lượt quét nhanh nhất giờ mất khoảng 2,5 giây vì đi đủ ba khâu. Bản 29 có thể xong trong nửa giây nếu mọi thứ đã đúng chỗ. Đây là đánh đổi có chủ ý.
- Các mốc thời gian 0,3 · 0,35 · 0,45 · 0,7 · 0,9 · 1,2 giây là lựa chọn ban đầu, chưa chỉnh theo người dùng thật.
- Khung ngắm rộng dần chỉ đổi phần hiển thị. Phép đo vẫn cần móng nằm trong khoảng 6 mm quanh tâm khung hình như bản 29, nên khâu căn móng vẫn đòi tay khá vững.
- Hình camera không được làm chậm hay chống rung. Thứ đi chậm lại là trình tự của máy.
- Nguyên nhân đứng hình khi mở camera là suy đoán từ mã và từ video. Cần quay lại video trên iPhone để xác nhận đã hết.
- Mẹo cho trường hợp máy chưa đo được tới móng vẫn là mẹo của bản 29, viết ngắn lại. Chưa có số liệu thật cho biết mẹo nào hiệu quả.
- Bản này không đổi cách tính số đo, nên không có kết luận nào về sai số.
- Popup che một dải ở đáy hình camera. Móng nằm ở giữa hình nên không bị che, phần bị che là thân ngón.
- VoiceOver đọc được popup và thanh ba khâu. Chưa thử cả luồng quét bằng VoiceOver.
- Ở hồ sơ hai tay, lần đầu vào trang, nút **Chụp vòm 10 móng** bị thanh lưu che một phần, cuộn một chút là thấy.
- Luồng chụp vòm vẫn cần hai đến ba lần chạm cho mỗi móng, như ghi chú bản 29.

### Kiểm tra bản 30

| Kiểm tra | Kết quả |
|---|---|
| Thuật toán Swift và 13 bài Python, chạy trên Linux của CI | 1041 kiểm tra Swift đạt. Bản 29 có 923 |
| Measurement checks trên CI, gồm kiểm kiểu bằng SDK iPhone | [Đạt](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51902576676) tại `e2a5969` |
| Simulator full | [Đạt](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51903504746) tại `e2a5969`: 11 bài thao tác giao diện, trong đó có bài mới mở màn quét và quay lại. Sáu trạng thái của popup quét, màn duyệt ảnh chụp có nút **Lưu số đo**, màn kết quả, cỡ chữ lớn, bốn khung tay và bước đo hai vạch trên ảnh |
| Gói iPhone | [Đạt](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51903500735) tại `e2a5969`. `NailMeasure-0.17.0-30.ipa`, 11.154.656 byte, ARM64, iOS 17+, chưa ký, SHA-256 `e448339fc5ee313f03898ac6ee43b8883e1c5e7c51a8ac127b3e09b1a3a08760`. Gói mã hoá được giải mã trên máy nhận, mã băm khớp với CI. Gói không chứa mã thử của Simulator |
| iPhone thật | **Chưa thử** |

## 0.16.0 · Bản 29 · Một nền tối, một nút sáng, mốc 3 chọn đường mép và nhật ký thử thực tế

**Trạng thái** · Đã dựng trên CI bằng Xcode 26.6 và có IPA chưa ký. Measurement checks và Simulator full đạt tại `fe92c8c`. Gói iPhone dựng từ `5ece93f`, chỉ khác `fe92c8c` ở tệp ghi chú (`CHANGELOG.md`, `README.md`, `docs/`). Chưa thử trên iPhone thật. Mọi con số về bộ dò mép đo trên ảnh vẽ, chưa có ảnh móng thật.

**Vì sao có bản này** · Bản 28 chặn được số sai trên ảnh vẽ, nhưng chưa có số đo nào trên móng thật. Bản 29 làm hai việc. Một là dọn giao diện: mọi màn hình dùng chung một nền tối, một nút sáng và một màu tín hiệu, ít chữ hơn, không còn ảnh trang trí và cách gọi "AI". Hai là chuẩn bị cho đợt thử thực tế: mỗi ảnh vòm để lại đủ dữ liệu để biết vì sao số đo lệch thước, và gửi được trong một lần bấm.

**Cách dùng** · Luồng đo không đổi. Ba điểm mới:

- Khi app báo **Ảnh có hai đường mép**, có hai nút: **Chụp ảnh khác**, hoặc **Tự đặt mốc 3**. Chọn mốc 3 thì chạm lên **mép trước** của móng, là đường nằm dưới. Đường xanh bám theo mép đi qua mốc đó.
- **Thử thực tế**: ở trang chủ mở **Tùy chọn** (nút thanh trượt góc trên bên phải), bật **Ghi nhật ký thử**. Đo xong, quay lại đó bấm **Gửi nhật ký thử**.
- Khi nhật ký thử đang bật, trang hồ sơ có thêm ô **Đối chứng** để nhập số đo bằng thước của cả bàn tay trong một lượt.

![Bản 28 và bản 29: trang chủ và màn đo trên kính](docs/0.16.0-29/so-sanh-giao-dien.png)

![Bản 28 và bản 29: hướng dẫn chụp vòm và ảnh có hai đường mép](docs/0.16.0-29/so-sanh-chup-vom.png)

![Mốc 3, mục Thử thực tế, bảng nhập đối chứng và sai lệch trong hồ sơ](docs/0.16.0-29/thu-thuc-te.png)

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

## 0.15.1 · Bản 28 · Bộ dò mép không còn bám nhầm mép bàn, bóng đổ và viền sau của móng

**Trạng thái** · Đã dựng trên CI bằng Xcode 26.6 và có IPA chưa ký. Measurement checks và Simulator full đạt tại `24269e9`. Gói iPhone dựng từ `e1310f3`, chỉ khác `24269e9` ở tệp ghi chú (`CHANGELOG.md`, `README.md`, `docs/`). Chưa thử trên iPhone thật. Bộ dò mép mới được kiểm trên ảnh vẽ, chưa có ảnh móng thật.

**Vì sao có bản này** · Sau khi bản 27 có IPA, phần mới được soát mã độc lập và thử trên các ảnh vẽ khó hơn. Kết quả: bốn lỗi thật và ba tình huống mà bộ dò mép cho số sai mà không báo. Bản 28 sửa tất cả những gì sửa được tại chỗ, và ghi rõ phần còn lại.

**Cách dùng** · Không đổi so với bản 27: **Đo kết hợp**, chạm hai mép móng, xem đường xanh, **Áp dụng cho ngón này**. Hai điểm mới cần biết:

- Khi chụp, **hạ ống kính ngang đầu ngón hoặc thấp hơn một chút**, đến khi không còn thấy mặt móng. Nhìn từ dưới lên một chút vẫn đúng. Nhìn chếch xuống thì sai.
- App có thêm lời từ chối **Ảnh có hai đường mép**. Nghĩa là ảnh thấy cả mặt móng. Chụp lại thấp hơn, hoặc bấm **Đường xanh lệch? Tự đặt mốc 3** và đặt mốc 3 lên mép trước của móng.

| Mép bàn phía sau ngón | Ảnh thấy mặt móng |
|---|---|
| ![Đường xanh bám mép móng, không bám mép bàn](docs/0.15.1-28/sizer-trace.png) | ![App từ chối ảnh có hai đường mép](docs/0.15.1-28/sizer-double.png) |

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

## 0.15.0 · Bản 27 · Đo kết hợp, máy tự dò mép vòm trên ảnh

**Trạng thái** · Đã dựng trên CI từ `c30c039` bằng Xcode 26.6 và có IPA chưa ký. Measurement checks, Simulator full và gói iPhone đều đạt trên cùng mã đó. Chưa thử trên iPhone thật. Phần dò mép mới được kiểm trên ảnh vẽ, chưa có ảnh móng thật.

**Lỗi đã biết của IPA bản 27** · Tìm thấy sau khi bàn giao, sửa ở bản 28. Lượt chụp vòm tự mở lại sau mỗi lần **Đo lại**. Đường mép bàn hoặc bóng đổ phía sau ngón có thể kéo lệch đường dò: trên ảnh vẽ, cung thiếu 2,6 đến 4,0 % hoặc thừa tới 17,8 %, không báo. Ảnh thấy cả mặt móng làm đường dò bám viền sau, cung thừa 3 % trở lên, không báo. Trên iPhone màn 4,7 inch, nút **Đường xanh lệch? Tự đặt mốc 3** nằm dưới mép màn hình. Khi dùng bản 27, hãy so đường xanh với mép trước của móng trước khi áp dụng.

**Cách dùng** · Trang chủ có thêm **Đo kết hợp**. Đo bề ngang mười ngón trên kính như cũ. Xong ngón cuối, app tự chuyển sang chụp vòm từng ngón: đặt tay lên mép bàn, đầu ngón hướng vào camera sau, dựng máy thẳng đứng và giữ yên để máy tự chụp. Trên ảnh, chạm **hai mép móng**, chỗ móng gặp da. Máy tự vẽ đường xanh theo mép trên. Đường xanh trùng mép thì bấm **Áp dụng cho ngón này**, app sang ngón kế. Đầu trang ghi **Vòm · 2/10**.

| Trang chủ | Lượt chụp vòm nối tiếp | Đường dò mép |
|---|---|---|
| ![Trang chủ có Đo kết hợp](docs/0.15.0-27/sizer-home.png) | ![Vòm 1/10](docs/0.15.0-27/sizer-combined.png) | ![Đường xanh bám mép móng vẽ](docs/0.15.0-27/sizer-trace.png) |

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

## 0.14.0 · Bản 26 · Tự lưu từng ngón, đo kiểm ngón sát ranh, hồ sơ thành dòng số, đo vòm qua ba mốc

**Trạng thái** · Đã dựng trên CI từ `9c5a3f4` bằng Xcode 26.6 và có IPA chưa ký (SHA-256 `c959b80ccd19e984b5e4bd1cb2c32b7a02521b3d2b5f6979c5818a87d2eae3f8`). [Measurement checks](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51390181244) và [gói iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51390749222) đạt. [Simulator full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51390295071) hỏng một bài trong chín, `testPauseAndResume`: mở lại lượt đo dở thì ngón đầu tiên không được AI mở sẵn thước. Lỗi này sửa ở bản 27. Chưa thử trên iPhone thật.

**Cách dùng** · Chọn **Đo cả hai tay**, **Tay trái** hoặc **Tay phải**, đặt ngón và căn hai vạch như bản 25. Muốn chỉnh một mép thì vuốt ở bất kỳ đâu trên nửa kính bên đó, phía trên đầu ngón. Giữ nút −/+ để chạy liên tục. Mỗi ngón bấm xong được ghi ngay. Ngón cuối mở thẳng hồ sơ, bấm **Xong** để về trang chủ.

**Khi có dấu cảnh báo** · Bấm **Đo kiểm**. App chỉ mời lại những ngón đó, mở vạch lệch khỏi số cũ và ẩn số. Căn lại bằng mắt rồi bấm **Ghi lượt kiểm**. Hai lượt cách nhau không quá 0,5 mm được lấy trung bình. Có thể bỏ qua bước này.

**Khi phải dừng giữa chừng** · Cứ thoát. Lần sau bấm **Đo tiếp** ở trang chủ.

**Đo vòm bằng ảnh** · Mở một ngón trên hồ sơ, bấm **Đo vòm**. Đặt bàn tay lên mép bàn, dựng máy thẳng đứng ngang tầm đầu ngón. Thẻ **Nghiêng** phải nằm trong dải sáng thì máy mới tự chụp. Chụp xong, chạm lần lượt mép trái, mép phải rồi một điểm trên mép trên của móng, gần giữa. Kéo mốc cho đường xanh trùng mép móng rồi bấm **Áp dụng cho ngón này**.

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

**Giới hạn**

- **Chưa thử trên iPhone thật và chưa có số đo đối chứng**, nên chưa kết luận được sai số tăng hay giảm so với bản 25.
- Hai lượt của cùng một người có thể lệch cùng một kiểu, ví dụ do nhìn xiên. Đo kiểm chỉ làm bớt phần lệch ngẫu nhiên. Muốn biết sai số vẫn cần **Đối chứng**.
- App chỉ giữ một lượt dở. Bắt đầu lượt khác thì lượt dở cũ bị thay sau ngón đầu tiên được ghi.
- Hồ sơ cũ chỉ đổi được vòm khi bảng mã và quy tắc tính còn giống hôm nay. Hồ sơ ảnh cũ vẫn chỉ xem.
- Vùng vuốt rộng hơn nên lòng bàn tay chạm nhầm có thể kéo vạch. Phần này và tốc độ khi giữ nút −/+ phải thử trên máy thật.
- Vòm vẫn được coi là một cung tròn. Móng vuông hơn có cung thật dài hơn số app đưa ra: cùng bề ngang và vòm 0,23, nửa elip dài hơn cung tròn khoảng 4,5%. Chỉ **Đối chứng** bằng băng dính mới cho biết móng của mình lệch bao nhiêu.
- Thẻ **Nghiêng** đo độ nghiêng của máy, không đo ngón. Nó chỉ đúng khi ngón nằm ngang trên bàn. Mốc trái và mốc phải vẫn do người dùng đặt vào chỗ móng gặp da.
- Ngưỡng báo vòm khác thường lấy từ ba hình vòm của chính app, không phải thống kê trên người. Nó chỉ để hỏi lại một lần.
- Thẻ **Nghiêng** không hiện trong Simulator vì không có cảm biến, nên phần này chưa có bài kiểm tra giao diện.

| Kiểm tra | Kết quả |
|---|---|
| Thuật toán Swift, chạy bằng Swift 6.2.4 trên Linux, ngoài CI | 729 kiểm tra đạt. Bản 25 có 550 |
| Công cụ Python | 13 bài đạt |
| Cú pháp mọi tệp Swift của app và bài giao diện | Đạt |
| Kiểu dữ liệu của các màn đã sửa, gồm cả màn chụp vòm, đặt mốc và quét LiDAR | Đạt với một bản khai báo SwiftUI rút gọn tự viết. Năm lỗi cố ý cài vào đều bị bắt. Chỉ để lọc lỗi sớm, không thay cho SDK của Apple |
| Công cụ đo khoảng cách hai vạch trên ảnh | Đạt trên ảnh gốc bản 25: 201 điểm ảnh, đúng 11,1 mm |
| SDK iPhone · gói iPhone | Đạt trên CI tại `9c5a3f4`, Xcode 26.6 |
| Simulator full | **Hỏng một bài trong chín**: `testPauseAndResume`. Tám bài còn lại đạt |

Bản vẽ hồ sơ trước và sau, lý do đổi và các bước thử trên iPhone ở [ghi chú bản 26](docs/0.14.0-26/RELEASE.md).

## 0.13.0 · Bản 25 · Thước kẹp trên kính bám theo ngón và AI cá nhân mới

**Cách dùng** · Ở màn hình chính chọn **Đo cả hai tay**, **Tay trái** hoặc **Tay phải**. Đặt iPhone nằm phẳng ở nơi đủ sáng. Đặt đệm ngón lên hình móng, móng ngửa lên, giữ yên nửa giây. Hai vạch xanh chạy tới ngón. Nhắm một mắt và nhìn thẳng từ trên xuống. Dùng tay kia kéo ô **Mép trái** và **Mép phải** cho từng vạch chạm chỗ móng gặp da ở nơi rộng nhất, rồi bấm nút hồng. Từ ngón thứ hai, hai vạch đã mở sẵn theo bàn tay bạn.

**Khi số đo lạ** · Nếu một ngón cách xa các ngón đã đo, nút hồng đổi thành **Vẫn ghi … mm** và dòng nhắc chuyển màu cam. Xem lại hai mép, hoặc bấm lần nữa để giữ số đó.

| Hạng mục | Cách dùng 0.12.0 (24) | Thay đổi ở 0.13.0 (25) | Lợi ích cụ thể |
|---|---|---|---|
| AI gợi ý độ mở | Dựa vào độ lớn vùng chạm. Phải tự căn hai ngón mẫu, từ ngón thứ ba mới có gợi ý, và gợi ý có thể không hiện | Mô hình theo bàn tay: mười móng của một người to nhỏ theo nhau. Gợi ý có từ ngón thứ hai, luôn hiện, kèm khoảng chưa chắc dạng **±** | Ít phải kéo xa. Tay thứ hai thường chỉ cần kiểm tra lại |
| Vùng chạm | Dùng để đoán bề ngang | Chỉ dùng để biết ngón nằm ở đâu | iPhone báo độ lớn vùng chạm theo bậc khoảng 4 mm bề ngang, thô hơn khoảng cách 1 mm giữa hai cỡ móng |
| Lấy tâm | Giữ 0,38 giây, khóa một lần. Xê dịch ngón thì phải bấm **Đặt lại tâm** | Giữ 0,3 giây. Hai vạch bám theo khi ngón trượt quá 0,5 mm hoặc nhấc lên đặt lại, giữ nguyên độ mở và phần đã chỉnh | Không mất công căn lại khi lỡ xê dịch ngón |
| Thói quen nhìn lệch | Không xét | Khi các ngón trước đều cần dịch về một phía, ngón sau lệch sẵn về phía đó, tối đa 2 mm | Bớt một lần kéo cho mỗi ngón khi mắt không nằm đúng trên ngón |
| Điều khiển | Thanh trượt, nút −/+ 0,2 mm, hai mũi tên dịch, **Đặt lại tâm**, hai ô **Mép**, nút AI nằm giữa vùng đo | Thước cuộn 0,1 mm, nút −/+ 0,1 mm, hai ô **Mép**, một nút đặt lại. Nhãn AI chuyển lên cạnh số đo | Bỏ thanh trượt và hai mũi tên dịch. Nút đặt lại chỉ hiện khi đã chỉnh. Vùng đo chỉ còn hai vạch và hai ô kéo |
| Rung | Một nhịp mỗi 0,5 mm | Một nhịp mỗi 0,1 mm khi kéo chậm, thưa bớt khi kéo nhanh. Thêm một nhịp khi vạch bắt được ngón và một nhịp cảnh báo khi số lạ | Chỉnh từng nấc mà không cần nhìn số |
| Số đo khác thường | Chỉ gắn dấu cảnh báo ở trang kết quả | Hỏi lại một lần ngay lúc bấm, khi đã có ít nhất hai ngón khác để so | Thấy lỗi căn nhầm viền ngón trước khi sang ngón sau |
| Nhìn thẳng | Một dòng nhắc | Vòng ngắm phía trên đầu ngón, hướng dẫn nhắm một mắt, và dòng nhắc liếc lại cả hai mép trước khi bấm | Giảm lệch do nhìn xiên và do dịch đầu giữa hai lần chỉnh |
| Tiến độ | Chữ **Ngón 3 / 10** | Thêm hàng vạch nhỏ, mỗi ngón một vạch | Nhìn là biết đã đo đến đâu |
| Chuyển động | Vạch đổi chỗ tức thì | Vạch và thước cuộn trượt sang cỡ của ngón mới, số đo đổi kiểu đồng hồ, vòng sáng mời đặt ngón. Trên iOS 26 các nút dùng nền kính | Dễ theo dõi máy vừa làm gì |
| Cạnh dưới màn hình | Vuốt nhầm có thể về màn hình chính | Trong màn đo, cử chỉ cạnh dưới cần vuốt hai lần và thanh Home được ẩn | Đặt ngón từ dưới lên ít bị thoát app |
| Nhớ mẫu | Lưu mẫu vùng chạm | Lưu độ mở đã xác nhận. Lần sau hai vạch mở gần đúng cỡ cũ. Vẫn mặc định tắt. Mẫu lưu từ bản cũ vẫn dùng được | Đo lại cho cùng một người nhanh hơn |
| Thử độ lặp lại | A và B đều dùng thanh trượt | A dùng thước cuộn, tâm cố định. B có thêm hai ô **Mép** và vạch bám ngón | Vẫn so được hai cách căn |

Tùy chọn **Rung khi thao tác** và **Giảm chuyển động** của máy được tôn trọng. Hồ sơ cũ, Sổ móng, bảng mã tip, chọn vòm, đo vòm bằng ảnh và chế độ camera không đổi. Hai đại lượng **ngang ước tính** và **cung ước tính** vẫn tách riêng.

**Giới hạn**

- **Chưa thử trên iPhone thật.** Chưa có số đo đối chứng, nên chưa kết luận được sai số tăng hay giảm so với bản 24.
- AI chỉ mở sẵn thước. Sau một ngón, khoảng chưa chắc của ngón kế còn khoảng ±1 mm. Người đo vẫn căn hai mép và quyết định.
- Tham số AI lấy từ tài liệu nhân trắc, chưa phải từ hồ sơ đo thật của app.
- Vạch bám ngón, vòng ngắm và nhịp rung chỉ kiểm được trên máy thật.

Cả ba lượt đều đạt trên [6a9c4fd](https://github.com/moc-sinh/NailMeasure-iOS/commit/6a9c4fd8bc2f9ce5a789a6495fba91d93f13bef6), gồm bản sửa để nút **Đặt lại** không hiện chỉ vì thước bám theo ngón. Không dùng lại lượt bị hủy trên mã trước đó.

| Kiểm tra | Kết quả | Chờ máy | Thực thi |
|---|---|---:|---:|
| [Thuật toán · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51314540256) · Incredibuild Linux x64 | 550 kiểm tra Swift, 13 bài Python đạt | 4 giây | 10 giây |
| [SDK iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51314540256) · macos-26 | Đạt | 7 giây | 52 giây |
| [iPhone build](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51314554380) · macos-26 | Gói ARM64 đạt | 9 giây | 111 giây |
| [Simulator · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51314547906) · macos-26 | 7 bài giao diện đạt, 0 lỗi | 4 giây | 1.040 giây |

**IPA bàn giao riêng** · `NailMeasure-0.13.0-25.ipa` · 12.289.650 byte · iOS 17 trở lên, chưa ký. Đã kiểm tra cấu trúc ZIP, phiên bản, kiến trúc, mô hình Core ML, tài nguyên và đối chiếu SHA-256 với nhật ký dựng iPhone.

`b30887a5cf58ba5faf6004578ce76bf3b108e4a06b664f1ebe9a9b32a0ae9f75`

Ảnh minh họa lấy từ lượt Simulator đầy đủ. Chưa kiểm tra cảm ứng, rung, độ bám ngón và sai số trên iPhone thật.

Chi tiết, lý do đổi, công nghệ đã xem xét và bảng kiểm tra ở [ghi chú bản 25](docs/0.13.0-25/RELEASE.md).

## 0.12.0 · Bản 24 · Quét LiDAR theo nhóm mẫu khớp nhau

**Cách dùng** · Vào **Đo bằng camera → Quét một móng**. Úp tay trên bàn, giữ máy cách móng khoảng 30 cm sao cho chấm trắng nằm trong vạch sáng ở góc trên bên trái khung hình. Giữ yên đến khi đủ 4 đèn xanh. Thẻ **Ngang thẳng · Dài** hiện ngay trên khung hình khi xong.

**Khi chưa đo được** · Chạm **Cách quét**. Mục **Lượt quét vừa rồi** đếm số khung hình bị loại theo từng lý do. Bấm **Sao chép báo cáo** rồi gửi kèm khi cần hỗ trợ. Báo cáo chỉ gồm số đếm, dòng máy và phiên bản iOS, không có ảnh.

| Hạng mục | Cách dùng 0.11.0 (23) | Thay đổi ở 0.12.0 (24) | Lợi ích cụ thể |
|---|---|---|---|
| Gom mẫu | Cần 4 khung hình liên tiếp đều đạt. Một khung lỗi xóa hết mẫu đã có | Giữ mẫu đạt trong 2,4 giây. Lưu khi có 4 mẫu khớp nhau và chúng chiếm ít nhất hai phần ba số mẫu | Một khung mờ hoặc lóa không bắt giữ lại từ đầu |
| Móng nghiêng | Loại mẫu khi đầu ngón chúc quá khoảng 9° | Chỉ giới hạn chặt chiều nghiêng sang hai bên, khoảng 11°, vì nó làm hẹp bề ngang. Đầu ngón chúc tới khoảng 27° vẫn nhận và có ghi chú về chiều dài | Tay đặt tự nhiên trên bàn không bị báo **Móng đang nghiêng** liên tục |
| Độ sâu | Phải có đủ điểm ngay giữa móng | Khi giữa móng thiếu điểm, lấy độ sâu của chính đầu ngón sát quanh móng và ghi rõ nguồn. Mặt bàn phía sau không được dùng | Vẫn ra số khi móng bóng làm mất điểm ở giữa |
| Khoảng cách | 19–38 cm, khuyên 25 cm | 22–42 cm, khuyên 30 cm. Không gần hơn mức ống kính lấy nét được trên từng đời máy | Tránh vùng ống kính chưa nét và vùng LiDAR đọc kém |
| Mép móng | Mốc hít vào đường tương phản mạnh nhất trong 16% bề ngang, có thể là viền ngón | Chỉ nhận đường ở xa khi phía ngoài nó còn một đường viền nữa. Vị trí mép tính tới phần nhỏ của điểm ảnh | Bớt trường hợp hai chấm xanh nằm trên da |
| Số đo khác thường | Lưu thẳng | Bề ngang nằm ngoài khoảng thường gặp của ngón đó thì dừng lại để kiểm tra hai chấm | Có cơ hội thấy mốc đặt sai trước khi lưu |
| Màn hình quét | Chấm xanh nhảy theo từng khung, chữ **2/4 mẫu** | Chấm trượt theo móng, mỗi mẫu một đèn và một nhịp rung nhẹ, thước báo khoảng cách, thẻ số đo hiện trên khung | Biết đang gần, xa hay đủ mà không cần đọc chữ |
| Khi chưa đo được | Một dòng nhắc chung | **Cách quét** liệt kê lý do loại khung, có nút sao chép | Một lần sao chép đủ để biết khâu nào đang chặn |
| Lịch sử và CSV | 15 cột | Thêm cột `depth_source` ở cuối, ghi nơi lấy độ sâu | Lọc được số đo lấy độ sâu quanh móng |

Trên iOS 26, các nút tròn và thẻ trong màn hình quét dùng nền kính của hệ thống. Trên iOS 17 và 18 vẫn là nền mờ như bản trước. Tùy chọn **Rung khi thao tác** và **Giảm chuyển động** của máy được tôn trọng.

**Giới hạn**

- **Chưa thử trên iPhone thật.** Chưa có số đo đối chứng, nên chưa kết luận được sai số tăng hay giảm so với bản 23.
- Độ sâu của một ngón tay là số máy nội suy. Nếu LiDAR không tách được ngón khỏi mặt bàn, khoảng cách có thể dài hơn thực tế cỡ bề dày ngón. Ước tính trên giấy: 11 mm ở 30 cm tương ứng khoảng 4%, tức khoảng 0,5 mm trên móng 12 mm. Dòng **Nền quanh ngón thấp hơn móng** trong báo cáo cho biết máy có tách được hay không. Hãy so một móng với thước trước khi chọn size.
- Quy tắc cũ là không ra số khi giữa móng thiếu độ sâu. Bản này nới thành: được lấy độ sâu của đầu ngón sát quanh móng, có ghi **độ sâu ở da sát móng** trong kết quả, lịch sử và CSV. Khi cả vùng quanh móng cũng không có độ sâu thì vẫn không ra số.
- Số đo LiDAR vẫn là ngang thẳng và chiều dài nhìn từ trên xuống. Đầu ngón chúc xuống làm chiều dài ngắn hơn thực tế. Chưa quy đổi sang cung.
- Khoảng bề ngang thường gặp lấy từ [số đo móng người lớn của Jung và cộng sự 2015](https://pmc.ncbi.nlm.nih.gov/articles/PMC4659990/). Móng trẻ em hoặc móng rất rộng sẽ được hỏi lại, vẫn lưu được sau khi xác nhận.
- Mô hình tìm viền móng chưa đổi. Tác giả mô hình không công bố chỉ số chất lượng.
- Lọc độ sâu của Apple vẫn bật khi quét và có thể nội suy điểm khuyết.

**Kiểm tra bản 24**

Các lượt dưới đây dùng cùng [mã nguồn 47c17b9](https://github.com/moc-sinh/NailMeasure-iOS/commit/47c17b99cd2ae408f656c3572aac2f362916c026). Không dùng lại lượt của bản 23.

| Kiểm tra | Kết quả | Chờ máy | Thực thi |
|---|---|---:|---:|
| [Thuật toán · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51299416490) · Incredibuild Ubuntu x64 | 532 kiểm tra Swift và 13 bài Python đạt | 461 giây | 13 giây |
| [SDK iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51299416490) · macos-26 | Đạt | 6 giây | 55 giây |
| [iPhone build](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51299423845) · macos-26 | Đạt | 4 giây | 139 giây |
| [Simulator · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51299430607) · macos-26, iOS 26.5 | 7 bài UI đạt, 5 trạng thái quét, kết quả, chữ lớn, thước và hồ sơ | 4 giây | 1.091 giây |

Các bài mới gồm: mốc không bị kéo ra viền ngón, gom mẫu qua khung lỗi, hai nhóm số đo ngang nhau không được chốt, độ sâu lấy từ đầu ngón thay vì mặt bàn, bề ngang khác thường phải hỏi lại. Dữ liệu trong các bài này là mô phỏng. Ảnh giao diện trong thư mục này chụp từ Simulator với ngón tay minh họa.

Đã biết, chưa sửa: ở cỡ chữ trợ năng rất lớn, thẻ khoảng cách xuống hai dòng và che chấm đầu móng. Khi lưu xong có hai nhịp rung liền nhau.

**Tệp bàn giao riêng** · `NailMeasure-0.12.0-24.ipa` cho iPhone từ iOS 17, ARM64, chưa ký · 12.248.117 byte. Đã kiểm tra cấu trúc gói, phiên bản, tài nguyên và mã SHA-256.

`6ee553be6c42724e6038fb93e3d194d2a1ba5329ee17eade1737d8fe7d39f70f`

Xem [lý do đổi cách đọc LiDAR, các công nghệ đã xem xét và bài thử nhanh](docs/0.12.0-24/RELEASE.md).

## 0.11.0 · Bản 23 · Sổ móng và tự chụp theo khung

**Tự chụp** · Căn ngón vào khung, giữ yên và theo dõi thanh tiến độ. Khi mất viền hoặc thay đổi vị trí quá nhiều, máy cần lấy lại mẫu. Vẫn có nút chụp ngay. Tự chụp giúp lấy ảnh, còn kết quả mm phụ thuộc vào độ sâu hợp lệ.

**Sổ móng** · Mở biểu tượng đồng hồ ở trang chủ rồi chọn một hồ sơ đo trên kính. Với hồ sơ hai tay, chạm tên tay hoặc vuốt ngang để lật trang. Chạm từng ngón để xem chi tiết. **Chia sẻ trang** tạo ảnh riêng cho tay đang xem. **Bảng mã tip** giải thích cỡ móng giả. Trong bảng mẫu của ứng dụng, mã 1 tương ứng với tip rộng 16 mm. Cỡ này có thể khác giữa các hãng.

| Hạng mục | Cách dùng 0.10.2 (22) | Thay đổi ở 0.11.0 (23) | Lợi ích cụ thể |
|---|---|---|---|
| Quét một móng hoặc 10 móng | Máy lấy 4 mẫu chính diện. Nếu video thiếu điểm, cần bấm chụp | Vẫn lấy 4 mẫu. Khi viền rõ và giữ ổn định khoảng 0,85 giây nhưng chưa đủ mẫu, máy tự chụp ảnh LiDAR để kiểm tra | Bớt phải bấm chụp khi đang giữ ngón |
| Ảnh bốn ngón và ngón cái | Giữ tay khớp các ô, nhìn vòng tiến độ trên nút chụp | Thêm thanh phần trăm trên khung hình. Kiểm tra tối và lóa từng vùng móng. Lọc sâu bật sẵn, có thể tắt trong Cách đo | Dễ nhận ra lúc cần điều chỉnh ánh sáng trước khi chụp |
| Ảnh vòm từ đầu ngón | Căn rồi bấm máy ảnh hệ thống | Căn đường cong theo nét đứt, giữ ổn định khoảng 0,85 giây để tự chụp. Có nút chụp tay và tùy chọn tắt tự chụp | Rảnh tay khi đặt đầu ngón, sau đó vẫn kiểm tra và đặt ba mốc |
| Nhận diện màu và viền | Tìm móng trên ảnh gốc | Khi chưa tìm thấy viền, thử lại trên bản phối nhẹ sáng tối, tương phản và độ bão hòa nếu điều kiện cho phép | Có thêm cơ hội nhận viền tương phản thấp, giữ ảnh gốc để kiểm tra |
| Hồ sơ trên kính | Danh sách ngày và các dòng số đo | Bìa sổ, trang từng tay, hình tip theo chiều rộng danh nghĩa, mã và chiều rộng cạnh số đo cung | Nhìn riêng số đo của mình và cỡ tip gợi ý |
| Bảng mã và chia sẻ | Xem mã, sao chép chữ hoặc gửi CSV | Tra 10 cỡ bằng hình, lưu bảng cỡ cùng hồ sơ mới, chia sẻ trang đang mở dưới dạng ảnh | Gửi riêng một tay mà không cần kèm trường dữ liệu thiết bị trong CSV |

**Giới hạn** · Hình tip là minh họa tương đối. Bảng mẫu cộng đệm 0,25 mm vào cung ước tính trước khi chọn tip. Số đo LiDAR vẫn là ngang thẳng và chiều dài, không tự quy đổi sang cung. Khi thiếu độ sâu, không tự tạo số mm. [Bộ lọc của Apple](https://developer.apple.com/documentation/avfoundation/avcapturedepthdataoutput/isfilteringenabled) có thể nội suy điểm khuyết và ảnh hưởng kết quả. Chụp vòm dùng hình dạng đường biên, có thể nhầm nền cong. Ảnh đã cháy sáng hoặc mất nét vẫn cần chụp lại.

Chưa trực tiếp thử bản 23 trên iPhone thật về lấy nét, ghi ảnh LiDAR, nhận vòm, phản hồi rung, chia sẻ ảnh hay lưu khi cài đè. Chưa có số đo đối chứng để kết luận sai số giảm.

**Kiểm tra bản 23** · Các lượt dưới đây dùng cùng [mã nguồn fe07c44](https://github.com/moc-sinh/NailMeasure-iOS/commit/fe07c44997d7eeedb45ca0231c393b4d5f8b9151). Không dùng lại lượt của bản 22.

| Kiểm tra | Kết quả | Chờ máy | Thực thi |
|---|---|---:|---:|
| [Thuật toán · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51278119979) · Incredibuild Ubuntu x64 | 495 kiểm tra Swift và 13 bài Python đạt | 162 giây | 11 giây |
| [SDK iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51278119979) · macos-26 | Đạt | 5 giây | 38 giây |
| [iPhone build](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51278119830) · macos-26 | Đạt | 5 giây | 103 giây |
| [Simulator · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51278127528) · macos-26 | 7 bài UI đạt, đã kiểm tra mã 1 và 9, hồ sơ, 5 trạng thái quét và thước | 4 giây | 960 giây |

Core ML tìm được một móng trên hình minh họa Studio ghép với độ sâu mô phỏng và yêu cầu xác nhận tên ngón. Trên Simulator, khi chỉnh mép trái, mép phải giữ nguyên. Các ảnh giao diện và số đo trong hướng dẫn dùng dữ liệu mô phỏng.

**Tệp bàn giao riêng** · `NailMeasure-0.11.0-23.ipa` cho iPhone từ iOS 17, ARM64, chưa ký. Đã kiểm tra cấu trúc gói, phiên bản, tài nguyên và mã SHA-256.

`e1ca2192afc702727b3ddb93ed6b8f2a60408f50b822f7bda06a82970ee4a089`

## 0.10.2 · Bản 22 · Kiểm tra độ sâu trước khi mở ảnh

Trong **Quét một móng** hoặc **Quét 10 móng**, đặt tay phẳng, giữ yên rồi chọn **Chụp móng này** nếu cần xem lại. Kiểm tra các mốc trên móng trước khi lưu.

| Hạng mục | Cách dùng 0.10.1 (21) | Thay đổi ở 0.10.2 (22) | Lợi ích cụ thể |
|---|---|---|---|
| Chụp từng móng | Lấy một khung video kèm độ sâu chưa lọc | Ưu tiên ảnh LiDAR ở độ phân giải ảnh cao nhất của cấu hình đang dùng, bật lọc độ sâu. Nếu cần, kiểm tra tối đa 5 cặp video và độ sâu kế tiếp | Có thêm cơ hội lấy ảnh dùng được khi khung đầu thiếu điểm |
| Thiếu điểm đo | Có thể mở ảnh có sẵn mốc nhưng nút Lưu bị khóa | Kiểm tra vùng dưới móng trước khi mở ảnh. Có thể lấy thêm điểm trong vùng nhỏ quanh tâm nếu tâm vẫn có dữ liệu | Tránh yêu cầu người dùng căn mốc trên một ảnh thiếu độ sâu ngay từ đầu |
| Mép bên | Đường biên tương phản mạnh có thể kéo mốc ra da | Tìm thêm rãnh phía trong ở cả hai bên nếu có đủ dấu hiệu | Giảm nguy cơ chọn đường bao ngón thay cho mép móng, vẫn cần kiểm tra bằng mắt |
| Chụp lại | Phải đóng màn hình chỉnh mốc | Nút **Chụp lại** trên ảnh và hướng dẫn đổi khoảng cách, tránh lóa | Quay lại đúng ngón đang đo |

**Giới hạn** · [Lọc độ sâu của Apple](https://developer.apple.com/documentation/avfoundation/avcapturedepthdataoutput/isfilteringenabled) có thể nội suy điểm thiếu và ảnh hưởng số đo. Ứng dụng ghi trạng thái lọc trong CSV. Khi vẫn không đủ dữ liệu, không có kết quả mm. Ảnh chụp màn hình chỉ cho phép kiểm tra vị trí mép trên ảnh màu. Chưa kiểm tra độ sâu, tốc độ, độ nét, rung hoặc hiệu quả trên iPhone thật của bản này. Chưa có số đo đối chứng để kết luận sai số giảm.

**Kiểm tra bản 22**

| Kiểm tra | Kết quả | Chờ máy | Thực thi |
|---|---|---:|---:|
| [Thuật toán · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51276345167) · Incredibuild Ubuntu x64 | 476 kiểm tra Swift, 13 bài Python đạt | 80 giây | 10 giây |
| [SDK iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51276345167) · macos-26 | Đạt | 5 giây | 46 giây |
| [iPhone build](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51276279733) · macos-26 | Đạt | 4 giây | 90 giây |
| [Simulator · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51276124520) · macos-26 | 7 bài UI, 5 trạng thái quét và các kiểm tra thước đạt | 6 giây | 1.031 giây |

Thuật toán, SDK và IPA dùng [a0e2868](https://github.com/moc-sinh/NailMeasure-iOS/commit/a0e2868ef58ab8de2feff8bf2f16a337bd646b52). Simulator dùng [f22ec89](https://github.com/moc-sinh/NailMeasure-iOS/commit/f22ec89c187d62dc0e59e907dc2148db918a9069). Hai mã chỉ khác tên biến của dữ liệu kiểm tra trong `Tests/main.swift`. Mã ứng dụng và đầu vào của Simulator giống nhau.

**Tệp bàn giao riêng** · `NailMeasure-0.10.2-22.ipa` cho iPhone từ iOS 17, ARM64, chưa ký. Đã kiểm tra cấu trúc gói, phiên bản, tài nguyên và mã SHA-256.

`2df89ac7b4e1c5e622ff43078cdd3db199b60050e601e9d9cbadfd2c9ae70448`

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

## 0.10.0 · Bản 20 · Chọn móng trên hình bàn tay

**Đo trên màn hình** · Đặt iPhone nằm phẳng, chọn tay và đặt đệm ngón lên hình móng. Nhìn hình bàn tay cạnh tên ngón. Móng xanh có dấu tích là ngón cần đo. Căn và xác nhận hai ngón mẫu để AI có thể gợi ý độ mở cho ngón sau. Kiểm tra mép thật trước khi xác nhận.

**Quét một móng** · Vào **Đo bằng camera → Quét một móng**. Chọn tay trái hoặc phải. Úp tay như hình, chạm vào móng hoặc tên ngón. Kiểm tra tên trên nút quét rồi bấm để bắt đầu. Đưa đúng ngón vào giữa vòng, lăn nhẹ theo hướng dẫn. Khi quét 10 móng, hình bàn tay thay đổi theo từng ngón. Các chế độ trong mục này cần camera LiDAR.

**Chụp vòm** · Trong kết quả đo trên kính, chọn ngón rồi nhấn **Đo vòm**. Hình bàn tay đánh dấu đúng ngón. Hình nhìn từ đầu móng minh họa hướng quay mặt móng. Có thể chụp bằng camera sau hoặc chọn ảnh có sẵn.

| Hạng mục | Cách dùng 0.9.0 (19) | Thay đổi ở 0.10.0 (20) | Lợi ích cụ thể |
|---|---|---|---|
| Trang chủ | Hình thước chuyển động và nhiều lựa chọn đo | Ảnh nail hồng ánh ngọc, nền màu mận, nút đo một tay hoặc hai tay và mục camera riêng | Nhìn thấy ngay cách đo trên màn hình |
| Chụp với thẻ | Cần đặt thẻ, kiểm tra bốn góc và căn mép trên ảnh | Đã gỡ chụp thẻ, nhập ảnh kèm thẻ và thử màu trong luồng đó | Không cần tìm thẻ hay kiểm tra các góc thẻ |
| Chọn một móng | Đọc danh sách tên 10 ngón | Chạm trực tiếp vào móng trên hình bàn tay trái hoặc phải, hoặc chọn theo tên | Người chưa quen tên ngón có thể đối chiếu hình trước khi quét |
| Đặt và chụp ngón | Chủ yếu nhìn tên hoặc các vạch tượng trưng | Hình bàn tay có móng được đánh dấu ở thước, vòng quét, phần chụp ảnh và đo vòm | Kiểm tra được cả bên tay và vị trí ngón |
| Phản hồi | Rung khi căn tâm, đổi độ mở và lưu lượt quét | Thêm ánh sáng trên ảnh bìa, phản hồi khi chạm, rung theo mốc quét và dấu tích khi hoàn tất. Có công tắc **Tùy chọn → Rung khi thao tác** | Biết ứng dụng đã nhận thao tác và có thể tắt rung |
| Lịch sử | Hồ sơ ảnh nằm riêng trong mục chụp thẻ | Mở biểu tượng đồng hồ ở trang chủ để xem số đo ảnh cũ nếu còn trên máy | Đọc lại được hồ sơ trước đây mà không ghi đè tệp cũ |

**Giới hạn** · Bản thử nghiệm cho iPhone từ iOS 17. Đo trên màn hình và chụp vòm không cần LiDAR. Máy không có LiDAR đã mất cách đo bốn móng từ ảnh có thẻ. Hình bàn tay minh họa ngón cần đặt. Dấu tích trên móng được chọn không xác nhận camera đã nhận đúng ngón. Chưa thử trên iPhone thật các mức rung, lấy nét, lớp minh họa khi mở camera hệ thống, thao tác bằng hai tay và dữ liệu sau khi cài đè. Chưa có số đo đối chứng để kết luận sai số giảm.

**Kiểm tra bản 20**

- [Measurement checks · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51266748628) chạy trên [8f8b710](https://github.com/moc-sinh/NailMeasure-iOS/commit/8f8b710cd82f9eb09a715b255b42e7a582001cb7). Đạt 438 kiểm tra Swift, 13 bài Python và kiểm tra với SDK iPhone ARM64. Tệp hồ sơ ảnh mẫu giữ nguyên từng byte sau khi đọc. Số kiểm tra Swift thay đổi vì đã bỏ bộ kiểm tra của tính năng chụp thẻ. Incredibuild chờ 247 giây, chạy 38 giây. Kiểm tra SDK chờ 6 giây, chạy 50 giây.
- [IPA cho iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51266938685) dựng trên [292dacc](https://github.com/moc-sinh/NailMeasure-iOS/commit/292dacc5b244e0e437678ba7359e5c21730b6bce), chờ 4 giây, chạy 113 giây. So với 8f8b710, chỉ bổ sung khai báo CoreGraphics cho bài kiểm tra thước trên macOS sau khi gỡ bài kiểm tra thẻ. Mã ứng dụng, tài nguyên và Simulator giữ nguyên. Gói đã qua 438 kiểm tra Swift và 13 bài Python trên Mac. Đã đối chiếu phiên bản, nền tảng, tài nguyên, mô tả quyền camera và SHA-256. IPA chưa ký, bàn giao riêng. SHA-256 `18a9f1b857aef078d7cf4d9e0d30f6fb5f1350f51b96accafb19be85d80d6f91`.
- [Simulator · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51266757032) chạy trên mã 8f8b710, chờ 4 giây, chạy 1.117 giây. Đạt cả 7 bài giao diện, gồm đổi tay, chọn móng bằng hình và theo tên, bật tắt rung, gợi ý AI, lưu và mở lại hồ sơ. Đã đối chiếu ảnh thước 50 mm, độ mở 11 mm, hai ngón cái 14 mm và kiểm tra vạch đối diện đứng yên khi chỉnh riêng một mép. Ảnh dưới đây lấy từ Simulator. Ảnh bìa trong ứng dụng là ảnh minh họa tạo bằng AI.

| Trang chủ | Chọn ngón áp út trái | Chọn ngón cái phải |
|---|---|---|
| ![Trang chủ](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/nail-studio-0100/docs/0.10.0-20/sizer-studio.png) | ![Bàn tay trái](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/nail-studio-0100/docs/0.10.0-20/sizer-choose-left.png) | ![Bàn tay phải](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/nail-studio-0100/docs/0.10.0-20/sizer-choose-right.png) |

| Căn trên kính | Quét một móng | Chụp vòm |
|---|---|---|
| ![Gợi ý AI](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/nail-studio-0100/docs/0.10.0-20/sizer-prediction.png) | ![Vòng quét](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/nail-studio-0100/docs/0.10.0-20/scan-1.png) | ![Chụp vòm](https://github.com/moc-sinh/NailMeasure-iOS/raw/refs/heads/feature/nail-studio-0100/docs/0.10.0-20/sizer-profile-start.png) |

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

## 0.5.1 · Bản 15 · Đặt ngón khi iPhone nằm xuôi

Bản thử Phase 2.5 dành cho iPhone từ iOS 17. Đặt máy nằm phẳng, cạnh dưới gần người. Đặt nhẹ đệm ngón lên hình mờ, đầu ngón hướng lên trên màn hình. Dùng tay kia căn vạch ở chỗ rộng nhất. Tránh vuốt từ mép dưới vì iOS có cử chỉ về màn hình chính.

| Hạng mục | Cách dùng 0.5.0 (14) | Thay đổi ở 0.5.1 (15) | Lợi ích cụ thể |
|---|---|---|---|
| Tư thế | Đưa ngón từ cạnh trên, chỉnh ở dưới | Đặt ngón từ dưới lên. Nút và số ở phía trên | Máy nằm xuôi, tay đặt ngón không chắn nút |
| Ngón cái | Tìm tùy chọn ngang trong menu | Bấm **Đặt ngang** ngay trên màn đo. Tay trái vào từ trái, tay phải từ phải | Đổi hướng thước mà vẫn đọc chữ xuôi |
| Chuyển ngón | Xem tên và số thứ tự | Sơ đồ đánh dấu ngón hiện tại, nút báo ngón kế tiếp và lúc đổi tay | Biết đặt ngón nào sau mỗi lần xác nhận |
| Kết quả | Cuộn qua chi tiết từng ngón để lưu | Xem cung và mã theo hàng, mở chi tiết khi cần, nút lưu cố định bên dưới | Xem nhanh cả tay và lưu ngay |
| Vòm móng | Chỉnh ba mốc trên ảnh | Thêm kính lúp 2,5× và đường giữa hai mép | Thấy điểm đang chỉnh khi tay che ảnh |
| Khoảng cách mắt | Dùng PD giả định 62 mm | Có thể nhập PD hai mắt đã biết, quay về mặc định và xem nguồn theo ngón | Biết lúc nào camera dùng PD riêng hoặc phải dùng khoảng cách dự phòng |
| Kiểm tra lại | Cảnh báo nghiêng khi căn, chênh lệch luôn màu xanh | Hỏi lại khi xác nhận lúc máy nghiêng. Báo vàng nếu hụt hơn 0,3 mm hoặc dư hơn 0,5 mm so với đối chứng | Dễ tìm ngón cần đo lại |

**Ảnh từ iOS Simulator 26.5**

| Đặt dọc | Ngón cái trái | Ngón cái phải | Kết quả |
|---|---|---|---|
| ![Đặt từ dưới lên](https://github.com/minhdn-del/NailMeasure-iOS/raw/refs/heads/feature/iphone-ergonomics/docs/0.5.1-15/sizer-ruler.png) | ![Đặt từ trái](https://github.com/minhdn-del/NailMeasure-iOS/raw/refs/heads/feature/iphone-ergonomics/docs/0.5.1-15/sizer-thumb-left.png) | ![Đặt từ phải](https://github.com/minhdn-del/NailMeasure-iOS/raw/refs/heads/feature/iphone-ergonomics/docs/0.5.1-15/sizer-thumb-right.png) | ![Đủ năm hàng trên thanh lưu](https://github.com/minhdn-del/NailMeasure-iOS/raw/refs/heads/feature/iphone-ergonomics/docs/0.5.1-15/sizer-results.png) |

**Đã kiểm tra**

[Kiểm tra thuật toán và dữ liệu](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51211775923) gồm 356 kiểm tra Swift, 8 bài kiểm tra Python và kiểm tra biên dịch mã cho iPhone ARM64 từ iOS 17.

[Thử giao diện trên Simulator](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51212114606) gồm đặt ngón từ dưới, chạm vùng đo, đổi hướng hai ngón cái, quay lại, chuyển tay, căn lặp, chỉnh PD, đặt ba mốc vòm, nhập đối chứng, lưu và mở lại hồ sơ. Cả 4 bài đều qua. Với cỡ chữ và màn hình mô phỏng đã thử, cả năm ngón hiện phía trên thanh lưu. Trên ảnh gốc ở 460 ppi mô phỏng, thước 50 mm chiếm 905 pixel, khoảng mở dọc 11 mm chiếm 199 pixel và khoảng mở ngang 14 mm chiếm 253 pixel ở cả hai tay. Đây là số đo trên ảnh mô phỏng.

[IPA cho iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51211770774) được dựng từ [mã ứng dụng d2761b0](https://github.com/minhdn-del/NailMeasure-iOS/commit/d2761b0a65ac18d87b6a0fae4147acc13d18d3ac). Đã tải về và kiểm tra SHA-256, phiên bản, nền tảng, tài nguyên, quyền và cấu hình. Gói chưa ký, bàn giao riêng. SHA-256 là `59c854044c8cf380a69e47947a94ef0b6d8ed3a74f1661bc12782c57ceba7c6c`.

**Chưa thử trên iPhone thật**

Cần kiểm tra vị trí đặt tay, cử chỉ hệ thống ở cạnh dưới, việc chạm đồng thời khi giữ một ngón trên kính, độ sáng, cảnh báo nghiêng, camera trước, lấy nét đầu ngón, kích thước thước vật lý và Thu phóng màn hình. Xem [quy trình thử và đối chứng](https://github.com/minhdn-del/NailMeasure-iOS/blob/feature/iphone-ergonomics/docs/0.5.1-15/KIEM-THU.md).

**Giới hạn**

Camera trước mặc định tắt. Khoảng cách dự phòng là 330 mm. Chỉ nhập PD khi đã biết số đo hai mắt. Ba mốc vòm vẫn do người dùng chọn. Mô hình cung tròn, chiều cao ngón và bảng size mẫu có thể khác móng thật. Chưa có dữ liệu đối chứng của 15–20 người để kết luận sai số giảm. Giữ nguyên hệ số tính size, cần thử phom trước khi đặt móng.

## 0.5.0 · Bản 14 · Khoảng cách mắt và vòm móng trên iPhone

Bản thử Phase 2 chạy trên iPhone từ iOS 17. Ước tính khoảng cách mắt mặc định tắt. Vào **Tùy chọn** để bật, hoặc dùng trực tiếp thước của bản 13. Sau khi căn các ngón và chọn mức vòm chung, nhấn **Đo vòm** hoặc **Đối chứng** tại ngón cần thử.

| Hạng mục | Cách dùng 0.4.0 (13) | Thay đổi ở 0.5.0 (14) | Lợi ích cụ thể |
|---|---|---|---|
| Khoảng cách mắt | Dùng 330 mm cho mọi ngón | Tùy chọn camera trước ước tính khi mặt đủ thẳng và tín hiệu ổn định. Khi thiếu tín hiệu, dùng lại 330 mm | Thấy nguồn khoảng cách đã dùng cho từng ngón, vẫn đo được khi từ chối quyền |
| Vòm móng | Chọn một trong ba mức | Có thể chụp hoặc chọn ảnh đầu móng, phóng ảnh và chỉnh ba mốc. Hệ số từ ảnh thay cả hai hệ số vòm cũ | Thử riêng từng ngón và có thể quay về mức chọn tay |
| Đối chứng | Ghi kết quả ngoài ứng dụng để đối chiếu | Nhập cung thực đo bằng băng mỏng, xem phần dư hoặc thiếu. Khi dùng cảm biến hoặc ảnh, xem thêm kết quả tính theo cách cũ | So sánh hai công thức trên cùng độ mở, không phải căn lại |
| Hồ sơ và CSV | Lưu số đo màn hình và mã mẫu | Đọc được hồ sơ bản 13, ghi thêm nguồn khoảng cách, tỉ lệ vòm, cung đối chứng và chênh lệch | Phân tích theo ngón và thiết bị, không cần lưu ảnh trong hồ sơ |

**Đã kiểm tra**

[GitHub Actions](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51201981037) đã chạy đạt 204 phép kiểm tra Swift và 7 bài kiểm tra Python. Các bài thử gồm lọc tín hiệu mắt không ổn định, số đo quá hạn, đổi góc và tỉ lệ ảnh tổng hợp, bảo toàn hồ sơ bản 13 theo cấu trúc dữ liệu cũ và đọc CSV do Swift xuất.

[Ba bài kiểm thử trên Simulator iOS 26.5](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51201477590) đã đạt. Đã thử đo một tay, căn lặp, sửa ngón, hiển thị khoảng cách 300 mm giả lập, đặt ba điểm trên hình vòm minh họa, chỉnh đỉnh, nhập đối chứng 14 mm, lưu và mở lại hồ sơ. [Ảnh giao diện](https://github.com/minhdn-del/NailMeasure-iOS/tree/feature/iphone-phase2/docs/0.5.0-14) dùng số liệu mô phỏng. Giá trị dư 0,92 mm trong ảnh minh họa chỉ là kết quả của ca kiểm thử.

[IPA arm64](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51201483600) được dựng từ [mã ứng dụng e42c790](https://github.com/minhdn-del/NailMeasure-iOS/commit/e42c790febb78813526a204ab88636324536187a), tải về và kiểm tra phiên bản, quyền camera, dữ liệu cấu hình và SHA-256. Các thay đổi sau đó chỉ liên quan tới công cụ kiểm thử, phân tích và tài liệu.

**Chưa thử trên iPhone thật**

Chưa xác minh kích thước vật lý của thước, Display Zoom, cảm ứng khi giữ ngón trên kính, quyền camera, góc mặt, độ ổn định khi tay che camera, lấy nét đầu móng, chọn ảnh thật, độ sáng, thời gian thao tác và độ vừa khi đeo. [Quy trình đối chứng trên iPhone](https://github.com/minhdn-del/NailMeasure-iOS/blob/feature/iphone-phase2/docs/0.5.0-14/KIEM-THU.md) gồm cách kiểm tra cả khi tắt hoặc từ chối quyền.

**Giới hạn**

Khoảng cách hai đồng tử 62 mm, chiều cao ngón và hình vòm tròn là giả định. Khi ngoài 200–500 mm, ứng dụng dùng giá trị dự phòng thay vì ép vào biên. Vòm tại đầu móng có thể khác vòm tại chỗ rộng nhất. Cách cũ hiển thị trong cùng phiên là số tính lại với 330 mm và mức vòm chọn tay. Bảng size và đệm 0,25 mm vẫn là mẫu. Chưa có dữ liệu thực địa 15–20 người để kết luận sai số giảm, đạt ±0,25–0,35 mm hay đủ điều kiện dùng để chốt đơn. Bản này tập trung iPhone, chưa triển khai Android.

Gói IPA chưa ký, bàn giao riêng. SHA-256 là `bc9095c0d2f7bc117e3bdf67121c661a2d50731a1a4e4a29c448521fb6772d4b`.

## 0.4.0 · Bản 13 · Đo trên màn hình

Bản thử Phase 1 cho iPhone chạy iOS 17 trở lên. Chọn một hoặc cả hai tay, đặt máy phẳng, đưa đệm ngón từ cạnh trên vào vùng tối và chỉnh hai vạch theo mép móng. Ở ngón cái, nút ba chấm có thêm cách đặt ngang. Chạm **Lưu hồ sơ** để giữ kết quả.

| Hạng mục | Cách dùng 0.3.0 (11) | Thay đổi ở 0.4.0 (13) | Lợi ích cụ thể |
|---|---|---|---|
| Đo móng | Đưa ngón vào khung camera LiDAR và lăn hai bên | Đặt ngón lên kính, chỉnh độ mở từng 0,1 mm, có thể dịch cả hai vạch | Đo trực tiếp trên iPhone thiếu LiDAR, không cần cấp quyền camera cho luồng mới |
| Tỉ lệ | Dựa vào thông tin độ sâu khi quét | Tra mật độ điểm ảnh theo mã máy, có thước 10 và 50 mm, lưu hiệu chỉnh từng cấu hình | Có thể đối chiếu thước độc lập khi đổi Display Zoom |
| Độ cong và size | Xem bề ngang thẳng và chiều dài | Chọn một trong ba vòm, sửa riêng từng ngón, xem cung ước tính và cảnh báo khi một nấc 0,1 mm có thể đổi mã | Phân biệt số đọc trên kính với gợi ý chọn móng úp |
| Kiểm tra thao tác | Quét lại để so các lần lưu | Thử ba lượt ẩn số trên ngón cái, trỏ, út với tâm cố định hoặc dịch được | Xem độ dao động, nhận biết lượt bỏ qua trước khi đánh giá độ chính xác |
| Hồ sơ | Lịch sử camera và CSV | Lưu riêng từng phiên đo màn hình, đo lại từng ngón, sao chép hoặc xuất CSV | Giữ nguyên lịch sử cũ và các lần căn trước khi sửa |

**Đã kiểm tra**

Trên [mã nguồn 6061812](https://github.com/minhdn-del/NailMeasure-iOS/commit/606181296ff8969a72496035d5bd7ecd0bbbc153), GitHub Actions đã chạy đạt [177 phép kiểm tra Swift, bài kiểm tra CSV và kiểm tra mã cho iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51193406785). [Gói IPA arm64](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51193401780) đã được tải về, kiểm tra phiên bản, hai bảng JSON và mã SHA-256.

[Hai bài kiểm thử giao diện trên iOS Simulator](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51193394884) đạt. Đã thử mở thước, chạm vùng đặt ngón, căn lặp 9 lượt theo cách A, đo một tay, chọn vòm, sửa ngón cái, lưu, về trang chính và mở lại số đo 14,4 mm. Các bài thử camera bằng dữ liệu mẫu vẫn đạt. Trong [ảnh mô phỏng](https://github.com/minhdn-del/NailMeasure-iOS/tree/feature/screen-sizer-040/docs/0.4.0-13), năm đoạn thước 10 mm đều dài 181 pixel ở cấu hình giả lập 460 ppi. Thời gian và số đo trên ảnh do phần mềm tạo ra.

SHA-256 của IPA cuối cùng là `b1fd6123a1c68c39f8e2078b2da8515f69549b3bd7640dff7a2c9badae4dc465`.

**Chưa thử trên iPhone thật**

Chưa xác minh cài đặt sau khi ký, thước vật lý, Display Zoom, cỡ chữ, giữ hai ngón trên kính, thao tác với ngón cái, rung, cảnh báo nghiêng, khôi phục độ sáng, thời gian mỗi tay và độ vừa của móng úp. Cần thử trên máy thật theo [hướng dẫn](https://github.com/minhdn-del/NailMeasure-iOS/blob/feature/screen-sizer-040/docs/0.4.0-13/KIEM-THU.md).

**Giới hạn**

Thước tra 41 mã iPhone, một số đời cũ không chạy được iOS 17. Máy chưa nhận diện cần thước thật để hiệu chuẩn. Mức chỉnh 0,1 mm là bước điều khiển. Khoảng cách mắt 330 mm, chiều cao ngón và hệ số vòm là giả định thử nghiệm. Bảng mẫu lấy mã 0 là 17 mm, mã 9 là 8 mm, cộng 0,25 mm khi chọn mã. Chưa dùng thay bảng phom của shop. Không có dữ liệu đối chứng để kết luận sai số giảm hay đạt ±0,25–0,35 mm. Chưa triển khai Android, đo mắt bằng camera hoặc quét mặt cắt.

Gói thử được bàn giao riêng, chưa ký. Mục camera và LiDAR vẫn dùng cách đo của bản 11.

## 0.3.0 · Bản 11 · Quét video từng móng

Chọn **Quét một móng** để thử hoặc **Quét 10 móng** để đo cả hai tay. Đưa móng vào giữa vòng, giữ yên rồi lăn nhẹ theo mũi tên cong. Khi thấy dấu tích, số đo đã được lưu. Có thể bỏ qua và quét bù ở trang kết quả.

Bản 7 là bản 0.2.0 đã công bố. Bản 10 là bản thử riêng của 0.3.0. Bản 11 giữ cách tính của bản 10 và sửa giao diện.

| Hạng mục | Cách dùng ở bản trước | 0.3.0 · Bản 11 | Lợi ích khi dùng |
|---|---|---|---|
| Quét móng | 0.2.0 (7) · Căn bốn ngón rồi chụp riêng ngón cái | Quét video từng móng, chọn một hoặc cả mười ngón. Vẫn có **Đo bằng ảnh** | Có thể thử ngay một ngón, không cần căn cả bàn tay vào khuôn |
| Hướng dẫn | 0.2.0 (7) · Theo dõi khung tay và khoảng cách | Mũi tên thẳng chỉ hướng dịch máy, mũi tên cong chỉ hướng lăn. Có thể bật giọng Việt | Biết khi nào cần dịch máy, khi nào cần lăn ngón |
| Xác nhận | 0.2.0 (7) · Dấu tích báo khớp vị trí. Xem ảnh rồi lưu | Vòng sáng theo ba góc. Có dấu tích, rung và tự chuyển ngón sau khi lưu | Tránh nhầm bước căn với bước hoàn tất. Có thể đo bù riêng từng ngón |
| Thanh chụp ảnh | 0.3.0 (10) · Nhãn bước bị cắt khi thanh công cụ chật | Nút đóng bên trái, lịch sử bên phải. Bốn bước hiện dưới tiêu đề | Dễ đọc tên bước và tìm nút thoát |
| Xem kết quả | 0.3.0 (10) · Số đo và nút thao tác cùng màu xanh | Số đo màu trắng, có nhãn đọc ngang và dài cho VoiceOver. Nút quét bù màu xanh | Dễ tìm móng còn thiếu, phân biệt hai kích thước |

**Đã kiểm tra**

GitHub Actions đã chạy thành công [133 kiểm tra tự động và kiểm tra mã cho iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51169956557). Đã [dựng IPA arm64](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51169991652), kiểm tra phiên bản, mô hình Core ML và đối chiếu mã SHA-256 sau khi tải lại.

Trên [iOS Simulator](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51169956331), đã thử Core ML, mẫu hình chữ nhật 12 × 14 mm, lưu và mở lại lịch sử, xuất CSV và ngăn ghi đè khi lịch sử bị lỗi. Đã xem [ảnh giao diện bản 11](https://github.com/minhdn-del/NailMeasure-iOS/tree/main/docs/0.3.0-11) ở ba trạng thái quét, bốn bước chụp ảnh, màn hình kết quả và cỡ chữ lớn. Tiêu đề và nút đóng hiển thị đầy đủ ở cả bốn bước. Các ảnh và số đo kiểm thử đều dùng dữ liệu mô phỏng.

**Chưa thử trên iPhone thật**

Cần thử cài sau khi ký, nhận đúng từng ngón, lấy nét, thu độ sâu khi lăn, giọng đọc, VoiceOver, rung và thời gian chuyển ngón. Chưa có số đo đối chứng trên người thật để kết luận sai số giảm.

**Giới hạn và cách đối chiếu**

Ứng dụng cần iPhone có LiDAR mặt sau và iOS 17 trở lên. Video được xử lý trên máy và không lưu lại. Kết quả là trung vị của bốn lần đo chính diện ổn định. Ba khung ở mỗi bên dùng để kiểm tra góc lăn. Móng bóng, nhỏ hoặc bị che có thể khó quét.

Chỉ ước tính **ngang thẳng × chiều dài phần móng lộ ra**. Chưa đo ngang theo mặt cong hay chọn size móng giả. Khi so với thước, đo cùng hai điểm và đặt lại tay ít nhất ba lần cho mỗi cách. Có thể nhập số thước từ trang kết quả và xuất CSV trong lịch sử.

**Cài bản thử riêng**

Tải `NailMeasure-0.3.0-11.ipa` vào Tệp trên iPhone. Đây là IPA chưa ký. Mở AltStore Classic, chọn **My Apps → +** rồi chọn IPA khi AltServer đang chạy. Nếu cần giữ số đo cũ, xuất CSV trước khi xóa ứng dụng hoặc đổi tài khoản ký.

## 0.3.0 · Bản 10 · Quét video từng móng

Chọn **Quét một móng** để thử trước. Đặt tay trên nền mờ, đủ sáng. Giữ máy cách tay khoảng 25–35 cm. Đưa móng vào giữa vòng, giữ yên rồi lăn nhẹ sang hai bên theo mũi tên. Khi có dấu tích, số đo đã được lưu trên iPhone.

| Hạng mục | 0.2.0 · Bản 7 | 0.3.0 · Bản 10 | Lợi ích khi dùng |
|---|---|---|---|
| Bắt đầu | Căn bốn ngón theo hình rồi chụp riêng ngón cái | Chọn quét một móng hoặc cả 10 móng. Vẫn có **Đo bằng ảnh** | Có thể thử một ngón hoặc dùng lại cách đo quen thuộc |
| Căn máy | Theo viền bàn tay và khoảng cách trên màn hình | Nhìn dấu ngắm và một lời nhắc. Mũi tên thẳng chỉ hướng dịch máy, mũi tên cong chỉ hướng lăn | Biết nên dịch máy hay lăn tay. Có thể bật giọng Việt |
| Kiểm tra | Dấu tích cho biết đầu ngón khớp khung | Vòng sáng theo dữ liệu chính diện và hai bên. Dấu tích và rung chỉ xuất hiện sau khi lưu | Phân biệt lúc đang căn với lúc đã xong |
| Lấy số đo | Kiểm tra và chỉnh mốc trên từng ảnh | Lấy trung vị từ bốn khung chính diện ổn định. Kiểm tra thêm ba khung ở mỗi bên | Không phải tự đặt mốc trong lúc quét |
| Chuyển ngón | Xác nhận rồi chuyển bước chụp | Tự chuyển ngón sau khi lưu. Có thể bỏ qua và quét bù ở trang kết quả | Giữ lại các móng đã đo khi một ngón khó nhận |
| Đối chiếu | Nhập số thước lúc chỉnh ảnh | Chạm số đo để nhập số thước. Vào lịch sử để xuất CSV | Có thể so từng lần quét với cùng một phép đo thẳng |

**Đã kiểm tra**

Đạt [133 kiểm tra dữ liệu mô phỏng và kiểm tra mã cho iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51168108322). Đã [dựng IPA arm64](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51168123571), kiểm tra phiên bản, mô hình Core ML và mã SHA-256 sau khi tải lại. [iOS Simulator](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51168108190) đã chạy mẫu 12 × 14 mm, ba trạng thái vòng quét, bốn khung ảnh, cỡ chữ lớn, lưu và đọc lịch sử, bảo vệ lịch sử lỗi và xuất CSV. Khi xem lại ảnh chụp màn hình, phát hiện nhãn bước bị cắt ở chế độ ảnh.

**Chưa thử trên iPhone thật**

Cần thử nhận đúng từng ngón, lấy nét, độ sâu khi lăn, giọng đọc, rung, tốc độ chuyển ngón và cài đặt sau khi ký. Cần đo cùng vị trí bằng thước và đặt tay lại ít nhất ba lần mỗi cách để đối chiếu.

**Giới hạn**

Cần iPhone có LiDAR mặt sau và iOS 17 trở lên. Ứng dụng xử lý video trên máy, không lưu video. Hai số đo là chiều ngang thẳng và chiều dài phần móng lộ ra. Góc lăn được ước tính từ độ sâu cục bộ. Móng nhỏ, bóng hoặc bị che có thể khó quét. Chưa đo ngang theo mặt cong, chưa xác định size móng giả và chưa có dữ liệu đối chứng để kết luận sai số giảm.

**Cài bản thử**

IPA chưa ký. Lưu vào Tệp trên iPhone rồi dùng AltStore Classic khi AltServer đang chạy. Có thể dùng phương thức ký cá nhân đang dùng cho bản 7. Bản 10 được bàn giao riêng.

## [0.2.0 · Bản 7](https://github.com/minhdn-del/NailMeasure-iOS/releases/tag/v0.2.0-beta.2)

Bản này giúp người chụp biết cần đặt tay ở đâu, dịch máy theo hướng nào và còn thiếu ngón nào.

[Xem bốn khung chụp trên giả lập](README.md#đo-theo-hình-hướng-dẫn)

| Hạng mục | 0.1 · Bản 4 | 0.2 · Bản 7 | Lợi ích khi dùng |
|---|---|---|---|
| Căn tay | Dấu cộng ở giữa ảnh | Viền đỏ theo tay trái, tay phải và khung riêng cho ngón cái | Nhìn thấy vị trí cần đặt từng ngón |
| Di chuyển máy | Chủ yếu nhắc gần hoặc xa | Hiện hướng dịch trái, phải, về đầu ngón hoặc cổ tay. Nhắc khi máy nghiêng | Biết nên dịch điện thoại theo hướng nào |
| Nhận biết đã khớp | Tự nhìn và ước lượng | Ô từng móng chuyển xanh, có dấu tích và bộ đếm số ngón khớp | Thấy ngón nào còn lệch |
| Chụp một tay | Bấm nút hoặc hẹn 3 giây | Thêm tự chụp sau khoảng 1,2 giây giữ yên khi đủ điều kiện | Giảm thao tác bấm khi đang căn |
| Thứ tự chụp | Tự chọn tay và nhớ ngón | 4 lượt có hướng dẫn và màn hình đếm số móng đã lưu trên 10 | Biết bước nào cần chụp bổ sung |
| Lưu kết quả | Lưu từng móng | Có thể lưu chung khi app xác định đủ số đo và tên ngón | Giảm số lần bấm lưu |
| Độ chính xác | Chưa kiểm chứng bằng thước trên tay thật | Giữ cách đo ngang thẳng và chiều dài. Chưa đo mặt cong | Chưa có bằng chứng sai số giảm |

**Đã kiểm tra.** [39 kiểm tra tính toán và hướng dẫn](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51126320849) đạt, gồm nhận đúng hướng, phát hiện thiếu ngón, đổi tay và ngắt tự chụp khi tay lệch. [Kiểm tra giao diện trên giả lập](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51133096548) đã chạy Core ML và tính đúng mẫu 12 × 14 mm từ các mốc nhập sẵn. Đã xem cả bốn khung chụp với vị trí ngón mô phỏng. [Gói iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51126654801) được dựng trên GitHub.

**Giao diện trên iOS 26.5.** [Lần kiểm tra bổ sung](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51137628919) xác nhận có đường viền đúng màu ở cả 4 lượt trên giả lập. Chữ “Bước” ở góc trái bị rút gọn khi dựng bằng bộ công cụ mới. Tên ngón và thanh chọn bốn lượt vẫn hiện rõ. Ảnh trong hướng dẫn lấy từ giả lập iOS 18.5. Chưa kiểm tra cách hiển thị trên iPhone thật.

**Cần thử thực tế.** Đối chiếu vị trí các ô với bàn tay, đặc biệt khi chụp riêng ngón cái. So với thước ở cùng vị trí sau 3 lần đặt lại tay. Dấu tích xanh chỉ xác nhận vị trí ước tính của đầu ngón. Nếu máy khó nhận tay, bấm chụp và chỉnh mốc trên ảnh.

## [0.1.0 · Bản 4](https://github.com/minhdn-del/NailMeasure-iOS/releases/tag/v0.1.0-beta.1)

Bản đầu dùng làm mốc so sánh. Đã [dựng IPA và chạy giả lập](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51119956744).

| Hạng mục | Trước bản thử | 0.1 · Bản 4 | Lợi ích khi dùng |
|---|---|---|---|
| Đo kích thước | Chưa có ứng dụng | Đề xuất mép móng từ ảnh và dùng LiDAR ước tính ngang thẳng, dài theo mm | Có số đo để thử đối chiếu |
| Sửa nhận diện | Chưa có | Kéo bốn mốc trực tiếp trên hình phóng to | Có thể sửa khi nhận sai viền |
| Kiểm tra sai số | Chưa có | Nhập số thước, lưu và xuất CSV | Đối chiếu số tự động, số đã chỉnh và số trên thước |

**Giới hạn.** Chưa có số đo đối chứng trên iPhone thật. Ảnh mẫu hình chữ nhật 12 × 14 mm chỉ kiểm tra cách tính và hiển thị.
