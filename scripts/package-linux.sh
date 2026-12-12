#!/usr/bin/env bash
# Package the built native binary as tar.gz, Arch pacman package and AppImage.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${VERSION:-2.0.0}"
BIN="${1:-${BIN:-$ROOT/build/tdesktop/out/Release/Telegram}}"
OUT="$ROOT/dist/native"
APPDIR_NAME="QGram-Desktop-${VERSION}-linux-x86_64"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

if [ ! -x "$BIN" ]; then
  echo "native binary not found: $BIN" >&2
  echo "run scripts/build-linux.sh first or pass the path" >&2
  exit 1
fi

for tool in strip bsdtar zstd; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "$tool is required" >&2
    exit 1
  }
done

rm -rf "$OUT"
mkdir -p "$OUT/$APPDIR_NAME"

echo "==> staging portable directory"
mkdir -p "$WORK/compat"
cp "$BIN" "$WORK/qgram-desktop.bin"
strip --strip-unneeded "$WORK/qgram-desktop.bin"
cp "$ROOT/packaging/libselinux.so.1" "$WORK/compat/libselinux.so.1"
cp "$ROOT/assets/qgram-256.png" "$WORK/qgram-desktop.png"
cp "$ROOT/assets/qgram-desktop.desktop" "$WORK/qgram-desktop.desktop"

cat > "$WORK/qgram-desktop" <<'EOF'
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
if [ ! -e /lib/x86_64-linux-gnu/libselinux.so.1 ] && \
   [ ! -e /usr/lib/x86_64-linux-gnu/libselinux.so.1 ] && \
   [ ! -e /usr/lib/libselinux.so.1 ] && \
   [ ! -e /lib64/libselinux.so.1 ]; then
  export LD_LIBRARY_PATH="$HERE/compat${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi
exec "$HERE/qgram-desktop.bin" "$@"
EOF
chmod 755 "$WORK/qgram-desktop"
chmod 644 "$WORK/compat/libselinux.so.1" "$WORK/qgram-desktop.png" "$WORK/qgram-desktop.desktop"

mkdir -p "$OUT/$APPDIR_NAME/compat"
cp "$WORK/qgram-desktop" "$WORK/qgram-desktop.bin" \
   "$WORK/qgram-desktop.png" "$WORK/qgram-desktop.desktop" "$OUT/$APPDIR_NAME/"
cp "$WORK/compat/libselinux.so.1" "$OUT/$APPDIR_NAME/compat/libselinux.so.1"
cp "$ROOT/assets/README-native.txt" "$OUT/$APPDIR_NAME/README.txt" 2>/dev/null || true
cp "$ROOT/LICENSE" "$OUT/$APPDIR_NAME/LICENSE"

echo "==> tar.gz"
tar -C "$OUT" -czf "$OUT/$APPDIR_NAME.tar.gz" "$APPDIR_NAME"

echo "==> pacman package"
STAGE="$WORK/pkg"
mkdir -p "$STAGE/opt/qgram-desktop/compat" \
  "$STAGE/usr/share/applications" \
  "$STAGE/usr/share/icons/hicolor/256x256/apps" \
  "$STAGE/usr/bin" \
  "$STAGE/usr/share/doc/qgram-desktop"
cp "$WORK/qgram-desktop" "$WORK/qgram-desktop.bin" "$STAGE/opt/qgram-desktop/"
cp "$WORK/compat/libselinux.so.1" "$STAGE/opt/qgram-desktop/compat/libselinux.so.1"
cp "$WORK/qgram-desktop.png" "$STAGE/usr/share/icons/hicolor/256x256/apps/qgram-desktop.png"
sed 's#^Exec=.*#Exec=/opt/qgram-desktop/qgram-desktop %U#; s#^TryExec=.*#TryExec=/opt/qgram-desktop/qgram-desktop#' \
  "$WORK/qgram-desktop.desktop" > "$STAGE/usr/share/applications/qgram-desktop.desktop"
ln -s /opt/qgram-desktop/qgram-desktop "$STAGE/usr/bin/qgram-desktop"
cp "$ROOT/LICENSE" "$STAGE/usr/share/doc/qgram-desktop/LICENSE"
cp "$ROOT/assets/README-native.txt" "$STAGE/usr/share/doc/qgram-desktop/README" 2>/dev/null || true

