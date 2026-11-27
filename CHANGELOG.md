# Hugo Open Key Changelog

## Version 3.2.4 (2026-11-27) — Modern Windows Card UI (macOS Parity), Single-Window UX & P0 Reliability Hardening
- **Redesigned Modern Windows UI Matching macOS (`ModernUI.h`, `MainControlDialog.cpp`, `MacroDialog.cpp`, `ConvertToolDialog.cpp`)**:
  - Rebuilt all 3 Windows dialogs (*Bảng điều khiển*, *Thiết lập Gõ tắt*, *Công cụ chuyển mã*) using a lightweight native C++ Win32 + GDI+ + UxTheme + DWM Card & Segmented Pill design matching macOS 1-to-1: `#F3F4F6` backdrop with Windows 11 rounded corners, `#FFFFFF` rounded cards (`10px`), live Vietnamese/English header badge + `[ Tiếng Việt | Tiếng Anh ]` pill toggle, centered 4-tab segmented bar (`[ Bộ gõ | Gõ tắt & Gõ nhanh | Hệ thống | Giới thiệu ]`), `Segoe UI` uppercase section headers, resizable Explorer-themed macro table, `PerMonitorV2` live DPI scaling (`WM_DPICHANGED`), and `vFreeMark` free-tone placement parity.
- **Unified Single-Window UX & Consistent Credits (macOS & Windows)**:
  - Fixed unexpected multi-window popups on launch/install (`vShowOnStartUp = 0` default, `--startup` / `--postinstall` flags on Windows, clean permission handoff on macOS) and routed tray/menu-bar *Giới thiệu* directly into the unified **Giới thiệu** tab of **Bảng điều khiển**.
- **Engine, Structural JSON Parser & CTest Suite (`P0.1` & `P0.2` — `tests/engine_tests.cpp`, `UpdateConfig.h`, `ConvertTool.cpp`)**:
  - Replaced `<cassert>` with always-active `HUGO_CHECK` / `HUGO_CHECK_EQ` (**390 checks** across Debug & Release on Linux, macOS, and Windows), fixed `ConvertTool.cpp` trailing NUL byte and uppercase preservation bugs, and implemented a strict RFC 8259 recursive-descent JSON parser with bounded `0..9999` semver validation.
- **Transactional macOS Upgrade, Off-UI Async Update & Atomic Public Release (`P0.2`–`P0.4`)**:
  - Replaced `pgrep -x` checks on macOS (`AppDelegate.m`, `scripts/install-macos.sh`) with canonical `realpath` bundle + version readiness verification (`ready-state.txt`), mandatory `SHA256SUMS.txt` verification on network installs, bundle integrity verification before Keychain re-signing, and automatic backup restoration + relaunch on failure.
  - Moved Windows WinHTTP update checks off the UI/hook thread (`OpenKeyManager.cpp`), enforced mandatory native `ARM64`, `x64`, and `x86` PE headers in CI, and updated `scripts/publish-public-release.sh` to upload and verify all 3 release assets before updating `version.json`.

## Version 3.2.3 (2026-11-27) — SHA-256 Verified In-App Auto-Update, Windows DPI Font Fix & macOS DMG Auto-Replace
- **Windows Dialog Overlap Fix (`AboutDialog.cpp`, `MainControlDialog.cpp`, `OpenKey.rc`)**:
  - Replaced raw pixel `CreateFont(48, ...)` with DPI-scaled `CreateFontW(-MulDiv(18, dpiY, 72), ...)` (`Segoe UI Semibold`) and increased vertical spacing in `IDD_ABOUTBOX` and `IDD_DIALOG_TAB_INFO`, fixing clipped descenders (`g`, `p`, `y`) in `"Hugo Open Key"`.
- **SHA-256 Verified In-App Auto-Update & Startup Check (Windows & macOS)**:
  - Enabled asynchronous startup update check by default on both Windows and macOS.
  - Clicking `"Kiểm tra bản mới..."` now checks live `version.json` first (`no-cache`) and, when a newer version is available, offers 1-click **"Tải & Cài đặt ngay"** — downloading the official installer + `SHA256SUMS.txt` over HTTPS, verifying cryptographic SHA-256 (`BCrypt` on Windows / `CommonCrypto` on macOS), installing silently/cleanly, and restarting automatically.
