# Changelog

## 2.0.1

### Fixed
- Show signup recovery codes once before importing the native MTProto ticket.
- Update native client version metadata and Linux download artifacts to 2.0.1.

## 2.0.0

### Added
- Native C++/Qt desktop client forked from `telegramdesktop/tdesktop` 7.5.3 (`2ace1e894515be4cf8c9e9c69347346404effe42`).
- Native QGram login screen (`intro/intro_qgram.cpp`) using `https://qgram.fun/api/qgram/auth/email/*` and `auth.importWebTokenAuthorization`.
- Direct MTProto 2.0 connection to QGram DC 2 (`178.236.248.60:5222`) with QGram RSA public key.
- `qgram://` deep-link registration and handling without conflicting with official Telegram Desktop (`tg://`).
- Isolated application data storage (`QGramDesktop`), unique Windows `AppId` GUID, `QGram.QGramDesktop` AppUserModelId, and multi-resolution QGram `.ico` icon.
- Reproducible Linux build & packaging (`AppImage`, `tar.gz`, Arch Linux `pkg.tar.zst`) with conditional `compat/libselinux.so.1` fallback.
- GitHub Actions MSVC workflow (`.github/workflows/windows-native.yml`) with dependency caching, smoke test, portable ZIP, and Inno Setup installer (`QGram-Desktop-2.0.0-windows-x64-setup.exe`).
