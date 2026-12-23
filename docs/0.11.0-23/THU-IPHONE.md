# Xác minh trên iPhone · Điểm xuất phát 0.11.0 (23)

**Việc còn mở** · Chưa có kết quả đo thực địa của bản 23. Bài thử dưới đây là đề xuất để khoanh vùng khi phát triển tiếp. Ghi rõ phiên bản thật trên máy và điều kiện thử.

## Hai phản hồi cần tái hiện

1. Ở bản 20, người dùng giữ yên lâu trong khung kiểu Face ID mà luồng quét không hoàn tất. Bản 21 bỏ bước lăn hai bên, thay bằng bốn mẫu chính diện. Xem [thay đổi bản 21](../0.10.1-21/RELEASE.md).
2. Ảnh phản hồi trong đợt thử bản 21 cho thấy **ngón trỏ trái** đã ở gần giữa ảnh. Hai mốc xanh nằm ra phía da, có vệt phản sáng, nút **Lưu** mờ và thông báo thiếu điểm LiDAR ở giữa móng. Ảnh chụp màn hình không chứa bản đồ sâu hay dữ liệu hiệu chuẩn. Chưa xác định được nguyên nhân gốc từ ảnh đó. [Bản 22](../0.10.2-22/RELEASE.md) thêm kiểm tra độ sâu và tìm mép phía trong. [Bản 23](RELEASE.md) bổ sung tự chụp. Cả hai thay đổi đều cần kiểm tra lại trên máy thật.

## Lượt thử ngắn ưu tiên cao

1. Trên iPhone có LiDAR sau, mở **Đo bằng camera → Quét một móng → Tay trái → Trỏ**. Đặt úp tay trên nền trơn mờ, đầu ngón hướng lên trên, dùng ánh sáng tản, giữ máy gần song song mặt móng ở khoảng 25 cm.
2. Đưa móng vào khung nét đứt, giữ yên rồi quan sát khoảng cách, thanh phần trăm, số mẫu, hai chấm ngang, đầu và gốc. Ghi riêng lúc nhìn thấy viền, lúc chụp, lúc ra kết quả và lúc lưu. Dịch ngón ra ngoài khung trước khi hoàn tất ở một lượt riêng để kiểm tra có hủy tiến độ.
3. So hai tình huống có đủ bàn tay và chỉ thấy một ngón. Khi không chắc ngón, mong đợi màn hình xác nhận. Khi đã xác minh đúng và đủ 4 mẫu, mong đợi lưu một lần. Xem lại tên tay, ngón, số đo và phương pháp trong lịch sử. Không lăn ngón.
4. Khi có viền ổn định nhưng không đủ 4 mẫu, theo dõi tự chụp ảnh LiDAR. Phần trăm cho biết tiến độ chụp. Ảnh có thể vẫn cần kiểm tra, chỉnh mốc và bấm Lưu. Nếu thất bại, thử lại ở 25–30 cm, thay đổi một yếu tố mỗi lần rồi so với nút **Chụp móng này**.
5. Lặp lại trong điều kiện phản sáng và thiếu sáng. Nếu sót ngón hoặc cần xác nhận danh tính, không tự tính là đã đo thành công. Không lưu số đo khi thiếu dữ liệu sâu. Thử ra nền và quay lại khi đang giữ hoặc vừa bấm chụp.

## Phân loại theo dấu hiệu

| Quan sát | Nơi đọc trước | Điều cần kiểm chứng |
|---|---|---|
| Không có ảnh, camera bị chặn hoặc khoảng cách không đọc được | [Camera.swift](../../NailMeasure/Camera.swift), [ScanRun.swift](../../NailMeasure/ScanRun.swift) | Quyền, loại thiết bị, cặp video/độ sâu, khung bị bỏ, độ chính xác tuyệt đối, ma trận và tỉ lệ ảnh. Phân biệt chưa có cặp mới với có cặp nhưng tâm thiếu dữ liệu |
| Có cm, chưa tìm được hai mép | [VideoNail.swift](../../NailMeasure/VideoNail.swift), [Detection.swift](../../NailMeasure/Detection.swift), [Edges.swift](../../NailMeasure/Edges.swift) | Khoảng cách, vị trí vùng cắt, xoay ảnh, nhận dạng tay, độ nét, lóa, đầu ra mô hình và lúc dùng bản cân sáng |
| Chấm xanh rơi ra da | [Regions.swift](../../NailMeasure/Regions.swift), [Edges.swift](../../NailMeasure/Edges.swift), [Review.swift](../../NailMeasure/Review.swift) | Đối chiếu biên phân vùng trước và sau tìm rãnh với mốc do người dùng xác nhận. Kiểm tra cả tọa độ hiển thị và ảnh gốc |
| Có viền nhưng bộ đếm thường xuyên về 0 | [Geometry.swift](../../NailMeasure/Geometry.swift), [NailScan.swift](../../NailMeasure/NailScan.swift) | Số điểm lõi, độ phân tán, điều kiện góc nghiêng, khoảng cách, sai khác vị trí và thời gian giữa các mẫu. Vùng tâm có thể đủ để xem ảnh nhưng vẫn thiếu điểm để tính góc |
| Tiến độ lên đầy, không lưu hoặc ảnh bị từ chối | [ScanRun.swift](../../NailMeasure/ScanRun.swift), [Camera.swift](../../NailMeasure/Camera.swift), [VideoNail.swift](../../NailMeasure/VideoNail.swift) | Tách `scan.result`, `needsConfirmation`, yêu cầu ảnh tĩnh, `retryStream`, `hasReviewDepth` và `Editor`. Khi chờ ảnh có thời hạn 6 giây. Khi đang nhận video mà mất khung mới, có cảnh báo sau khoảng 4 giây |
| Nhận sai ngón hoặc lưu hai lần | [ScanRun.swift](../../NailMeasure/ScanRun.swift), [Logbook.swift](../../NailMeasure/Logbook.swift) | Mã yêu cầu, ngón đang quét, đổi bước, xác nhận thủ công, hủy lệnh cũ, ghi thành công trước khi chuyển ngón |

