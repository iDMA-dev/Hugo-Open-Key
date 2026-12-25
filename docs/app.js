(function () {
  "use strict";

  var REPO_OWNER = "iDMA-dev";
  var REPO_NAME = "Hugo-Open-Key";
  var DEFAULT_VERSION = "3.2.12";

  var I18N = {
    en: {
      page_title: "Hugo Open Key — Modern Vietnamese Input Method (IME) for macOS & Windows",
      meta_desc:
        "Free, lightweight, zero-telemetry Vietnamese Input Method (IME) for macOS 12–27+ (Apple Silicon & Intel) and Windows 10/11 (x64 & ARM64). Supports Telex, VNI, Simple Telex, Spotlight/Raycast auto-English, and real-time Cloud macro sync.",
      nav_features: "Features",
      nav_screenshots: "Screenshots",
      nav_install: "Install",
      nav_security: "Security",
      nav_faq: "FAQ",
      hero_badge: "Free • GPL-3.0 • 100% Offline • Zero Telemetry",
      hero_title: "Modern Vietnamese Input Method for macOS & Windows",
      hero_subtitle:
        "Fast, lightweight, privacy-first Vietnamese typing (Telex, VNI, Simple Telex) built on OpenKey. Native for Apple Silicon & Intel Macs and Windows 10/11 (x64 & ARM64), featuring Spotlight auto-English and real-time Cloud macro sync.",
      cta_mac: "Download for macOS",
      cta_mac_sub: "macOS 12–27+ • Universal (.dmg)",
      cta_win: "Download for Windows",
      cta_win_sub: "Win 10/11 • x64 / ARM64 / x86 (.exe)",
      rec_tag: "Recommended",
      hero_all_releases: "All Releases & SHA-256",
      hero_changelog: "Changelog",
      hero_guide: "Setup Guide (VI)",
      cli_label: "macOS 1-Line Terminal Install (bypasses Gatekeeper warning)",
      copy_btn: "Copy",
      copied_btn: "Copied!",
      hero_shot_caption: "Actual Control Panel UI — Clean Card Layout",
      hero_shot_more: "View all 6 screenshots →",
      trust_mac: "macOS 12–27+ (Apple Silicon & Intel)",
      trust_win: "Windows 10/11 (x64, ARM64, x86)",
      trust_input: "Telex • VNI • Simple Telex 1 & 2",
      trust_privacy: "100% Offline • Zero Keylogging",
      features_eyebrow: "Why Hugo Open Key",
      features_title: "Built for Modern macOS & Windows Workflows",
      features_subtitle:
        "Upgraded from OpenKey with modern C++17 architecture, native ARM64 support, smart launcher detection, and seamless cross-platform sync.",
      f1_title: "Native Apple Silicon & Win 11 ARM64",
      f1_desc:
        "Universal macOS binary (M1–M4 & Intel) and smart Windows installer that auto-detects x64, Snapdragon ARM64, and x86 with crisp High-DPI rendering.",
      f2_title: "Auto-English on Spotlight & Raycast",
      f2_desc:
        "Automatically switches to English (E) inside Spotlight, macOS Siri AI, Raycast, and Alfred without altering your active app's Vietnamese mode.",
      f3_title: "SmartSwitchKey & Hard Exclusion",
      f3_desc:
        "Remembers V/E mode per application (including Windows UWP apps) and lets you bypass typing hooks completely for IDEs, Terminals, and games.",
      f4_title: "Real-Time Mac ↔ Windows Macro Sync",
      f4_desc:
        "Syncs text expansion tables automatically via your local Google Drive, OneDrive, iCloud Drive, or Dropbox folder — no external login needed.",
      f5_title: "1-Click Secure Input & Touch ID Keep",
      f5_desc:
        "Detects password managers holding macOS Secure Input (V!) and preserves Accessibility permission across updates with a 1-time Touch ID local cert.",
      f6_title: "Modern Windows 11 App Fixes",
      f6_desc:
        "Eliminates stuck characters in Windows Terminal, PowerShell, modern Notepad, Start Search, Chrome, Edge, VS Code, and Microsoft Office.",
      f7_title: "Smart Spellcheck & Quick Convert",
      f7_desc:
        "Avoids mangling common English words (raw, law, saw, saas), supports Telex/VNI/Simple Telex, 5 encodings, and instant clipboard conversion.",
      f8_title: "Bilingual UI & SHA-256 Auto-Update",
      f8_desc:
        "Switch between English and Vietnamese UI instantaneously without restarting, and upgrade in 1 click with verified SHA-256 integrity.",
      shots_eyebrow: "Real Interface",
      shots_title: "Clean, Native UI Designed for Daily Clarity",
      shots_subtitle:
        "Explore all 6 actual screens from Hugo Open Key — consistent card-based layout across macOS and Windows.",
      shot_tab_0: "Typing Engine",
      shot_tab_1: "System & Updates",
      shot_tab_2: "Macro & Cloud Sync",
      shot_tab_3: "Quick Consonants",
      shot_tab_4: "About",
      shot_tab_5: "Update Check",
      zoom_hint: "Click to zoom",
      shots_cta: "Download Now",
      install_eyebrow: "Quick Setup",
      install_title: "Install in 30 Seconds",
      install_subtitle:
        "One unified installer per operating system. Verified SHA-256 checksums and public VirusTotal scans included.",
      mac_s1_t: "Run 1-Line Terminal Installer",
      mac_s1_d:
        "Paste the curl command above into Terminal to verify SHA-256, install into /Applications, and launch without Gatekeeper popups — or drag HugoOpenKey.app from the .dmg.",
      mac_s2_t: "Grant Accessibility Permission",
      mac_s2_d:
        "Toggle Hugo Open Key ON in System Settings → Privacy & Security → Accessibility so Vietnamese accent marks work across every app.",
      mac_s3_t: "Keep Permission Forever (Touch ID)",
      mac_s3_d:
        "In Control Panel → System, click “Keep accessibility permanently across updates” once with Touch ID so future updates never ask for permission again.",
      mac_tip:
        "Tip: If you installed manually via .dmg and macOS says “Not Opened”, click Done (never Move to Trash) → System Settings → Privacy & Security → Open Anyway.",
      win_s1_t: "Run HugoOpenKey-Setup.exe",
      win_s1_d:
        "Double-click the single unified installer and pick English or Tiếng Việt right on the first screen.",
      win_s2_t: "Auto-Detects Your CPU",
      win_s2_d:
        "Automatically installs the native binary for 64-bit x64, Snapdragon ARM64, or 32-bit x86 and closes any running older version cleanly.",
      win_s3_t: "1-Click In-App Updates",
      win_s3_d:
        "Whenever a new version ships, click “Check for Updates…” → “Download & Install Now” with built-in SHA-256 verification.",
      win_tip:
        "Tip: If Microsoft SmartScreen shows a blue prompt for a newly released open-source build, click “More info” → “Run anyway”.",
      tbl_platform: "Platform",
      tbl_file: "Installer File",
      tbl_scan: "Verification",
      sec_eyebrow: "Privacy & Transparency",
      sec_title: "Zero Keylogger Commitment — Verifiable in 1 Minute",
      sec_subtitle:
        "Every system-wide Vietnamese IME needs keyboard event access to compose diacritics. Hugo Open Key ensures all typing stays strictly in memory on your device.",
      sec1_t: "🛡️ 100% Offline Typing & Zero Telemetry",
      sec1_d:
        "Never logs keystrokes to disk and never sends typing data to any server. Network access is used solely when checking GitHub for updates (and can be disabled anytime).",
      sec2_t: "🧹 Automatic RAM Buffer Wipe",
      sec2_d:
        "The in-progress word buffer is securely zeroed out (secureZeroMemoryPortable) whenever you finish a word, switch apps, click, or exit.",
      sec3_t: "🔐 Secure Input & Password Field Protection",
      sec3_d:
        "Immediately pauses keyboard processing and clears buffers whenever macOS Secure Event Input activates in password fields, banking apps, or Bitwarden/1Password.",
      sec4_t: "🔍 Verify Yourself with Any Firewall",
      sec4_d:
        "Block all outbound connections for HugoOpenKey in macOS Firewall, Little Snitch, LuLu, or Windows Defender Firewall — Vietnamese typing continues working 100% normally.",
      sec_btn_policy: "Read Security Architecture (SECURITY.md)",
      sec_btn_license: "GNU GPL v3.0 License",
      faq_eyebrow: "FAQ",
      faq_title: "Frequently Asked Questions",
      faq1_q: "Is Hugo Open Key a good replacement for UniKey, EVKey, or classic OpenKey?",
      faq1_a:
        "Yes. Hugo Open Key builds on the open-source OpenKey engine and upgrades it for modern systems: native Apple Silicon (M1–M4) & macOS 12–27+ support, native Windows 11 ARM64 + High-DPI card UI, fixes for Windows Terminal & Notepad, Spotlight auto-English, and real-time Cloud macro sync.",
      faq2_q: "Why does Spotlight / Raycast switch to English while keeping Vietnamese in my editor?",
      faq2_a:
        "Hugo Open Key detects floating search launchers (Spotlight, macOS Siri AI, Raycast, Alfred) and temporarily forces English (E) so search queries are never altered, without modifying the remembered state of the app behind them. You can also add IDEs, Terminals, or games to the Hard Exclusion list.",
      faq3_q: "How do I sync my text-expansion shortcuts (Macros) between Mac and Windows?",
      faq3_a:
        "Open the Macro Editor and choose Cloud Sync. Hugo Open Key automatically detects your local Google Drive, OneDrive, iCloud Drive, or Dropbox folder and keeps macros synchronized both ways in real time without creating any extra account.",
      faq4_q: "How do I stop macOS from asking for Accessibility permission after every update?",
      faq4_a:
        "Open Control Panel → System and click “Keep accessibility permanently across updates” (confirm with Touch ID once). Future updates installed via the 1-click updater or install-macos.sh will automatically re-sign locally with your trusted Keychain certificate.",
      faq5_q: "Is it completely free with no ads?",
      faq5_a:
        "Yes — 100% free, no ads, no telemetry, licensed under GNU GPL v3.0. Corresponding source code is available on request via GitHub Issues under GPL-3.0 terms.",
      bottom_title: "Ready for Smooth, Reliable Vietnamese Typing?",
      bottom_subtitle:
        "Download the latest official release for macOS or Windows — free, offline-first, and verified with SHA-256.",
      footer_copy: "Developed by Hugo © 2026 • Based on OpenKey (GNU GPL v3.0)",
      footer_releases: "Releases",
      footer_issues: "Issues & Support",
      lb_prev: "← Prev",
      lb_next: "Next →",
      lb_close: "Close (Esc)",
      shots: [
        {
          src: "images/control-panel-typing.png",
          title: "Typing Engine & Smart App Rules",
          desc: "Configure Telex, VNI, or Simple Telex, switch encodings, enable Vietnamese spellcheck, Spotlight/search auto-English, and manage per-app exclusion lists in one clean view."
        },
        {
          src: "images/control-panel-system.png",
          title: "System Preferences, Compatibility & Updates",
          desc: "Toggle launch at login, menu bar monochrome icon, Chromium double-char fix, Dvorak/Colemak support, Accessibility management, and instant English/Vietnamese UI switching."
        },
        {
          src: "images/macro-editor-cloud-sync.png",
          title: "Macro Editor & Real-Time Cloud Sync",
          desc: "Create text shortcuts, toggle smart capitalization (vn/Vn → Việt Nam, VN → VIỆT NAM), import/export cross-platform profiles, and sync automatically across Mac & Windows via Cloud Drive."
        },
        {
          src: "images/control-panel-macro.png",
          title: "Macros & Quick Consonant Shortcuts",
          desc: "Enable text expansion in both Vietnamese and English modes, plus optional Telex quick consonants (cc=ch, gg=gi, kk=kh, f→ph, j→gi, w→qu) for faster typing."
        },
        {
          src: "images/control-panel-about.png",
          title: "About & Direct Official Links",
          desc: "Displays exact build version, official repository links, issue tracker, GPL-3.0 attribution, and instant update checks with zero telemetry."
        },
        {
          src: "images/auto-update-check.png",
          title: "1-Click Verified Update Check",
          desc: "Clean in-app update verification over HTTPS with SHA-256 validation, upgrading directly to the newest release while keeping all settings and macros intact."
        }
      ]
    },
    vi: {
      page_title: "Hugo Open Key — Bộ gõ Tiếng Việt Hiện đại cho macOS & Windows",
      meta_desc:
        "Bộ gõ Tiếng Việt miễn phí, gọn nhẹ, 100% offline cho macOS 12–27+ (Apple Silicon & Intel) và Windows 10/11 (x64 & ARM64). Hỗ trợ Telex, VNI, tự chuyển Tiếng Anh trên Spotlight/Raycast và đồng bộ gõ tắt Cloud Mac ↔ Windows.",
      nav_features: "Tính năng",
      nav_screenshots: "Giao diện",
      nav_install: "Cài đặt",
      nav_security: "Bảo mật",
      nav_faq: "Hỏi đáp",
      hero_badge: "Miễn phí • GPL-3.0 • 100% Offline • Không Telemetry",
      hero_title: "Bộ gõ Tiếng Việt Hiện đại cho macOS & Windows",
      hero_subtitle:
        "Gọn nhẹ, ổn định và bảo mật cao (Telex, VNI, Simple Telex) phát triển trên nền OpenKey. Hỗ trợ native macOS Apple Silicon & Intel và Windows 10/11 (x64 & ARM64), tự chuyển Tiếng Anh trên Spotlight và đồng bộ gõ tắt Cloud 2 chiều.",
      cta_mac: "Tải cho macOS",
      cta_mac_sub: "macOS 12–27+ • Universal (.dmg)",
      cta_win: "Tải cho Windows",
      cta_win_sub: "Win 10/11 • x64 / ARM64 / x86 (.exe)",
      rec_tag: "Khuyên dùng",
      hero_all_releases: "Tất cả phiên bản & SHA-256",
      hero_changelog: "Lịch sử cập nhật",
      hero_guide: "Hướng dẫn chi tiết",
      cli_label: "Cài nhanh macOS bằng 1 dòng lệnh Terminal (không bị Gatekeeper chặn)",
      copy_btn: "Sao chép",
      copied_btn: "Đã chép!",
      hero_shot_caption: "Ảnh chụp giao diện thực tế — Bố cục Card hiện đại",
      hero_shot_more: "Xem đủ 6 ảnh thực tế →",
      trust_mac: "macOS 12–27+ (Apple Silicon & Intel)",
      trust_win: "Windows 10/11 (x64, ARM64, x86)",
      trust_input: "Telex • VNI • Simple Telex 1 & 2",
      trust_privacy: "100% Offline • Không Keylogger",
      features_eyebrow: "Điểm nổi bật",
      features_title: "Tối ưu Toàn diện cho macOS & Windows Đời mới",
      features_subtitle:
        "Nâng cấp toàn diện từ OpenKey với lõi C++17 hiện đại, hỗ trợ native ARM64, nhận diện thanh tìm kiếm thông minh và đồng bộ xuyên nền tảng.",
      f1_title: "Native Apple Silicon & Win 11 ARM64",
      f1_desc:
        "Universal Binary cho macOS (M1–M4 & Intel) và bộ cài Windows duy nhất tự nhận diện x64, Snapdragon ARM64, x86 kèm giao diện High-DPI sắc nét.",
      f2_title: "Tự chuyển Anh (E) trên Spotlight & Raycast",
      f2_desc:
        "Tự động gõ Tiếng Anh khi mở Spotlight, Siri AI (macOS 27+), Raycast và Alfred mà không làm sai lệch chế độ Tiếng Việt của app phía sau.",
      f3_title: "Nhớ ứng dụng & Loại trừ cứng",
      f3_desc:
        "Tự nhớ chế độ V/E theo từng ứng dụng (kể cả app UWP trên Windows) và cho phép loại trừ cứng hoàn toàn khỏi hook cho IDE, Terminal hoặc Game.",
      f4_title: "Đồng bộ Gõ tắt Mac ↔ Windows thời gian thực",
      f4_desc:
        "Tự động đồng bộ bảng gõ tắt qua thư mục Google Drive, OneDrive, iCloud Drive hoặc Dropbox sẵn có trên máy — không cần đăng nhập tài khoản ngoài.",
      f5_title: "Sửa Secure Input & Giữ quyền Touch ID",
      f5_desc:
        "Phát hiện ngay ứng dụng đang giữ Secure Input (biểu tượng V !) và giữ quyền Trợ năng vĩnh viễn khi nâng cấp chỉ với 1 lần xác nhận Touch ID.",
      f6_title: "Khắc phục triệt để lỗi Windows 11 mới",
      f6_desc:
        "Sửa sạch lỗi dính khoảng trắng/mất chữ trên Windows Terminal, PowerShell, Notepad mới, Start Search, Chrome, Edge, VS Code và Office.",
      f7_title: "Chính tả thông minh & Chuyển mã nhanh",
      f7_desc:
        "Tránh biến đổi nhầm từ tiếng Anh (raw, law, saw, saas...), hỗ trợ Telex/VNI/Simple Telex, 5 bảng mã chuẩn và chuyển mã clipboard tức thì.",
      f8_title: "Giao diện Song ngữ & Update 1 chạm SHA-256",
      f8_desc:
        "Chuyển đổi Tiếng Việt / English ngay lập tức không cần khởi động lại, và cập nhật bản mới ngay trong app kèm xác minh mã băm SHA-256.",
      shots_eyebrow: "Giao diện Thực tế",
      shots_title: "Thiết kế Gọn gàng, Trực quan & Đồng nhất",
      shots_subtitle:
        "Xem trọn bộ 6 màn hình thực tế từ Hugo Open Key — bố cục thẻ Card bo góc hiện đại trên cả macOS và Windows.",
      shot_tab_0: "Tab Bộ gõ",
      shot_tab_1: "Tab Hệ thống",
      shot_tab_2: "Gõ tắt & Cloud",
      shot_tab_3: "Gõ nhanh phụ âm",
      shot_tab_4: "Tab Giới thiệu",
      shot_tab_5: "Kiểm tra cập nhật",
      zoom_hint: "Bấm để phóng to",
      shots_cta: "Tải bản chính thức",
      install_eyebrow: "Cài đặt nhanh",
      install_title: "Cài đặt Trong 30 Giây",
      install_subtitle:
        "Mỗi hệ điều hành chỉ có đúng 1 tệp cài đặt duy nhất, đính kèm mã băm SHA-256 và kết quả quét VirusTotal công khai.",
      mac_s1_t: "Chạy lệnh Terminal 1 dòng",
      mac_s1_d:
        "Dán lệnh curl phía trên vào Terminal để xác minh SHA-256, cài vào /Applications và mở ngay không vướng Gatekeeper — hoặc kéo thả từ tệp .dmg.",
      mac_s2_t: "Bật quyền Trợ năng (Accessibility)",
      mac_s2_d:
        "Mở System Settings → Privacy & Security → Accessibility và gạt bật công tắc Hugo Open Key để gõ dấu trong mọi ứng dụng.",
      mac_s3_t: "Giữ quyền vĩnh viễn qua Touch ID",
      mac_s3_d:
        "Trong Bảng điều khiển → Hệ thống, bấm “Giữ quyền vĩnh viễn khi cập nhật…” 1 lần bằng Touch ID để các bản mới không bao giờ hỏi lại quyền.",
      mac_tip:
        "Mẹo: Nếu tự mở tệp .dmg và macOS báo “Not Opened”, hãy bấm Done (KHÔNG bấm Move to Trash) → System Settings → Privacy & Security → Open Anyway.",
      win_s1_t: "Chạy tệp Setup.exe duy nhất",
      win_s1_d:
        "Nhấp đúp vào HugoOpenKey-Setup.exe và chọn ngôn ngữ cài đặt Tiếng Việt hoặc English ngay ở màn hình đầu tiên.",
      win_s2_t: "Tự động nhận diện CPU máy",
      win_s2_d:
        "Bộ cài tự chọn đúng bản native cho 64-bit x64, Snapdragon ARM64 hoặc 32-bit x86 và tự đóng nhẹ nhàng bản cũ nếu đang chạy.",
      win_s3_t: "Cập nhật 1 chạm ngay trong app",
      win_s3_d:
        "Khi có phiên bản mới, bấm “Kiểm tra bản mới…” → “Tải & Cài đặt ngay” với cơ chế đối chiếu toàn vẹn SHA-256 tự động.",
      win_tip:
        "Mẹo: Nếu Windows SmartScreen hiện màn hình xanh cho tệp mới phát hành, bấm “More info” (Thông tin thêm) → chọn “Run anyway” (Vẫn chạy).",
      tbl_platform: "Hệ điều hành",
      tbl_file: "Tệp cài đặt",
      tbl_scan: "Kiểm định",
      sec_eyebrow: "Minh bạch Bảo mật",
      sec_title: "Cam kết Không Keylogger — Tự kiểm chứng trong 1 phút",
      sec_subtitle:
        "Mọi bộ gõ Tiếng Việt cấp hệ thống đều cần quyền đọc sự kiện phím để ghép dấu. Hugo Open Key xử lý 100% cục bộ trong RAM và không thu thập bất kỳ dữ liệu nào.",
      sec1_t: "🛡️ 100% Offline & Không Telemetry",
      sec1_d:
        "Tuyệt đối không ghi log phím ra ổ cứng và không gửi dữ liệu gõ phím lên mạng. Kết nối mạng chỉ dùng để kiểm tra version.json trên GitHub (có thể tắt hẳn).",
      sec2_t: "🧹 Tự động xoá trắng bộ đệm RAM",
      sec2_d:
        "Bộ đệm từ đang gõ được xoá sạch ngay trong bộ nhớ (secureZeroMemoryPortable) khi dứt từ, chuyển ứng dụng, click chuột hoặc thoát.",
      sec3_t: "🔐 Bảo vệ ô mật khẩu (Secure Input)",
      sec3_d:
        "Tự động tạm dừng hoàn toàn và xoá bộ đệm ngay khi macOS bật Secure Event Input tại ô mật khẩu, app ngân hàng hoặc Bitwarden/1Password.",
      sec4_t: "🔍 Tự kiểm chứng bằng Firewall",
      sec4_d:
        "Thử chặn toàn bộ kết nối ra ngoài (Outbound) của HugoOpenKey bằng macOS Firewall, Little Snitch, LuLu hay Windows Firewall — bộ gõ vẫn hoạt động 100% bình thường.",
      sec_btn_policy: "Xem kiến trúc bảo mật (SECURITY.md)",
      sec_btn_license: "Giấy phép GNU GPL v3.0",
      faq_eyebrow: "Hỏi đáp",
      faq_title: "Câu hỏi Thường gặp (FAQ)",
      faq1_q: "Hugo Open Key có thay thế tốt UniKey, EVKey hay OpenKey cũ không?",
      faq1_a:
        "Có. Hugo Open Key kế thừa lõi OpenKey mã nguồn mở và nâng cấp toàn diện cho hệ điều hành mới: chạy native Apple Silicon (M1–M4) trên macOS 12–27+, native Windows 11 ARM64 + giao diện Card sắc nét, sửa lỗi Windows Terminal/Notepad, tự chuyển Anh trên Spotlight và đồng bộ gõ tắt Cloud.",
      faq2_q: "Vì sao mở Spotlight / Raycast tự chuyển Tiếng Anh mà cửa sổ phía sau vẫn giữ Tiếng Việt?",
      faq2_a:
        "Bộ gõ nhận diện thông minh các thanh tìm kiếm nổi (Spotlight, Siri AI macOS 27+, Raycast, Alfred) để tạm gõ Tiếng Anh (E) giúp tìm kiếm chính xác, hoàn toàn không làm lệch trạng thái Tiếng Việt (V) của app đang mở phía sau. Bạn cũng có thể thêm IDE, Terminal hoặc Game vào danh sách Loại trừ cứng.",
      faq3_q: "Làm sao đồng bộ bảng gõ tắt (Macro) giữa máy Mac và máy Windows?",
      faq3_a:
        "Mở cửa sổ Thiết lập Gõ tắt và bấm Đồng bộ Cloud. Hugo Open Key tự phát hiện thư mục Google Drive, OneDrive, iCloud Drive hoặc Dropbox đang cài trên máy để đồng bộ 2 chiều theo thời gian thực mà không cần tạo tài khoản mới.",
      faq4_q: "Làm sao để không phải cấp lại quyền Trợ năng mỗi lần cập nhật trên macOS?",
      faq4_a:
        "Mở Bảng điều khiển → Hệ thống và bấm nút “Giữ quyền vĩnh viễn khi cập nhật…” (xác nhận Touch ID 1 lần duy nhất). Từ đó về sau, các bản cập nhật cài qua tính năng tự update hoặc install-macos.sh sẽ tự ký khớp chứng chỉ cục bộ để giữ nguyên quyền trọn đời.",
      faq5_q: "Ứng dụng có miễn phí hoàn toàn và không quảng cáo không?",
      faq5_a:
        "Hoàn toàn miễn phí 100%, không quảng cáo, không telemetry, phát hành theo giấy phép GNU GPL v3.0. Mã nguồn tương ứng luôn sẵn sàng cung cấp theo điều khoản GPL-3.0 khi có yêu cầu tại GitHub Issues.",
      bottom_title: "Trải nghiệm Gõ Tiếng Việt Mượt mà & An toàn Ngay Hôm nay",
      bottom_subtitle:
        "Tải bản cài đặt chính thức cho macOS hoặc Windows — miễn phí, chạy offline và đã xác minh SHA-256.",
      footer_copy: "Phát triển bởi Hugo © 2026 • Phát triển dựa trên OpenKey (GNU GPL v3.0)",
      footer_releases: "Các bản phát hành",
      footer_issues: "Báo lỗi & Hỗ trợ",
      lb_prev: "← Trước",
      lb_next: "Tiếp →",
      lb_close: "Đóng (Esc)",
      shots: [
        {
          src: "images/control-panel-typing.png",
          title: "Tab Bộ gõ & Quản lý ứng dụng thông minh",
          desc: "Chọn kiểu gõ Telex, VNI, Simple Telex, bảng mã chuẩn, kiểm tra chính tả, tự chuyển Tiếng Anh trên Spotlight/thanh tìm kiếm và quản lý danh sách loại trừ từng ứng dụng."
        },
        {
          src: "images/control-panel-system.png",
          title: "Tab Hệ thống, Tương thích & Cập nhật",
          desc: "Tuỳ chỉnh khởi động cùng hệ thống, biểu tượng đơn sắc, sửa đúp từ Chromium, hỗ trợ Dvorak/Colemak, kiểm tra bản mới và chuyển ngôn ngữ Tiếng Việt / English tức thì."
        },
        {
          src: "images/macro-editor-cloud-sync.png",
          title: "Thiết lập Gõ tắt & Đồng bộ Cloud thời gian thực",
          desc: "Tạo từ gõ tắt nhiều dòng, tự động đổi chữ hoa (vn/Vn → Việt Nam, VN → VIỆT NAM), nhập/xuất hồ sơ Mac ↔ Windows và đồng bộ tự động qua Cloud Drive."
        },
        {
          src: "images/control-panel-macro.png",
          title: "Tab Gõ tắt & Gõ nhanh phụ âm",
          desc: "Bật gõ tắt ở cả chế độ Tiếng Việt và Tiếng Anh, tuỳ chọn gõ nhanh phụ âm Telex (cc=ch, gg=gi, kk=kh, f→ph, j→gi, w→qu) giúp tăng tốc độ soạn thảo."
        },
        {
          src: "images/control-panel-about.png",
          title: "Tab Giới thiệu & Thông tin chính thức",
          desc: "Hiển thị rõ số phiên bản, liên kết trang chủ chính thức, trang tải bản mới, mục hỗ trợ GitHub Issues và thông tin bản quyền GPL-3.0."
        },
        {
          src: "images/auto-update-check.png",
          title: "Kiểm tra & Cập nhật 1 chạm trong ứng dụng",
          desc: "Kiểm tra phiên bản mới qua HTTPS an toàn ngay trong Bảng điều khiển, đối chiếu SHA-256 và tự động nâng cấp mà vẫn giữ nguyên toàn bộ cài đặt."
        }
      ]
    }
  };

  var currentLang = "en";
  var currentShot = 0;

  function detectInitialLang() {
    try {
      var params = new URLSearchParams(window.location.search);
      var qLang = (params.get("lang") || "").toLowerCase();
      if (qLang === "vi" || qLang === "en") {
        return qLang;
      }
      var saved = (window.localStorage.getItem("hugo_lang") || "").toLowerCase();
      if (saved === "vi" || saved === "en") {
        return saved;
      }
    } catch (_) {
      // Ignore storage/URL access errors
    }
    return "en";
  }

  function applyLang(lang, persist) {
    currentLang = lang === "vi" ? "vi" : "en";
    var dict = I18N[currentLang];

    document.documentElement.lang = currentLang;
    document.title = dict.page_title;
    var metaDesc = document.getElementById("meta-description");
    if (metaDesc) {
      metaDesc.setAttribute("content", dict.meta_desc);
    }

    var nodes = document.querySelectorAll("[data-i18n]");
    for (var i = 0; i < nodes.length; i++) {
      var key = nodes[i].getAttribute("data-i18n");
      if (Object.prototype.hasOwnProperty.call(dict, key)) {
        nodes[i].textContent = dict[key];
      }
    }

    var langBtns = document.querySelectorAll("[data-lang-btn]");
    for (var j = 0; j < langBtns.length; j++) {
      var btnLang = langBtns[j].getAttribute("data-lang-btn");
      var active = btnLang === currentLang;
      langBtns[j].classList.toggle("is-active", active);
      langBtns[j].setAttribute("aria-pressed", active ? "true" : "false");
    }

    renderShot(currentShot);

    if (persist) {
      try {
        window.localStorage.setItem("hugo_lang", currentLang);
        var url = new URL(window.location.href);
        if (currentLang === "vi") {
          url.searchParams.set("lang", "vi");
        } else {
          url.searchParams.delete("lang");
        }
        window.history.replaceState({}, "", url.toString());
      } catch (_) {
        // Ignore storage/history errors
      }
    }
  }

  function renderShot(index) {
    var shots = I18N[currentLang].shots;
    if (!shots || !shots.length) return;
    currentShot = ((index % shots.length) + shots.length) % shots.length;
    var shot = shots[currentShot];

    var img = document.getElementById("gallery-active-img");
    var title = document.getElementById("gallery-active-title");
    var desc = document.getElementById("gallery-active-desc");
    if (img) {
      img.src = shot.src;
      img.alt = shot.title;
    }
    if (title) title.textContent = shot.title;
    if (desc) desc.textContent = shot.desc;

    var tabs = document.querySelectorAll(".gallery-tab");
    for (var i = 0; i < tabs.length; i++) {
      var idx = parseInt(tabs[i].getAttribute("data-shot-index"), 10);
      tabs[i].classList.toggle("is-active", idx === currentShot);
    }

    var thumbs = document.querySelectorAll(".thumb-btn");
    for (var j = 0; j < thumbs.length; j++) {
      var tIdx = parseInt(thumbs[j].getAttribute("data-shot-index"), 10);
      thumbs[j].classList.toggle("is-active", tIdx === currentShot);
    }

    var lbImg = document.getElementById("lightbox-img");
    var lbCap = document.getElementById("lightbox-caption");
    if (lbImg) {
      lbImg.src = shot.src;
      lbImg.alt = shot.title;
    }
    if (lbCap) {
      lbCap.textContent = shot.title + " (" + (currentShot + 1) + "/" + shots.length + ")";
    }
  }

  function openLightbox() {
    var lb = document.getElementById("lightbox");
    if (!lb) return;
    renderShot(currentShot);
    lb.classList.add("is-open");
    document.body.style.overflow = "hidden";
  }

  function closeLightbox() {
    var lb = document.getElementById("lightbox");
    if (!lb) return;
    lb.classList.remove("is-open");
    document.body.style.overflow = "";
  }

  function selectOsTab(os) {
    var target = os === "win" ? "win" : "mac";
    var btns = document.querySelectorAll("[data-os-tab]");
    var panels = document.querySelectorAll("[data-os-panel]");
    for (var i = 0; i < btns.length; i++) {
      btns[i].classList.toggle("is-active", btns[i].getAttribute("data-os-tab") === target);
    }
    for (var j = 0; j < panels.length; j++) {
      panels[j].classList.toggle("is-active", panels[j].getAttribute("data-os-panel") === target);
    }
  }

  function detectVisitorOs() {
    var ua = (navigator.userAgent || "").toLowerCase();
    var platform = (navigator.platform || "").toLowerCase();
    var isWin = ua.indexOf("win") !== -1 || platform.indexOf("win") !== -1;
    var isMac = ua.indexOf("mac") !== -1 || platform.indexOf("mac") !== -1;

    var macBtn = document.getElementById("dl-mac-hero");
    var winBtn = document.getElementById("dl-win-hero");
    if (isWin && macBtn && winBtn) {
      winBtn.classList.add("is-recommended", "btn-primary");
      winBtn.classList.remove("btn-secondary");
      macBtn.classList.remove("is-recommended", "btn-primary");
      macBtn.classList.add("btn-secondary");
      selectOsTab("win");
    } else if (isMac && macBtn) {
      macBtn.classList.add("is-recommended");
      selectOsTab("mac");
    }
  }

  function setupCopyButton() {
    var btn = document.getElementById("copy-cli-btn");
    var codeEl = document.getElementById("mac-cli-cmd");
    if (!btn || !codeEl) return;

    btn.addEventListener("click", function () {
      var text = codeEl.textContent || "";
      var done = function () {
        btn.classList.add("is-copied");
        btn.textContent = I18N[currentLang].copied_btn;
        window.setTimeout(function () {
          btn.classList.remove("is-copied");
          btn.textContent = I18N[currentLang].copy_btn;
        }, 1800);
      };

      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).then(done).catch(function () {
          fallbackCopy(text);
          done();
        });
      } else {
        fallbackCopy(text);
        done();
      }
    });
  }

  function fallbackCopy(text) {
    var ta = document.createElement("textarea");
    ta.value = text;
    ta.setAttribute("readonly", "");
    ta.style.position = "fixed";
    ta.style.opacity = "0";
    document.body.appendChild(ta);
    ta.select();
    try {
      document.execCommand("copy");
    } catch (_) {
      // Ignore copy failure
    }
    document.body.removeChild(ta);
  }

  function isValidSemver(v) {
    return typeof v === "string" && /^[0-9]+\.[0-9]+\.[0-9]+$/.test(v);
  }

  function hydrateRemoteMetadata() {
    if (typeof window.fetch !== "function") return;

    // 1. Fetch latest version.json so download links stay up to date automatically
    window
      .fetch("https://raw.githubusercontent.com/" + REPO_OWNER + "/" + REPO_NAME + "/main/version.json", {
        cache: "no-store"
      })
      .then(function (r) {
        return r.ok ? r.json() : null;
      })
      .then(function (data) {
        if (!data) return;
        var macVer = data.latestVersion && data.latestVersion.versionName;
        var winVer = data.latestWinVersion && data.latestWinVersion.versionName;
        var ver = isValidSemver(macVer) ? macVer : isValidSemver(winVer) ? winVer : DEFAULT_VERSION;

        var verNodes = document.querySelectorAll("[data-version-label]");
        for (var i = 0; i < verNodes.length; i++) {
          verNodes[i].textContent = "v" + ver;
        }

        if (isValidSemver(macVer)) {
          var macFile = "HugoOpenKey-" + macVer + "-macOS-Universal.dmg";
          var macUrl =
            "https://github.com/" + REPO_OWNER + "/" + REPO_NAME + "/releases/latest/download/" + macFile;
          var macHero = document.getElementById("dl-mac-hero");
          var macBot = document.getElementById("dl-mac-bottom");
          var tblMac = document.getElementById("tbl-mac-name");
          if (macHero) macHero.href = macUrl;
          if (macBot) macBot.href = macUrl;
          if (tblMac) tblMac.textContent = macFile;
        }

        if (isValidSemver(winVer)) {
          var winFile = "HugoOpenKey-" + winVer + "-Windows-Setup.exe";
          var winUrl =
            "https://github.com/" + REPO_OWNER + "/" + REPO_NAME + "/releases/latest/download/" + winFile;
          var winHero = document.getElementById("dl-win-hero");
          var winBot = document.getElementById("dl-win-bottom");
          var tblWin = document.getElementById("tbl-win-name");
          if (winHero) winHero.href = winUrl;
          if (winBot) winBot.href = winUrl;
          if (tblWin) tblWin.textContent = winFile;
        }
      })
      .catch(function () {
        // Silent fallback to built-in v3.2.12 defaults
      });

    // 2. Fetch GitHub star count gracefully
    window
      .fetch("https://api.github.com/repos/" + REPO_OWNER + "/" + REPO_NAME)
      .then(function (r) {
        return r.ok ? r.json() : null;
      })
      .then(function (repo) {
        if (!repo || typeof repo.stargazers_count !== "number") return;
        var wrap = document.getElementById("gh-star-wrap");
        var count = document.getElementById("gh-stars");
        if (wrap && count) {
          count.textContent = String(repo.stargazers_count);
          wrap.hidden = false;
        }
      })
      .catch(function () {
        // Ignore rate-limit or offline errors
      });
  }

  function init() {
    var langBtns = document.querySelectorAll("[data-lang-btn]");
    for (var i = 0; i < langBtns.length; i++) {
      langBtns[i].addEventListener("click", function () {
        applyLang(this.getAttribute("data-lang-btn"), true);
      });
    }

    var shotTriggers = document.querySelectorAll("[data-shot-index]");
    for (var j = 0; j < shotTriggers.length; j++) {
      shotTriggers[j].addEventListener("click", function () {
        var idx = parseInt(this.getAttribute("data-shot-index"), 10);
        if (!isNaN(idx)) renderShot(idx);
      });
    }

    var osTabs = document.querySelectorAll("[data-os-tab]");
    for (var k = 0; k < osTabs.length; k++) {
      osTabs[k].addEventListener("click", function () {
        selectOsTab(this.getAttribute("data-os-tab"));
      });
    }

    var openLbBtn = document.getElementById("open-lightbox-btn");
    var closeLbBtn = document.getElementById("lb-close");
    var prevLbBtn = document.getElementById("lb-prev");
    var nextLbBtn = document.getElementById("lb-next");
    var lb = document.getElementById("lightbox");

    if (openLbBtn) openLbBtn.addEventListener("click", openLightbox);
    if (closeLbBtn) closeLbBtn.addEventListener("click", closeLightbox);
    if (prevLbBtn) {
      prevLbBtn.addEventListener("click", function () {
        renderShot(currentShot - 1);
      });
    }
    if (nextLbBtn) {
      nextLbBtn.addEventListener("click", function () {
        renderShot(currentShot + 1);
      });
    }
    if (lb) {
      lb.addEventListener("click", function (e) {
        if (e.target === lb) closeLightbox();
      });
    }

    document.addEventListener("keydown", function (e) {
      var lbEl = document.getElementById("lightbox");
      if (!lbEl || !lbEl.classList.contains("is-open")) return;
      if (e.key === "Escape") closeLightbox();
      else if (e.key === "ArrowLeft") renderShot(currentShot - 1);
      else if (e.key === "ArrowRight") renderShot(currentShot + 1);
    });

    setupCopyButton();
    detectVisitorOs();
    applyLang(detectInitialLang(), false);
    hydrateRemoteMetadata();
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
