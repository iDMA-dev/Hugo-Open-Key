# Hugo Open Key Changelog

## Version 3.2.12 (2026-12-25) — Digitally Signed In-App Updates
- **Signed Updates on macOS & Windows (`UpdateConfig.h`, `WinUpdateSignature.h`, `OpenKeyManager.m`, `OpenKeyHelper.cpp`)**:
  - Every release now ships `SHA256SUMS.txt.sig`, an ECDSA P-256 / SHA-256 signature. The app verifies it with public keys built into the app before it reads any checksum or downloads an installer.
  - An update with a missing or invalid signature is refused. A network problem is reported separately, with a prompt to try again.
  - Two public keys are built in (primary and backup), so updates can continue if the primary key ever has to be retired.
- **Update Dialog**: removed the "Open GitHub Page" button from the update flow, so an update that fails verification is not followed by a prompt to install by hand.
- **Verify It Yourself (`SECURITY.md`)**: added both public keys and the OpenSSL commands to check a release.
- **Note**: updating from 3.2.11 or earlier to 3.2.12 still relies on the SHA-256 check only. Signature verification applies to updates installed from 3.2.12 onwards.

## Version 3.2.11 (2026-12-24) — Windows Accent-Loss Fix, Keyboard Hook Self-Recovery, Clipboard History Privacy & macOS Typing Fixes
- **Windows Typing Reliability (`OpenKey.cpp`, `WinKeyClassifier.h`, `WinHookRecoveryPolicy.h`)**:
  - Fixed the next word losing its accents after pressing Caps Lock, F1–F24, Menu, volume/media or numpad keys: these keys no longer enter the typing engine as if they were letters.
  - Added automatic keyboard hook recovery after sleep/wake, screen unlock or a stalled app, while keeping the current word intact when the hook is still healthy.
- **Windows Clipboard Privacy (`OpenKey.cpp`, `OpenKeyHelper.cpp`)**:
  - Text pasted through the clipboard by the typing engine is now excluded from Win+V clipboard history and Cloud Clipboard.
- **macOS Typing & Spotlight Fixes (`OpenKey.mm`, `OpenKeyManager.m`)**:
  - Cleared the pending word when the system interrupts the keyboard event tap, kept the V/E shortcut working while Spotlight is open, stopped splitting emoji inside macros, and kept Spotlight detection stable when clicking inside Spotlight or opening it from the menu bar.
- **Engine & Converter Correctness (`Engine.cpp`, `ConvertTool.cpp`)**:
  - Fixed leftover word history after very long runs of symbols and prevented the code-table converter from merging characters outside the legacy two-byte range.
- **Lower Background Resource Use (`OpenKey.mm`, `OpenKeyManager.cpp`, `Macro.cpp`)**:
  - Fixed a slow memory leak of accessibility objects when switching apps on macOS, removed Spotlight probing on ordinary app switches, stopped Cloud macro sync wakeups on Windows when sync is off, and moved Cloud folder discovery to the background.
- **Homepage Links**: the in-app and installer homepage links now open `https://idma-dev.github.io/Hugo-Open-Key/`.

## Version 3.2.10 (2026-12-23) — Low-Spec Performance Optimization, Unified Macro Delivery, Engine/Memory Safety & Cross-Platform Cloud/UIPI Hardening
- **Low-Spec Performance & Zero-Lag Hooks (`OpenKey.mm`, `OpenKeyManager.m`, `AppDelegate.m`, `OpenKey.cpp`, `OpenKeyHelper.cpp`, `SystemTrayHelper.cpp`, `AppDelegate.cpp`)**:
  - Moved macOS Spotlight / Siri AI / Raycast / Alfred probing onto a serialized background queue protected by `_spotlightStateMtx` (100% lock-free on the hot typing path when hidden) with cached multi-monitor top-bar bounds (`NSApplicationDidChangeScreenParametersNotification`).
  - Moved macOS `Secure Input` hidden-suspect inspection off the main thread using main-thread app snapshots and epoch invalidation so UI and typing stay responsive.
  - Eliminated synchronous `8× GetAsyncKeyState` calls per keystroke on Windows using per-side L/R modifier tracking with focus-change resync before modifier edge updates.
  - Gated Windows CJK IME probes by `HKL` primary language first (zero `GetGUIThreadInfo` overhead for Vietnamese/English users) with `150ms` caching and `120ms` toggle grace.
  - Replaced blocking `Sleep(1000)` tray startup loops with `WM_TIMER` retries and asynchronous language-switch UI/Registry persistence.
