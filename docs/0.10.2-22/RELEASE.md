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
