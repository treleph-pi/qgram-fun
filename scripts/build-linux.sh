#!/usr/bin/env bash
# Build the native QGram Desktop client (tdesktop fork) inside the official
# Telegram Desktop build environment.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TD_SHA="2ace1e894515be4cf8c9e9c69347346404effe42" # tdesktop 7.5.3
TD_SRC="${TD_SRC:-$ROOT/build/tdesktop}"
JOBS="${JOBS:-4}"
IMAGE="${IMAGE:-qgram-tdesktop-env:2.0}"

: "${QGRAM_API_ID:?Set QGRAM_API_ID (QGram platform api_id)}"
: "${QGRAM_API_HASH:?Set QGRAM_API_HASH (QGram platform api_hash)}"

if ! command -v docker >/dev/null 2>&1; then
  echo "docker is required" >&2
  exit 1
fi

if [ ! -d "$TD_SRC/Telegram" ]; then
  echo "==> cloning telegramdesktop/tdesktop @ $TD_SHA"
  mkdir -p "$TD_SRC"
  git -C "$TD_SRC" init -q
  git -C "$TD_SRC" remote add origin https://github.com/telegramdesktop/tdesktop.git 2>/dev/null || true
  git -C "$TD_SRC" fetch --depth 1 origin "$TD_SHA"
  git -C "$TD_SRC" checkout -q FETCH_HEAD
  git -C "$TD_SRC" submodule update --init --recursive --depth 1
fi

for PATCH in 0001-qgram-native.patch 0002-qgram-email-totp.patch 0003-qgram-change-phone.patch; do
  if git -C "$TD_SRC" apply --reverse --check "$ROOT/patches/$PATCH" 2>/dev/null; then
    echo "==> $PATCH already applied"
  else
    echo "==> applying $PATCH"
    git -C "$TD_SRC" apply "$ROOT/patches/$PATCH"
  fi
done

echo "==> building build environment (ada/protobuf + official tg_owt/Qt)"
docker build -f "$ROOT/Dockerfile.qgram-env" -t "$IMAGE" "$ROOT"

echo "==> building QGram Desktop (JOBS=$JOBS)"
docker run --rm -u 0 -w /usr/src/tdesktop \
  -v "$TD_SRC:/usr/src/tdesktop" \
  -e HOME=/tmp \
  -e CMAKE_BUILD_PARALLEL_LEVEL="$JOBS" \
  "$IMAGE" \
  /usr/src/tdesktop/Telegram/build/docker/centos_env/build.sh \
  -DCMAKE_BUILD_TYPE=Release \
  -DTDESKTOP_API_ID="$QGRAM_API_ID" \
  -DTDESKTOP_API_HASH="$QGRAM_API_HASH" \
  -DDESKTOP_APP_DISABLE_AUTOUPDATE=ON \
  -DDESKTOP_APP_DISABLE_CRASH_REPORTS=ON

BIN="$TD_SRC/out/Release/Telegram"
if [ ! -x "$BIN" ]; then
  echo "build finished without $BIN" >&2
  exit 1
fi
echo "==> built $BIN ($(du -h "$BIN" | cut -f1))"
