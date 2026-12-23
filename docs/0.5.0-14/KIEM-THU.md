# Thử Phase 2 trên iPhone • 0.5.0 (14)

Bản thử cho iOS 17 trở lên. Chế độ căn trên kính vẫn dùng được khi tắt camera. Camera trước và ảnh vòm là hai lựa chọn độc lập. Thử từng tính năng riêng trước khi dùng chung.

## Thử nhanh

1. Vào **Tùy chọn → Kiểm tra thước**. Kiểm vạch 10 mm và 50 mm bằng chuẩn thật. Ghi mức lệch trước khi hiệu chỉnh. Thử cả Display Zoom và chữ lớn theo [quy trình bản 13](../0.4.0-13/KIEM-THU.md). Cần kiểm chứng vật lý kể cả khi phép vẽ đúng trên Simulator.
2. Trong **Tùy chọn**, bật **Ước tính khoảng cách mắt**. Chọn tay trái hoặc phải. Cho phép camera nếu muốn thử. Đặt iPhone trên bàn, để trống camera trước, nhìn thẳng xuống màn hình. Vùng căn dịch sang bên để giảm nguy cơ che ống kính.
3. Nhìn dòng trạng thái mắt khi chỉnh hai vạch. Dòng xanh là ước tính đang dùng. Dòng vàng báo đang dùng số dự phòng 330 mm. Nếu máy không có dữ liệu phù hợp hoặc không cấp quyền, vẫn có thể hoàn thành. Dùng nút ba chấm để tắt trong lúc đo. Hai chế độ thử lặp A/B giữ nguyên cách đo bản 13.
4. Sau khi chọn vòm chung, vào kết quả, chạm **Đo vòm** cạnh đúng ngón. Hướng đầu ngón vào camera sau, nhìn rõ mặt cắt, giữ mặt móng ở phía trên. Chụp hoặc chọn ảnh có sẵn. Nếu máy không lấy nét ở gần, lùi ra rồi phóng ảnh. Không cần thẻ chuẩn trong ảnh.
5. Kéo ảnh vào giữa, chỉnh phóng đại rồi chạm **Đặt ba mốc**. Chạm mép trái, mép phải, đỉnh vòm. Kéo từng điểm hoặc chọn nhãn rồi dùng mũi tên để chỉnh. Đường nét đứt nối hai mép. Đường xanh mô phỏng cung tròn. Nếu hình vòm thật không khớp đường xanh, hủy và dùng mức vòm chọn tay. Khi đúng, chạm **Áp dụng cho ngón này**.
6. Chọn một mức vòm thủ công để bỏ tỉ lệ từ ảnh. Đo lại độ rộng sẽ xóa tỉ lệ ảnh cũ của riêng ngón đó. Đo lại mà vẫn là cùng móng thì số đối chứng được giữ, có thể sửa hoặc bỏ riêng. Bỏ qua móng sẽ xóa cả hai. Không có thao tác nào thay đổi ngón còn lại.
7. Đo cung thật độc lập rồi bấm **Đối chứng**, nhập mm, bấm **Ghi số đối chứng**. Ở cuối kết quả chọn **Lưu hồ sơ** và **Chia sẻ CSV**. Mở lại hồ sơ để kiểm tra. Chỉ sửa được trong phiên đo đang mở.

## Kiểm tra cảm biến và quyền

| Tình huống | Cần quan sát trên iPhone |
|---|---|
| Tắt ước tính mắt | Căn trực tiếp không yêu cầu camera. Hồ sơ ghi mặc định 330 mm |
| Bật camera trước | Chỉ chạy trong lúc căn khi ứng dụng hoạt động. Di chuyển mặt gần rồi xa, chờ số ổn định trước khi xác nhận |
| Nhìn xiên, nhiều người, che ống kính, ngắt ứng dụng | Ứng dụng không giữ số mắt cũ quá 0,8 giây nếu mất khung. Kiểm tra việc chuyển sang 330 mm, dừng camera khi ra nền và hoạt động trở lại |
| Từ chối quyền | Căn bằng 330 mm, chọn vòm tay hoặc ảnh đã có. Không bắt buộc mở camera |
| Chuyển sang kết quả | Camera trước dừng. Thử chụp bằng camera sau và quay về. Chụp lại hoặc hủy không được làm biến mất những số đo đã xác nhận |
| Ảnh quá xiên, đỉnh ngoài vùng giữa, mép chạm nhau | Sửa mốc hoặc chụp lại. Chỉ nhận khi ba điểm đủ điều kiện |
| Lưu hồ sơ | So sánh số trước và sau khi mở lại. Ứng dụng lưu số và nguồn tính, không ghi ảnh mặt hoặc ảnh đầu ngón vào hồ sơ. Ảnh đã chọn từ thư viện vẫn thuộc thư viện |

## Cách tính và giới hạn

