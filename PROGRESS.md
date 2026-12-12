# QGram Desktop 2.0.0 — Progress

## Completed
- Audited `/opt/qgram/native-client`, `/opt/tdesktop-qgram` (upstream `telegramdesktop/tdesktop` 7.5.3, commit `2ace1e894515be4cf8c9e9c69347346404effe42`), and `/opt/qgram/native-pkg`.
- Verified auth contract alignment across `/opt/qgram/platform/app/auth.py`, `ImportWebTokenAuthorizationHandler.cs`, and `Telegram/SourceFiles/intro/intro_qgram.cpp` (`email/send-code`, `email/verify-code`, `email/sign-up`, `auth.importWebTokenAuthorization`).
- Fixed `PeerType` mismatch (`2` -> `3` for `PeerType.User`) in `/opt/qgram/platform/app/auth.py` and existing `eventflow-usernamereadmodel` records, and rebuilt/restarted `qgram-platform`.
- Verified `qgram-desktop-2.0.0-1-x86_64.pkg.tar.zst` installation, `ldd` dependencies, and clean uninstallation inside `archlinux:latest` Docker container.
- Executed E2E native Linux tests under Xvfb:
  - Registration & login (`email/send-code` -> `email/verify-code` -> `email/sign-up` -> `auth.importWebTokenAuthorization`).
  - MTProto connection to `178.236.248.60:5222` (Layer 237, `Desktop[237]`) and session persistence across restart.
  - Non-root execution (`nobody`) without `libselinux.so.1` version warnings.
  - `qgram://resolve?domain=misapofi821` deep link + `SendMessageHandler` & `ReadHistoryHandler` to `User 2000003`.
- Rebuilt Linux native binary incrementally (`cmake --build out --config Release -j 2`) and repackaged `AppImage`, `tar.gz`, `pkg.tar.zst`, and `SHA256SUMS.txt`.
- Updated `0001-qgram-native.patch` (verified `git apply --check` on clean `2ace1e89` worktree):
  - Multi-size QGram `Telegram/Resources/art/icon256.ico` and `Telegram/Resources/winrc/Telegram.rc` metadata (`QGram Desktop 2.0.0.0`).
  - Unique `AppId` GUID (`{8F4B9A21-3C7D-4E8A-9B12-6D5E4F3A2B10}`) and `AppUserModelIdBase` (`QGram.QGramDesktop`) to avoid conflicts with official Telegram Desktop.
  - `qgram://` URI scheme registration and normalization in `application.cpp`, `ui_integration.cpp`, `click_handler_types.cpp`.
  - Updated `Telegram/build/setup.iss` for QGram Desktop Inno Setup installer.
- Updated `scripts/package-linux.sh` to place `libselinux.so.1` in `compat/` and load it only when system `libselinux.so.1` is missing.
- Updated `.github/workflows/windows-native.yml` with `actions/cache@v4` for `../Libraries`, Windows smoke test, and Inno Setup installer (`QGram-Desktop-2.0.0-windows-x64-setup.exe`).
- Added `CHANGELOG.md` and updated `README.md` with Windows & Arch Linux installation instructions.

## Current CI / Build Status
- GitHub Actions workflow `windows-native.yml` (ID `451171914`):
  - Run `48989212143` (job `150679626161`): `in_progress` (step 9: `Prepare third-party libraries`, running since `2026-12-12T15:04:56Z`).
- GitHub Release `v2.0.0` (ID `479525524`): has Linux artifacts (`AppImage`, `tar.gz`, `pkg.tar.zst`, `SHA256SUMS.txt`).

## Next Steps
1. Wait for run `48989212143` to finish (or inspect if it fails), then commit & push the updated patch, `package-linux.sh`, and `windows-native.yml` to `main` and trigger a Windows build with caching + installer + QGram icon/AppId/`qgram://`.
2. Re-package Linux artifacts with the updated `libselinux.so.1` compat launcher (and incremental Ninja rebuild if needed for `qgram://` + `AppId` changes).
3. Test two-client MTProto messaging & WebK synchronization, 2FA/TOTP, logout, media/files, and profile settings.
4. Download Windows artifacts from GitHub Actions, verify checksums, upload to GitHub Release, update `SHA256SUMS.txt`, `README.md`, `CHANGELOG.md`.