SIZE=$(du -sb "$STAGE/opt" "$STAGE/usr" | awk '{s+=$1} END{print s}')
cat > "$STAGE/.PKGINFO" <<EOF
pkgname = qgram-desktop
pkgbase = qgram-desktop
pkgver = ${VERSION}-1
pkgdesc = Native QGram Desktop messenger (Telegram Desktop fork)
url = https://qgram.fun
builddate = $(date +%s)
packager = QGram <support@qgram.fun>
size = $SIZE
arch = x86_64
license = GPL-3.0-or-later
depend = gtk3
depend = libx11
depend = libxext
depend = libxrender
depend = libxfixes
depend = libxrandr
depend = libxcomposite
depend = libxdamage
depend = libxcb
depend = libxkbcommon
depend = mesa
depend = dbus
depend = alsa-lib
depend = libpulse
depend = pipewire
depend = libva
depend = libvdpau
depend = fontconfig
depend = freetype2
depend = zlib
depend = libpng
depend = harfbuzz
depend = fribidi
depend = libthai
depend = expat
depend = pcre2
depend = bzip2
depend = brotli
depend = graphite
depend = util-linux
depend = libffi
depend = gcc-libs
depend = glibc
EOF
cat > "$STAGE/.INSTALL" <<'EOF'
post_install() {
  gtk-update-icon-cache -q -t -f usr/share/icons/hicolor 2>/dev/null || true
  update-desktop-database -q usr/share/applications 2>/dev/null || true
  update-mime-database usr/share/mime 2>/dev/null || true
}
post_upgrade() { post_install; }
post_remove() {
  gtk-update-icon-cache -q -t -f usr/share/icons/hicolor 2>/dev/null || true
  update-desktop-database -q usr/share/applications 2>/dev/null || true
}
EOF
chmod 644 "$STAGE/.PKGINFO" "$STAGE/.INSTALL"
(
  cd "$STAGE"
  bsdtar -czf .MTREE --format=mtree \
    --options='!all,use-set,type,uid,gid,mode,time,size,md5,sha256,link' \
    .PKGINFO .INSTALL opt usr
  bsdtar -cf - .PKGINFO .INSTALL .MTREE opt usr |
    zstd -19 -T0 -q -f -o "$OUT/qgram-desktop-${VERSION}-1-x86_64.pkg.tar.zst"
)

echo "==> AppImage"
APP="$WORK/AppDir"
mkdir -p "$APP/compat" "$APP/usr/share/applications" "$APP/usr/share/icons/hicolor/256x256/apps"
cp "$WORK/qgram-desktop.bin" "$WORK/qgram-desktop.png" "$APP/"
cp "$WORK/compat/libselinux.so.1" "$APP/compat/libselinux.so.1"
cp "$WORK/qgram-desktop.png" "$APP/usr/share/icons/hicolor/256x256/apps/qgram-desktop.png"
sed 's#^Exec=.*#Exec=AppRun %U#; s#^TryExec=.*#TryExec=AppRun#' \
  "$WORK/qgram-desktop.desktop" > "$APP/qgram-desktop.desktop"
cp "$APP/qgram-desktop.desktop" "$APP/usr/share/applications/qgram-desktop.desktop"
cat > "$APP/AppRun" <<'EOF'
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
if [ ! -e /lib/x86_64-linux-gnu/libselinux.so.1 ] && \
   [ ! -e /usr/lib/x86_64-linux-gnu/libselinux.so.1 ] && \
   [ ! -e /usr/lib/libselinux.so.1 ] && \
   [ ! -e /lib64/libselinux.so.1 ]; then
  export LD_LIBRARY_PATH="$HERE/compat${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi
exec "$HERE/qgram-desktop.bin" "$@"
EOF
chmod 755 "$APP/AppRun"

TOOLS="$ROOT/.tools"
mkdir -p "$TOOLS"
if [ ! -x "$TOOLS/appimagetool.AppImage" ]; then
  curl -sSL -o "$TOOLS/appimagetool.AppImage" \
    https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage
  chmod +x "$TOOLS/appimagetool.AppImage"
fi
ARCH=x86_64 "$TOOLS/appimagetool.AppImage" --appimage-extract-and-run \
  "$APP" "$OUT/QGram-Desktop-${VERSION}-linux-x86_64.AppImage"

echo
ls -lh "$OUT"
