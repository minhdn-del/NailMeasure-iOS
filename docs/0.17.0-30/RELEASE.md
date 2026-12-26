## 0.17.0 · Bản 30 · Quét LiDAR theo ba khâu, hướng dẫn bằng popup nhỏ ngay trên hình camera

**Trạng thái** · Đã dựng trên CI bằng Xcode 26.6 và có IPA chưa ký. Measurement checks, Simulator full và gói iPhone đều đạt tại `e2a5969`. Các commit sau đó chỉ thêm ghi chú và ảnh (`README.md`, `CHANGELOG.md`, `CLAUDE.md`, `docs/`). Chưa thử trên iPhone thật.

**Vì sao có bản này** · Video quay một lượt quét thật trên iPhone cho thấy người không rành kĩ thuật khó chụp được. Trong 8 giây, dòng chỉ dẫn đổi 7 lần, mỗi lần kèm một câu phụ. Màn hình có năm chỗ chữ cùng lúc, trong đó có **LiDAR · Chưa đọc được**, **Tự chụp 0%** và **0/4 mẫu**. Khoảng cách 30 cm chỉ được nói bằng chữ. Máy tự chụp trong lúc người dùng còn đang căn, chụp hỏng thì hiện hộp thoại năm dòng rồi tắt mở lại camera. iOS còn báo app đứng hình hơn nửa giây mỗi lần mở camera. Bản 30 làm lại màn quét theo hai yêu cầu của người dùng: hướng dẫn phải là popup nhỏ hiện đúng lúc đang làm, không phải trang để đọc trước, và máy phải đi chậm theo từng khâu để người dùng làm xong khâu này mới sang khâu sau. Bản này cũng sửa ba điểm yếu bản 29 tự ghi nhận.

**Cách dùng** · Mở **Đo bằng camera**, chọn ngón, bấm quét. Camera mở ngay, không có trang nào phải đọc trước. Làm theo popup nhỏ ở đáy hình camera, mỗi lúc một việc:

1. **Khoảng cách** · Nhìn thước dọc ở mép phải hình. Chấm chạy lên xuống theo khoảng cách thật, kèm số cm. Nâng hoặc hạ máy cho chấm vào đoạn sáng, khoảng 30 cm trên bàn tay.
2. **Căn móng** · Soi thẳng từ trên xuống, đưa móng vào khung nét đứt. Mũi tên lớn trên hình chỉ hướng dịch máy. Khung ngắm thu dần lại khi đã thấy móng.
3. **Đo** · Giữ yên. Vòng tròn khép dần quanh móng, máy tự lưu.

Khâu trước đạt thì có dấu tích rồi mới mở khâu sau. Máy chỉ đo ở khâu 3. Nút **Chụp tay** chỉ hiện khi máy chưa tự chụp được sau 9 giây hoặc sau một lần chụp hỏng. Ai muốn xem cả ba khâu bằng hình thì chạm **Hướng dẫn**.

![Ba khâu của bản 30 và lúc đã lưu](ba-khau.png)

![Bản 29 và bản 30: căn móng, giữ yên và khi có trở ngại](so-sanh-quet.png)

![Duyệt ảnh chụp, và ba điểm yếu của bản 29 đã sửa](duyet-va-diem-yeu.png)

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
