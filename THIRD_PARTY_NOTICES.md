# Third-party notices

QGram Desktop is a fork of [Telegram Desktop](https://github.com/telegramdesktop/tdesktop)
and is distributed under the GNU GPL v3.0 or later. See `LICENSE`.

The Linux packages bundle `libselinux.so.1` (SELinux userspace library,
LGPL-2.1) because the build environment links GLib/GIO with SELinux support
and Arch Linux does not ship this library in its official repositories.
Source: https://github.com/SELinuxProject/selinux