- **macOS Smart DMG Drag-and-Drop Watcher (`NSWorkspaceDidMountNotification`)**:
  - When `HugoOpenKey` is running and the user opens a `Hugo Open Key` `.dmg`, the running instance automatically steps out of the way so Finder Drag-and-Drop to `Applications` never shows *"is open / đang sử dụng"*, then strips quarantine, ejects the `.dmg`, and launches the newly copied app automatically.

## Version 3.2.2 (2026-11-27) — Redesigned Visual macOS DMG Installer & Gatekeeper Guide
- **macOS Graphical 2-Icon DMG Installer (`create-styled-dmg.sh` + `generate-dmg-background.swift`)**:
  - Replaced plain Finder folder DMG (and removed loose `HUONG_DAN_CAI_DAT.txt` file) with a custom Retina HiDPI (`@1x` + `@2x`) graphical installer window showing **only 2 locked icons**: `HugoOpenKey` on the left ━━━▶ `Applications` on the right.
  - Added an embedded Vietnamese Gatekeeper walkthrough directly on the DMG background so users downloading via Chrome/Safari clearly see **Step 1 (Drag & Drop)** and **Step 2 (Click "Done" — NOT "Move to Trash" — then Privacy & Security → "Open Anyway")**.

## Version 3.2.1 (2026-11-27) — Official Public Release & Update Channel (`iDMA-dev/Hugo-Open-Key`)
- **Separated Private Development Repo & Public Release Channel**:
  - Updated all in-app auto-update checks (`version.json`), release download links, installer metadata (`HugoOpenKeySetup.iss`), and 1-line macOS installer (`scripts/install-macos.sh`) on both macOS and Windows to point to the official public distribution repository: **`https://github.com/iDMA-dev/Hugo-Open-Key`**.
  - Added comprehensive Vietnamese installation & update guide (`HUONG_DAN_CAI_DAT_VA_UPDATE.md`) and automated public release sync script.

## Version 3.2.0 (2026-11-27) — Security Hardening & Antivirus False-Positive Elimination
- **Antivirus False-Positive Elimination (Windows)**:
  - Removed `URLDownloadToFile` (`urlmon.dll`), hidden `WinExec("schtasks /rl highest ...")`, and separate `HugoOpenKeyUpdate.exe` downloader binary; update prompts now open the official GitHub Releases page directly in the user's browser over HTTPS.
  - Replaced `urlmon.dll` version check with in-memory **WinHTTP HTTPS (TLS 1.2 / TLS 1.3)** with strict timeouts and 64 KB response bounds (zero `%TEMP%` files created).
  - Updated `HugoOpenKeySetup.iss` to use Windows Restart Manager (`AppMutex` + `WM_CLOSE`) instead of `taskkill.exe /F` and standard `lzma2` compression with full PE version metadata.
- **Memory Safety & Binary Hardening**:
  - Replaced all unbounded `wsprintf` / `GetCurrentDirectory` calls across Win32 (`AppDelegate.cpp`, `MainControlDialog.cpp`, `AboutDialog.cpp`, `OpenKeyManager.cpp`, `stdafx.h`) with bounds-checked `swprintf_s` and strict semver validation (fixing stack buffer overflow and CWE-426 untrusted search path issues), plus quoted `HKCU\...\Run` startup path (fixing CWE-428).
  - Added volatile RAM scrubbing (`secureZeroMemoryPortable` & `vKeyFree()`) in `Engine.cpp` so `TypingWord`, `KeyStates`, and `_typingStates` are zeroed on session reset, app switch, mouse click, and exit.
  - Enabled `/guard:cf` (Control Flow Guard), `/CETCOMPAT` (Shadow Stack), `/HIGHENTROPYVA`, `/DYNAMICBASE`, and `/NXCOMPAT` across Windows Release builds.
- **Supply Chain Provenance**:
  - Added SLSA build provenance attestation (`actions/attest-build-provenance@v2`), `SHA256SUMS.txt`, optional Authenticode `signtool` CI hook, and `SECURITY.md`.

