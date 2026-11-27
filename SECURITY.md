# Chính sách Bảo mật & Kiến trúc An toàn (Security Policy)

**Hugo Open Key** là bộ gõ Tiếng Việt mã nguồn mở (GPL-3.0) chạy cục bộ 100% trên thiết bị người dùng.

## 1. Cam kết Quyền riêng tư (Zero Telemetry)
- **Không thu thập dữ liệu bàn phím:** Hugo Open Key không ghi nhật ký phím gõ ra ổ cứng và không gửi bất kỳ dữ liệu người dùng nào ra mạng.
- **Tự động xóa bộ đệm RAM (`vKeyFree` / `startNewSession`):** Toàn bộ bộ đệm từ đang gõ (`TypingWord`, `KeyStates`, `_typingStates`) được ghi đè bằng `0` (`secureZeroMemoryPortable`) ngay khi kết thúc từ, chuyển ứng dụng, bấm chuột hoặc thoát chương trình.
- **Kết nối mạng duy nhất:** Khi người dùng bật tùy chọn *"Kiểm tra bản mới"*, ứng dụng chỉ đọc tệp JSON tĩnh `version.json` trên GitHub qua **HTTPS TLS 1.2 / TLS 1.3** trong bộ nhớ RAM (không ghi tệp tạm, không tự động tải và chạy tệp `.exe` ngầm).

## 2. Các lớp bảo vệ phần mềm (Hardening từ bản `v3.2.0`)
- **Windows (`x64` / `ARM64` / `x86`):**
  - Bật **Control Flow Guard (`/guard:cf`)**, **Hardware-enforced Stack Protection (`/CETCOMPAT` Shadow Stack)**, **High-Entropy 64-bit ASLR (`/DYNAMICBASE /HIGHENTROPYVA`)** và **DEP (`/NXCOMPAT`)**.
  - Thay thế hoàn toàn `URLDownloadToFile` (`urlmon.dll`), `WinExec("schtasks ...")` và `wsprintf` bằng **WinHTTP HTTPS TLS 1.2+**, đường dẫn khởi động Registry có ngoặc kép chống CWE-428, và chuỗi an toàn bộ nhớ `swprintf_s`.
  - Trình cài đặt Inno Setup sử dụng **Windows Restart Manager (`AppMutex` + `WM_CLOSE`)** thay cho lệnh `taskkill.exe /F`, loại bỏ các mẫu hành vi dễ bị trình diệt virus nhận diện nhầm (False Positive).
- **macOS (`arm64` + `x86_64` Universal):**
  - Tự động phát hiện trạng thái `Secure Event Input` toàn hệ thống và hỗ trợ chứng chỉ ký cục bộ cố định trong Keychain.

## 3. Xác minh tính toàn vẹn gói cài đặt (SHA-256)
Mọi bản phát hành chính thức tại `https://github.com/iDMA-dev/Hugo-Open-Key/releases` đều đi kèm tệp băm `SHA256SUMS.txt` để đối chiếu tính toàn vẹn trước khi cài đặt:
```bash
# macOS / Linux:
shasum -a 256 -c Releases/SHA256SUMS.txt

# Windows PowerShell:
Get-FileHash .\HugoOpenKey-3.2.1-Windows-Setup.exe -Algorithm SHA256
```

## 4. Xử lý khi Microsoft SmartScreen hoặc Antivirus cảnh báo file mới
- Nếu chưa gắn chứng chỉ thương mại (Azure Trusted Signing / EV Code Signing), Windows có thể hiện màn hình SmartScreen cho tệp `.exe` mới xuất bản (bấm *More info → Run anyway*).
- Quản trị viên dự án có thể gửi tệp `Setup.exe` mới phát hành lên cổng miễn phí của Microsoft để đăng ký whitelist toàn cầu trong vài giờ:
  - https://www.microsoft.com/en-us/wdsi/filesubmission *(chọn "Software developer" → nộp file `HugoOpenKey-x.y.z-Windows-Setup.exe`)*.
