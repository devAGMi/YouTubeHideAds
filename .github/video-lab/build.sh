#!/usr/bin/env bash
# Run from the repository root on Linux x86-64 with JDK 17+ and unzip.
set -euo pipefail
export LC_ALL=C
lab=build/lab
mkdir -p "$lab"
fetch() {
    local url=$1 out=$2 expected=$3
    if [[ ! -f $out ]]; then
        curl --proto '=https' --proto-redir '=https' -fsSL --retry 3 "$url" -o "$out.tmp"
        printf '%s  %s\n' "$expected" "$out.tmp" | sha256sum -c -
        mv "$out.tmp" "$out"
    fi
    printf '%s  %s\n' "$expected" "$out" | sha256sum -c -
}
pin=$(python3 -c 'import json; print(json.load(open("toolchains.json"))["xax"]["commit"])')
fetch "https://raw.githubusercontent.com/MrxSiN/XAX/$pin/compiler/bootstrap/seed/xaxc-linux-x86_64" "$lab/xaxc" \
    1eb0eb598969c6de1ffc71a955e00c73967439a6ebf6f6fcff051915483013bb
chmod +x "$lab/xaxc"
fetch https://dl.google.com/android/repository/build-tools_r36_linux.zip "$lab/bt.zip" \
    5d9ac77fb6ff43d9da518a337b4fcf8f9097113df531d99ccefe80ef7ce8250b
fetch https://dl.google.com/android/repository/platform-36_r02.zip "$lab/pf.zip" \
    37607369a28c5b640b3a7998868d45898ebcb777565a0e85f9acf36f29631d2e
fetch https://github.com/MrxSiN/YouTubeHideAds/releases/download/v1.5.1/YouTubeHideAds-v1.5.1.apk "$lab/base.apk" \
    55749e9c64957738ce8abd5a7f6e237e51b4d84d1a9ede50ecb508e40b25ecae
unzip -qo "$lab/bt.zip" -d "$lab"
unzip -qo "$lab/pf.zip" '*/android.jar' -d "$lab"
bt=$lab/android-16
"$bt/apksigner" verify --print-certs "$lab/base.apk" > "$lab/upstream.txt"
grep -F 'certificate SHA-256 digest: 1218cf622afdf8ecec0d46b7a13b6377013d865ec7dc86303098a27a065e4c0f' "$lab/upstream.txt"
unzip -qjo "$lab/base.apk" 'lib/arm64-v8a/*.so' classes4.dex -d "$lab/inputs"
AAPT2="$bt/aapt2" ANDROID_JAR="$lab/android-36/android.jar" bash .github/video-lab/resources.sh
echo '22019c47a850e8cec2c67fd142fb844c8f1b6b041ae4da78f024a288916674ca  build/lab/branding.apk' | sha256sum -c -
store=source/video-lab/diagnostic.xax
"$lab/xaxc" verify "$store" "$lab/verify"
"$lab/xaxc" build "$store" "$lab/raw.apk" "$lab/provenance" "$lab/branding.apk" "$lab"/inputs/*
"$bt/zipalign" -P 16 -f 4 "$lab/raw.apk" "$lab/aligned.apk"
# Use a fresh local key. Never publish a key or rely on upstream signing credentials.
priv=$(mktemp -d)
trap 'rm -rf "$priv"' EXIT
export LAB_PASSWORD
LAB_PASSWORD=$(openssl rand -hex 24)
keytool -genkeypair -keystore "$priv/lab.p12" -storetype PKCS12 -storepass:env LAB_PASSWORD \
    -alias lab -keyalg RSA -keysize 3072 -validity 3650 -dname 'CN=YouTube Hide Ads Lab'
apk=$lab/YouTubeHideAds-Lab2.apk
"$bt/apksigner" sign --ks "$priv/lab.p12" --ks-pass env:LAB_PASSWORD --out "$apk" "$lab/aligned.apk"
"$bt/apksigner" verify --verbose --print-certs "$apk"
"$bt/zipalign" -c -P 16 4 "$apk"
"$bt/aapt2" dump badging "$apk" > "$lab/badging"
grep -F "package: name='io.github.devagmi.ythavideolab' versionCode='173' versionName='1.5.1-lab2'" "$lab/badging"
python3 .github/video-lab/check.py "$lab/base.apk" "$apk"
(cd "$lab"; sha256sum YouTubeHideAds-Lab2.apk > SHA256SUMS)
