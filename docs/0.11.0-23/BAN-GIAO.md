# Bàn giao Đo móng 0.11.0 (23) · 23/12/2026

## Bắt đầu trong một phút

**Tình trạng** · Có IPA thử riêng, chưa ký. Đã kiểm tra mã, gói iPhone và Simulator. Chưa xác nhận bản 23 tự quét thành công trên ngón thật. Ưu tiên đầu tiên nếu tiếp tục phát triển là tái hiện lỗi ngón trỏ trái và phân biệt lỗi tìm mép, thiếu điểm sâu, lệch tọa độ hay thiếu mẫu ổn định.

| Mốc | Cách đối chiếu |
|---|---|
| Repo | [moc-sinh/NailMeasure-iOS](https://github.com/moc-sinh/NailMeasure-iOS/tree/feature/nail-journal-0110) · công khai · nhánh `feature/nail-journal-0110` |
| Mã dựng bản 23 | [fe07c44](https://github.com/moc-sinh/NailMeasure-iOS/commit/fe07c44997d7eeedb45ca0231c393b4d5f8b9151) · cả ba workflow đều chạy mã này |
| Mã kèm ảnh và ghi chú | [c337aa2](https://github.com/moc-sinh/NailMeasure-iOS/tree/c337aa2e860160d526c21ec30baff2979372918b) · đích bản nháp `v0.11.0-beta.1`. Bản nháp không có IPA công khai. Người đọc chỉ cần quyền đọc repo để lấy [ghi chú tương ứng](RELEASE.md) |
| Nhánh mặc định tại thời điểm bàn giao | `main` ở `46eefce`, 0.3.0 (11). Mốc `c337aa2` đi trước 51 commit. Đọc `project.yml` ở đúng ref trước khi sửa |
| Ứng dụng | SwiftUI, Swift 5, iPhone từ iOS 17, dọc, bundle `com.minhdndel.nailmeasure`. XcodeGen tạo project từ `project.yml` |
| Nơi tra cứu | [Tất cả tệp ở c337aa2](TEP.tsv) · [Hướng dẫn dùng](../../README.md) · [Quy định bàn giao](../../AGENTS.md) · [Lịch sử](../../CHANGELOG.md) |

Bộ tài liệu và công cụ bàn giao trong `handoff/` được thêm sau `c337aa2`. Khi có commit mới, kiểm tra `git diff --name-status c337aa2 HEAD` và `git status -sb`. Mã dựng, mã đính kèm tài liệu và HEAD có thể khác nhau.

Danh mục `TEP.tsv` liệt kê 164 tệp tại `c337aa2`, gồm 85 tệp văn bản, 78 PNG và 1 mô hình. Cột `git_blob_short` là 9 ký tự đầu của mã đối tượng tệp trong Git. Đối chiếu bằng `git ls-tree -r --long c337aa2`. Tệp `README.md` sau mốc này có thêm đường dẫn vào bộ bàn giao.

## Đọc qua Bridge và GitHub

**NailMeasure CI Bridge** · Claude Code dùng máy chủ MCP riêng `nailmeasure-ci`, dự án `nailmeasure-ios`. Cổng này đọc bản đã commit và chỉ truy vấn kết quả GitHub Actions công khai khi được yêu cầu. Xem [hướng dẫn kết nối](../../handoff/ci-bridge/README.md) khi đổi máy. Tên công cụ có thể có tiền tố MCP.

| Thứ tự | Công cụ | Tham số mẫu |
|---|---|---|
| 1 | `bridge_status` | `{}`. Kiểm tra có `nailmeasure-ios` |
| 2 | `source_changes` | `{"projectId":"nailmeasure-ios"}`. So `revision` đang đọc với `branch`, `head` và `dirty` của checkout |
| 3 | `read_source_file` | `{"projectId":"nailmeasure-ios","path":"CLAUDE.md","startLine":1,"maxLines":120}` |
| 4 | `list_source_files` | `{"projectId":"nailmeasure-ios","path":"NailMeasure","offset":0,"limit":100}` |
| 5 | `search_source` | `{"projectId":"nailmeasure-ios","query":"hasReviewDepth","pathPrefix":"NailMeasure","limit":20}` |
| 6 | `read_ci_run` trên máy chủ Claude Code | `{"projectId":"nailmeasure-ios","runId":51278127528}`. Đọc kết quả công khai, kiểm tra `head_sha` và `conclusion`. Các đường dẫn Actions nằm trong [RELEASE.md](RELEASE.md) |

Dùng `nextLine` và `nextOffset` đến khi hết. Nếu bị cắt, giảm số dòng và đọc lại cùng vị trí. Tìm kiếm có giới hạn. Cổng trả văn bản và ảnh PNG, với mô hình Core ML trả kích thước, mã băm và liên kết tệp trong Git. Bản nhị phân gốc nằm trong repo và ZIP. Dùng đường dẫn tương đối trên Bridge. Cổng không đọc nội dung chưa commit, lịch sử trò chuyện hay tài liệu riêng ngoài dự án, không ghi tệp và không khởi chạy workflow.

**GitHub** · Với connector, chỉ rõ `moc-sinh/NailMeasure-iOS` và `ref=feature/nail-journal-0110` hoặc SHA đầy đủ. Nếu giao diện chỉ hiện `main`, chọn đúng nhánh trước khi tìm `CLAUDE.md`. Khi cần bản sao độc lập, từ thư mục cha chưa có thư mục đích, chạy lệnh dưới đây.

```powershell
git clone --branch feature/nail-journal-0110 https://github.com/moc-sinh/NailMeasure-iOS.git NailMeasure-23
Set-Location -LiteralPath NailMeasure-23
git status -sb
git rev-parse HEAD
git ls-remote origin refs/heads/feature/nail-journal-0110
git diff --name-status fe07c44 HEAD -- NailMeasure Tests UITests Tools .github project.yml THIRD_PARTY.md
Get-Content -Encoding utf8 CLAUDE.md
```

Nếu đã có checkout, kiểm tra trạng thái trước, tránh đổi nhánh trong thư mục người khác đang sử dụng. Đường đọc qua Bridge vẫn trỏ tới checkout được cấu hình. Khi làm trong bản sao mới cần so SHA và đúng thư mục trước khi đối chiếu. Nếu chỉ có GitHub và thiếu Bridge, có thể đọc trọn mã đã commit bằng ref trên. Dùng Git hoặc công cụ repo đã được cấp quyền khi cần sửa.

## Những quyết định sản phẩm cần giữ

- Tập trung vào trải nghiệm tự đo. Dùng hình bàn tay chỉ rõ ngón đang đo, khung hình móng, chỉ dẫn ngắn bằng tiếng Việt, phản hồi theo tín hiệu thực và tùy chọn tắt rung. Không yêu cầu lăn ngón để đủ mẫu chính diện.
- Đo trên màn hình vẫn là lối chính. Tín hiệu chạm cho biết vùng tiếp xúc của da. Ứng dụng học từ ví dụ do người dùng xác nhận, vẫn cho kiểm tra từng mép. Mô hình phân vùng móng dùng ảnh camera là cơ chế khác.
- Chụp cùng thẻ và thử màu trên ảnh đã bỏ khỏi luồng mới. Chỉ đọc hồ sơ thẻ cũ để giữ lịch sử. Việc cân chỉnh màu phục vụ phát hiện viền, giữ ảnh gốc cho người dùng kiểm tra.
- Sổ móng phân trang theo tay, minh họa chiều rộng tương đối mỗi tip. Mỗi hãng có thể dùng bảng cỡ khác. Không quy ngang thẳng đo bằng LiDAR thành cung móng hay mã tip nếu chưa có mô hình và đối chứng phù hợp.
- Cần gửi IPA sớm, chỉ chạy đúng nhóm khi đang sửa. Khi bàn giao bản mới, giữ đủ phần kiểm tra quy định trong [AGENTS.md](../../AGENTS.md). Phân biệt bản đã dựng, bản đã cài và kết quả đo thật.

| Hạng mục | Cách dùng bản trước | Thay đổi ở bản mới | Lợi ích |
|---|---|---|---|
| Quét | 0.10.0 (20) có vòng tròn và yêu cầu lăn hai bên | 0.10.1 (21) căn hình móng, lấy 4 mẫu chính diện | Có thể giữ ngón trên bàn |
| Thiếu độ sâu | 0.10.1 (21) có thể vào ảnh rồi bị khóa Lưu | 0.10.2 (22) kiểm độ sâu trước khi mở ảnh, thử ảnh tĩnh và các cặp dự phòng | Bớt công chỉnh ảnh thiếu dữ liệu |
| Tự chụp | 0.10.2 (22) đôi lúc cần bấm chụp từng móng, ảnh vòm chụp tay | 0.11.0 (23) theo dõi độ ổn định và hiển thị tiến độ cho các cách chụp | Cho biết lúc cần giữ yên hay chỉnh lại |
| Hồ sơ | 0.10.2 (22) danh sách số đo | 0.11.0 (23) sổ từng tay, hình tip, bảng cỡ và ảnh chia sẻ | Đọc số đo và cỡ gợi ý ngay cạnh nhau |

## Bản đồ mã nguồn

Các tên Swift dưới đây thuộc [NailMeasure/](../../NailMeasure). Bắt đầu với `NailMeasureApp.swift` → `SizerHome.swift`. Khi chạy một số kịch bản Simulator, ứng dụng chuyển thẳng vào `MeasureHome`.

| Phần | Đọc theo thứ tự | Điểm cần giữ |
|---|---|---|
| Giao diện và chọn ngón | `SizerHome`, `Manicure`, `MeasureHome`, `Assets.xcassets` | Hình tay trái/phải, tên ngón, màu, bìa Studio và Journal. `NailTarget.id = hand * 5 + finger`. Tay trái trước tay phải. Cái, trỏ, giữa, áp út, út |
| Đo trên kính | `SizingFlow`, `NailSizerScreen`, `GlassControls`, `Placement`, `TouchFit` | Giữ để lấy tâm, chỉnh hai cạnh độc lập. Hồi quy láng giềng gần nhất có trọng số cần ví dụ của ít nhất hai ngón hợp lệ. Không học lại dự đoán chưa chỉnh |
| Quy đổi trên kính | `PhysicalDisplayService`, `device_ppi_db.json`, `NailSizingEngine`, `nail_size_charts.json` | Mật độ màn hình, hiệu chuẩn, độ mở, bề ngang ước tính, cung, mã tip. Bảng 0–9 từ 17 đến 8 mm, cộng 0,25 mm vào cung chưa làm tròn rồi chọn tip nhỏ nhất đủ rộng |
| Hỗ trợ quang học | `PupilSettings`, `EyeParallaxService`, `SizingOptics`, `ReferenceArcScreen` | Camera trước tùy chọn, PD và đối chứng đo theo cung. Đọc thông số đã dùng trong kết quả |
| Vòm đầu ngón | `CurvatureScanScreen`, `Camera`, `Guidance.ArchContour`, `SizingOptics.ArchProfile` | Dùng camera sau thường hoặc ảnh có sẵn. Tự chụp chỉ lấy ảnh. Người dùng vẫn đặt trái, phải và đỉnh vòm |
| Sổ và lưu hồ sơ | `SizingSession`, `SizingResults`, `NailJournal` | Trang giấy, mã, từng ngón, vuốt đổi tay, chia sẻ ảnh của tay hiện tại. Phân biệt ảnh chia sẻ và bản CSV kỹ thuật |
| Chụp 4 ngón và ngón cái | `NailMeasureApp.Home`, `Guidance`, `HandGuide`, `Camera`, `Detection`, `Review` | 4 trái → cái trái → 4 phải → cái phải. Có chế độ tự động, thủ công và hẹn 3 giây. Kiểm tra từng móng sau khi chụp |
| Quét từng ngón hoặc 10 ngón | `ScanRun`, `ScanScreen`, `Camera`, `VideoNail`, `NailScan`, `ScanResults` | Tách hướng dẫn căn, nhận dạng, lấy mẫu, chụp dự phòng, xác nhận và lưu |
| Viền và độ sâu | `Detection`, `NailMask.mlmodel`, `Regions`, `Edges`, `Geometry` | Vision ước lượng khớp tay, Core ML tìm vùng móng, tinh chỉnh biên trên ảnh màu, đối chiếu tọa độ và độ sâu |
| Dữ liệu camera | `Review`, `Logbook`, `ScanResults` | Bốn mốc trên ảnh, hai kích thước thẳng, số đối chứng, lịch sử và CSV |
| Kiểm tra | `SimulatorCheck`, [Tests](../../Tests), [UITests](../../UITests), [Tools](../../Tools), [.github/workflows](../../.github/workflows) | Phân biệt dữ liệu mô phỏng và tín hiệu cảm biến. [CI và đóng gói](CI-IPA.md) |

### Luồng LiDAR cần nắm trước khi thay đổi

1. `Camera.configure` mở camera sau hỗ trợ LiDAR. `dataOutputSynchronizer` lấy cặp ảnh màu và độ sâu đồng bộ, bỏ khung rơi, trùng hoặc lệch thời gian từ 45 ms. `Camera.grid` kiểm tra loại dữ liệu, ma trận hiệu chuẩn, tỉ lệ ảnh và phép xoay.
2. `Detection.inspect` trong `VideoNail.swift` xác minh tay và ngón khi có đủ khớp. Nếu thiếu toàn cảnh vẫn tìm viền, còn khi rõ là sai tay hoặc sai ngón thì loại. `NailWindow` biến đổi qua lại giữa vùng cắt với ảnh gốc. Đừng dùng tọa độ khung xem trước để đọc thẳng bản đồ sâu.
3. `centeredNails` và `Detection` ưu tiên ảnh gốc. Khi thiếu đề xuất, có thể thử `Edges.balanced` trên bản sao. `Regions` và `NailSidewalls` tìm rãnh mép. Cần coi chừng biên nền mạnh hơn biên móng, bóng đèn phản chiếu và ảnh mờ.
4. `DepthGrid.read` lấy trung vị độ sâu trong vùng giữa và dùng tia từ hiệu chuẩn để quy đổi mm. Khi vùng lõi thưa, chỉ mở sang elip bên trong khi lõi có ít nhất 3 điểm hợp lệ và đủ một phần ba, elip có ít nhất 6 và đủ một nửa. Kiểm tra độ nghiêng `tilt` chặt hơn. Có số cm ở giữa khung chưa chứng minh có đủ điểm dưới móng.
5. `NailScan.ingest` cần 4 mẫu chính diện ổn định, khoảng cách 19–38 cm, biến thiên ngang tối đa 0,45 mm và dọc 0,60 mm trong nhóm. Đây là điều kiện nhận mẫu. Kết quả dùng trung vị, tự lưu khi tất cả mẫu xác nhận đúng ngón. Nếu thiếu nhận dạng, kiểm tra ảnh dừng rồi xác nhận.
6. `ScanRun.process` còn theo dõi `CaptureHold` độc lập. Khi có viền ổn định nhưng chưa đủ kết quả, từ 5 quan sát liên tiếp và 0,85 giây có thể kích hoạt `requestSnapshot`. Ưu tiên ảnh tĩnh kèm độ sâu đã lọc, sau đó thử tối đa 5 cặp video nếu cần. `Capture.hasReviewDepth` chặn dữ liệu không phù hợp trước khi mở `Editor`. Phép thử giữa ảnh khi chưa có viền chỉ xét điều kiện mở, không được dùng làm kích thước lưu.
7. `ScanRoute` và `Logbook` chỉ chuyển tiếp sau khi ghi thành công hoặc người dùng bỏ qua. Xem [các trường hợp cần thử](THU-IPHONE.md) trước khi điều chỉnh ngưỡng.

### Tệp dữ liệu và tài nguyên

- Trong Application Support, `screen-sessions.json` lưu lượt trên kính và thông tin bảng cỡ. `measurements.json` lưu kết quả camera. `card-sessions.json` là lịch sử chỉ đọc. Tránh đổi bundle ID, schema hoặc cách hiểu mã cũ khi nâng cấp thử. Việc cài đè và giữ dữ liệu chưa được kiểm tra trực tiếp cho bản 23.
- `screen.ai.remember` mặc định tắt, hồ sơ gợi ý lưu cục bộ khi bật. Dữ liệu huấn luyện gắn với màn hình và phiên bản quy tắc. `studio.haptics` và `scanVoice` điều khiển phản hồi. Không đưa ảnh khách, CSV thật hoặc thông tin ký vào repo.
- Mô hình `NailMask.mlmodel` nằm sẵn trong Git, 7.705.485 byte, SHA-256 `2d725922ab25929a432c0667c53f87bb81b3301d4be25a6634bd312aa288cda2`. Xem [giấy phép](../../THIRD_PARTY.md), [cách chuyển mô hình](../../Tools/convert.py) và [cách dựng bảng PPI](../../Tools/build_device_ppi_db.py) khi thay dữ liệu.
- [Ảnh quét 2/4](scan-1.png) · [Thiếu chiều sâu](scan-4.png) · [Căn ngón cái](guide-1.png) · [Danh sách hồ sơ](sizer-journal.png) · [Trang một tay](sizer-results.png) · [Mã 1](sizer-tipchart.png). Đây là ảnh Simulator. Ảnh thực địa của người dùng không nằm trong bộ công khai.
