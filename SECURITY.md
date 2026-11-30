# Chính sách Bảo mật & Kiến trúc An toàn (Security Policy)

**Hugo Open Key** là bộ gõ Tiếng Việt mã nguồn mở (GPL-3.0) chạy cục bộ 100% trên thiết bị người dùng.

## 1. Cam kết Quyền riêng tư (Zero Telemetry)
- **Không thu thập dữ liệu bàn phím:** Hugo Open Key không ghi nhật ký phím gõ ra ổ cứng và không gửi bất kỳ dữ liệu người dùng nào ra mạng.
- **Tự động xóa bộ đệm RAM (`vKeyFree` / `startNewSession`):** Toàn bộ bộ đệm từ đang gõ (`TypingWord`, `KeyStates`, `_typingStates`) được ghi đè bằng `0` (`secureZeroMemoryPortable`) ngay khi kết thúc từ, chuyển ứng dụng, bấm chuột hoặc thoát chương trình.
- **Kiểm tra phiên bản an toàn ngoài luồng giao diện:**
  - Tác vụ kiểm tra bản mới chỉ đọc tệp JSON tĩnh `version.json` tại kho công khai `https://raw.githubusercontent.com/iDMA-dev/Hugo-Open-Key/main/version.json` qua **HTTPS TLS 1.2 / TLS 1.3** hoàn toàn trong bộ nhớ RAM (giới hạn tối đa 64 KB, kiểm tra nghiêm ngặt định dạng `major.minor.patch`, hợp nhất các yêu cầu đồng thời ngoài luồng UI).
  - **Cập nhật tự động 1 chạm có xác minh mật mã SHA-256 (`v3.2.6+`):** Khi người dùng chủ động bấm **`Tải & Cài đặt ngay`**, ứng dụng tải tệp `SHA256SUMS.txt` và bộ cài đặt chính thức qua **HTTPS TLS 1.2 / TLS 1.3** (`WinHTTP` vào thư mục `Downloads` dưới dạng `.part` trên Windows, `NSURLSession` trên macOS) và bắt buộc đối chiếu khớp mã băm **SHA-256** theo thời gian hằng (`BCrypt` trên Windows, `CommonCrypto` trên macOS) trước khi cho phép gắn/chạy bộ cài; nếu mã băm sai lệch dù chỉ 1 bit, tệp tải về sẽ bị xoá ngay lập tức.

## 2. Các lớp bảo vệ phần mềm & Cài đặt An toàn (`v3.2.0` → `v3.2.6`)
- **Windows (`x64` / `ARM64` / `x86` native):**
  - Bật **Control Flow Guard (`/guard:cf`)**, **Hardware-enforced Stack Protection (`/CETCOMPAT` Shadow Stack)**, **High-Entropy 64-bit ASLR (`/DYNAMICBASE /HIGHENTROPYVA`)** và **DEP (`/NXCOMPAT`)**.
  - Thay thế hoàn toàn `URLDownloadToFile` (`urlmon.dll`), `WinExec("schtasks ...")` và `wsprintf` bằng **WinHTTP HTTPS TLS 1.2+**, đường dẫn khởi động Registry có ngoặc kép chống CWE-428, và hàm chuỗi kiểm tra biên `swprintf_s`.
  - Bộ cài `Setup.exe` thống nhất kiểm chứng đủ 3 kiến trúc native (`ARM64`, `x64`, `x86`) và sử dụng **Windows Restart Manager (`AppMutex` + `WM_CLOSE`)** thay cho `taskkill.exe /F`, giữ nguyên hoạt động của phiên bản hiện tại nếu người dùng huỷ cài đặt hoặc từ chối UAC.
- **macOS (`arm64` + `x86_64` Universal):**
  - Tuân thủ đầy đủ cơ chế **macOS Gatekeeper** và `codesign --verify --deep --strict`.
  - Quá trình nâng cấp từ `.dmg` và `scripts/install-macos.sh` kiểm tra trước quyền ghi, dung lượng ổ đĩa trống, chữ ký & kiến trúc Universal ở vùng đệm (staging) trước khi dừng ứng dụng cũ, đồng thời **tự động khôi phục (rollback) bản cũ** nếu quá trình thay thế hoặc khởi chạy gặp sự cố.
  - Tự động phát hiện trạng thái `Secure Event Input` toàn hệ thống và hỗ trợ chứng chỉ ký cục bộ cố định trong Keychain cá nhân của người dùng.

## 3. Xác minh tính toàn vẹn gói cài đặt (SHA-256)
Mọi bản phát hành chính thức tại `https://github.com/iDMA-dev/Hugo-Open-Key/releases` đều đi kèm tệp băm `SHA256SUMS.txt` để đối chiếu tính toàn vẹn trước khi cài đặt:
```bash
# macOS / Linux:
shasum -a 256 -c Releases/SHA256SUMS.txt

# Windows PowerShell:
Get-FileHash .\HugoOpenKey-3.2.4-Windows-Setup.exe -Algorithm SHA256
```

## 4. Xử lý khi Microsoft SmartScreen hoặc macOS Gatekeeper cảnh báo tệp mới
- **Windows:** Nếu chưa gắn chứng chỉ thương mại (Azure Trusted Signing / EV Code Signing), Windows có thể hiện màn hình SmartScreen cho tệp `.exe` mới xuất bản (*More info → Run anyway*). Quản trị viên dự án có thể gửi tệp `Setup.exe` lên cổng miễn phí Microsoft WDSI (`https://www.microsoft.com/en-us/wdsi/filesubmission`) để đăng ký danh tiếng tệp.
- **macOS:** Khi tải `.dmg` qua trình duyệt mà chưa qua Apple Developer ID Notarization, người dùng chọn *Done* (không chọn *Move to Trash*) rồi mở **System Settings → Privacy & Security → Open Anyway**.
