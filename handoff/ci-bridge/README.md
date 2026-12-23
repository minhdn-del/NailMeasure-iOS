# NailMeasure CI Bridge cho Claude Code

Máy chủ MCP cục bộ `nailmeasure-ci` giúp Claude đọc bộ bàn giao theo đúng một commit Git của `moc-sinh/NailMeasure-iOS`. Chạy bằng stdio trong Claude Code. Không mở cổng mạng, dùng chung dịch vụ với dự án khác hay cần khóa GitHub. Chỉ công cụ `read_ci_run` gửi yêu cầu GET đến GitHub cho ID lượt chạy công khai của repo này.

**Đọc trước** · [CLAUDE.md](../../CLAUDE.md) và [bản đồ dự án](../../docs/0.11.0-23/BAN-GIAO.md). Nếu chỉ đọc trên web hoặc trong ứng dụng không có kết nối MCP cục bộ, dùng GitHub đúng nhánh hoặc ZIP mã nguồn.

## Trên máy đã cấu hình

Mở đúng checkout `feature/nail-journal-0110` trong Claude Code. Dùng `claude mcp get nailmeasure-ci` để kiểm tra trạng thái. Đối chiếu `bridge_status().revision` với SHA bàn giao. `source_changes` trả thêm nhánh, HEAD và cờ thay đổi của thư mục đang được theo dõi. Cấu hình local có thể dùng chung giữa các worktree của cùng repo.

| Công cụ | Công dụng |
|---|---|
| `bridge_status` | Xem repo, mã dự án, commit được đọc và số tệp |
| `source_changes` | So `revision` với `head` và `dirty`. Nội dung chưa commit chỉ xem bằng Git tại checkout |
| `list_source_files` | Duyệt cây Git. Dùng đường dẫn tương đối phân cách bằng `/`, thư mục gốc là chuỗi rỗng |
| `read_source_file` | Đọc từng phần văn bản, ảnh PNG hoặc thông tin mô hình. Theo `nextLine` cho tới khi hết |
| `search_source` | Tìm chuỗi trong văn bản. Thu hẹp `pathPrefix` nếu kết quả bị cắt |
| `read_ci_run` | Xác minh `head_sha`, trạng thái và kết quả một lượt GitHub Actions. Khi GitHub giới hạn truy vấn, dùng các liên kết trong [ghi chú bản 23](../../docs/0.11.0-23/RELEASE.md) |

Cổng không nhận lệnh shell, tên repo khác, thao tác ghi, yêu cầu chạy CI hay ref từ hội thoại. Chỉ người thiết lập máy chủ chọn thư mục và SHA. Mã app, ảnh và mô hình lấy từ đối tượng Git của mốc đã chọn. Cần đọc mô hình nhị phân gốc bằng checkout hoặc ZIP. Không có quyền truy cập IPA, khóa ký hoặc lịch sử trò chuyện qua cổng này.

## Thiết lập trên một máy khác nếu cần

Dùng Git, Node.js, npm và Claude Code. Đã thử với Node.js 24 trên Windows. Cần checkout Git có lịch sử chứa commit bàn giao và `origin` trỏ về repo trên. ZIP có thể dùng để đọc ngoại tuyến. Để khởi động máy chủ, dùng bản clone Git. Chỉ thực hiện khi cần kết nối ở máy mới.

Trong thư mục gốc của repo, kiểm tra đúng SHA **đã công bố** có bộ bàn giao trước khi chép máy chủ. Các lệnh PowerShell dưới đây đặt bản chạy riêng bên ngoài checkout để việc chuyển nhánh không thay đổi mã máy chủ.

```powershell
$root = git rev-parse --show-toplevel
$sha = git rev-parse HEAD
git status -sb
git remote -v
git ls-remote origin refs/heads/feature/nail-journal-0110
git show HEAD:project.yml
```

Sau khi đối chiếu SHA và các tệp trong `handoff/ci-bridge`, dùng một thư mục mới. Các bản thử ở máy này có thể có đường dẫn khác.

```powershell
$ErrorActionPreference = 'Stop'
$dst = Join-Path $HOME "NailMeasure-CI-$($sha.Substring(0,9))"
if (Test-Path -LiteralPath $dst) { throw 'Thư mục đã tồn tại' }
New-Item -ItemType Directory -Path $dst | Out-Null
foreach ($file in 'package.json','package-lock.json','nailmeasure-ci.mjs','verify.mjs') {
    Copy-Item -LiteralPath (Join-Path $root "handoff/ci-bridge/$file") -Destination $dst
}
Push-Location -LiteralPath $dst
try {
    npm.cmd ci --ignore-scripts --no-audit --no-fund
    if ($LASTEXITCODE) { throw 'Lỗi cài thư viện' }
    node verify.mjs $root $sha
    if ($LASTEXITCODE) { throw 'Kiểm tra lại mã nguồn hoặc kết nối tới GitHub' }
} finally {
    Pop-Location
}
$node = (Get-Command node.exe).Source
$script = Join-Path $dst 'nailmeasure-ci.mjs'
claude mcp add --scope local --transport stdio nailmeasure-ci -- $node $script $root $sha
claude mcp get nailmeasure-ci
```

`verify.mjs` đối chiếu cây tệp, văn bản và ảnh trả về qua MCP với Git, kiểm tra SHA-256 của mô hình bản 23 và đọc ba lượt CI lịch sử. Cần Internet cho phần tra GitHub. Sau khi kết nối, mở phiên Claude Code mới tại thư mục dự án nếu phiên cũ chưa thấy công cụ.

Để gỡ cấu hình riêng này tại dự án, dùng `claude mcp remove nailmeasure-ci --scope local`. Khi nhận bản sau, kiểm tra mã mới, cập nhật các mốc kiểm chứng theo phiên bản và đăng ký lại với SHA đã chọn nếu cần chuyển điểm đọc. Tránh ghi đè thiết lập toàn cục.