- **Unified Option (c) Macro Delivery & Double-Code `_syncKey` Parity (`OpenKey.mm`, `OpenKey.cpp`, `Engine.cpp`, `SystemTrayHelper.cpp`)**:
  - Unified synchronous atomic macro emission within safe hook budgets (`128` event-pairs on macOS via `CGEventTapPostEvent`, covering ~1,900–2,000 characters in default 16-unit chunked mode; `256` event-pairs on Windows via single-call `SendInput` or verified non-elevated clipboard) and removed multi-tick async macro queues to prevent lost delimiters, out-of-order characters, or cross-focus leaks.
  - When an ultra-long macro exceeds the synchronous budget without a safe clipboard path, the trigger is preserved untouched, the engine resets once, `_syncKey` stays accurate on `Space`/punctuation (clearing on `Return`/`KeypadEnter`/`Tab`/`Esc`), and the original delimiter passes through cleanly.
  - Fixed `KEY_SPACE` explicitly setting `hExt = 3` when returning `vDoNothing`, capped `_syncKey` as a rolling tail (`<= 1024`), and cleared `_syncKey` before and after English-mode macros so consecutive English macros never emit stale VNI/Compound backspaces.
- **Engine Bounds, Memory Safety & Windows MSVC Compatibility (`Engine.cpp`, `OpenKey.cpp`, `OpenKeyHelper.cpp`, `ModernUI.h`, `win32.h`, `CMakeLists.txt`, `OpenKey.vcxproj`)**:
  - Added bounded run-length typing history (`TypingHistoryEntry`), raw `KeyStates` invalidation guards (`_hasValidKeyStatesForCurrentWord`), `hMacroKey` (`255`) and `_spaceCount` (`100,000`) caps, and immediate buffer wiping across app, caret, mode, and `Secure Input` transitions.
  - Enabled `NOMINMAX` across all Windows targets along with a `Gdiplus` `std::min`/`std::max` compatibility shim in `ModernUI.h` (supporting both Windows 10 SDK `19041` and Windows 11 SDK `22621+`), restored `isAlphaWinKeyCode`/`checkHotKey`, and removed dead async/unused static symbols.
- **Windows Cloud Sync I/O & UIPI Hardening (`Macro.cpp`, `OpenKeyHelper.cpp`, `OpenKey.cpp`, `OpenKeyManager.m`)**:
  - Refused elevated Windows Cloud file mutations (fail-closed) and upgraded temp-file atomic publish to single-handle `GENERIC_WRITE | DELETE | FILE_READ_ATTRIBUTES` `FileRenameInfo` with 128-bit `FileIdInfo` (+ 64-bit fallback) `Win32HandleIdentity` and strict post-close `outPublishedFpVerified` timestamp verification (`FILE_FLAG_OPEN_REPARSE_POINT`).
  - Added fail-closed tri-state Windows foreground elevation caching (`fg == NULL || fgPid == 0` treated as `Unknown`, never touching clipboard on `Unknown`, auto-clearing the 3s UIPI latch once verified), bounded clipboard `GlobalSize` NUL verification, and strict macOS HTTPS redirect host validation with streaming `64 KiB` metadata caps.

## Version 3.2.9 (2026-12-11) — Upgraded Vietnamese Spell Checking, Hard-Excluded App Rules UI, SmartSwitchKey Fixes & macOS Spotlight Auto-English
- **Upgraded Vietnamese Spell Checking (`Engine.cpp`, `Vietnamese.cpp`)**:
  - Disallowed open `ă`/`â` without a closing consonant at word end so English words (`raw`, `law`, `saw`, `paw`, `saas`, `paas`) restore cleanly while valid Vietnamese (`ăn`, `ân`, `câu`, `cây`) remains intact.
  - Enforced required closing codas (`codaRule = 2`) for `iê`, `yê`, `uô`, `ươ`, and `uyê` when ending a word, added initial `ng` + `e/ê/i` spelling checks (preserving `ko`/`kô`), and restricted `-ch`/`-nh` (plus quick-end `-k`/`-h`) codas to follow `a`, `ê` (`e` mid-word), `i`, or `y` (preventing false transforms on `muchs`, `suchs`, `lochs`, `techs`).
