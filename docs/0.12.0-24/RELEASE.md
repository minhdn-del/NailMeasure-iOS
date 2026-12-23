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

### Vì sao đổi cách đọc LiDAR

- Apple cho biết bản đồ sâu dày là kết quả ghép các điểm đo thưa của LiDAR với ảnh màu. Xem [WWDC22 phiên 110429](https://developer.apple.com/videos/play/wwdc2022/110429/). Các phép đo độc lập ghi nhận 576 điểm trên iPhone 12 Pro và 112 điểm trên iPhone 15 Pro, xem [Zea và Hanebeck 2022](https://isas.iar.kit.edu/pdf/JAIF22_Zea.pdf) và [Yole tại ISSW 2024](https://imagesensors.org/Past%20Workshops/2024%20ISSW/Papers/R06.1.pdf). Ở 25–30 cm, một móng 12 mm vì vậy chỉ nhận khoảng một điểm đo thật.
- Vì thế bản này dùng LiDAR để lấy khoảng cách tới đầu ngón. Bề ngang và chiều dài vẫn đo trên ảnh màu.
- Cờ `depthDataAccuracy` của LiDAR có lúc báo `relative` dù dữ liệu là mét thật, xem [diễn đàn Apple Developer](https://developer.apple.com/forums/thread/712089). Bản này ghi giá trị đó vào báo cáo và thôi dùng nó để chặn khung hình.
- Camera chính của iPhone 14 Pro và 15 Pro lấy nét gần nhất khoảng 20 cm. Ứng dụng đọc `minimumFocusDistance` của máy để đặt giới hạn gần.

### Giới hạn

- **Chưa thử trên iPhone thật.** Chưa có số đo đối chứng, nên chưa kết luận được sai số tăng hay giảm so với bản 23.
- Độ sâu của một ngón tay là số máy nội suy. Nếu LiDAR không tách được ngón khỏi mặt bàn, khoảng cách có thể dài hơn thực tế cỡ bề dày ngón. Ước tính trên giấy: 11 mm ở 30 cm tương ứng khoảng 4%, tức khoảng 0,5 mm trên móng 12 mm. Dòng **Nền quanh ngón thấp hơn móng** trong báo cáo cho biết máy có tách được hay không. Hãy so một móng với thước trước khi chọn size.
- Quy tắc cũ là không ra số khi giữa móng thiếu độ sâu. Bản này nới thành: được lấy độ sâu của đầu ngón sát quanh móng, có ghi **độ sâu ở da sát móng** trong kết quả, lịch sử và CSV. Khi cả vùng quanh móng cũng không có độ sâu thì vẫn không ra số.
- Số đo LiDAR vẫn là ngang thẳng và chiều dài nhìn từ trên xuống. Đầu ngón chúc xuống làm chiều dài ngắn hơn thực tế. Chưa quy đổi sang cung.
- Khoảng bề ngang thường gặp lấy từ [số đo móng người lớn của Jung và cộng sự 2015](https://pmc.ncbi.nlm.nih.gov/articles/PMC4659990/). Móng trẻ em hoặc móng rất rộng sẽ được hỏi lại, vẫn lưu được sau khi xác nhận.
- Mô hình tìm viền móng chưa đổi. Tác giả mô hình không công bố chỉ số chất lượng.
- Lọc độ sâu của Apple vẫn bật khi quét và có thể nội suy điểm khuyết.

### Đã xem xét, chưa đưa vào bản này

| Công nghệ | Nhận định | Lý do chưa làm |
|---|---|---|
| Camera trước TrueDepth | Hơn 30.000 điểm chiếu, bản đồ sâu 640×480, khớp trong khoảng 1 mm ở 20 cm trên iPhone 11 Pro theo [nghiên cứu này](https://ar5iv.labs.arxiv.org/html/2201.10865). Phù hợp với vật nhỏ hơn LiDAR | Đổi cách cầm máy và cần thử chiều xoay ảnh trên máy thật, nhất là iPhone 17 |
| SAM 2.1 bản Core ML của Apple | Giấy phép Apache-2.0, bản nhỏ nhất nặng khoảng 80 MB | Có báo cáo cho kết quả rỗng trên Simulator, chưa ai công bố tách đúng bản móng |
| ARKit `sceneDepth` | Có độ tin cậy cho từng điểm | Cùng phần cứng thưa, phải viết lại phần camera, không thêm độ chính xác |
| Huấn luyện lại mô hình tìm viền | Dữ liệu gốc có 702 ảnh kiểm tra | Cần đo chất lượng mô hình hiện tại trước |

### Kiểm tra bản 24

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

### Thử nhanh trên iPhone

1. **Quét một móng → Tay trái → Trỏ**, tay úp trên bàn nền trơn mờ, ánh sáng dịu, máy cách móng khoảng 30 cm.
2. Nếu lưu được, đo cùng móng đó bằng thước kẹp rồi nhập vào **Kết quả → tên ngón → Đối chiếu với thước**.
3. Dù lưu được hay không, mở **Cách quét** và bấm **Sao chép báo cáo**.
