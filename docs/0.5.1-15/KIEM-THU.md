# Thử 0.5.1 (15) trên iPhone

Đây là quy trình thử đề xuất. Chưa có số đo vật lý từ phiên bản này. Hãy giữ riêng dữ liệu của từng người và dùng mã ẩn danh khi tổng hợp.

## Kiểm nhanh tư thế

1. Đặt iPhone dọc trên bàn, đầu có camera trước ở xa người. Kiểm tra chữ xuôi suốt lượt đo. Chọn **Tay trái**, đặt nhẹ đệm ngón vào bóng mờ ở dưới. Nhấc rồi đặt xuống để tránh cử chỉ vuốt từ mép máy.
2. Để nguyên ngón. Tay kia chỉnh thước ở trên. Kiểm tra các nút trừ, cộng, thanh trượt, dịch tâm, đặt lại tâm và xác nhận. Chạm, giữ hoặc rê trong vùng thước không được đổi số, bấm nút hoặc chuyển ngón. Ghi lại nếu iOS nhận nhầm cử chỉ hệ thống, nếu tay che chữ, hoặc nếu phải nhấc ngón mới bấm được nút.
3. Với ngón cái trái, bấm **Đặt ngang** và đưa ngón từ trái sang. Chỉnh lên, xuống rồi đặt lại tâm. Chuyển sang ngón trỏ, kiểm tra vạch quay về dọc. Chạm quay lại và kiểm tra tư thế ngang được giữ. Thử tương tự bên phải.
4. Thử **Đo cả hai tay**. Kiểm tra thứ tự từ cái đến út, thời điểm đổi tay, nút bỏ qua trong menu ba chấm và đo lại một ngón. Xem kết quả, mở chi tiết một ngón, lưu rồi mở lại từ hồ sơ.
5. Lặp lại trên máy có màn hình nhỏ, khi tăng cỡ chữ và khi bật Thu phóng màn hình. Với chữ rất lớn, thử cuộn riêng phần nút phía trên và kiểm tra thước phía dưới vẫn đứng yên. Kiểm tra độ sáng khôi phục khi ra nền hoặc thoát.

## Thước và độ lặp lại

- Trong **Tùy chọn → Kiểm tra thước**, đối chiếu các mốc 10 và 50 mm bằng thước vật lý, tránh nhìn xiên. Ghi riêng máy, chế độ hiển thị, số đọc trước và sau hiệu chuẩn. Mốc kiểm tra của kế hoạch cho cả hai chiều dài là sai lệch không quá 0,2 mm. Khi đổi chế độ hiển thị cần kiểm tra lại.
- Tại cùng một độ mở, kiểm tra khoảng cách vạch cho cả đặt dọc và đặt ngang. Dịch cả hai vạch sang hai biên và đo lại. Không dùng ảnh Simulator làm chuẩn cho màn hình thật.
- Chạy hai lượt **A · Cố định tâm** và **B · Dịch tâm**. Nhấc hẳn ngón trước khi đặt lại. Mỗi lượt gồm ba lần cho từng ngón cái, trỏ và út trái. Dao động nhỏ chỉ cho biết tính lặp lại.

## Camera, vòm và đối chứng

| Tình huống | Quan sát cần ghi |
|---|---|
| Tắt camera trước hoặc từ chối quyền | Vẫn căn được, chi tiết ngón phân biệt mặc định với dự phòng 330 mm |
| Bật hỗ trợ, che ống kính rồi bỏ tay | Kiểm tra tín hiệu mất sau tối đa 0,8 giây từ mẫu cuối, quay lại khi ổn định, ghi đúng nguồn lúc xác nhận |
| Có PD hai mắt đã đo | Thử nhập số có dấu phẩy, bấm lưu rồi mở lại. Chọn **Dùng mặc định** khi đổi người. Nếu chưa biết PD, giữ 62 mm |
| Nghiêng máy quá 15° | Khi có dữ liệu cảm biến, thử cả **Căn lại** và **Vẫn ghi nhận**. Đặt máy nằm phẳng rồi kiểm tra cảnh báo biến mất |
| Đo vòm | Thử ảnh chụp và ảnh thư viện, kéo và phóng ảnh rồi kiểm tra kính lúp đi theo mốc. Chọn hai mép trước, đặt đỉnh gần đường vàng. Kiểm tra cung xanh có bám đường vòm thật |
| Đối chứng | Nhập cung đo độc lập. Chênh lệch âm nghĩa là hụt. Kiểm tra cảnh báo khi hụt hơn 0,3 mm hoặc dư hơn 0,5 mm |
| Lưu và xuất | Đo lại một ngón sẽ xóa vòm ảnh của riêng ngón đó. Bỏ qua ngón sẽ xóa cả số đối chứng của ngón. Kiểm tra lịch sử cũ, nhãn nguồn và CSV |

Khi vị trí hai mép hoặc đỉnh không rõ, hủy bước ảnh và chọn một trong ba mức vòm. Kính lúp phóng ảnh có sẵn. Mô hình cung tròn không bao quát mọi dạng móng.

## Đánh giá với dữ liệu thật

Đo độc lập phần rộng nhất trên cùng móng bằng băng mỏng không co giãn, đánh dấu hai mép, dán phẳng và đọc bằng thước mm. Ghi số này trước khi xem kết quả của ứng dụng. Nhập qua **Kết quả → Tên ngón → Đối chứng**. Đối chiếu thêm với độ vừa thật của móng úp.

- Để so tư thế của 0.5.0 (14) và 0.5.1 (15), dùng cùng máy, cùng ngón, cùng thước và cùng cài đặt. Đổi thứ tự thử giữa các người tham gia. Tách CSV theo bản. Ghi thời gian, số lần chạm nhầm, số lần phải nhấc tay để bấm, số ngón bỏ qua và số lần phải xoay máy.
- Mỗi bản dùng thư mục riêng, mỗi người một thư mục con như `mau15/P01/trai.csv` và `mau15/P01/phai.csv`. Chỉ dùng một phiên chính cho mỗi ngón. Không đưa CSV thật lên GitHub. Chạy `py Tools/field_validation.py mau15` từ thư mục mã nguồn. Cột `personal_pd` cho biết camera có dùng PD riêng hay không. Dữ liệu cũ có thể thiếu cột này. Tệp xuất không chứa trị số PD hay ảnh mặt.
- Trong báo cáo, **Bản 13 tính lại** dùng cùng độ mở với 330 mm và vòm chọn tay. Đây không phải phép thử hai tư thế giữa bản 14 và 15. Cần so riêng các lần căn thật theo từng người và ngón.
- Kế hoạch cần 15–20 người, ít nhất 90% số ngón lệch không quá 0,5 mm và không ngón nào hụt quá 0,3 mm. Ghi cả tỷ lệ bỏ qua, dự phòng và số thiếu đối chứng. Chưa điều chỉnh bảng hệ số từ dữ liệu mô phỏng.

## Kiểm tra ảnh Simulator

Với Python và Pillow, chạy `py Tools/verify_placement.py duong-dan-thu-muc-anh` trên ảnh gốc trong gói `simulator` của GitHub Actions. Công cụ kiểm tra mốc 50 mm, các đoạn 10 mm, khoảng cách hai vạch ở 11 mm dọc, 14 mm ngang, và phía xuất hiện của bóng ngón cái ở mật độ mô phỏng 460 ppi.