- [Vision](https://developer.apple.com/documentation/vision/vnfaceobservation) cung cấp góc mặt và [vị trí các mốc](https://developer.apple.com/documentation/vision/vnfacelandmarkregion2d/pointsinimage%28imagesize%3A%29). Dùng tâm đồng tử nếu có đủ hai bên, hoặc tâm hai đường viền mắt. Góc mặt chỉ giúp lọc tư thế, không xác định chính xác hướng nhìn.
- Ước tính khoảng cách theo độ tách hai mắt trên ảnh và tiêu cự pixel từ [ma trận nội tại từng khung hình](https://developer.apple.com/videos/play/wwdc2017/507/). Giả định khoảng cách hai đồng tử 62 mm như kế hoạch. Sai khác cá nhân có thể làm lệch kết quả. Nếu thiếu thông số máy, không có đúng một khuôn mặt, góc quay hoặc cúi quá 15°, hay số nằm ngoài 200–500 mm, dùng số dự phòng. Không ép một giá trị ngoài dải thành 200 hoặc 500 mm.
- Cần tối thiểu ba mẫu, lấy trung vị tối đa năm mẫu. Khoảng dao động không quá 8% trung vị. Cách nhau trên 0,65 giây thì lấy lại chuỗi. Đây là ngưỡng thử nghiệm.
- Gọi W là khoảng cách hai mép trên ảnh, H là khoảng cách vuông góc từ đỉnh tới đường nối hai mép. Tỉ lệ α = H/W không phụ thuộc phóng đại đồng đều. Chấp nhận W từ 20% chiều rộng khung, hình chiếu đỉnh trong vùng 32–68% dây cung và 0 ≤ α ≤ 0,5. Hệ số cung tròn là (1 + 4α²) × atan(2α) / (2α), bằng 1 khi phẳng. Hệ số này thay thế cả hai hệ số vòm chọn tay. Móng nhìn từ đầu ngón có thể cong khác ở chỗ rộng nhất, đặc biệt khi móng cắt sát, lệch hoặc có lớp đắp.
- Công thức từ bản 13 được tính lại trên cùng độ mở, cùng mức vòm thủ công, với khoảng cách mắt mặc định. Đây là so sánh phương pháp tính. Cần đối chứng để kết luận độ chính xác. Hệ số chiều cao từng ngón, quy ước mã 0 rộng 17 mm và đệm 0,25 mm vẫn là giả định thử.

## Thu đối chứng và phân tích

Thử 15–20 người độc lập. Đánh dấu hai rãnh bên tại chỗ móng rộng nhất bằng băng mỏng không giãn ôm đúng vòm. Trải phẳng rồi đọc giữa hai dấu. Đọc hai lần trước khi xem số ứng dụng, đọc lần ba nếu chênh quá 0,3 mm và giữ trung vị. Ghi cả lần không rõ mốc. Chưa thay hệ số theo bộ dùng để đánh giá. Nếu cần hiệu chỉnh, dùng nhóm người riêng và kiểm tra lại trên một nhóm độc lập.

CSV có các cột bổ sung sau.

| Cột | Cách đọc |
|---|---|
| eye_mm và eye_source | Giá trị dùng lúc xác nhận. camera là ước tính, fallback là dự phòng, manualDefault là tắt tùy chọn. simulation chỉ có trong thử nghiệm |
| arch_ratio và arch_factor | Tỉ lệ H/W nếu có ảnh và hệ số đã dùng. arch là mức vòm chọn tay làm mốc so sánh |
| baseline_arc_mm và arc_mm | Ước tính theo cách bản 13 và kết quả hiện tại, cùng một lần căn |
| reference_arc_mm và error_mm | Số đối chứng và hiệu của kết quả hiện tại trừ số đối chứng. Âm là hụt |
| latest | Chỉ dòng true được dùng khi tổng hợp. Mỗi phiên giữ cả các lần căn trước khi sửa |

Đặt tệp cục bộ theo cấu trúc `mau/P01/tay.csv`, `mau/P02/trai.csv`, `mau/P02/phai.csv` và tiếp tục theo mã ẩn danh. Mỗi người một thư mục, mỗi ngón một lượt chính. Không đưa dữ liệu cá nhân lên kho GitHub. Từ thư mục mã nguồn, chạy `python3 Tools/field_validation.py mau` hoặc `py Tools/field_validation.py mau` trên Windows.

Báo cáo ghép cùng một móng với cùng số đối chứng, phân nhóm theo loại nguồn, ngón và mã máy. Kiểm tra số ngón bỏ qua, số thiếu đối chứng và số lượt về dự phòng. Đánh giá tỷ lệ trong ±0,35 mm và ±0,5 mm, trung vị và phân vị 90 của sai số tuyệt đối, sai lệch có dấu, số lần hụt quá 0,3 mm. Mốc thử của kế hoạch là ít nhất 90% trong ±0,5 mm và không có ngón hụt quá 0,3 mm trong mẫu. Một mẫu nhỏ không bảo đảm độ chính xác cho mọi người. Cần kiểm tra độ vừa với móng úp thật theo phom của shop.
