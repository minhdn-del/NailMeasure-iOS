# Tiếp tục kiểm tra và đóng gói iPhone

## Bằng chứng có sẵn cho bản 23

Cả ba lượt đã hoàn thành với `success` trên `fe07c44997d7eeedb45ca0231c393b4d5f8b9151`. Không dùng lại lượt của bản 22. Mốc `c337aa2` và phần bàn giao sau đó chỉ bổ sung tài liệu, ảnh và cổng đọc độc lập trong [handoff/ci-bridge](../../handoff/ci-bridge/README.md). Đầu vào dựng ứng dụng giữ nguyên. Số liệu chi tiết ở [RELEASE.md](RELEASE.md).

| Lượt | Chờ máy | Thực thi | Kết quả được xác nhận |
|---|---:|---:|---|
| [Measurement checks · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51278119979) | 162 giây Linux, 5 giây Mac | 11 giây Linux, 38 giây Mac | 495 kiểm tra Swift, 13 bài Python và typecheck iPhone SDK |
| [iPhone build](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51278119830) | 5 giây | 103 giây | Gói iPhone ARM64 iOS 17+, chưa ký |
| [Simulator · full](https://github.com/moc-sinh/NailMeasure-iOS/actions/runs/51278127528) | 4 giây | 960 giây | 7 bài UI đạt, 4 hướng dẫn tay, 5 trạng thái quét, Core ML với độ sâu mô phỏng, thước, hồ sơ và mã tip |

**IPA riêng** · `NailMeasure-0.11.0-23.ipa` · 12.184.506 byte · SHA-256 `e1ca2192afc702727b3ddb93ed6b8f2a60408f50b822f7bda06a82970ee4a089`. Tệp cần ký mới cài được. Mã băm chỉ áp dụng cho IPA gốc trước khi ký. Tệp và khóa giải mã không nằm trong Git, ZIP mã nguồn hoặc CI Bridge.

## Đọc lại kết quả mà không khởi chạy CI

Claude Code có thể dùng `read_ci_run` trên máy chủ `nailmeasure-ci` với từng ID ở trên. Giới hạn GitHub công khai có thể áp dụng. Có thể dùng GitHub CLI từ thư mục repo để xem chi tiết.

```powershell
$repo = 'moc-sinh/NailMeasure-iOS'
foreach ($id in 51278119979,51278119830,51278127528) {
    gh run view $id --repo $repo --json headSha,headBranch,workflowName,status,conclusion,attempt,url,jobs
}
git diff --exit-code fe07c44 HEAD -- NailMeasure UITests Tests Tools .github project.yml THIRD_PARTY.md
git status -sb
```

Nếu mã đầu vào khác, chỉ dùng các lượt này làm bằng chứng lịch sử. Nếu artifact đã hết hạn, xem ảnh chọn lọc trong thư mục này và kết quả trên GitHub. Không cần chạy lại bản 23 để đọc bàn giao.

## Khi sửa tính năng theo yêu cầu mới

1. Kiểm tra nhánh, công việc chưa commit và mốc từ xa. Đọc [AGENTS.md](../../AGENTS.md) và [bảng nhóm kiểm tra](../CI.md). Tạo nhánh công việc từ đúng bản đã xác minh. Không đẩy lên `main` chỉ để kích hoạt CI.
2. XcodeGen sinh project từ `project.yml`. [Tools/project.sh](../../Tools/project.sh) tải và kiểm tra XcodeGen 2.49.1 trong môi trường CI. [Tools/checks.sh](../../Tools/checks.sh) biên dịch nhóm Swift thuần và chạy unittest Python. Khi chạy cục bộ cần Swift, Python 3 và Bash. Xcode và Simulator cần Mac.
3. Khi đưa thay đổi lên nhánh đã được phép, kiểm tra SHA từ xa. Chọn nhóm nhỏ theo phần sửa, ví dụ `python Tools/simulator_ci.py scan` cho giao diện quét, `photo` cho khung chụp, `ruler` cho sổ, `optics` cho ảnh vòm. `python Tools/simulator_ci.py full --queue-seconds 600` là lệnh dùng cho bản 23.
4. Runner Linux ưu tiên Incredibuild nếu đang kết nối. Xem `gh variable get INCREDIBUILD_LINUX_RUNNER` và trạng thái máy trong GitHub Actions. Bản 23 dùng `incredibuild-ubuntu-2404`. Khi chưa được cấp máy, workflow dùng `ubuntu-24.04` với biến trống. Xcode, SDK và iOS Simulator ưu tiên `macos-26` Apple silicon. Đối chiếu thời gian xếp hàng và thực thi.
5. Trên nhánh `feature/nail-journal-0110`, các workflow không tự chạy đầy đủ chỉ vì có push. Khi được giao dựng bản mới, xác minh các đầu vào đã commit, đã đẩy đúng nhánh. Chạy các việc độc lập trên cùng mã.

```powershell
$branch = git branch --show-current
if (!$branch) { throw 'HEAD đang tách khỏi nhánh' }
$sha = git rev-parse HEAD
$remote = git ls-remote --exit-code origin "refs/heads/$branch"
if ($LASTEXITCODE -or !$remote -or ($remote -split '\s+')[0] -ne $sha) { throw 'Kiểm tra lại HEAD trên GitHub' }
gh workflow run geometry.yml --ref $branch -f scope=full
gh workflow run ios.yml --ref $branch
python Tools/simulator_ci.py full --queue-seconds 600
```

Lệnh `ios.yml` trên chỉ xác minh gói. Nếu cần nhận IPA, thay dòng đó bằng lệnh có `recipient` được mô tả bên dưới **ngay trong cùng lượt**. Ghi lại URL từng lượt và theo dõi `gh run view` tới khi hoàn thành. Kiểm tra `headSha` của cả ba. Công cụ Simulator có thể chọn lượt tương đương trong 30 lượt gần đây theo `same_inputs`. Ghi đúng SHA thực sự được dùng lại. Không giả định mọi tệp Markdown ở gốc đều thuộc danh sách loại trừ.

## Nhận gói riêng khi thật sự cần bàn giao IPA

- [ios.yml](../../.github/workflows/ios.yml) nhận `recipient` là chứng thư công khai X.509 dạng DER mã hóa Base64. Người nhận giữ khóa riêng ở thư mục riêng ngoài checkout. Nếu chưa có chứng thư, tạo một cặp mới cho lần bàn giao theo quy trình hiện hành trên máy. Không truyền khóa riêng cho workflow, hội thoại hoặc kho công khai.
- Sau khi đặt biến `$certDer` thành đường dẫn tới chứng thư **công khai** và xác minh đúng người nhận, dùng hai lệnh sau thay cho lượt dựng chỉ kiểm tra.

```powershell
$recipient = [Convert]::ToBase64String([IO.File]::ReadAllBytes($certDer))
gh workflow run ios.yml --ref $branch -f "recipient=$recipient"
```

- Trong thời hạn lưu 1 ngày của artifact `NailMeasure-iPhone-private`, tải bằng `gh run download <id> -n NailMeasure-iPhone-private -D <thu-muc-rieng>`. Mở `NailMeasure.ipa.cms` với OpenSSL CMS và khóa tương ứng trên máy người nhận. Đối chiếu SHA-256 của IPA với `NailMeasure.ipa.sha256`.
- Kiểm tra ZIP nguyên vẹn, phiên bản trong `Payload/NailMeasure.app/Info.plist`, ARM64 iPhone, mô hình đã biên dịch, tài nguyên, bảng PPI, bảng cỡ, giấy phép và trạng thái ký. Đặt tên tệp theo phiên bản và build. Chỉ bàn giao trực tiếp theo phạm vi được phép.
- Khi cập nhật ứng dụng, tăng phiên bản và build trong `project.yml`. Ghi bảng so sánh bằng tiếng Việt vào bàn giao, đầu [CHANGELOG](../../CHANGELOG.md) và ghi chú GitHub Release. Giữ lịch sử cũ. Đối chiếu kết quả Simulator, kết quả thiết bị thật và giới hạn còn lại. Duy trì bản nháp riêng cho đến khi có yêu cầu phát hành.

Xem thêm [simulator.yml](../../.github/workflows/simulator.yml), [geometry.yml](../../.github/workflows/geometry.yml), [build.sh](../../Tools/build.sh) và [các bài UI](../../UITests/ScreenSizingTests.swift). Sau khi tải artifact đầy đủ, `python Tools/verify_placement.py <thu-muc-anh>` với Pillow kiểm tra ảnh thước trên màn hình mô phỏng.
