# Hướng dẫn Cài đặt & Cập nhật (Update) Hugo Open Key

Tài liệu này hướng dẫn chi tiết cách **cài đặt mới**, **kiểm tra & nâng cấp phiên bản mới (Update)**, và **xử lý nhanh các câu hỏi thường gặp** trên cả **macOS** và **Windows**.

- 🌐 Trang tải bản chính thức mới nhất: **https://github.com/iDMA-dev/Hugo-Open-Key/releases/latest**
- 💬 Báo lỗi & Hỗ trợ kỹ thuật: **https://github.com/iDMA-dev/Hugo-Open-Key/issues**

---

## PHẦN 1: DÀNH CHO NGƯỜI DÙNG WINDOWS (Windows 10 / Windows 11)

### 1.1. Cài đặt lần đầu trên Windows
Bạn chỉ cần tải **đúng 1 tệp duy nhất**:
- **`HugoOpenKey-<phiên_bản>-Windows-Setup.exe`** *(ví dụ: `HugoOpenKey-3.2.6-Windows-Setup.exe`)*

**Các bước thực hiện:**
1. Nhấp đúp vào tệp `HugoOpenKey-...-Windows-Setup.exe` và chọn ngôn ngữ cài đặt (**Tiếng Việt** hoặc **English**).
2. *(Nếu xuất hiện màn hình xanh "Windows protected your PC" của Microsoft SmartScreen)*:
   - Nhấp vào dòng chữ **`More info`** *(Thông tin thêm)*.
   - Bấm nút **`Run anyway`** *(Vẫn chạy)*.
3. Giữ nguyên 2 tùy chọn mặc định:
   - ✅ *Tạo biểu tượng Hugo Open Key trên Desktop*
   - ✅ *Tự khởi động Hugo Open Key cùng Windows*
4. Bấm **Next → Install → Finish**. Bộ gõ sẽ xuất hiện ngay ở khay hệ thống góc dưới bên phải màn hình (biểu tượng chữ **`V`** màu đỏ = Tiếng Việt, chữ **`E`** = Tiếng Anh).

> 💡 **Không cần lo chọn bản 32-bit, 64-bit hay ARM64:** Bộ cài `Setup.exe` tự động kiểm tra chip máy tính của bạn (Intel, AMD hay Snapdragon ARM64) và cài đúng tệp tối ưu nhất dưới tên gọn gàng `HugoOpenKey.exe`.

---

### 1.2. Cách cập nhật (Update) lên bản mới trên Windows

#### Cách A — Tự động Tải & Cài đặt 1 chạm ngay trong ứng dụng *(Khuyên dùng)*
1. Nhấp chuột phải vào biểu tượng **Hugo Open Key (`V` / `E`)** ở góc phải thanh Taskbar → chọn **Bảng điều khiển...**
2. Mở tab **Hệ thống** *(hoặc tab **Giới thiệu**)* → bấm nút **`Kiểm tra bản mới...`**.
3. Khi có bản mới trên `iDMA-dev/Hugo-Open-Key`, bấm ngay nút **`Tải & Cài đặt ngay`**:
   - Ứng dụng tự động tải bộ cài chính thức về thư mục **`Downloads`**, đối chiếu mã băm bảo mật **SHA-256** khớp 100%, tự đóng bản cũ nhẹ nhàng, giữ nguyên ngôn ngữ giao diện & toàn bộ bảng gõ tắt, nâng cấp và mở lại bản mới ngay!

#### Cách B — Chạy đè trực tiếp tệp `Setup.exe` mới
- Khi chạy tệp `Setup.exe` mới, trình cài đặt sử dụng **Windows Restart Manager** tự động đóng nhẹ nhàng phiên bản cũ đang chạy, giữ nguyên toàn bộ cấu hình phím tắt & bảng gõ tắt (Macro) của bạn, cập nhật lên bản mới và mở lại ngay.

---

## PHẦN 2: DÀNH CHO NGƯỜI DÙNG macOS (macOS 12 → macOS 27+ Apple Silicon & Intel)

### 2.1. Cài đặt nhanh & Cập nhật bằng 1 câu lệnh (Khuyên dùng nhất)
Cách nhanh nhất để **cài mới** hoặc **update lên bản mới nhất** trên macOS mà không bị hỏi cảnh báo Gatekeeper:

1. Mở ứng dụng **Terminal** (`⌘ + Space` → gõ `Terminal` → `Enter`).
2. Dán dòng lệnh sau và nhấn `Enter`:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/iDMA-dev/Hugo-Open-Key/main/scripts/install-macos.sh | bash
   ```
3. Script sẽ tự động:
   - Tải bản `.dmg` Universal mới nhất kèm `SHA256SUMS.txt` từ `https://github.com/iDMA-dev/Hugo-Open-Key/releases/latest` và kiểm tra mã băm SHA-256 trước khi cài đặt.
   - Kiểm tra toàn vẹn gói mới, dừng bản cũ an toàn, chép bản mới vào `/Applications/HugoOpenKey.app` (giữ nguyên mọi thiết lập & bảng gõ tắt, tự khôi phục bản cũ nếu gặp sự cố).
   - Nếu bạn đã bật tính năng **Giữ quyền vĩnh viễn khi cập nhật** trong Keychain, script sẽ ký lại gói đã xác minh nguồn gốc để bạn gõ Tiếng Việt ngay lập tức mà không cần cấp lại quyền Trợ năng!

