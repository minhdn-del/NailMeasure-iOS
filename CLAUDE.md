# NailMeasure iOS · Tiếp nhận dự án

Ứng dụng **Đo móng** chạy trên iPhone từ iOS 17. Điểm bàn giao ngày 23/12/2026 là **0.11.0 (23)**. Trọng tâm là căn móng dễ dàng, tự chụp khi đủ tín hiệu và xem hồ sơ theo từng tay. Trao đổi và viết giao diện bằng tiếng Việt.

**Bản mới nhất là 0.17.0 (30)** trên nhánh `feature/guided-scan-0170`. Đọc [ghi chú bản 30](docs/0.17.0-30/RELEASE.md) trước. Phần dưới đây mô tả mốc bàn giao 0.11.0 (23) và vẫn đúng về quy ước, cách chạy CI và các giới hạn cần giữ. Riêng màn quét LiDAR đã đổi: hướng dẫn là popup nhỏ trên hình camera, máy đi qua ba khâu trong `NailMeasure/ScanCoach.swift` và chỉ nhận mẫu đo ở khâu cuối.

## Mở đúng bản

- Repo [moc-sinh/NailMeasure-iOS](https://github.com/moc-sinh/NailMeasure-iOS/tree/feature/nail-journal-0110), nhánh `feature/nail-journal-0110`. Tại thời điểm bàn giao, `main` vẫn là **0.3.0 (11)**. Giữ nguyên công việc chưa lưu của người dùng.
- Mã dựng IPA và ba lượt CI là `fe07c44997d7eeedb45ca0231c393b4d5f8b9151`. Mốc có thêm ghi chú và ảnh là `c337aa2e860160d526c21ec30baff2979372918b`. Các tệp bàn giao được thêm sau đó. Kiểm tra HEAD hiện tại trước khi suy ra phiên bản.
- Qua [NailMeasure CI Bridge](handoff/ci-bridge/README.md) trên Claude Code, gọi `bridge_status` rồi `source_changes` với `projectId=nailmeasure-ios`. Bridge đọc đúng commit bàn giao `revision`. Nếu `head` khác hoặc `dirty=true`, xem thay đổi mới trực tiếp bằng Git. Qua GitHub, chỉ định cả repo và ref. Qua Git cục bộ, chạy `git status -sb`, `git rev-parse HEAD`, `git remote -v` và kiểm tra `project.yml`.
- Nếu nhánh đã có thay đổi mới, so với mốc bàn giao và giữ lại phần phát triển tiếp theo. Nếu chỉ có ZIP, xem đây là bản chụp tại một thời điểm.

## Thứ tự đọc

1. [Quy ước dự án](AGENTS.md) và [bản đồ mã nguồn, quyết định, việc còn mở](docs/0.11.0-23/BAN-GIAO.md).
2. [Cách tái hiện và kiểm chứng trên iPhone](docs/0.11.0-23/THU-IPHONE.md). Ưu tiên tình huống ngón trỏ nằm giữa ảnh nhưng thiếu điểm LiDAR và hai mốc nằm trên da.
3. [Quy trình CI và IPA riêng](docs/0.11.0-23/CI-IPA.md), [chọn nhóm kiểm tra](docs/CI.md), [bằng chứng bản 23](docs/0.11.0-23/RELEASE.md).
4. [README và ảnh giao diện](README.md), [lịch sử phiên bản](CHANGELOG.md), [danh mục tệp tại mốc bàn giao](docs/0.11.0-23/TEP.tsv) và [nguồn mô hình, giấy phép](THIRD_PARTY.md).

## Giới hạn cần giữ

- Màn hình cảm ứng đo vùng chạm. `TouchFit` gợi ý theo mẫu đã xác nhận. Camera màu tìm viền móng. LiDAR cung cấp chiều sâu để quy đổi ra mm.
- Tiến độ tự chụp, số mẫu đo, nhận đúng ngón và lưu thành công là các trạng thái riêng. Thiếu độ sâu thì yêu cầu thử lại hoặc đo trên kính. Khi chưa chắc danh tính ngón, người dùng xác nhận trước khi lưu.
- Giữ tính năng chọn ngón bằng hình, phản hồi rung tùy chọn, hồ sơ cũ và hai đại lượng riêng biệt là ngang thẳng và cung ước tính. Luồng chụp cùng thẻ đã bỏ.
- Bản 23 đã qua CI và Simulator. Chưa có bằng chứng thực địa xác nhận hết lỗi hoặc giảm sai số. Nếu chỉ được yêu cầu tiếp nhận, báo lại phiên bản, HEAD, việc còn mở và chờ yêu cầu cụ thể trước khi sửa ứng dụng.