- **SmartSwitchKey Reliability, Hard-Excluded Applications & Unified Manage Applications Window (`SmartSwitchKey.h/.cpp`, `AppRulesViewController.h/.mm`, `AppRulesDialog.h/.cpp`, `OpenKey.mm`, `OpenKey.cpp`, `OpenKeyHelper.cpp`, `AppDelegate.m/.cpp`, `MainControlDialog.cpp`, `TrayMenuLayout.h`)**:
  - Fixed `SmartSwitchKey` failing to persist newly visited applications in Vietnamese (`V`) mode when *Remember Character Set* (`vRememberCode`) was disabled; prevented >255-byte key overflow; filtered invalid/legacy placeholders (`UnknownApp`, `UnknownProgram`, `TheHugoOpenKeyProject`, `TheOpenKeyProject`); resolved real UWP/Store `.exe` binaries hosted inside `ApplicationFrameHost.exe` and normalized Windows `.exe` keys to lowercase; and fixed single-modifier detection for temporary `Ctrl` / `Cmd` / `Alt` bypass.
  - Added an independent **Hard Exclusion List (`excludedApps`, `HOKEXCL1`)** that completely bypasses keyboard hooks, macros, and shortcuts (even when SmartSwitch is off), prevents hard-excluded apps from leaking back into `smartSwitchKey`, keeps Hugo Open Key's own dialogs editable, and synchronizes foreground changes cleanly on Windows (`_lastHookFgWnd` across hook and `winEventProcCallback`).
  - Added a synchronized bilingual VI/EN **Manage Applications (`Quản lý ứng dụng…`)** window on both macOS and Windows alongside Menu Bar / System Tray **`Loại trừ ứng dụng đang mở` (`Exclude current application`)** quick toggles.
- **macOS Spotlight / Raycast / Alfred Auto-English (`OpenKey.mm`, `ViewController.m`, `AppDelegate.m`)**:
  - Added `AutoEnglishSpotlight` (enabled by default) to automatically type clean English inside search launchers without altering `vLanguage` or the background app's remembered `SmartSwitchKey` state.
  - Implemented a 2-layer detector (`AXFocusedApplication` `kAXFocusedApplicationAttribute` with a `50ms` `AXUIElementSetMessagingTimeout` EventTap stall guard + `CGWindowListCopyWindowInfo`) supporting macOS 12–26 `Spotlight`, **macOS 27+ unified `Siri AI` (`com.apple.campo`, `layer >= 20`)**, `Raycast`, and `Alfred`, including fast recheck on toggle shortcuts, hardware Search keys (`160`/`177`), and mouse-click dismissal.

## Version 3.2.8 (2026-12-07) — Vietnamese Spell-Checking & Engine Fixes, 1-Click macOS Secure Input Recovery, Seamless Windows Update & Hardened Admin Staging
- **Windows Seamless Update & Uninstall Closing + DLL & Admin Staging Hardening (`HugoOpenKeySetup.iss`, `WinAdminStagingSecurity.h`, `OpenKeyHelper.cpp`, `OpenKeyManager.cpp`, `OpenKey.vcxproj`, `main.cpp`)**:
  - Removed `AppMutex` pre-blocking and added unified `CloseRunningHugoOpenKey(IsSilent)` inside both `InitializeSetup()` and `InitializeUninstall()` so `HugoOpenKey-<ver>-Windows-Setup.exe` gracefully signals `WM_CLOSE` via `HugoOpenKeyTrayHelper` before file replacement — eliminating *"Setup has detected that Hugo Open Key is currently running"* dialogs while keeping silent updates fail-closed if an elevated instance cannot close; added `runasoriginaluser` to `[Run]` and ignored `WM_ENDSESSION(FALSE)`.
  - Replaced legacy nullable DACL calls with strict `WinAdminStagingSecurity.h` verification across `%ProgramData%\HugoOpenKey` and `Updates` (no NULL DACL, ancestor & handle reparse-point/junction blocking, `SYSTEM`/`Administrators` ownership enforcement, `SE_DACL_PROTECTED` kernel readback, pre-launch handle verification across `computeHandleSha256Hex()` -> `CreateProcessW`/`ShellExecuteExW`, and standard-user write denial `ERROR_ACCESS_DENIED`).
  - Enabled `/DEPENDENTLOADFLAG:0x800` across all Windows build targets (`x86`, `x64`, `ARM64`), `SetDefaultDllDirectories(LOAD_LIBRARY_SEARCH_SYSTEM32)` at startup, strict `isSafeMacroCloudSyncPath()` validation blocking system folders and NTFS junctions/symlinks while preserving Cloud Files placeholders, dynamic `GetModuleFileNameW`, and clean `beginShutdown()` teardown.
