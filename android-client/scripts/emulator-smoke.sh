#!/usr/bin/env bash
set -Eeuo pipefail

APK=upstream/TMessagesProj_App/build/outputs/apk/afat/debug/app.apk
APP_ID=""

collect_diagnostics() {
  local status=$?
  trap - ERR
  echo "QGRAM_ANDROID_SMOKE_FAILURE_STATUS=$status"
  adb logcat -d -t 2000 > "$RUNNER_TEMP/qgram-android-logcat.txt" 2>&1 || true
  adb shell dumpsys activity activities > "$RUNNER_TEMP/qgram-android-activities.txt" 2>&1 || true
  if [[ -n "$APP_ID" ]]; then
    adb shell dumpsys package "$APP_ID" > "$RUNNER_TEMP/qgram-android-package.txt" 2>&1 || true
  fi
  adb shell screencap -p /sdcard/qgram-diagnostic.png >/dev/null 2>&1 || true
  adb pull /sdcard/qgram-diagnostic.png "$RUNNER_TEMP/qgram-android-diagnostic.png" >/dev/null 2>&1 || true
  adb shell uiautomator dump /sdcard/qgram-diagnostic.xml >/dev/null 2>&1 || true
  adb pull /sdcard/qgram-diagnostic.xml "$RUNNER_TEMP/qgram-android-window.xml" >/dev/null 2>&1 || true
  exit "$status"
}
trap collect_diagnostics ERR

APP_ID="$("$ANDROID_HOME/build-tools/36.0.0/aapt" dump badging "$APK" | sed -n "s/^package: name='\([^']*\)'.*/\1/p")"
test -n "$APP_ID"
echo "QGRAM_ANDROID_APPLICATION_ID=$APP_ID"
timeout 240s adb install --no-streaming "$APK"
adb shell monkey -p "$APP_ID" -c android.intent.category.LAUNCHER 1
for attempt in $(seq 1 30); do
  if adb shell pidof "$APP_ID" | grep -q '[0-9]'; then
    break
  fi
  sleep 2
done
adb shell pidof "$APP_ID" | grep -q '[0-9]'
for attempt in $(seq 1 30); do
  if adb shell uiautomator dump /sdcard/qgram-window.xml >/dev/null 2>&1 \
      && adb pull /sdcard/qgram-window.xml "$RUNNER_TEMP/qgram-android-window.xml" >/dev/null 2>&1 \
      && grep -q 'Sign in to QGram' "$RUNNER_TEMP/qgram-android-window.xml" \
      && grep -q 'Email address' "$RUNNER_TEMP/qgram-android-window.xml"; then
    break
  fi
  sleep 2
done
grep -q 'Sign in to QGram' "$RUNNER_TEMP/qgram-android-window.xml"
grep -q 'Email address' "$RUNNER_TEMP/qgram-android-window.xml"
adb shell screencap -p /sdcard/qgram-login.png
adb pull /sdcard/qgram-login.png "$RUNNER_TEMP/qgram-android-login.png"
python3 - "$RUNNER_TEMP/qgram-android-window.xml" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
visible_text = ' | '.join(filter(None, (
    node.attrib.get('text', '') or node.attrib.get('content-desc', '') or node.attrib.get('hint', '')
    for node in root.iter()
)))
print('QGRAM_ANDROID_VISIBLE_TEXT=' + visible_text)
if 'Sign in to QGram' not in visible_text or 'Email address' not in visible_text:
    raise SystemExit('QGram email login screen was not found in the emulator UI hierarchy')
PY
