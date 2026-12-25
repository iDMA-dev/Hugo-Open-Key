# Chính sách Bảo mật & Kiến trúc An toàn (Security Policy)

**Hugo Open Key** là bộ gõ Tiếng Việt mã nguồn mở (GPL-3.0) chạy cục bộ 100% trên thiết bị người dùng.

## 1. Cam kết Quyền riêng tư (Zero Telemetry)
- **Không thu thập dữ liệu bàn phím:** Hugo Open Key không ghi nhật ký phím gõ ra ổ cứng và không gửi bất kỳ dữ liệu người dùng nào ra mạng.
- **Tự động xóa bộ đệm RAM (`vKeyFree` / `startNewSession`):** Toàn bộ bộ đệm từ đang gõ (`TypingWord`, `KeyStates`, `_typingStates`) được ghi đè bằng `0` (`secureZeroMemoryPortable`) ngay khi kết thúc từ, chuyển ứng dụng, bấm chuột hoặc thoát chương trình.
- **Kiểm tra phiên bản an toàn ngoài luồng giao diện:**
  - Tác vụ kiểm tra bản mới chỉ đọc tệp JSON tĩnh `version.json` tại kho công khai `https://raw.githubusercontent.com/iDMA-dev/Hugo-Open-Key/main/version.json` qua **HTTPS TLS 1.2 / TLS 1.3** hoàn toàn trong bộ nhớ RAM (giới hạn tối đa 64 KB, kiểm tra nghiêm ngặt định dạng `major.minor.patch`, hợp nhất các yêu cầu đồng thời ngoài luồng UI).
  - **Cập nhật tự động 1 chạm có xác minh mật mã SHA-256 (`v3.2.6+`):** Khi người dùng chủ động bấm **`Tải & Cài đặt ngay`**, ứng dụng tải tệp `SHA256SUMS.txt` và bộ cài đặt chính thức qua **HTTPS TLS 1.2 / TLS 1.3** (`WinHTTP` vào thư mục `Downloads` dưới dạng `.part` trên Windows, `NSURLSession` trên macOS) và bắt buộc đối chiếu khớp mã băm **SHA-256** theo thời gian hằng (`BCrypt` trên Windows, `CommonCrypto` trên macOS) trước khi cho phép gắn/chạy bộ cài; nếu mã băm sai lệch dù chỉ 1 bit, tệp tải về sẽ bị xoá ngay lập tức.