- **macOS `Secure Input` ChromeUX, EventTap Optimization & Accessibility Handoff Continuity (`AppDelegate.m`, `OpenKeyManager.m`, `OpenKey.mm`, `MJAccessibilityUtils.m`, `scripts/install-macos.sh`)**:
  - Reduced false `V !` alerts in Chromium/Chrome password fields (`2.5s` transient debounce + cross-app guidance + *"Chuyển tới ứng dụng đó"* focus button), optimized `TISCopyCurrentKeyboardInputSource` caching and Spotlight cache invalidation (`Escape`/`Return`/`Enter`/`Cmd+Space`), and ensured macOS/Windows Cloud Sync workers cleanly restart after Sleep/Wake.
  - Added `relaunching_ax_handoff` continuity tracking across `AppDelegate.m` (`dmgUpgradeShellScript`) and `scripts/install-macos.sh` to avoid false *"thoát sớm"* rollbacks during Accessibility reset restarts (`PID A -> /usr/bin/open -n -> PID B`), clearly distinguished live processes without `ready-state` from early exits, kept strict dual `status=active` confirmation before deleting `.HugoOpenKey.backup.app`, and stripped test-only environment hooks from production macOS binaries (`HUGO_ENABLE_TEST_HOOKS`).
- **C++ Engine Bounds & Memory Safety (`Engine.cpp`, `ConvertTool.cpp`, `SmartSwitchKey.cpp`, `OpenKey.cpp`, `AppDelegate.cpp`)**:
  - Added strict bounds checks across `getCharacterCode()`, `insertMark()` (fixing edge cases such as `"dqunj"` while preserving `"gí"`), `checkQuickConsonant()`, `vKeyHandleEvent()`, `findKeyCode()`, `convertUtil()`, `initSmartSwitchKey()`, Windows Registry enum clamping, modifier mask resynchronization, and `handleMacro()` byte wraparound prevention.
- **Vietnamese Spell-Checking, Engine & Cross-Platform Parity (`Engine.cpp`, `Vietnamese.cpp`, `AppDelegate.m`, `OpenKey.mm`, `OpenKey.cpp`, `MainControlDialog.cpp`, `MyTextField.m`)**:
  - Tightened closed-syllable vowel rules (`-c/-p/-t/-ch/-k`), fixed `_vowelCombine` length matching and `q/gh/ngh/c/g` consonant rules, restored `đ` in `checkRestoreIfWrongSpelling()`, isolated `Ctrl` temporary spell-check bypass from UI state, fixed 5 `handleModernMark()` edge cases, separated `vFreeMark` from `thuơn → thươn`, fixed `vQuickTelex`, `vQuickStartConsonant` (`w → qu`), and `vUpperCaseFirstChar` (`?`/`!`, `capsStatus == 1`), enabled `vRestoreIfWrongSpelling = 1` by default on macOS, separated `vRememberCode` from `vUseSmartSwitchKey`, added Edge to Chromium list, fixed clipboard HTML conversion and Windows `hasDesktopShortcut()` hook-path I/O.
