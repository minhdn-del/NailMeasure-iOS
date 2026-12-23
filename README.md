# Đo móng · NailMeasure

[![Kiểm tra số đo](https://github.com/minhdn-del/NailMeasure-iOS/actions/workflows/geometry.yml/badge.svg?branch=feature%2Fiphone-phase3&event=workflow_dispatch)](https://github.com/minhdn-del/NailMeasure-iOS/actions/workflows/geometry.yml)
[![Mô phỏng iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/workflows/simulator.yml/badge.svg?branch=feature%2Fiphone-phase3&event=workflow_dispatch)](https://github.com/minhdn-del/NailMeasure-iOS/actions/workflows/simulator.yml)
[![Dựng ứng dụng iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/workflows/ios.yml/badge.svg?branch=feature%2Fiphone-phase3&event=workflow_dispatch)](https://github.com/minhdn-del/NailMeasure-iOS/actions/workflows/ios.yml)

[So sánh từng phiên bản](CHANGELOG.md) · [Các bản đã công bố](https://github.com/minhdn-del/NailMeasure-iOS/releases)

**[0.9.0 (19) · AI gợi ý độ mở](docs/0.9.0-19/RELEASE.md) · iPhone từ iOS 17.** Chọn tay, đặt máy nằm phẳng rồi giữ đệm ngón trên hình móng. Căn và xác nhận hai ngón mẫu. Từ ngón tiếp theo, AI có thể tự đặt hai vạch dựa trên các mẫu và vùng chạm. Kiểm tra phần rộng nhất của móng trước khi bấm tiếp. Chế độ này không cần camera hay LiDAR.

## Một ảnh cho bốn ngón

| Kiểm tra thẻ | Căn mép | Thử màu | Thêm ngón cái |
|---|---|---|---|
| ![Bốn góc thẻ](docs/0.6.0-16/sizer-card-corners.png) | ![Hai mép](docs/0.6.0-16/sizer-card-edges.png) | ![Màu minh họa](docs/0.6.0-16/sizer-card-color.png) | ![Kết quả năm ngón](docs/0.6.0-16/sizer-card-five.png) |

1. Chọn đúng tay. Đặt bốn đầu ngón hướng lên, móng hướng về camera. Đặt thẻ trống [ID-1 cỡ 85,60 × 53,98 mm](https://www.iso.org/standard/31432.html) nằm ngang phía trên các đầu ngón. Kê mặt thẻ ngang tầm mặt móng. Tránh dùng giấy tờ, thẻ có số hoặc thông tin cá nhân.
2. Chụp thẳng từ trên xuống hoặc lấy ảnh có sẵn. Kiểm tra đủ bốn góc rồi xác nhận thẻ. Nếu cần, bấm **Đặt lại** và chạm lần lượt từ góc trên trái theo chiều kim đồng hồ.
3. Làm từ trái qua phải trên ảnh. Mỗi móng cần hai mốc ở phần rộng nhất. Kiểm tra mốc gợi ý, kéo để chỉnh hoặc chạm hai mép nếu chưa có mốc. Dùng nút mũi tên để dịch từng điểm.
4. Chọn **Mộc** để xem ảnh gốc hoặc chạm một trong năm màu. Vùng tô mô phỏng theo viền nhận diện hoặc hình bo tròn khi đặt tay. Chọn độ cong chung rồi bấm **Xem kết quả**.
5. Có thể đo thêm ngón cái trên kính. Bấm **Lưu hồ sơ ảnh** để lưu kết quả vào máy. Mở lại bằng nút đồng hồ trong **Chụp 4 ngón với thẻ**. Sao chép và chia sẻ chỉ dùng văn bản. Ảnh gốc không nằm trong hồ sơ.

Ảnh trên là mẫu mô phỏng. [Hướng dẫn kiểm tra trên iPhone](docs/0.6.0-16/KIEM-THU.md) mô tả cách đặt thẻ, hạn chế của phép đo và cách đối chứng. Hiện chưa có số đo trên tay thật để xác nhận sai số.

## Đo khi iPhone nằm xuôi

Đặt máy nằm phẳng, cạnh dưới gần người. Đọc chữ xuôi trong suốt lượt đo. Ảnh dưới đây là giao diện cách đo trên kính của bản 15.

| Đặt ngón từ dưới | Ngón cái trái | Ngón cái phải | Kết quả |
|---|---|---|---|
| ![Căn hai mép](docs/0.5.1-15/sizer-ruler.png) | ![Đặt từ trái](docs/0.5.1-15/sizer-thumb-left.png) | ![Đặt từ phải](docs/0.5.1-15/sizer-thumb-right.png) | ![Mở chi tiết từng ngón](docs/0.5.1-15/sizer-results.png) |

1. Chọn **Tay trái**, **Tay phải** hoặc **Đo cả hai tay**. Nhìn sơ đồ ngón ở đầu màn hình. Đặt nhẹ đệm ngón lên bóng mờ phía dưới, đầu ngón hướng lên trên màn hình. Tránh vuốt từ sát cạnh dưới vì iOS có cử chỉ về màn hình chính.
2. Với ngón cái, có thể chạm **Đặt ngang** để đưa ngón từ bên cùng tay. Chạm **Đặt dọc** để trở lại. Mỗi ngón tiếp theo bắt đầu từ dưới.
3. Giữ khoảng 0,38 giây để lấy tâm. Kéo từng ô **Mép** để chỉnh riêng một vạch. Khi đặt ngang, kéo lên xuống. Thanh trượt và nút −/+ vẫn chỉnh cả hai vạch. Mũi tên dịch cả cặp. Bấm **Đặt lại tâm** nếu muốn đặt lại ngón. Chạm nút xanh để ghi nhận hoặc vào **… → Bỏ qua** nếu không rõ mép.
4. Chọn vòm chung, rồi mở từng ngón để đo lại, chụp vòm hoặc nhập số đối chứng. Bấm **Lưu hồ sơ** ở thanh dưới. Nút đồng hồ tại màn hình chính mở lại hồ sơ.
5. Trong **Tùy chọn**, có thể kiểm tra thước, thay đổi độ sáng và thử độ lặp lại A hoặc B. Máy chưa có trong bảng mật độ điểm ảnh cần kiểm thước thật trước.

## Tùy chọn camera trước và ảnh vòm

| Cài đặt | Đặt ba mốc | So sánh với số đối chứng |
|---|---|---|
| ![Cài đặt](docs/0.5.1-15/sizer-optics.png) | ![Kính lúp khi đặt mốc](docs/0.5.1-15/sizer-points.png) | ![Kiểm tra độ chênh](docs/0.5.1-15/sizer-comparison.png) |

- **Tùy chọn → Ước tính khoảng cách mắt** mặc định tắt. Khi bật, camera trước dùng khoảng cách hai đồng tử (PD) mặc định 62 mm. Nếu đã biết PD hai mắt của mình, có thể nhập riêng. Hãy chờ tín hiệu ổn định. Khi thiếu tín hiệu, ứng dụng dùng 330 mm và ghi rõ ở chi tiết từng ngón.
- **Kết quả → Tên ngón → Đo vòm** dùng ảnh đầu ngón. Căn ảnh rồi chạm mép trái, mép phải và đỉnh vòm. Kính lúp 2,5× theo mốc đang chỉnh. Kiểm tra cung xanh trước khi áp dụng.
- **Đối chứng** nhận độ dài băng đã đánh dấu dọc theo vòm. [Hướng dẫn thử trên iPhone](docs/0.5.1-15/KIEM-THU.md) có cách kiểm tra cả tư thế và số đo.

Các hình trên lấy từ Simulator, số liệu là minh họa. Độ mở trên kính, bề ngang ước tính và chiều rộng theo cung là ba đại lượng khác nhau. Vòm được xấp xỉ bằng cung tròn. Mã 0–9 và bộ XS–L theo bảng mẫu với mức đệm 0,25 mm. Hãy thử với phom móng của shop. Chưa xác nhận sai số trên iPhone thật.

Xem lại [giao diện và ghi chú bản 14](docs/0.5.0-14/RELEASE.md) và [bản 13](docs/0.4.0-13/RELEASE.md).

## Chế độ camera và LiDAR

Chỉ mục **Đo bằng camera và LiDAR** của các bản cũ cần iPhone có LiDAR phía sau.

**Phạm vi.** Hai số đo là hình chiếu gần đúng khi camera song song với móng. Chưa đo chiều dài theo mặt cong, chưa dựng mẫu 3D và chưa có xác nhận sai số trên thiết bị thật. Hai chữ số thập phân để so sánh các lần thử, không thể hiện độ chính xác đến 0,01 mm.

## Cài thử

1. Lưu `NailMeasure-0.6.0-16.ipa` vào ứng dụng **Tệp** trên iPhone. Bản **0.6.0 (16)** được bàn giao riêng. Các bản cũ đã công bố vẫn có trên GitHub. Đây là gói chưa ký nên mở trực tiếp bằng Safari sẽ không cài được.
2. Nếu có AltStore Classic, chạy AltServer trên máy tính, kết nối điện thoại với máy tính qua USB hoặc Wi-Fi đã thiết lập. Mở AltStore Classic → My Apps → dấu + và chọn tệp IPA. Xem [hướng dẫn AltStore trên Windows](https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows) nếu chưa cài. Tài khoản miễn phí cần làm mới chữ ký định kỳ.
3. Hoặc trên Mac, cài Xcode và XcodeGen rồi chạy `xcodegen generate`. Mở `NailMeasure.xcodeproj`, chọn tài khoản ký của mình, đổi Bundle ID nếu cần, chọn iPhone đã ghép đôi và chạy.
4. Camera cần quyền khi bật ước tính mắt, chụp vòm hoặc dùng chế độ LiDAR. Nếu cần giữ số đo cũ, hãy xuất CSV trước khi thay đổi tài khoản ký, mã ứng dụng hoặc xóa bản đã cài.

## Quét từng móng bằng LiDAR · Giao diện cũ 0.3.0 (11)

| Chọn cách đo | Căn giữa | Lăn theo hướng dẫn | Đã lưu |
|---|---|---|---|
| ![Chọn quét 10 móng hoặc một móng](docs/0.3.0-11/home.png) | ![Đưa một móng vào dấu ngắm](docs/0.3.0-11/scan-0.png) | ![Vòng sáng theo các góc đã đủ](docs/0.3.0-11/scan-1.png) | ![Dấu tích sau khi lưu số đo](docs/0.3.0-11/scan-2.png) |

Ảnh chụp từ iOS Simulator dùng ngón tay minh họa. Khi quét trên iPhone, vòng hiển thị hình trực tiếp từ camera. Xem thêm [kết quả và quét bù](docs/0.3.0-11/results.png) hoặc [hướng dẫn khi tăng cỡ chữ](docs/0.3.0-11/large-type.png).

1. Chọn **Quét một móng** để thử một ngón, hoặc **Quét 10 móng** để quét từ cái đến út, tay trái trước. Đặt tay trên nền mờ, đủ sáng và cách máy khoảng 25–35 cm. Để lộ cả bàn tay cho camera dù vòng chỉ hiển thị vùng ở giữa.
2. Đưa móng được gọi tên vào dấu ngắm, hướng đầu ngón lên trên. Khi thấy mũi tên thẳng, dịch điện thoại theo mũi tên. Khi vòng sáng ở trên và ảnh phóng gần, giữ máy yên. Lăn nhẹ ngón theo mũi tên cong và dừng một nhịp ở mỗi bên. Bên nào đạt trước đều được.
3. Chạm biểu tượng loa để bật hoặc tắt giọng Việt. Vòng chỉ đầy khi đủ dữ liệu. Dấu tích và rung báo đã lưu. Nếu mất tín hiệu ngắn, phần đã đủ có thể được giữ lại. Đổi nhầm ngón hoặc mất dấu lâu sẽ bắt đầu lại móng đang đo.
4. Chọn **Bỏ qua** khi cần. Ở trang kết quả, bấm **Quét bổ sung** cho ngón thiếu hoặc chạm số đo để quét lại và nhập số đối chứng. Lần quét lại thành công tạo dòng mới trong lịch sử. Không có video trong tệp xuất.
5. Nếu vòng liên tục dừng, kiểm tra ánh sáng và hướng ngón, mở trợ giúp bằng dấu hỏi hoặc dùng **Đo bằng ảnh**. Tránh chọn size móng giả chỉ dựa vào bề ngang thẳng.

### Cách tính trong chế độ quét

- Mỗi mẫu dùng video và độ sâu tuyệt đối cùng thời điểm. Khung mất, thiếu hiệu chuẩn hoặc không khớp tỉ lệ bị bỏ qua. Tham khảo [cách đồng bộ của Apple](https://developer.apple.com/documentation/avfoundation/capturing-depth-using-the-lidar-camera).
- Vision dùng toàn cảnh để nhận bàn tay và khớp. Ứng dụng chọn vùng vuông ở giữa theo ngón, khoảng cách và tiêu cự để mô hình tìm viền. Các mốc được đưa về tọa độ gốc trước khi đo. Ảnh màu được kiểm tra độ sáng, phản chiếu và tương phản tại biên.
- Mặt phẳng khớp với vùng sâu giữa móng chỉ dùng để ước tính hướng nghiêng. Bốn khung chính diện phải có khoảng biến thiên ngang tối đa 0,45 mm và dọc tối đa 0,60 mm. Cần thêm ba khung tương thích ở mỗi bên. Các ngưỡng thử nghiệm này kiểm tra độ ổn định, không biểu thị sai số với thước.
- Kết quả là trung vị riêng cho hai kích thước chính diện. Với các dòng `Quét video`, cột `samples` là số điểm sâu ít nhất và `p90_p10_mm` là độ phân tán lớn nhất trong nhóm chính diện. Các khung bên không được cộng vào chiều rộng.

## Đo theo hình hướng dẫn

Chọn **Đo bằng ảnh** để dùng cách đo của bản 7. Trên bản 11, nút đóng nằm bên trái tiêu đề khi đang căn máy. Bốn thẻ bên dưới cho phép chọn bước chụp.

| 1 · Bốn ngón trái | 2 · Ngón cái trái | 3 · Bốn ngón phải | 4 · Ngón cái phải |
|---|---|---|---|
| ![Đặt tay theo viền đỏ](docs/0.3.0-11/guide-0.png) | ![Ngón cái trái đã khớp](docs/0.3.0-11/guide-1.png) | ![Mũi tên nhắc dịch máy sang trái](docs/0.3.0-11/guide-2.png) | ![Ngón cái phải đã khớp](docs/0.3.0-11/guide-3.png) |

*Giao diện bản 11 trên giả lập. Vị trí ngón và khoảng cách trong ảnh được mô phỏng. Chạm từng ảnh để xem lớn. [Xem ảnh bản 7](docs/0.2.0-7).*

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

- AVFoundation lấy ảnh và bản đồ chiều sâu tuyệt đối trong cùng lần chụp. Tùy chọn lọc sâu mặc định tắt. Khi thiếu dữ liệu liên tục có thể thử bật trong **Cách đo**. Tệp xuất đánh dấu cột `filtered`.
- Vision ước lượng hướng và tên ngón. Core ML đề xuất vùng móng, thuật toán tìm biên trên ảnh màu điều chỉnh các mốc. Mô hình có thể nhầm da, vùng phản sáng hoặc bỏ sót móng. [Nguồn mô hình và giấy phép](THIRD_PARTY.md).
- Hiệu chỉnh méo xuyên tâm khi có bảng hiệu chuẩn, đổi điểm sang tia camera, áp dụng độ sâu trung vị ở giữa từng móng. Bộ lọc loại các lần đo thiếu dữ liệu, ngoài khoảng 16–46 cm hoặc phân vị 90 và 10 của độ sâu cách nhau trên 8 mm. Không tự bù góc nghiêng của từng ngón. Đây là ngưỡng thử nghiệm.
- Không cần máy chủ. Ảnh ở trong bộ nhớ khi xem kết quả. Chỉ lưu số đo và thông tin lần đo trong vùng dữ liệu ứng dụng. Không yêu cầu đăng nhập trong app.

## Kiểm tra và đóng gói

Xem [bàn giao 0.6.0 (16)](docs/0.6.0-16/RELEASE.md), [bàn giao 0.5.1 (15)](docs/0.5.1-15/RELEASE.md) và [lượt kiểm thử và bàn giao 0.5.0 (14)](docs/0.5.0-14/RELEASE.md).

Các lượt chạy của **0.4.0 (13)** trên GitHub Actions gồm [kiểm tra thuật toán](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51193406785), [dựng ứng dụng iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51193401780) và [thử giao diện](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51193394884). Xem [ghi chú bản thử](docs/0.4.0-13/RELEASE.md).

Lịch sử chạy cho **0.3.0 (11)** trên GitHub Actions.

| Bài kiểm tra | Nội dung |
|---|---|
| [Số đo và mã iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51169956557) | Hình học, hướng lăn, nhận sai ngón, mất tín hiệu và điều kiện chuyển ngón |
| [Giao diện iOS Simulator](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51169956331) | Core ML, giao diện, lịch sử và CSV. Mục **Artifacts → simulator** chứa ảnh chụp màn hình |
| [Dựng IPA cho iPhone](https://github.com/minhdn-del/NailMeasure-iOS/actions/runs/51169991652) | Kiểm tra gói arm64, phiên bản, tài nguyên và mã SHA-256 |

- [GitHub Actions](https://github.com/minhdn-del/NailMeasure-iOS/actions) kiểm tra hình học và trình tự quét, biên dịch cho iPhone và chạy Core ML trên iOS Simulator. Hình chữ nhật, ngón tay minh họa và các số đo mẫu chỉ có trong bản mô phỏng.
- Bản dựng tự động trên nhánh chính kiểm tra gói IPA tại máy dựng. Để nhận bản riêng, quy trình iPhone build nhận chứng thư công khai DER mã hóa Base64 qua trường `recipient` khi chạy thủ công. Tệp đính kèm được mã hóa để người giữ khóa riêng mở tại máy của mình. Tuyệt đối giữ khóa riêng ở máy nhận.
