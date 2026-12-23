# Bàn giao phiên bản

Mỗi lần cập nhật ứng dụng, đưa bảng so sánh trực tiếp vào phần bàn giao bằng tiếng Việt, ghi chú GitHub Release và mục mới nhất của CHANGELOG.md. Giữ lại các mục cũ để theo dõi qua từng phiên bản.

Ghi rõ số phiên bản và số bản dựng đang so sánh. Bảng cần có hạng mục, cách dùng bản trước, thay đổi ở bản mới và lợi ích cụ thể. Ghi rõ phần đã kiểm tra, phần chưa thử trên iPhone thật và giới hạn còn lại. Chỉ kết luận sai số giảm khi có số đo đối chứng tương ứng.

## Ưu tiên tốc độ CI

Ưu tiên [Incredibuild](https://app.incredibuild.com/getting-started?step=1) cho công việc mà dịch vụ hỗ trợ. Trước khi chạy, kiểm tra máy đã được kết nối với kho và chọn cấu hình nhanh nhất sẵn có trong phạm vi được cấp. Trên nhánh có cấu hình `INCREDIBUILD_LINUX_RUNNER`, dùng nhãn Ubuntu x64 thực tế từ Incredibuild cho biến GitHub Actions này. Khi chưa được cấp máy, để biến trống để dùng Ubuntu của GitHub.

Dùng `macos-26` trên Apple silicon cho Xcode, bản iPhone và iOS Simulator khi Incredibuild chưa cung cấp máy Mac tương thích. Chạy các việc độc lập song song trên cùng mã, giữ đủ bài kiểm tra và tránh khởi chạy lại công việc đã đạt nếu không đổi mã liên quan. Đánh giá cả thời gian xếp hàng và thời gian thực thi.

Khi sửa một tính năng, dùng `python Tools/simulator_ci.py <nhóm>` theo [bảng chọn kiểm tra](docs/CI.md). Trước khi bàn giao bản iPhone, giữ `full`, kiểm tra SDK, thuật toán và gói iPhone. Ghi rõ nhóm đã chạy và mã nguồn thật của lượt được dùng lại. Không coi kiểm tra riêng là xác nhận phát hành.