- **macOS 1-Click `Secure Input` Recovery, Hidden Suspect Detection, Manual DMG UX & Relaunch Race Hardening (`AppDelegate.h`, `AppDelegate.m`, `Localization.h`, `scripts/generate-dmg-background.swift`)**:
  - Classified 6 `Secure Event Input` blocker categories (`LoginWindow`, `BackgroundHelper`, `Chromium`, `Orphaned`, `RegularApp`, `Unknown`), resolved parent host app names (`ZaloCap → Zalo`), added 1-click **`🔒 Lock Screen Now`** (`SACLockScreenImmediate`) and safe helper termination (`ownerUid == getuid()`, exact `proc_pidpath`, protected-process guard), added automatic hidden-suspect detection behind `loginwindow` (`Bitwarden`, `1Password`, `KeePassXC`, `Enpass`, `LastPass`, `Dashlane`, `Proton Pass`, `NordPass`, `RoboForm`, `Keeper`, `Terminal`/`iTerm2` with Secure Keyboard Entry, `Zalo`) with 1-click quit/switch buttons, added **`Quit to Install from DMG`** button + DMG background hint to avoid Finder *"in use"* errors, and hardened `applicationDidFinishLaunching:` duplicate-instance checks against `isTerminated`/`SZOMB` upgrade relaunch races.

## Version 3.2.7 (2026-12-02) — Real-Time Mac ↔ Windows Cloud Macro Sync, macOS Secure Input Clean Recovery & Hardened In-App Update
- **Real-Time Mac ↔ Windows Cloud Macro Sync via Google Drive / OneDrive / iCloud / Dropbox (`MacroCloudSync.h`, `Macro.cpp`, `OpenKey.mm`, `OpenKeyManager.cpp`, `MacroViewController.mm`, `MacroDialog.cpp`)**:
  - Added zero-OAuth, AV-clean two-way real-time macro synchronization using local Cloud Drive folders (`HugoOpenKey/HugoOpenKey-Macros.json`), while keeping an offline cache in `NSUserDefaults` / Windows Registry (`macroSyncMeta`).
  - Serialized background worker with atomic writes, exclusive first-create guards (never overwriting pre-existing remote profiles), deletion tombstones (deleted macros stay deleted after offline → online reconnect), safe conflict copy discovery & paged review (*Merge & Delete*, *Merge & Keep*, *Skip* tracked by full version signature `mtime + ctime + fileId + size + SHA-256`), and distinct bilingual error messages on macro Add/Delete failures.
- **macOS `Secure Input` Clean Session Recovery (`OpenKey.mm`, `OpenKeyManager.m`, `AppDelegate.m`)**:
  - Preserves 100% of macOS native `Secure Input` protection while pausing key/mouse processing during password entry and wiping conversion buffers (`RequestNewSession()`, `vKeyFree()`, `_syncKey`, `_lastFlag`, `_hasJustUsedHotKey`, `_newCharString`) on both entry and exit (via callback check + lightweight `80ms` observer), fixing stale-buffer accent corruption (e.g. typing `"sao"` after leaving a password field) on Safari and Chrome.
- **Hardened macOS Update & Accessibility Protection (`AppDelegate.m`, `OpenKeyManager.m`, `MJAccessibilityUtils.m`)**:
  - Removed app-replacement from manually mounted DMG volumes (`receiveVolumeMountNote:` now strictly guides the user to **In-App Update — Check for Updates…** without staging, stripping quarantine, re-signing, or stopping the running app).
  - Enforced strict read-only unshadowed DMG verification (`writeable == NO`, `shadow-path == nil`) + constant-time `SHA-256` verification in the In-App Update gate before staging/swapping with automatic rollback on startup failure, and blocked accidental `tccutil reset` when launched from `/Volumes/` or `/AppTranslocation/`.

## Version 3.2.6 (2026-11-30) — 1-Click SHA-256 Verified In-App Auto-Update (macOS & Windows)
- **macOS 1-Click Auto-Download, SHA-256 Verification & Permission-Preserving Upgrade (`OpenKeyManager.m`, `AppDelegate.m`)**:
  - Replaced browser-only update redirection with 1-click **`Tải & Cài đặt ngay` (`Download & Install Now`)** featuring a live AppKit progress panel (`%`, `MB`, and `Cancel` button).
  - Downloads `SHA256SUMS.txt` and `HugoOpenKey-<ver>-macOS-Universal.dmg` directly over `NSURLSession` HTTPS (TLS 1.2+), verifies cryptographic **SHA-256** (`CommonCrypto` `CC_SHA256`) in constant time before mounting, strips browser quarantine flags, mounts silently (`-nobrowse -readonly`), re-signs automatically with the user's `"Hugo Open Key Code Signing"` Keychain certificate (keeping Accessibility permission intact), swaps atomically with `.HugoOpenKey.backup.app` rollback safety, and relaunches automatically.