## Version 3.1.2 (2026-11-27) — Unified Single-File Windows Installer (`Setup.exe`) & Clean 1-File-Per-OS Releases
- **Windows Single-File Installer (`HugoOpenKey-3.1.2-Windows-Setup.exe`)**:
  - Added Inno Setup 6 unified installer (`Sources/OpenKey/win32/HugoOpenKeySetup.iss`) that packages `x64`, `ARM64`, and `x86` builds into **one single `.exe` installer**.
  - Automatically detects Windows CPU architecture (`ARM64` / `x64` / `x86`), installs the matching binary cleanly as `HugoOpenKey.exe`, creates Desktop & Start Menu shortcuts, configures Windows startup, and launches immediately without requiring users to choose among 4 `.exe` files.
  - Updated `OpenKeyUpdate.cpp` to download and run `Windows-Setup.exe` silently on auto-update.
- **Streamlined `Releases/` Packaging**:
  - Standardized releases to **1 file for macOS** (`HugoOpenKey-3.1.2-macOS-Universal.dmg`) and **1 file for Windows** (`HugoOpenKey-3.1.2-Windows-Setup.exe`).

## Version 3.1.1 (2026-11-27) — Auto-Reinsert into macOS System Settings After TCC Reset
- **macOS Accessibility List Registration Fix**:
  - Fixed an issue where running `tccutil reset` from the same running process cleared the row in macOS 27 **Device Control and Data Access / Accessibility** without re-inserting `Hugo Open Key` because `ApplicationServices` caches `AXIsProcessTrustedWithOptions` per process lifetime.
  - Now relaunches a fresh process with `--open-ax-panel` after `tccutil reset` (and after persistent signing), immediately registering `Hugo Open Key` back into the System Settings list.

## Version 3.1.0 (2026-11-27) — Modern Redesigned UI (Zero Overlap on macOS 12–27+ & Windows 10/11)
- **macOS Complete Programmatic AutoLayout UI Redesign**:
  - Replaced legacy 2019 `Main.storyboard` fixed-frame layout (which overlapped on macOS 26/27 Liquid Glass control metrics) with 100% native AppKit AutoLayout (`NSStackView`, rounded `NSBox` cards, `NSSegmentedControl`, Dark/Light adaptive colors) across all 4 windows: **Bảng điều khiển**, **Thiết lập Gõ tắt**, **Công cụ chuyển mã**, and **Giới thiệu**.
  - Added standard macOS `Edit` (`⌘+X/C/V/A/Z`) and `Window` (`⌘+W/M`) menus so clipboard shortcuts work inside all text fields.
  - Removed `ibtool` / `Main.storyboardc` runtime dependency so both Xcode and CommandLineTools-only builds produce the identical full GUI.
- **Windows Dialog Layout Refinement (`OpenKey.rc`)**:
  - Widened `IDD_DIALOG_MAIN` (`326×266`) and aligned 2-column spacing in `IDD_DIALOG_TAB_GENERAL`, `IDD_DIALOG_TAB_MACRO`, `IDD_DIALOG_TAB_SYSTEM`, and `IDD_ABOUTBOX` to eliminate text clipping and overlapping labels.

## Version 3.0.2 (2026-11-27) — 1-Click Accessibility Repair & Persistent Update Signing
- **1-Click Accessibility Auto-Repair (Cách 1)**:
  - Menu bar icon (`V !`) and top menu item now clearly warn whenever Accessibility (`kTCCServiceAccessibility`) is missing or invalidated after an update instead of silently showing a normal `V` icon.
  - Added 1-click **"Làm mới & Mở Cài đặt (1 chạm)"** directly inside the app (`MJAccessibilityResetAndOpenPanel`), automatically clearing stale TCC entries (`tccutil reset`) and opening System Settings -> Accessibility so toggling ON works immediately without Terminal or manual `-` / `+` removal.
