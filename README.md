# Đo móng · NailMeasure

[![Kiểm tra số đo](https://github.com/moc-sinh/NailMeasure-iOS/actions/workflows/geometry.yml/badge.svg?branch=feature%2Fguided-scan-0170&event=workflow_dispatch)](https://github.com/moc-sinh/NailMeasure-iOS/actions/workflows/geometry.yml)
[![Mô phỏng iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/workflows/simulator.yml/badge.svg?branch=feature%2Fguided-scan-0170&event=workflow_dispatch)](https://github.com/moc-sinh/NailMeasure-iOS/actions/workflows/simulator.yml)
[![Dựng ứng dụng iPhone](https://github.com/moc-sinh/NailMeasure-iOS/actions/workflows/ios.yml/badge.svg?branch=feature%2Fguided-scan-0170&event=workflow_dispatch)](https://github.com/moc-sinh/NailMeasure-iOS/actions/workflows/ios.yml)

[So sánh từng phiên bản](CHANGELOG.md) · [Các bản đã công bố](https://github.com/moc-sinh/NailMeasure-iOS/releases)

**Tiếp nhận phát triển** · [Bắt đầu với Claude](CLAUDE.md) · [Bản đồ mã nguồn và việc còn mở](docs/0.11.0-23/BAN-GIAO.md) · [Kiểm chứng trên iPhone](docs/0.11.0-23/THU-IPHONE.md) · [CI và IPA](docs/0.11.0-23/CI-IPA.md)

**[0.17.0 (30) · Quét LiDAR theo ba khâu, hướng dẫn bằng popup nhỏ ngay trên hình camera](docs/0.17.0-30/RELEASE.md)** · Đã dựng trên CI, có IPA chưa ký. Camera mở ngay, không có trang phải đọc trước. Popup nhỏ trên hình nêu mỗi lúc một việc: đưa máy tới khoảng cách theo thước ở mép hình, đưa móng vào khung theo mũi tên, giữ yên cho vòng tròn khép lại. Máy chỉ đo ở khâu cuối. Sửa thêm ba điểm yếu của bản 29. Chưa thử trên iPhone thật.

[![Ba khâu của bản 30](docs/0.17.0-30/ba-khau.png)](docs/0.17.0-30/RELEASE.md)

*Ảnh Simulator.*

**[0.16.0 (29) · Một nền tối, một nút sáng, mốc 3 chọn đường mép và nhật ký thử thực tế](docs/0.16.0-29/RELEASE.md)** · Đã dựng trên CI, có IPA chưa ký. Mọi màn hình dùng chung một nền tối, một nút sáng và một màu tín hiệu, ít chữ hơn. Ảnh thấy mặt móng có lối xử lý tại chỗ bằng mốc 3. **Tùy chọn → Ghi nhật ký thử** giữ dữ liệu của từng ảnh vòm để gửi đi phân tích. Chưa thử trên iPhone thật.

[![Bản 28 và bản 29 đặt cạnh nhau](docs/0.16.0-29/so-sanh-giao-dien.png)](docs/0.16.0-29/RELEASE.md)

*Ảnh Simulator. Trong mỗi cặp, bên trái là bản 28, bên phải là bản 29.*

**[0.15.1 (28) · Bộ dò mép không còn bám nhầm mép bàn, bóng đổ và viền sau của móng](docs/0.15.1-28/RELEASE.md)** · Đã dựng trên CI, có IPA chưa ký. Sửa bốn lỗi và ba tình huống cho số sai mà lượt soát độc lập tìm thấy ở bản 27. Chưa thử trên iPhone thật.

**[0.15.0 (27) · Đo kết hợp, máy tự dò mép vòm trên ảnh](docs/0.15.0-27/RELEASE.md)** · Đã dựng trên CI, có IPA chưa ký. Có lỗi đã biết, xem ghi chú bản 27. Trang chủ có thêm **Đo kết hợp**: đo bề ngang trên kính rồi chụp vòm từng móng nối tiếp, dùng được trên mọi iPhone chạy iOS 17. Trên ảnh chỉ cần chạm hai mép móng, máy tự dò mép trên. Phần dò mép mới được kiểm trên ảnh vẽ. Chưa thử trên iPhone thật.

**[0.14.0 (26) · Tự lưu từng ngón, đo kiểm ngón sát ranh, hồ sơ thành dòng số](docs/0.14.0-26/RELEASE.md)** · Đã dựng trên CI, có IPA chưa ký. Một bài Simulator hỏng, đã sửa ở bản 27. Mỗi ngón bấm xong được ghi ngay. Lượt dở mở lại bằng **Đo tiếp**. Hồ sơ là bảng **Ngang · Cung · Tip · Mã**. Chưa thử trên iPhone thật.

**[0.13.0 (25) · Thước kẹp trên kính bám theo ngón và AI cá nhân mới](docs/0.13.0-25/RELEASE.md)** · Đặt ngón lên kính, hai vạch tự chạy tới và bám theo. Từ ngón thứ hai, AI mở sẵn thước theo bàn tay bạn và hỏi lại khi một số đo khác thường. Chưa thử trên iPhone thật.

**[0.12.0 (24) · Quét LiDAR theo nhóm mẫu khớp nhau](docs/0.12.0-24/RELEASE.md)** · Giữ máy cách móng khoảng 30 cm và chờ đủ 4 đèn xanh. Khi chưa đo được, mở **Cách quét** để xem và sao chép báo cáo. Chưa thử trên iPhone thật.

**[0.11.0 (23) · Sổ móng và tự chụp](docs/0.11.0-23/RELEASE.md) · iPhone từ iOS 17.** Đặt máy nằm phẳng, chọn tay và giữ ngón trên hình móng. Căn hai ngón mẫu để AI gợi ý cho các ngón tiếp theo. Hãy kiểm tra hai mép trước khi xác nhận. Chế độ này không cần camera hay LiDAR.

## Sổ móng

[![Hồ sơ bản 25 và bản 26](docs/0.14.0-26/ban-ve-ho-so.png)](docs/0.14.0-26/RELEASE.md)

*Ảnh bản 25 lấy từ Simulator. Hình bản 26 là bản vẽ bố cục theo mã nguồn với số liệu minh họa, chưa phải ảnh chụp ứng dụng. Xem riêng [danh sách sổ](docs/0.11.0-23/sizer-journal.png), [trang kết quả](docs/0.11.0-23/sizer-results.png) và [bảng mã](docs/0.11.0-23/sizer-tipchart.png) của bản trước.*

Bấm biểu tượng đồng hồ ở trang chủ rồi mở một hồ sơ đo trên kính. Mỗi ngón là một dòng số theo cột **Ngang · Cung · Tip · Mã**, đơn vị mm. Với hồ sơ cả hai tay, trang **Hai tay** đặt trái và phải cạnh nhau. Chạm tên tay hoặc vuốt ngang trang giấy để xem riêng. Chạm ngón để xem cách ra số, đo lại, đo vòm hoặc nhập đối chứng. Nút **Ảnh** chia sẻ trang đang xem. CSV chứa dữ liệu kỹ thuật riêng.

- Dải **Vòm** dưới bảng đổi vòm cho mọi ngón, trừ ngón đã đo vòm từ ảnh. Muốn đổi riêng một ngón thì mở ngón đó. Số và mã đổi theo ngay, kể cả ở hồ sơ đã lưu nếu bảng mã và quy tắc tính còn như cũ.
- Dấu tam giác cam là ngón nên đo kiểm. Dấu tích xanh là ngón có hai lượt khớp nhau. Hai lượt khớp chưa chứng minh số đo đúng với thước.

- **Bảng mã tip** cho xem từng cỡ từ 0 đến 9. Trong bảng mẫu hiện tại, mã 1 chỉ tip rộng 16 mm. Ứng dụng cộng 0,25 mm vào số đo cung chưa làm tròn rồi chọn tip nhỏ nhất đủ rộng. Kiểm tra bảng của hãng khi đặt móng. Hình chỉ minh họa sự khác nhau về cỡ.
- Bản mới lưu bảng chiều rộng cùng hồ sơ. Khi xem hồ sơ trước đây, ứng dụng chỉ bổ sung chiều rộng danh nghĩa nếu khớp phiên bản quy tắc, tên bảng và mức đệm. Không ghi lại số đo cũ khi mở sổ.
- Hồ sơ trên kính dùng cung ước tính để gợi ý tip. Số đo LiDAR trong lịch sử camera là chiều ngang thẳng và chiều dài. Hai đại lượng này không thay thế nhau.

## Chọn ngón bằng hình bàn tay

Vào **Đo bằng camera → Quét một móng**, chọn tay trái hoặc phải và chạm vào móng trên hình. Ngón được chọn có viền trắng, màu xanh và dấu tích. Cũng có thể chọn theo tên. Kiểm tra tên ngón trên nút trước khi quét. Khi đo vòm từ kết quả trên kính, dùng hình bàn tay để kiểm tra đúng ngón và hình nhìn ngang để căn góc chụp.

Trong **Tùy chọn**, tắt **Rung khi thao tác** nếu muốn. Chạm biểu tượng đồng hồ để mở kết quả trên kính và xem lại các hồ sơ ảnh cũ nếu có. Ứng dụng đã bỏ chụp cùng thẻ và thử màu trên ảnh.

## Đo khi iPhone nằm xuôi

Đặt máy nằm phẳng, cạnh dưới gần người. Đọc chữ xuôi trong suốt lượt đo. Ảnh dưới đây là giao diện cách đo trên kính của bản 29, lấy từ Simulator.

| Đặt ngón từ dưới | Vạch mở sẵn | Ngón cái trái | Hỏi lại số lạ |
|---|---|---|---|
| ![Chờ đặt ngón](docs/0.16.0-29/sizer-ruler.png) | ![Gợi ý](docs/0.16.0-29/sizer-prediction.png) | ![Đặt từ trái](docs/0.16.0-29/sizer-thumb-left.png) | ![Hỏi lại](docs/0.16.0-29/sizer-doubt.png) |

1. Chọn **Tay trái**, **Tay phải** hoặc **Đo cả hai tay**. Nhìn sơ đồ ngón và số thứ tự **Ngón 2 / 5** ở đầu màn hình. Đặt nhẹ đệm ngón lên bóng mờ phía dưới, đầu ngón hướng lên trên màn hình. Trong màn đo, cử chỉ về màn hình chính ở cạnh dưới cần vuốt hai lần.
2. Với ngón cái, có thể chạm **Đặt ngang** để đưa ngón từ bên cùng tay. Chạm **Đặt dọc** để trở lại. Mỗi ngón tiếp theo bắt đầu từ dưới.
3. Giữ khoảng 0,3 giây để hai vạch bắt ngón. Vạch bám theo khi ngón xê dịch hoặc nhấc lên đặt lại. Nhắm một mắt, nhìn thẳng xuống. Vuốt trên nửa kính trái hoặc phải, phía trên đầu ngón, để chỉnh riêng một vạch tới chỗ móng gặp da. Khi đặt ngang, vuốt lên xuống. Thước cuộn và nút −/+ chỉnh cả hai vạch, mỗi nấc 0,1 mm. Giữ nút để chạy liên tục. Nút mũi tên vòng đưa hai vạch về chỗ ban đầu. Từ ngón thứ hai, nhãn **Gợi ý** cho biết hai vạch đã mở sẵn và còn chưa chắc bao nhiêu. Chạm nút sáng để ghi nhận hoặc vào **… → Bỏ qua** nếu không rõ mép.
4. Mỗi ngón bấm xong được ghi ngay. Ngón cuối mở thẳng hồ sơ. Lần đầu, chọn hình vòm giống móng mình, app nhớ cho lần sau. Nếu có nút **Đo kiểm**, bấm để căn lại riêng các ngón có dấu cảnh báo. Bấm **Xong** để về trang chủ, nút đồng hồ mở lại hồ sơ. Khi phải dừng giữa chừng, cứ thoát rồi bấm **Đo tiếp**.
5. Trong **Tùy chọn**, có thể kiểm tra thước, thay đổi độ sáng và thử độ lặp lại A hoặc B. Máy chưa có trong bảng mật độ điểm ảnh cần kiểm thước thật trước.

## Tùy chọn camera trước và ảnh vòm

| Cài đặt | Đặt ba mốc | So sánh với số đối chứng |
|---|---|---|
| ![Cài đặt](docs/0.5.1-15/sizer-optics.png) | ![Kính lúp khi đặt mốc](docs/0.5.1-15/sizer-points.png) | ![Kiểm tra độ chênh](docs/0.5.1-15/sizer-comparison.png) |

- **Tùy chọn → Ước tính khoảng cách mắt** mặc định tắt. Khi bật, camera trước dùng khoảng cách hai đồng tử (PD) mặc định 62 mm. Nếu đã biết PD hai mắt của mình, có thể nhập riêng. Hãy chờ tín hiệu ổn định. Khi thiếu tín hiệu, ứng dụng dùng 330 mm và ghi rõ ở chi tiết từng ngón.
- **Kết quả → Tên ngón → Đo vòm** dùng ảnh đầu ngón. Đặt bàn tay lên mép bàn, dựng máy thẳng đứng, hạ ống kính ngang đầu ngón hoặc thấp hơn một chút đến khi không còn thấy mặt móng, đặt vòm theo nét đứt trên nền tương phản và giữ yên để tự chụp. Thẻ **Nghiêng** báo khi máy chúi quá 15°, lúc đó máy không tự chụp. Có thể bấm **Chụp ngay** hoặc chọn ảnh có sẵn. Chạm mép trái rồi mép phải, chỗ móng gặp da. App dò mép trên của móng giữa hai mốc, vẽ đường xanh và tính cung theo độ dài đường đó. Kính lúp 2,5× theo mốc đang chỉnh, mũi tên dịch mốc từng nửa điểm. Đường xanh trùng mép móng thì áp dụng. Lệch thì kéo hai mốc, hoặc bấm **Đường xanh lệch? Tự đặt mốc 3** để app tính vòng tròn qua ba mốc như bản 26. **Đo kết hợp** ở trang chủ chạy bước này lần lượt cho mọi ngón sau khi đo trên kính. Vòm khác xa ba hình có sẵn thì app hỏi lại một lần.
- **Đối chứng** nhận độ dài băng đã đánh dấu dọc theo vòm. [Hướng dẫn thử trên iPhone](docs/0.5.1-15/KIEM-THU.md) có cách kiểm tra cả tư thế và số đo.

Các hình trên lấy từ Simulator, số liệu là minh họa. Độ mở trên kính, bề ngang ước tính và chiều rộng theo cung là ba đại lượng khác nhau. Vòm được xấp xỉ bằng cung tròn, nên móng vuông hơn có cung thật dài hơn số ước tính. Mã 0–9 và bộ XS–L theo bảng mẫu với mức đệm 0,25 mm. Hãy thử với phom móng của shop. Chưa xác nhận sai số trên iPhone thật.

Xem lại [giao diện và ghi chú bản 14](docs/0.5.0-14/RELEASE.md) và [bản 13](docs/0.4.0-13/RELEASE.md).

## Chế độ camera và LiDAR

Các lựa chọn trong **Đo bằng camera** cần iPhone có LiDAR phía sau. Chụp vòm từ kết quả đo trên kính chỉ cần camera sau hoặc ảnh có sẵn.

**Phạm vi.** Hai số đo là hình chiếu gần đúng khi camera song song với móng. Chưa đo chiều dài theo mặt cong, chưa dựng mẫu 3D và chưa có xác nhận sai số trên thiết bị thật. Hai chữ số thập phân để so sánh các lần thử, không thể hiện độ chính xác đến 0,01 mm.

## Cài thử

1. Lưu `NailMeasure-0.17.0-30.ipa` vào ứng dụng **Tệp** trên iPhone. Bản **0.17.0 (30)** được bàn giao riêng và là bản cài được mới nhất. Các bản cũ đã công bố vẫn có trên GitHub. Đây là gói chưa ký nên mở trực tiếp bằng Safari sẽ không cài được.
2. Nếu có AltStore Classic, chạy AltServer trên máy tính, kết nối điện thoại với máy tính qua USB hoặc Wi-Fi đã thiết lập. Mở AltStore Classic → My Apps → dấu + và chọn tệp IPA. Xem [hướng dẫn AltStore trên Windows](https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows) nếu chưa cài. Tài khoản miễn phí cần làm mới chữ ký định kỳ.
3. Hoặc trên Mac, cài Xcode và XcodeGen rồi chạy `xcodegen generate`. Mở `NailMeasure.xcodeproj`, chọn tài khoản ký của mình, đổi Bundle ID nếu cần, chọn iPhone đã ghép đôi và chạy.
4. Camera cần quyền khi bật ước tính mắt, chụp vòm hoặc dùng chế độ LiDAR. Nếu cần giữ số đo cũ, hãy xuất CSV trước khi thay đổi tài khoản ký, mã ứng dụng hoặc xóa bản đã cài.

## Quét từng móng bằng LiDAR · 0.17.0 (30)

| 1 · Khoảng cách | 2 · Căn móng | 3 · Đo | Khi có trở ngại |
|---|---|---|---|
| ![Thước ở mép hình và popup](docs/0.17.0-30/scan-5.png) | ![Mũi tên trên hình camera](docs/0.17.0-30/scan-0.png) | ![Vòng tròn khép quanh móng](docs/0.17.0-30/scan-1.png) | ![Một dòng mẹo và nút Chụp tay](docs/0.17.0-30/scan-4.png) |

Các hình trên dùng ngón tay và dữ liệu mô phỏng. Xem [giao diện bản 24](docs/0.12.0-24/scan-1.png), [bản 23](docs/0.11.0-23/scan-1.png) và [vòng tròn của bản 20](docs/0.10.0-20/scan-1.png) để so sánh.

1. Chọn **Quét một móng** hoặc **Quét 10 móng**. Camera mở ngay, không có trang nào phải đọc trước. Úp tay lên bàn ở chỗ đủ sáng rồi làm theo popup nhỏ ở đáy hình camera: mỗi lúc popup nêu một việc. Máy đi qua ba khâu, khâu trước đạt mới mở khâu sau.
2. **Khoảng cách.** Thước dọc ở mép phải hình có một chấm chạy lên xuống theo khoảng cách thật, kèm số cm. Đưa chấm vào đoạn sáng, từ 22 đến 42 cm. Khoảng 30 cm là vừa.
3. **Căn móng.** Soi thẳng từ trên xuống, đầu ngón hướng lên trên, đưa móng vào khung nét đứt. Mũi tên lớn trên hình chỉ hướng dịch máy. Khung ngắm thu dần lại qua từng khâu. Khung nét đứt chỉ gợi ý vị trí.
4. **Đo.** Giữ yên. Máy chỉ bắt đầu nhận mẫu ở khâu này, sau một nhịp ngắn cho tay dừng hẳn. Vòng tròn khép dần quanh móng, mỗi mẫu khớp kèm một nhịp rung nhẹ. Hai chấm xanh lớn đánh dấu bề ngang, hai chấm nhỏ chỉ đầu và gốc. Một khung hình lỗi không làm mất các mẫu đã có và không đổi chữ trên popup. Trở ngại kéo dài, như lóa hay thiếu sáng, mới hiện thành một dòng mẹo. Mẫu cũ hơn 2,4 giây tự hết hạn.
5. Khi đủ 4 mẫu khớp nhau, ứng dụng lưu nếu đã xác định đúng bàn tay và ngón, và popup hiện **Đã lưu** cùng hai số **Ngang thẳng × dài**. Nếu hỏi lại tên ngón hoặc báo **Kiểm tra hai chấm xanh**, xem ảnh dừng rồi chọn **Đúng ngón, lưu số đo** hoặc **Quét lại**. Có thể tắt hướng dẫn bằng giọng nói bằng biểu tượng loa, tắt rung trong **Tùy chọn**.
6. Khi viền rõ và nằm yên khoảng 0,85 giây nhưng chưa đủ mẫu, máy tự chụp ảnh có độ sâu để kiểm tra. Giữ yên tới khi chụp xong. Kéo bốn chấm về đúng mép rồi bấm **Lưu số đo**. Chụp hỏng thì popup báo ngay và máy quét tiếp, không cần bấm gì. Nút **Chụp tay** hiện sau 9 giây chưa chụp được hoặc sau một lần chụp hỏng. Ảnh chỉ dùng tạm trên máy.
7. Chạm **Hướng dẫn** nếu muốn xem cả ba khâu bằng hình. Mục **Báo cáo lượt quét vừa rồi** ở đó đếm số khung hình bị loại theo từng lý do. Bấm **Sao chép báo cáo** để gửi khi cần hỗ trợ. Báo cáo không chứa ảnh.
8. Khi quét 10 móng, từ ngón thứ hai máy mở thẳng khâu căn móng. Chọn **Bỏ qua** để sang ngón sau. Ở trang kết quả, bấm **Quét bổ sung** cho ngón thiếu hoặc chạm số đo để quét lại và nhập số đối chứng. Lần quét lại thành công tạo dòng mới trong lịch sử.
### Cách tính trong chế độ quét

- Mỗi mẫu dùng video và độ sâu cùng thời điểm. Khung mất, thiếu hiệu chuẩn hoặc không khớp tỉ lệ bị bỏ qua. Tham khảo [cách đồng bộ của Apple](https://developer.apple.com/documentation/avfoundation/capturing-depth-using-the-lidar-camera).
- Vision dùng toàn cảnh để nhận bàn tay và khớp. Ứng dụng chọn vùng vuông ở giữa theo ngón, khoảng cách và tiêu cự để mô hình tìm viền. Các mốc được đưa về tọa độ gốc trước khi đo. Ảnh màu được kiểm tra độ sáng, phản chiếu và tương phản tại biên.
- LiDAR chỉ có vài trăm điểm đo thật cho cả khung hình. Ứng dụng dùng nó để lấy khoảng cách tới đầu ngón, ưu tiên vùng giữa móng. Khi giữa móng thiếu điểm, ứng dụng lấy bề mặt gần nhất của chính đầu ngón sát quanh móng và ghi `nearby` vào cột `depth_source`. Mặt bàn phía sau không được dùng.
- Các mẫu được so với nhau trong 2,4 giây. Hai mẫu khớp khi bề ngang lệch tối đa 0,30 mm, chiều dài 0,45 mm và khoảng cách 8 mm. Cần 4 mẫu khớp và chúng phải chiếm ít nhất hai phần ba số mẫu. Các ngưỡng thử nghiệm này kiểm tra độ ổn định, không biểu thị sai số với thước.
- Nghiêng sang hai bên quá khoảng 11° bị loại vì làm hẹp bề ngang. Đầu ngón chúc xuống tới khoảng 27° vẫn nhận, chiều dài khi đó ngắn hơn thực tế. Khi không ước tính được độ nghiêng, mẫu vẫn được nhận và báo cáo ghi lại.
- Kết quả là trung vị riêng cho hai kích thước. Với các dòng `Quét video`, cột `samples` là số điểm sâu ít nhất và `p90_p10_mm` là độ phân tán lớn nhất trong nhóm. Ảnh chụp bằng nút trong khi quét lưu với nhãn `Ảnh quét đã xác nhận`.

## Đo theo hình hướng dẫn

Chọn **Đo bằng ảnh**. Bốn nút trên cùng cho phép đổi bước chụp. Khi các ngón khớp và ánh sáng phù hợp, thanh tiến độ cho biết còn bao lâu trước khi tự chụp.

| 1 · Bốn ngón trái | 2 · Ngón cái trái | 3 · Bốn ngón phải | 4 · Ngón cái phải |
|---|---|---|---|
| ![Đặt tay theo viền đỏ](docs/0.11.0-23/guide-0.png) | ![Ngón cái trái đã khớp](docs/0.11.0-23/guide-1.png) | ![Mũi tên nhắc dịch máy sang trái](docs/0.11.0-23/guide-2.png) | ![Ngón cái phải đã khớp](docs/0.11.0-23/guide-3.png) |

*Giao diện bản 23 trên giả lập. Vị trí ngón và khoảng cách trong ảnh được mô phỏng. Chạm từng ảnh để xem lớn. [Xem ảnh bản 7](docs/0.2.0-7).*

1. Chụp theo thứ tự **4 ngón trái → cái trái → 4 ngón phải → cái phải**. Có thể chạm thanh bước phía trên để đổi lượt. Đặt úp bàn tay trên bàn ngang, dùng nền trơn mờ, đủ sáng, tránh bóng đèn phản chiếu. Xoay mặt móng cái lên khi chụp riêng.
2. Đưa các đầu ngón vào hình vẽ. Ô nét đứt là vị trí cần đặt móng. Chấm trắng là vị trí app ước tính dựa trên khớp ngón. Dịch **điện thoại** theo hướng mũi tên. Giữ máy song song với bàn, cách khoảng 25–35 cm. Không cần ép cả bàn tay khớp hoàn toàn với nét đỏ.
3. Các ô khớp sẽ chuyển xanh và có dấu tích. Giữ yên khoảng 1,2 giây để tự chụp. Mất ngón, lệch vị trí, rung nhiều hoặc thiếu tín hiệu độ sâu sẽ ngắt bộ đếm. Nút bên trái chuyển giữa tự chụp, bấm tay và hẹn 3 giây. Có thể bấm nút chụp khi khung chưa xanh nếu tay khác hình mẫu hoặc máy khó nhận ngón cái.
4. Kiểm tra ảnh vừa chụp. Chạm từng móng để sửa mốc, nhập số thước và lưu. Nếu nhận được đủ số đo và tên ngón, có thể xác nhận lưu chung các ngón còn thiếu. Khi chuyển bước, chỉ các số đã lưu được giữ lại. Màn hình cuối cho phép chụp bổ sung các ngón thiếu.

**Dấu tích xanh chỉ báo vị trí đặt tay.** Khoảng cách giữa khung hình hỗ trợ căn máy. Từng móng được đo lại bằng độ sâu của riêng nó sau khi chụp. Khung xem trước được phóng to để dễ căn, ảnh đo vẫn ở kích thước gốc.

## Xem lại và chỉnh mốc ảnh
- Xem kỹ **4 mốc**. Hai mốc xanh đo ngang chỗ rộng nhất. Hai mốc vàng đo từ đầu tới gốc lộ ra. Kéo từng mốc hoặc chọn tên mốc rồi chạm vị trí đúng. Nếu app không tìm được viền, chạm giữa móng trong ảnh rồi tự đặt cả 4 mốc. Nếu một mốc chưa vừa khung, bấm **Xem rộng**.
- Ô đối chiếu là số đọc độc lập từ thước. Có thể để trống hoặc nhập bằng dấu phẩy hay dấu chấm. Nhấn **Lưu** cho từng móng. Mỗi lần nhấn tạo một dòng lịch sử riêng.
- Nút đồng hồ mở lịch sử và nút chia sẻ xuất CSV. Vuốt sang trái để xóa một lần đo. Đừng đưa CSV hoặc ảnh cá nhân lên kho mã nguồn công khai.

## Thử sai số trong chế độ camera

Với cùng một móng, đo bằng thước theo đoạn thẳng giữa hai mép ở chỗ rộng nhất. Đo chiều dài từ đầu tới gốc móng lộ ra. Băng dính uốn theo mặt cong cho đại lượng khác. Đặt tay lại và thử ít nhất ba lần ở mỗi chế độ trên cả móng nhỏ và lớn. Ghi riêng các lần thiếu viền, thiếu độ sâu và cần quét lại vì CSV chỉ có các lần lưu thành công.

CSV lưu cả số tự động ban đầu nếu có (`auto_width_mm`, `auto_length_mm`) và số cuối cùng (`width_mm`, `length_mm`). Hai cột `absolute_*_error_mm` so sánh số **cuối cùng** với thước. Lịch sử tính sai số bề ngang trên tất cả các dòng có đối chứng, kể cả đã chỉnh và thủ công. Khi đánh giá riêng AI, tách theo cột `method` và so cột tự động với thước. Độ lặp lại tốt chưa chứng minh số đo đúng.

## Cách hoạt động của chế độ ảnh

- AVFoundation lấy ảnh và bản đồ chiều sâu tuyệt đối trong cùng lần chụp. Lọc sâu mặc định bật. Chế độ đo bằng ảnh có thể tắt trong **Cách đo**. [Bộ lọc](https://developer.apple.com/documentation/avfoundation/avcapturedepthdataoutput/isfilteringenabled) có thể nội suy điểm thiếu và ảnh hưởng kết quả. Tệp xuất đánh dấu cột `filtered`.
- Khi không tìm thấy viền trên ảnh gốc, ứng dụng có thể thử lại trên bản phối sáng tối và tương phản nhẹ. Ảnh gốc vẫn dùng để kiểm tra mép. Không thể phục hồi chi tiết đã cháy sáng.
- Vision ước lượng hướng và tên ngón. Core ML đề xuất vùng móng, thuật toán tìm biên trên ảnh màu điều chỉnh các mốc. Mô hình có thể nhầm da, vùng phản sáng hoặc bỏ sót móng. [Nguồn mô hình và giấy phép](THIRD_PARTY.md).
- Hiệu chỉnh méo xuyên tâm khi có bảng hiệu chuẩn, đổi điểm sang tia camera, áp dụng độ sâu trung vị ở giữa từng móng. Bộ lọc loại các lần đo thiếu dữ liệu, ngoài khoảng 16–46 cm hoặc phân vị 90 và 10 của độ sâu cách nhau trên 8 mm. Không tự bù góc nghiêng của từng ngón. Đây là ngưỡng thử nghiệm.
- Không cần máy chủ. Ảnh ở trong bộ nhớ khi xem kết quả. Chỉ lưu số đo và thông tin lần đo trong vùng dữ liệu ứng dụng. Không yêu cầu đăng nhập trong app.

## Kiểm tra và đóng gói

[Bản 0.11.0 (23)](docs/0.11.0-23/RELEASE.md) · [Bản 0.10.2 (22)](docs/0.10.2-22/RELEASE.md) · [Bản 0.10.1 (21)](docs/0.10.1-21/RELEASE.md)

Xem [bàn giao 0.6.0 (16)](docs/0.6.0-16/RELEASE.md), [bàn giao 0.5.1 (15)](docs/0.5.1-15/RELEASE.md) và [lượt kiểm thử và bàn giao 0.5.0 (14)](docs/0.5.0-14/RELEASE.md).

Các lượt chạy của **0.4.0 (13)** trên GitHub Actions gồm [kiểm tra thuật toán](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51193406785), [dựng ứng dụng iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51193401780) và [thử giao diện](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51193394884). Xem [ghi chú bản thử](docs/0.4.0-13/RELEASE.md).

Lịch sử chạy cho **0.3.0 (11)** trên GitHub Actions.

| Bài kiểm tra | Nội dung |
|---|---|
| [Số đo và mã iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51169956557) | Hình học, hướng lăn, nhận sai ngón, mất tín hiệu và điều kiện chuyển ngón |
| [Giao diện iOS Simulator](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51169956331) | Core ML, giao diện, lịch sử và CSV. Mục **Artifacts → simulator** chứa ảnh chụp màn hình |
| [Dựng IPA cho iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51169991652) | Kiểm tra gói arm64, phiên bản, tài nguyên và mã SHA-256 |

- [GitHub Actions](https://github.com/moc-sinh/NailMeasure-iOS/actions) kiểm tra hình học và trình tự quét, biên dịch cho iPhone và chạy Core ML trên iOS Simulator. Hình chữ nhật, ngón tay minh họa và các số đo mẫu chỉ có trong bản mô phỏng.
- Bản dựng tự động trên nhánh chính kiểm tra gói IPA tại máy dựng. Để nhận bản riêng, quy trình iPhone build nhận chứng thư công khai DER mã hóa Base64 qua trường `recipient` khi chạy thủ công. Tệp đính kèm được mã hóa để người giữ khóa riêng mở tại máy của mình. Tuyệt đối giữ khóa riêng ở máy nhận.
