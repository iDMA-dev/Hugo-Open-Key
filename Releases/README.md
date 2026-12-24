# Hugo Open Key — Releases (Bản đóng gói cài đặt chính thức)

Thư mục `Releases/` chứa **đúng 1 bộ cài đặt duy nhất cho mỗi hệ điều hành** (đồng bộ trực tiếp với **[GitHub Public Releases](https://github.com/iDMA-dev/Hugo-Open-Key/releases/latest)**):

| Hệ điều hành | Tên gói cài đặt | Hỗ trợ phần cứng | Cách cài đặt |
| :--- | :--- | :--- | :--- |
| **macOS (12 → 27+)** | `HugoOpenKey-3.2.11-macOS-Universal.dmg` | Apple Silicon (`M1/M2/M3/M4`) + Intel (`x86_64`) | Mở `.dmg` → Kéo `HugoOpenKey` thả vào `Applications` |
| **Windows (10 / 11)** | `HugoOpenKey-3.2.11-Windows-Setup.exe` | Tự động nhận diện `64-bit (x64)`, `ARM64`, `32-bit (x86)` | Bấm đúp chạy `Setup.exe` → Tự cài đặt, tạo icon Desktop & mở bộ gõ ngay |

## Ghi chú cài đặt nhanh trên macOS
- **Cách 1 (1 lệnh tự động qua Terminal, không bị chặn Gatekeeper):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/iDMA-dev/Hugo-Open-Key/main/scripts/install-macos.sh | bash
  ```
- **Cách 2 (Cài từ file `.dmg`):**
  1. Kéo `HugoOpenKey.app` thả vào thư mục `Applications`.
  2. Nếu macOS hỏi xác minh Gatekeeper: chạy `xattr -cr /Applications/HugoOpenKey.app` hoặc mở **System Settings → Privacy & Security → Open Anyway**.
  3. Mở ứng dụng và bật công tắc **Hugo Open Key** trong **Accessibility / Device Control** *(khuyên bấm **🔐 Giữ quyền vĩnh viễn khi cập nhật (Touch ID)** ngay trên hộp thoại để các bản cập nhật sau không cần bật lại)*.
