# Hugo Open Key — Bộ gõ Tiếng Việt Hiện đại cho macOS & Windows

**Hugo Open Key** là bộ gõ Tiếng Việt gọn nhẹ, ổn định và an toàn bảo mật cao (không thu thập dữ liệu, tự động xóa bộ đệm phím gõ trong RAM), được tối ưu hoá cho các hệ điều hành mới nhất:
- **macOS 12 → macOS 27+** *(Universal Binary chạy native cho cả chip Apple Silicon `M1/M2/M3/M4` và Intel `x86_64`)*
- **Windows 10 & Windows 11 (24H2 / 25H2+)** *(Trình cài đặt thông minh tự nhận diện `64-bit x64`, `ARM64` Snapdragon/Surface, và `32-bit x86`)*
- **🌐 Giao diện Song ngữ tức thì (`Tiếng Việt` & `English`):** Đổi ngôn ngữ giao diện chỉ với 1 cú nhấp tại menu **`🌐 Ngôn ngữ / Language`** trên thanh Menu Bar / System Tray, ở thanh dưới cùng của **Bảng điều khiển**, hoặc ngay từ bước đầu của bộ cài Windows `Setup.exe`.
- **☁️ Đồng bộ Bảng gõ tắt thời gian thực Mac ↔ Windows:** Tự động đồng bộ 2 chiều qua thư mục Google Drive, OneDrive, iCloud Drive hoặc Dropbox ngay trên máy (không cần đăng nhập tài khoản ngoài).
- **🚀 Cập nhật tự động 1 chạm (`Tải & Cài đặt ngay`):** Tự động tải gói mới qua HTTPS, kiểm tra toàn vẹn mã băm **SHA-256** và nâng cấp trực tiếp ngay trong ứng dụng trên cả macOS và Windows.

---

## 📥 Tải về bản chính thức mới nhất (`v3.2.8`)

👉 Trang tải chính thức: **[GitHub Releases — Tải ngay tại đây](https://github.com/iDMA-dev/Hugo-Open-Key/releases/latest)**  
*(Hoặc tải trực tiếp trong thư mục [`Releases/`](./Releases) của kho lưu trữ này)*

| Hệ điều hành | Tệp cài đặt (chỉ 1 file duy nhất) | Dòng máy hỗ trợ | Link tải nhanh |
| :--- | :--- | :--- | :--- |
| **🍎 macOS** | `HugoOpenKey-3.2.8-macOS-Universal.dmg` | macOS 12 → 27+ (`Apple Silicon` + `Intel`) | **[Tải bản macOS (.dmg)](https://github.com/iDMA-dev/Hugo-Open-Key/releases/latest/download/HugoOpenKey-3.2.8-macOS-Universal.dmg)** |
| **🪟 Windows** | `HugoOpenKey-3.2.8-Windows-Setup.exe` | Windows 10 / 11 (`x64` / `ARM64` / `x86`) | **[Tải bản Windows (Setup.exe)](https://github.com/iDMA-dev/Hugo-Open-Key/releases/latest/download/HugoOpenKey-3.2.8-Windows-Setup.exe)** |
| **🔐 Checksum** | `SHA256SUMS.txt` | Mã kiểm tra toàn vẹn tệp tin | **[Xem SHA256SUMS.txt](./Releases/SHA256SUMS.txt)** |

---

## ⚡ Cài đặt nhanh trong 30 giây

### 1. Trên macOS
- **Cách 1 — Cài tự động bằng 1 dòng lệnh Terminal *(Khuyên dùng — không bị Gatekeeper chặn)*:**
  Mở ứng dụng **Terminal** và dán lệnh sau rồi nhấn `Enter`:
  ```bash
  curl -fsSL https://raw.githubusercontent.com/iDMA-dev/Hugo-Open-Key/main/scripts/install-macos.sh | bash
  ```
- **Cách 2 — Cài từ tệp `.dmg`:**
  1. Tải và mở `HugoOpenKey-3.2.8-macOS-Universal.dmg`, kéo biểu tượng **HugoOpenKey** thả vào **Applications** theo mũi tên trên cửa sổ.
  2. Nếu macOS báo *"HugoOpenKey Not Opened"*: bấm **Done** *(tuyệt đối KHÔNG bấm Move to Trash)* → mở **System Settings → Privacy & Security** → kéo xuống bấm **Open Anyway** *(hoặc chạy `xattr -cr /Applications/HugoOpenKey.app` trong Terminal)*.
  3. Bật công tắc **Hugo Open Key** trong mục **Accessibility (Trợ năng / Device Control)**.
  4. **Mẹo quan trọng:** Trong lần đầu mở **Bảng điều khiển → Hệ thống**, hãy bấm nút **`🔐 Giữ quyền vĩnh viễn khi cập nhật...`** (xác nhận Touch ID 1 lần duy nhất) để từ nay về sau mỗi khi nâng cấp bản mới sẽ **không bao giờ phải cấp lại quyền Trợ năng nữa**!

### 2. Trên Windows 10 / Windows 11
1. Tải tệp duy nhất **`HugoOpenKey-3.2.8-Windows-Setup.exe`** và nhấp đúp để chạy.
2. Nếu Windows SmartScreen hiện thông báo bảo vệ cho tệp mới phát hành: bấm **`More info` (Thông tin thêm)** → chọn **`Run anyway` (Vẫn chạy)**.
3. Trình cài đặt sẽ tự nhận diện cấu hình máy (`64-bit`, `ARM64` hoặc `32-bit`), tự động đóng bản cũ (nếu đang chạy), tạo biểu tượng ngoài Desktop, bật khởi động cùng Windows và mở bộ gõ ngay lập tức.

---

## 🔄 Hướng dẫn Cập nhật (Update) phiên bản mới
Xem tài liệu hướng dẫn chi tiết từng bước (kèm cách xử lý mọi tình huống trên macOS & Windows) tại:
👉 **[HUONG_DAN_CAI_DAT_VA_UPDATE.md](./HUONG_DAN_CAI_DAT_VA_UPDATE.md)**

---

## 🛡️ Bảo mật & Quyền riêng tư
- **100% Offline Keyboard Processing:** Không ghi log bàn phím, không thu thập dữ liệu cá nhân, tự động xóa trắng vùng nhớ đệm gõ phím trong RAM (`secureZeroMemoryPortable`).
- **Binary Hardening:** Bật đầy đủ Control Flow Guard (`/guard:cf`), Shadow Stack (`/CETCOMPAT`), High-Entropy ASLR & DEP trên Windows; tích hợp bộ phát hiện xung đột `Secure Event Input` trực tiếp trên thanh Menu Bar của macOS.
- Chi tiết kiến trúc bảo mật: **[SECURITY.md](./SECURITY.md)** • Lịch sử phiên bản: **[CHANGELOG.md](./CHANGELOG.md)**

---

## 📄 Giấy phép & Hỗ trợ
- Phát hành bởi **Hugo** theo giấy phép **[GNU GPL v3.0](./LICENSE)** (phát triển dựa trên OpenKey; mã nguồn tương ứng luôn sẵn sàng cung cấp theo điều khoản GPL-3.0 khi có yêu cầu tại mục Issues).
- Báo lỗi hoặc góp ý tính năng: **[GitHub Issues](https://github.com/iDMA-dev/Hugo-Open-Key/issues)**