---

### 2.2. Cài đặt hoặc Update thủ công bằng tệp `.dmg`
1. Tải tệp **`HugoOpenKey-<phiên_bản>-macOS-Universal.dmg`** tại trang [Releases](https://github.com/iDMA-dev/Hugo-Open-Key/releases/latest).
2. Mở tệp `.dmg`, kéo **`HugoOpenKey`** thả vào thư mục **`Applications`** *(nếu đang cập nhật, chọn **Replace / Thay thế** khi được hỏi)*.
3. Nếu macOS báo *"HugoOpenKey Not Opened / Apple could not verify..."*:
   - Mở **System Settings (Cài đặt hệ thống) → Privacy & Security (Quyền riêng tư & Bảo mật)** → cuộn xuống dưới bấm **`Open Anyway` (Vẫn mở)**, **hoặc**
   - Mở Terminal chạy:
     ```bash
     xattr -cr /Applications/HugoOpenKey.app && open /Applications/HugoOpenKey.app
     ```
4. Cấp quyền **Accessibility (Trợ năng / Device Control and Data Access)**:
   - Bật công tắc cạnh **Hugo Open Key** sang **ON**.

---

### 2.3. Bí quyết giữ quyền Trợ năng vĩnh viễn khi Update trên macOS (Chỉ làm 1 lần)
Mặc định trên macOS, các ứng dụng miễn phí chưa đóng phí Apple Developer \$99/năm sẽ thay đổi mã định danh (`cdhash`) mỗi khi cập nhật bản mới, khiến macOS yêu cầu tắt/bật lại quyền Trợ năng.

**Hugo Open Key đã tích hợp sẵn giải pháp tự động ngay trong ứng dụng:**
1. Bấm vào biểu tượng **`V`** trên thanh Menu Bar → chọn **`Bảng điều khiển...`** → chuyển sang tab **`Hệ thống`**.
2. Bấm nút **`🔐 Giữ quyền vĩnh viễn khi cập nhật...`** và xác nhận **Touch ID / Mật khẩu máy** 1 lần duy nhất.
3. Từ thời điểm đó trở đi, mọi bản cập nhật mới (`3.2.2`, `3.3.0`, `4.0.0`...) khi mở lên sẽ **tự động ký khớp chứng chỉ cá nhân của máy bạn** và giữ nguyên quyền gõ Tiếng Việt trọn đời!

---

## PHẦN 3: XỬ LÝ NHANH CÁC TÌNH HUỐNG THƯỜNG GẶP (FAQ)

### Câu 1: Trên macOS, biểu tượng trên thanh menu hiện chữ `V !` (có dấu chấm than) và không bỏ dấu được?
Bấm trực tiếp vào biểu tượng **`V !`** trên thanh menu để xem nguyên nhân chính xác ở dòng đầu tiên:
- **Trường hợp 1 — `⚠️ Chưa có quyền Trợ năng — Bấm để mở Cài đặt...`:**
  - Bấm ngay dòng cảnh báo ở đầu menu → ứng dụng sẽ tự làm sạch bộ nhớ quyền cũ của macOS, tự thêm lại **Hugo Open Key** vào danh sách Cài đặt để bạn gạt nút **ON** là gõ được ngay.
- **Trường hợp 2 — `⚠️ Đang bị chặn bởi Secure Input (...)`:**
  - Một ứng dụng quản lý mật khẩu (như *Bitwarden*, *1Password*, cửa sổ nhập mật khẩu trình duyệt hoặc Terminal bật *Secure Keyboard Entry*) đang khóa bàn phím toàn hệ thống của macOS.
  - Cách xử lý: Đóng hoặc khóa (Lock) ứng dụng đang giữ Secure Input, hoặc nhấn **`⌃ + ⌘ + Q` (Lock Screen)** rồi mở khóa lại bằng Touch ID — biểu tượng sẽ tự động trở lại chữ **`V`** bình thường ngay lập tức!

### Câu 2: Làm sao để đổi ngôn ngữ giao diện sang Tiếng Anh (English)?
- Nhấp vào biểu tượng **`V` / `E`** trên thanh Menu Bar (macOS) hoặc khay hệ thống System Tray (Windows) → trỏ vào **`🌐 Ngôn ngữ / Language`** → chọn **`English`** *(hoặc bấm nút **`🌐 [ Tiếng Việt | English ]`** ở góc dưới bên trái cửa sổ **Bảng điều khiển**)*. Toàn bộ giao diện sẽ đổi ngôn ngữ ngay lập tức mà không cần khởi động lại ứng dụng!

### Câu 3: Làm sao để gõ Tiếng Việt trong các phần mềm chạy quyền Admin / Game trên Windows?
- Mở **Bảng điều khiển → Hệ thống** → tích chọn **`Chạy với quyền Quản trị viên (Admin)`** → khởi động lại Hugo Open Key.

### Câu 4: Làm sao kiểm tra tệp tải về là bản gốc an toàn 100%?
So sánh mã băm SHA-256 của tệp vừa tải với tệp `SHA256SUMS.txt` đính kèm trên trang Release:
- **Trên macOS:**
  ```bash
  shasum -a 256 ~/Downloads/HugoOpenKey-*-macOS-Universal.dmg
  ```
- **Trên Windows (PowerShell):**
  ```powershell
  Get-FileHash $HOME\Downloads\HugoOpenKey-*-Windows-Setup.exe -Algorithm SHA256
  ```
