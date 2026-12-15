#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
mkdir -p .browsers
cd .browsers

# Playwright 1.28의 Chromium 108을 기본 브라우저 캐시와 분리한다.
case "$(uname -s)-$(uname -m)" in
    Darwin-arm64) platform=mac-arm64 ;;
    Darwin-x86_64) platform=mac ;;
    Linux-aarch64|Linux-arm64) platform=linux-arm64 ;;
    Linux-x86_64) platform=linux ;;
    *) echo "지원하지 않는 환경입니다. $(uname -sm)" >&2; exit 1 ;;
esac

if [[ -x chromium-108 ]]; then
    echo "Chromium 108이 이미 설치되어 있습니다."
    exit 0
fi

archive=$(mktemp)
trap 'rm -f "$archive"' EXIT
curl -fsSL --retry 3 "https://cdn.playwright.dev/builds/chromium/1033/chromium-$platform.zip" -o "$archive"
unzip -qo "$archive" -d chromium-1033

if [[ "$platform" == mac* ]]; then
    executable=chromium-1033/chrome-mac/Chromium.app/Contents/MacOS/Chromium
else
    executable=chromium-1033/chrome-linux/chrome
fi
test -x "$executable"
ln -sfn "$executable" chromium-108
echo "Chromium 108 설치 완료 ($platform)"