- **Windows AV-Clean 1-Click Auto-Download, `BCrypt` SHA-256 Verification & Language-Preserving Upgrade (`OpenKeyHelper.cpp`, `OpenKeyManager.cpp`, `UpdateConfig.h`)**:
  - Added a modern DPI-aware **Update & Live Progress Card Window** (`HugoOpenKeyModernUpdateWnd`) with smooth rounded GDI+ progress bar, bilingual `Tiếng Việt` / `English` prompts, and optional `Mở trang GitHub` fallback.
  - Streams `HugoOpenKey-<ver>-Windows-Setup.exe.part` over native **`WinHTTP` HTTPS (TLS 1.2 / TLS 1.3)** directly into the user's official `Downloads` folder (zero `urlmon.dll` and zero `%TEMP%` `.exe` drops), verifies on-disk **SHA-256 via Windows CNG (`BCrypt`)** against `SHA256SUMS.txt` before renaming `.part` → `.exe`, and launches the installer with `/SILENT /CLOSEAPPLICATIONS /LANG=vietnamese|english` (preserving the user's selected interface language and upgrading cleanly via Windows Restart Manager).

## Version 3.2.5 (2026-11-30) — Bilingual VI/EN Live UI, Zero-Lag macOS Accessibility & Persistent Keychain Signing, Unified Tray Menus & Macro Profile v1
- **Full Bilingual Vietnamese / English UI with Instant Live-Reload (`Localization.h`, `AppDelegate.m`, `MainControlDialog.cpp`, `HugoOpenKeySetup.iss`)**:
  - Added complete cross-platform bilingual localization (`Tiếng Việt` default + `English`) across **Bảng điều khiển / Control Panel**, **Thiết lập Gõ tắt / Macro Settings**, **Công cụ chuyển mã / Code Converter**, **Menu Bar / System Tray**, and alerts/tooltips with instant live-reload (no restart required).
  - Added 3 fast-access language entry points for international and bilingual users: **1-click `🌐 Ngôn ngữ / Language  ▸` (`Tiếng Việt` / `English`)** submenu right on the macOS Menu Bar & Windows System Tray, a persistent **`🌐 [ Tiếng Việt | English ]`** pill toggle on the Control Panel Footer across all 4 tabs, and a bilingual language selector dialog (`Tiếng Việt` / `English`) in `HugoOpenKey-3.2.5-Windows-Setup.exe` (`HKCU\SOFTWARE\HugoOpenKey\vUiLanguage`).
  - Clarified the Control Panel Header input-mode switch as **`[ Gõ Việt (V) | Gõ Anh (E) ]`** (`[ Vietnamese (V) | English (E) ]` in English UI) so typing mode is never confused with interface language.
- **Zero-Lag macOS Accessibility Grant & Automatic Keychain Update Signing (`OpenKeyManager.m`, `ViewController.m`, `AppDelegate.m`)**:
  - Switched mouse-click session reset tap to passive `kCGEventTapOptionListenOnly` (removing `MouseDragged` interception), moved `SMAppService` Launch-at-Login IPC off the main UI thread, and cached `SecStaticCode` ad-hoc status — eliminating the brief macOS WindowServer pause when toggling Accessibility ON.
  - Added automatic `tryAutoResignWithExistingCertificateIfNeeded` on launch so users who activated **`🔐 Giữ quyền vĩnh viễn khi cập nhật...`** once keep their macOS Accessibility permission seamlessly across `.dmg` drag-and-drop, in-app auto-updates, and CLI upgrades.
- **Synchronized 1-to-1 macOS & Windows Tray Menus & Windows Switch-Key Polish (`AppDelegate.m`, `SystemTrayHelper.cpp`, `TrayMenuLayout.h`, `ModernUI.h`)**:
  - Unified all menu items, ordering, and quick-toggle switches (`Bật Tiếng Việt`, `Kiểu gõ`, `Bảng mã`, `Gõ tắt…`, `Công cụ chuyển mã…`, `Chuyển mã nhanh`, `Bảng điều khiển…`, `Giới thiệu`, `Bật kiểm tra chính tả`, `Bật loại trừ ứng dụng thông minh`, `Bật gõ tắt`, `🌐 Ngôn ngữ / Language`, `Thoát`) between macOS and Windows.
  - Fixed Windows default switch-key `Alt + Z` encoding (`0x5A00025A` with automatic migration of legacy `0x06` tofu box) and enabled `DT_NOPREFIX` across ModernUI controls so `&` labels render cleanly without underlined mnemonics.
