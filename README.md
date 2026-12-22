# Đo móng · NailMeasure

[So sánh từng phiên bản](CHANGELOG.md) · [Tải bản thử](https://github.com/minhdn-del/NailMeasure-iOS/releases)

Ứng dụng thử nghiệm bằng tiếng Việt cho iPhone có **LiDAR mặt sau và iOS 17 trở lên**. Ứng dụng ước tính chiều ngang thẳng và chiều dài phần móng đang lộ ra. Không cần đặt thẻ chuẩn khi chụp.

**Phạm vi.** Hai số đo là hình chiếu gần đúng khi camera song song với móng. Chưa đo chiều dài theo mặt cong, chưa dựng mẫu 3D và chưa có xác nhận sai số trên thiết bị thật. Hai chữ số thập phân để so sánh các lần thử, không thể hiện độ chính xác đến 0,01 mm.

## Cài thử

1. Mở [các bản thử](https://github.com/minhdn-del/NailMeasure-iOS/releases) trên iPhone, tải tệp `NailMeasure.ipa` và lưu vào Tệp. Đây là gói chưa ký. Mở trực tiếp bằng Safari sẽ không cài được.
2. Nếu có AltStore Classic, chạy AltServer trên máy tính, kết nối điện thoại với máy tính qua USB hoặc Wi-Fi đã thiết lập. Mở AltStore Classic → My Apps → dấu + và chọn tệp IPA. Xem [hướng dẫn AltStore trên Windows](https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows) nếu chưa cài. Tài khoản miễn phí cần làm mới chữ ký định kỳ.
3. Hoặc trên Mac, cài Xcode và XcodeGen rồi chạy `xcodegen generate`. Mở `NailMeasure.xcodeproj`, chọn tài khoản ký của mình, đổi Bundle ID nếu cần, chọn iPhone đã ghép đôi và chạy.
4. Cho phép camera khi mở ứng dụng. Máy thiếu LiDAR sẽ không có số đo.

## Đo theo hình hướng dẫn

| 1 · Bốn ngón trái | 2 · Ngón cái trái | 3 · Bốn ngón phải | 4 · Ngón cái phải |
|---|---|---|---|
| ![Đặt tay theo viền đỏ](docs/0.2.0-7/guide-0.png) | ![Ngón cái trái đã khớp](docs/0.2.0-7/guide-1.png) | ![Mũi tên nhắc dịch máy sang trái](docs/0.2.0-7/guide-2.png) | ![Ngón cái phải đã khớp](docs/0.2.0-7/guide-3.png) |

*Giao diện bản 7 trên giả lập. Vị trí ngón và khoảng cách trong ảnh được mô phỏng. Chạm từng ảnh để xem lớn.*

1. Chụp theo thứ tự **4 ngón trái → cái trái → 4 ngón phải → cái phải**. Có thể chạm thanh bước phía trên để đổi lượt. Đặt úp bàn tay trên bàn ngang, dùng nền trơn mờ, đủ sáng, tránh bóng đèn phản chiếu. Xoay mặt móng cái lên khi chụp riêng.
2. Đưa các đầu ngón vào hình vẽ. Ô nét đứt là vị trí cần đặt móng. Chấm trắng là vị trí app ước tính dựa trên khớp ngón. Dịch **điện thoại** theo hướng mũi tên. Giữ máy song song với bàn, cách khoảng 25–35 cm. Không cần ép cả bàn tay khớp hoàn toàn với nét đỏ.
3. Các ô khớp sẽ chuyển xanh và có dấu tích. Giữ yên khoảng 1,2 giây để tự chụp. Mất ngón, lệch vị trí, rung nhiều hoặc thiếu tín hiệu độ sâu sẽ ngắt bộ đếm. Nút bên trái chuyển giữa tự chụp, bấm tay và hẹn 3 giây. Có thể bấm nút chụp khi khung chưa xanh nếu tay khác hình mẫu hoặc máy khó nhận ngón cái.
4. Kiểm tra ảnh vừa chụp. Chạm từng móng để sửa mốc, nhập số thước và lưu. Nếu nhận được đủ số đo và tên ngón, có thể xác nhận lưu chung các ngón còn thiếu. Khi chuyển bước, chỉ các số đã lưu được giữ lại. Màn hình cuối cho phép chụp bổ sung các ngón thiếu.

**Dấu tích xanh chỉ báo vị trí đặt tay.** Khoảng cách giữa khung hình hỗ trợ căn máy. Từng móng được đo lại bằng độ sâu của riêng nó sau khi chụp. Khung xem trước được phóng to để dễ căn, ảnh đo vẫn ở kích thước gốc.

## Xem lại và chỉnh mốc
- Xem kỹ **4 mốc**. Hai mốc xanh đo ngang chỗ rộng nhất. Hai mốc vàng đo từ đầu tới gốc lộ ra. Kéo từng mốc hoặc chọn tên mốc rồi chạm vị trí đúng. Nếu app không tìm được viền, chạm giữa móng trong ảnh rồi tự đặt cả 4 mốc. Nếu một mốc chưa vừa khung, bấm **Xem rộng**.
- Ô đối chiếu là số đọc độc lập từ thước. Có thể để trống hoặc nhập bằng dấu phẩy hay dấu chấm. Nhấn **Lưu** cho từng móng. Mỗi lần nhấn tạo một dòng lịch sử riêng.
- Nút đồng hồ mở lịch sử và nút chia sẻ xuất CSV. Vuốt sang trái để xóa một lần đo. Đừng đưa CSV hoặc ảnh cá nhân lên kho mã nguồn công khai.

## Thử sai số

Đo thử riêng một móng bằng thước theo đoạn thẳng giữa hai mép. Không dùng chiều dài của băng dính uốn cong để đối chiếu bề ngang. Thử đặt tay lại và chụp 3 lần. Lặp lại với móng nhỏ và lớn. Ghi chú bên ngoài số lần thiếu viền, thiếu độ sâu hoặc phải chụp lại vì CSV chỉ có các lần bấm lưu.

CSV lưu cả số tự động ban đầu nếu có (`auto_width_mm`, `auto_length_mm`) và số cuối cùng (`width_mm`, `length_mm`). Hai cột `absolute_*_error_mm` so sánh số **cuối cùng** với thước. Lịch sử tính sai số bề ngang trên tất cả các dòng có đối chứng, kể cả đã chỉnh và thủ công. Khi đánh giá riêng AI, tách theo cột `method` và so cột tự động với thước. Độ lặp lại tốt chưa chứng minh số đo đúng.

## Cách hoạt động

- AVFoundation lấy ảnh và bản đồ chiều sâu tuyệt đối trong cùng lần chụp. Tùy chọn lọc sâu mặc định tắt. Khi thiếu dữ liệu liên tục có thể thử bật trong **Cách đo**. Tệp xuất đánh dấu cột `filtered`.
- Vision ước lượng hướng và tên ngón. Core ML đề xuất vùng móng, thuật toán tìm biên trên ảnh màu điều chỉnh các mốc. Mô hình có thể nhầm da, vùng phản sáng hoặc bỏ sót móng. [Nguồn mô hình và giấy phép](THIRD_PARTY.md).
- Hiệu chỉnh méo xuyên tâm khi có bảng hiệu chuẩn, đổi điểm sang tia camera, áp dụng độ sâu trung vị ở giữa từng móng. Bộ lọc loại các lần đo thiếu dữ liệu, ngoài khoảng 16–46 cm hoặc phân vị 90 và 10 của độ sâu cách nhau trên 8 mm. Không tự bù góc nghiêng của từng ngón. Đây là ngưỡng thử nghiệm.
- Không cần máy chủ. Ảnh ở trong bộ nhớ khi xem kết quả. Chỉ lưu số đo và thông tin lần đo trong vùng dữ liệu ứng dụng. Không yêu cầu đăng nhập trong app.
- GitHub Actions chạy kiểm tra hình học, dựng IPA arm64 chưa ký và thử nạp Core ML trên iOS Simulator. Mẫu hình chữ nhật tổng hợp chỉ có trong bản simulator. Xem [quy trình kiểm tra](https://github.com/minhdn-del/NailMeasure-iOS/actions).
