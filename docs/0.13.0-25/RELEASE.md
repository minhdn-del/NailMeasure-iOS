## 0.13.0 · Bản 25 · Thước kẹp trên kính bám theo ngón và AI cá nhân mới

**Cách dùng** · Ở màn hình chính chọn **Đo cả hai tay**, **Tay trái** hoặc **Tay phải**. Đặt iPhone nằm phẳng ở nơi đủ sáng. Đặt đệm ngón lên hình móng, móng ngửa lên, giữ yên nửa giây. Hai vạch xanh chạy tới ngón. Nhắm một mắt và nhìn thẳng từ trên xuống. Dùng tay kia kéo ô **Mép trái** và **Mép phải** cho từng vạch chạm chỗ móng gặp da ở nơi rộng nhất, rồi bấm nút hồng. Từ ngón thứ hai, hai vạch đã mở sẵn theo bàn tay bạn.

**Khi số đo lạ** · Nếu một ngón cách xa các ngón đã đo, nút hồng đổi thành **Vẫn ghi … mm** và dòng nhắc chuyển màu cam. Xem lại hai mép, hoặc bấm lần nữa để giữ số đó.

| Đặt ngón | AI mở sẵn | Kéo mép | Hỏi lại số lạ |
|---|---|---|---|
| ![Chờ đặt ngón](sizer-ruler.png) | ![AI gợi ý](sizer-prediction.png) | ![Kéo ô Mép](sizer-adjusted.png) | ![Hỏi lại](sizer-doubt.png) |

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

### Vì sao đổi