- **Smart-Case Macro Matching (`vn / Vn / VN`) & Shift/Caps Lock Hardening (`Macro.cpp`, `Engine.cpp`, `OpenKey.mm`, `OpenKey.cpp`)**:
  - Updated `findMacro` with $O(\log N)$ Unicode-normalized case-insensitive lookup (`macroLowerIndex`) across ASCII, all Vietnamese accented vowels, and `đ/Đ` (`U+0111/U+0110`) so a single macro entry works identically whether saved as `vn`, `Vn`, or `VN`: typing `vn` preserves stored casing (`Việt Nam`), `Vn` uppercases only the first letter while preserving remaining characters (`Việt Nam` / `Xin chào Việt Nam`), and `VN` uppercases all letters (`VIỆT NAM`).
  - Preserved exact-match priority and stored casing when legacy profiles contain multiple triggers differing only by case with distinct contents, with deterministic fallback when non-exact variants are typed and strict exact matching when `vAutoCapsMacro` is off.
  - Restricted Caps Lock (`kCGEventFlagMaskAlphaShift` on macOS, `MASK_CAPITAL` on Windows) strictly to alphabetic keys (`A–Z`) while keeping Shift-XOR-CapsLock behavior on Windows letters in both Vietnamese and English modes, added punctuation/Enter macro expansion in English mode (`vEnglishMode`), and standardized the `vn / Vn → Việt Nam, VN → VIỆT NAM` option label with live sync across *Bảng điều khiển* and *Thiết lập Gõ tắt*.
- **Cross-Platform Versioned Macro Profile v1 (`Macro.h`, `Macro.cpp`, `MacroViewController.mm`, `MacroDialog.cpp`)**:
  - Added versioned JSON Macro Profile v1 (`schema: "com.hugo.openkey.macro-profile"`, `schemaVersion: 1`) for seamless Mac ↔ Windows sharing of macro entries and macro behavior options (`useMacro`, `useMacroInEnglishMode`, `autoCapsMacro`), with built-in canonical Unicode NFC normalization (resolving macOS NFD / OpenKey Compound / Windows CRLF & BOM differences) while preserving full backward compatibility with legacy UniKey/OpenKey `.txt` files.
  - Added pre-import dry-run validation, 3 explicit duplicate-handling modes (*Keep existing*, *Overwrite duplicates*, *Replace all*), atomic rejection of malformed/truncated/out-of-bounds files without touching active macros, and persistent 1-click **`Hoàn tác nhập`** snapshot recovery on both macOS and Windows.
  - Hardened legacy `.txt` export (`exportMacroLegacyTxtFile`) to validate round-trip representability before writing (guiding multi-line / `;`-prefixed / colon-ambiguous macros to `.json` while preserving target files on error), unified the exact `4 MiB` (`4,194,304` serialized post-escape bytes) limit across JSON export and import, fixed multi-line `\n` -> `VK_RETURN` macro expansion on Windows, and strictly decoded binary backup snapshots into a temporary map before mutating active macros or options.
- **macOS Upgrade Backup Retention, SemVer 2.0 Pre-Release Upgrade & 3-Asset SHA-256 Release Gate (`AppDelegate.m`, `UpdateConfig.h`, `scripts/publish-public-release.sh`)**:
  - Separated startup readiness states (`active`, `waiting_permission`, `init_failed`, `relaunching_ax`) so `.HugoOpenKey.backup.app` is removed **only after** the exact target PID, canonical bundle path, and version have initialized `CGEventTap` (`status=active`), preserving `--rollback` and Menu Bar `↩️ Khôi phục phiên bản cũ...` whenever needed.
  - Added SemVer 2.0 pre-release ordering (`X.Y.Z-test.N < X.Y.Z`) in `HugoUpdate::isRemoteVersionNewer` and enforced cryptographic SHA-256 verification across all 3 release assets (`macOS-Universal.dmg`, `Windows-Setup.exe`, and `SHA256SUMS.txt`) before updating `version.json`.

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