Nếu cần thêm chẩn đoán, ưu tiên tổng hợp nguyên nhân loại mẫu và số điểm theo từng lượt trên máy. Chỉ ghi những số liệu cần thiết. Tránh lưu khung hình, thông tin cá nhân hoặc bản đồ sâu vào log, CI và repo công khai.

## Các luồng còn lại

| Thử | Mong đợi để đối chiếu |
|---|---|
| Quét 10 móng, bỏ qua rồi quét bổ sung | Hình bàn tay chỉ đúng ngón, đổi ngón xóa mẫu cũ, giữ được kết quả đã lưu |
| Ảnh 4 ngón và ngón cái hai bên | Hiện % khi đủ điều kiện, tự chụp khi ổn định khoảng 1,2 giây. Lệch tay, thiếu tín hiệu hoặc vùng móng lóa làm ngắt quá trình. Thử cả bấm tay và hẹn giờ |
| Ảnh vòm | Đường cong ổn định khoảng 0,85 giây có thể kích hoạt chụp. Thử nền cong không có móng để đánh giá nhận nhầm. Xác nhận ba điểm vẫn cần đặt. Thử tắt tự chụp, chụp ngay và chọn ảnh sẵn có |
| Thước trên kính | Kiểm thước vật lý, căn riêng hai mép, đổi hướng hai ngón cái, bật và tắt gợi ý. Xem [quy trình thử thước và đối chứng](../0.5.1-15/KIEM-THU.md) |
| Sổ móng | Lưu, mở lại sau khi thoát, hồ sơ hai tay, đổi trang, xem mã 1 và 9, chia sẻ ảnh đúng một tay. Kiểm tra tiếng Việt, chữ lớn, rung bật và tắt, hồ sơ cũ và cài đè an toàn |

## Ghi nhận tối thiểu

Mỗi dòng cho một lần thử, kể cả lần không ra số. Dùng mã thử ẩn danh. Không đưa số nhận dạng thiết bị hoặc dữ liệu người dùng lên GitHub.

| Bản, dòng máy, iOS | Chế độ, tay, ngón | Ánh sáng, khoảng cách | Mốc ngang đúng hay sai | Mẫu, %, thời gian, lý do dừng | Kết quả và phương pháp | Đối chứng cùng đại lượng |
|---|---|---|---|---|---|---|
| — | — | — | — | — | — | — |

- Với camera, xem CSV của `Logbook` gồm số tự động, số sau chỉnh, đối chứng, khoảng cách, độ phân tán, số điểm và cờ lọc. CSV chỉ có lượt đã lưu. Cần ghi riêng lần thất bại để tính tỷ lệ thành công.
- Đối chiếu ngang thẳng và chiều dài với phép đo cùng phương. Đối chiếu cung bằng băng đánh dấu theo vòm. Ghi số tự động trước khi chỉnh để đánh giá riêng tác dụng của tự nhận diện.
- `Tools/repeatability.py` đọc thử lặp A/B của thước. `Tools/field_validation.py` đọc CSV đo trên kính có đối chứng. Hai công cụ này không đánh giá trực tiếp CSV LiDAR. Độ lặp lại, tỷ lệ tự chụp thành công và sai số là ba kết quả khác nhau.
- Khi so hai bản, dùng cùng ngón, tư thế, ánh sáng và cách đo đối chứng. Nêu số lần thử, thất bại, số cặp hợp lệ và kết quả thực tế. Chưa có dữ liệu thì giữ trạng thái chưa xác minh.
