#!/usr/bin/env bash
set -euo pipefail
: "${AAPT2:?}" "${ANDROID_JAR:?}"
mkdir -p build/lab
"$AAPT2" compile --dir source/branding/res -o build/lab/base.zip
"$AAPT2" compile source/video-lab/values/lab.xml source/video-lab/values-es/lab.xml -o build/lab/overlay.zip
"$AAPT2" link -I "$ANDROID_JAR" --manifest source/video-lab/AndroidManifest.xml \
  --auto-add-overlay -o build/lab/branding.apk build/lab/base.zip -R build/lab/overlay.zip