## 2. Các lớp bảo vệ phần mềm & Cài đặt An toàn (`v3.2.0` → `v3.2.9`)
- **Windows (`x64` / `ARM64` / `x86` native):**
  - Bật **Control Flow Guard (`/guard:cf`)**, **Hardware-enforced Stack Protection (`/CETCOMPAT` Shadow Stack)**, **High-Entropy 64-bit ASLR (`/DYNAMICBASE /HIGHENTROPYVA`)** và **DEP (`/NXCOMPAT`)**, đồng thời nạp DLL an toàn (`/DEPENDENTLOADFLAG:0x800` + `SetDefaultDllDirectories(LOAD_LIBRARY_SEARCH_SYSTEM32)`).
  - Thay thế hoàn toàn `URLDownloadToFile` (`urlmon.dll`), `WinExec("schtasks ...")` và `wsprintf` bằng **WinHTTP HTTPS TLS 1.2+**, đường dẫn khởi động Registry có ngoặc kép chống CWE-428, hàm chuỗi kiểm tra biên `swprintf_s`, và xác minh quyền sở hữu + ACL bảo vệ (`WinAdminStagingSecurity.h`) cho vùng đệm cập nhật.
  - Bộ cài `Setup.exe` thống nhất kiểm chứng đủ 3 kiến trúc native (`ARM64`, `x64`, `x86`) và đóng ứng dụng êm qua **`InitializeSetup` / `InitializeUninstall` (`WM_CLOSE` gửi tới `HugoOpenKeyTrayHelper`)** cùng **Windows Restart Manager** thay cho `taskkill.exe /F`, giữ nguyên hoạt động của phiên bản hiện tại nếu người dùng huỷ cài đặt hoặc từ chối UAC.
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
Get-FileHash .\HugoOpenKey-3.2.9-Windows-Setup.exe -Algorithm SHA256
```

### Chữ ký số của bản cập nhật (từ `v3.2.12`)
Mỗi bản phát hành đi kèm thêm `SHA256SUMS.txt.sig`, là chữ ký **ECDSA P-256 / SHA-256** trên nguyên byte tệp `SHA256SUMS.txt`. Khi bấm **`Tải & Cài đặt ngay`**, ứng dụng kiểm chữ ký này bằng khoá công khai có sẵn trong ứng dụng **trước khi** đọc mã băm và tải bộ cài. Chữ ký thiếu hoặc sai thì ứng dụng từ chối cập nhật.

Khoá công khai chính (lưu thành `primary.pub.pem`):
```
-----BEGIN PUBLIC KEY-----
MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEBPcN/IBf9waDr+199YPVkY8CREM3
QxZXkfFV1briZJmSBDzLzLBSCYMhbDuJdAAhr+662tC4TG/z08zgqfPSug==
-----END PUBLIC KEY-----
```
Khoá công khai dự phòng (chỉ dùng khi khoá chính không còn an toàn hoặc bị mất):
```
-----BEGIN PUBLIC KEY-----
MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAE8ZLfbcBCgx7ciF1tjvPLVlunemrI
SXO+kv0bkzbyRAf/yjM6tku2/nirNJM8tZkEZ72fFWcXrR8gPh5ob3NjrA==
-----END PUBLIC KEY-----
```
Tự kiểm bằng OpenSSL:
```bash
openssl base64 -d -A -in SHA256SUMS.txt.sig -out SHA256SUMS.sig.der
openssl dgst -sha256 -verify primary.pub.pem -signature SHA256SUMS.sig.der SHA256SUMS.txt
```
**Giới hạn:** chữ ký bảo vệ việc cập nhật ngay trong ứng dụng từ `v3.2.12` trở đi. Lần tải đầu tiên từ trang web, cài bằng lệnh `curl | bash` và lần cập nhật từ bản cũ lên `v3.2.12` vẫn chỉ đối chiếu SHA-256.

## 4. Xử lý khi Microsoft SmartScreen hoặc macOS Gatekeeper cảnh báo tệp mới
- **Windows:** Nếu chưa gắn chứng chỉ thương mại (Azure Trusted Signing / EV Code Signing), Windows có thể hiện màn hình SmartScreen cho tệp `.exe` mới xuất bản (*More info → Run anyway*). Quản trị viên dự án có thể gửi tệp `Setup.exe` lên cổng miễn phí Microsoft WDSI (`https://www.microsoft.com/en-us/wdsi/filesubmission`) để đăng ký danh tiếng tệp.
- **macOS:** Khi tải `.dmg` qua trình duyệt mà chưa qua Apple Developer ID Notarization, người dùng chọn *Done* (không chọn *Move to Trash*) rồi mở **System Settings → Privacy & Security → Open Anyway**.

## 5. Cách người dùng tự kiểm chứng Không Keylogger & Hành vi Mạng
- **Danh sách tên miền duy nhất được phép liên lạc:**
  - `raw.githubusercontent.com` *(đọc `iDMA-dev/Hugo-Open-Key/main/version.json` và `SHA256SUMS.txt` khi bật kiểm tra bản mới)*.
  - `github.com` / `objects.githubusercontent.com` *(chỉ khi người dùng bấm mở trang Releases hoặc chủ động bấm **`Tải & Cài đặt ngay`**)*.
  - **Không có bất kỳ kết nối mạng nào khác** khi người dùng gõ phím hằng ngày, và tắt hoàn toàn được trong **Bảng điều khiển → Hệ thống → Kiểm tra bản mới lúc khởi động**.
- **Tự kiểm chứng trong 1 phút:**
  1. **Kiểm tra SHA-256 & VirusTotal:** Tính `shasum -a 256` (macOS) hoặc `Get-FileHash -Algorithm SHA256` (Windows) trên tệp vừa tải, đối chiếu với `SHA256SUMS.txt` và mở trang `https://www.virustotal.com/gui/file/<SHA256>` để xem kết quả quét độc lập.
  2. **Kiểm tra Firewall / Network Monitor:** Chặn toàn bộ lưu lượng mạng ra ngoài (*Outbound*) của `HugoOpenKey` trong Windows Defender Firewall / macOS Firewall (hoặc theo dõi qua *Resource Monitor*, *Activity Monitor*, *Little Snitch*, *LuLu*) — ứng dụng vẫn gõ Tiếng Việt đầy đủ và không phát sinh kết nối ngầm.
  3. **Kiểm tra cách ly ô mật khẩu:** Khi đứng tại trường nhập mật khẩu trên Safari / Chrome / ứng dụng quản lý mật khẩu trên macOS, `Hugo Open Key` tôn trọng tuyệt đối `Secure Event Input` và tự xoá trắng bộ đệm RAM (`vKeyFree()` / `HugoObserveSecureInputState`).