- **Màn hình không nhìn thấy móng.** Cảm ứng chỉ cảm được đệm ngón. `UITouch` chỉ công khai một bán kính, không có hình elip hay ảnh điện dung ([tài liệu Apple](https://developer.apple.com/documentation/uikit/uitouch/majorradius)). Số đo cộng đồng cho thấy bán kính nhảy theo bậc khoảng 2 mm, tức khoảng 4 mm bề ngang. Bước lưới cảm biến 4 mm cũng là số ngành vẫn dùng ([CapContact, CHI 2021](https://static.siplab.org/papers/chi2021-capcontact.pdf)). Vì vậy bản này thôi suy bề ngang từ vùng chạm.
- **Mười móng to nhỏ theo nhau.** Bề ngang móng người lớn lệch khoảng 1 mm giữa người với người trong cùng một giới ([Jung và cộng sự 2015](https://pmc.ncbi.nlm.nih.gov/articles/PMC4659990/)). Chưa có số tương quan cho móng. Số thay thế là bề ngang khớp ngón: từ ngón trỏ đến ngón út tương quan 0,55–0,68 trong cùng một người ([Greiner 1991](https://archive.org/stream/DTIC_ADA244533/DTIC_ADA244533_djvu.txt), đọc từ bản quét). Trung bình móng hai tay không khác nhau ([khảo sát 162 người](https://pmc.ncbi.nlm.nih.gov/articles/PMC12309929/)). AI dùng ba điều này để ước lượng ngón chưa đo từ ngón đã xác nhận.
- **Sai số lớn nhất nằm ở mắt.** Móng cao hơn mặt kính khoảng 1 cm. Phần vạch dưới ngón bị che, nên người đo phải nối dài vạch bằng mắt. Sai số ngẫu nhiên ước 0,1–0,4 mm. Dịch đầu 10 mm giữa hai lần chỉnh mép thêm khoảng 0,4 mm. Nhìn hai mắt cho hai ảnh lệch nhau hơn 2 mm trên mặt kính. Vì vậy bản này nhắc nhắm một mắt, thêm vòng ngắm và thước cuộn chỉnh cả hai vạch cùng lúc.
- **Vòng ngắm dùng mặt kính làm gương.** Vùng kính tối soi được mắt người đo. Ảnh của một con mắt luôn nằm ngay dưới con mắt đó. Khi thấy mắt đang mở nằm trong vòng tròn phía trên đầu ngón là đang nhìn thẳng xuống.

Phép thử trên máy tính với người giả lập: AI cũ có gợi ý cho khoảng ba phần tư số ngón, AI mới có gợi ý cho mọi ngón từ ngón thứ hai, độ lệch trung bình của gợi ý tương đương. Người giả lập được sinh theo đúng giả định của mô hình, nên đây chỉ là phép thử logic, chưa phải kết quả trên người thật.

### Giới hạn

- **Chưa thử trên iPhone thật.** Chưa có số đo đối chứng, nên chưa kết luận được sai số tăng hay giảm so với bản 24. Simulator không có cảm ứng thật, rung hay camera.
- **AI chỉ mở sẵn thước.** Sau một ngón, khoảng chưa chắc của ngón kế còn khoảng ±1 mm. Sau một bàn tay, tay kia còn khoảng ±0,6–0,8 mm. Người đo vẫn phải căn hai mép và là người quyết định.
- **Tham số AI lấy từ tài liệu.** Số liệu gốc chủ yếu của người Hàn, và phần tương quan là số của bề ngang khớp ngón chứ chưa phải của móng. Cần thay bằng hồ sơ đo thật khi có đủ.
- **Vạch bám ngón chưa đo trên máy thật.** Ngưỡng 0,5 mm là số chọn theo lập luận. Nếu vùng chạm của ngón đang tì dao động hơn mức đó, hai vạch có thể nhích khi không mong muốn. Khi tay kia đang kéo một ô **Mép**, vạch không bám để tránh giằng co.
- **Vòng ngắm chưa thử ngoài thực tế.** Trong phòng tối hoặc khi màn hình bám vân tay, có thể không thấy ảnh mắt. Khi đó vẫn đo được như bản trước.
- **Cảnh báo số lạ chỉ bắt lỗi lớn.** Ngưỡng tương ứng lệch khoảng 2–3 mm so với ước lượng. Lệch nửa cỡ không bị hỏi lại.
- Độ mở trên kính, bề ngang ước tính và cung ước tính vẫn là ba đại lượng khác nhau. Bảng mã 0–9 là bảng mẫu. Mỗi hãng móng có bảng riêng, cùng tên cỡ nhưng khác mm.

### Đã xem xét, chưa đưa vào bản này

| Công nghệ | Nhận định | Lý do chưa làm |
|---|---|---|
| Theo dõi mắt bằng ARKit để hai vạch tự bù khi dịch đầu | Cho vị trí từng mắt và biết mắt nào đang nhắm. Sai số khoảng cách khoảng 5% ([Sensors 2023](https://www.mdpi.com/1424-8220/23/9/4486)) | Tài liệu Apple và mã cộng đồng nói ngược nhau về dấu của trục và nhãn mắt trái, phải. Sai dấu thì bù ngược, làm lệch gấp đôi. Simulator không chạy được ARKit, nên phải có iPhone để kiểm |
| Đo khoảng cách mắt chính xác hơn | Sai 15 mm ở khoảng cách mắt chỉ làm lệch khoảng 0,03 mm | Không phải khâu đang giới hạn độ chính xác. Tùy chọn camera trước hiện có vẫn giữ nguyên |
| Ảnh điện dung thô, lực nhấn, cảm ứng lơ lửng | iOS không cấp cho ngón tay | Không có giao diện lập trình công khai |
| Úp móng xuống kính rồi lăn để đo cung | Về lý thuyết đo được thẳng chiều cung | Móng không dẫn điện nên máy nhận lúc được lúc không. Chưa có ai kiểm chứng |
| Bảng cỡ riêng cho từng hãng | Các hãng dùng số mm khác nhau cho cùng tên cỡ | Cần chủ shop chọn hãng và cung cấp bảng |

### Kiểm tra bản 25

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

### Thử nhanh trên iPhone

1. Cài IPA như các bản trước. Mở app, chọn **Tay trái**.
2. Đặt ngón cái lên hình móng, giữ nửa giây. Kiểm tra: hai vạch có chạy tới ngón và có một nhịp rung không.
3. Xê ngón sang bên khoảng 2 mm rồi nhấc lên đặt lại. Kiểm tra: hai vạch có đi theo không, có tự nhích khi ngón đang nằm yên không.
4. Kéo hai ô **Mép** cho khớp, bấm nút hồng. Sang ngón trỏ, kiểm tra nhãn **AI gợi ý** và xem hai vạch mở sẵn lệch bao nhiêu so với móng thật.
5. Nhắm một mắt, nhìn vào vòng tròn phía trên đầu ngón. Ghi lại có thấy mắt mình trong đó không.
6. Đo xong một tay thì vào **Tùy chọn → Thử độ lặp lại → B** để đo ba lần ngón cái, trỏ và út. Đối chiếu độ dao động với ngưỡng thử lặp 0,5 mm. Độ lặp lại chưa cho biết sai số so với móng thật.
7. Nếu có băng dính trong: dán ngang chỗ rộng nhất của một móng, đánh dấu hai mép, gỡ ra đo trên thước rồi nhập ở **Kết quả → tên ngón → Đối chứng**. Nếu có thước kẹp, gửi thêm bề ngang thẳng của móng đó.