- **Persistent Code Signing Across Updates (Cách 2a)**:
  - Added in-app **"🔐 Giữ quyền vĩnh viễn khi cập nhật..."** and `scripts/setup-macos-signing.sh` to create & trust a persistent `"Hugo Open Key Code Signing"` certificate in Keychain (1-time Touch ID confirmation).
  - Automatic update preservation: `scripts/build-macos.sh`, `scripts/install-macos.sh`, and `HugoOpenKey.app` startup (`applicationDidFinishLaunching:`) automatically detect `"Hugo Open Key Code Signing"` in Keychain and re-sign new versions on first launch so Accessibility permissions persist permanently across future updates (`3.0.3`, `3.1.0`, `4.0.0`...).

## Version 3.0.1 (2026-11-27) — macOS Secure Event Input Detector & Auto-Recovery
- **macOS Secure Input Detector**:
  - Automatically detects `IsSecureEventInputEnabled()` across the system and reads `kCGSSessionSecureInputPID` from `IOKit` (`IOConsoleUsers`) to identify either the active locking app or an orphaned `WindowServer` PID.
  - Displays a **`V !`** indicator directly on the macOS menu bar icon whenever Secure Input is blocking system-wide keyboard events, plus a clickable warning banner in the menu explaining how to unlock it (`⌃ + ⌘ + Q` Lock Screen & unlock, or quitting the locking app).
  - Automatically re-enables the `CGEventTap` (`[OpenKeyManager ensureEventTapEnabled]`) and resets the typing session as soon as macOS Secure Input clears.
- **Local Build Script**:
  - Updated `scripts/build-macos.sh` to preserve `Main.storyboardc` when building in CommandLineTools-only environments.

## Version 3.0.0 (2026-11-27) — Hugo Open Key Fork & Modernization
- **Rebrand & Repository Migration**: Forked from `tuyenvm/OpenKey` to `tongdaitructuyen/OpenKeyHugo` as **Hugo Open Key**.
- **Core Engine (C++17)**:
  - Replaced deprecated `<codecvt>` / `std::wstring_convert` with a thread-safe, exception-free UTF-8 ↔ UTF-16 converter.
  - Added bounds checks in `initMacroMap` and `initSmartSwitchKey` binary deserializers.
  - Added `CMakeLists.txt` and `tests/engine_tests.cpp` with CTest integration.
- **macOS (12.0 → 27+ Universal arm64 + x86_64)**:
  - Fixed `CFRelease(langRef)` crash and `TISInputSourceRef` leak in `OpenKeyCallback`.
  - Added automatic `CGEventTap` recovery on `kCGEventTapDisabledByTimeout` and `kCGEventTapDisabledByUserInput`.
  - Updated startup registration to `SMAppService.mainAppService` on macOS 13+.
  - Improved Accessibility permission flow with direct System Settings deep link and polling timer instead of exiting immediately.
  - Fixed `loadDefaultConfig` bugs (`SwitchKeyStatus` and `SendKeyStepByStep`).
  - Added build script `scripts/build-macos.sh` supporting both full Xcode and CommandLineTools-only environments.
- **Windows (Windows 10 & Windows 11 x64 / x86 / ARM64)**:
  - Added native `ARM64` build configuration and Per-Monitor V2 DPI manifest (`DeclareDPIAware.manifest`).
  - Switched process detection to `PROCESS_QUERY_LIMITED_INFORMATION` + `QueryFullProcessImageNameW` for WinUI 3 / UWP compatibility.
  - Prevented `0x202F` injection in modern Windows 11 apps (`WindowsTerminal.exe`, `Notepad.exe`, `SearchHost.exe`, `pwsh.exe`).
  - Guarded IME check with `SendMessageTimeoutW` (`SMTO_ABORTIFHUNG`) to avoid low-level hook stalls.
  - Replaced `GetTempPath2` with `GetTempPathW` and fixed clipboard lifecycle in `quickConvert`.
- **CI/CD**:
  - Added `.github/workflows/build-and-release.yml` for automated Linux tests, macOS Universal DMG/ZIP, Windows x64/x86/ARM64 ZIP, and tag-based GitHub Releases.

---
*(Below is the upstream OpenKey changelog history)*

# OpenKey Change Log

##### Version 1.2 RC5: (26/08/2019)
- Sửa lỗi không gõ được chữ "quởn".
- Không kiểm tra chính tả khi sử dụng dấu "[ ] { }".
