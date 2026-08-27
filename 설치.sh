#!/usr/bin/env bash
# 조각난 APK를 하나로 합치고 헤드셋에 설치한다. (macOS · Linux)
#
# APK가 890 MB라 git 파일 한도(100 MB)를 넘으므로 90 MB씩 열 조각으로
# 나눠 두었다. 웹 데모가 WebGL 데이터를 다루는 방식과 같다.

set -euo pipefail
cd "$(dirname "$0")"

WANT="3ff1dd7f765228bfba1ea0fe5623d6b8e2f53f4a540fd2a62fce670640132b75"

echo "[1/3] 조각을 합치는 중..."
[ -f Build/Elementa.apk.part0 ] || { echo "    조각 파일이 없다. 브랜치를 통째로 받았는지 확인해라."; exit 1; }
cat Build/Elementa.apk.part[0-9] > Elementa.apk

echo "[2/3] 무결성 확인 중..."
if command -v sha256sum > /dev/null; then
  GOT=$(sha256sum Elementa.apk | cut -d' ' -f1)
else
  GOT=$(shasum -a 256 Elementa.apk | cut -d' ' -f1)
fi
if [ "$GOT" != "$WANT" ]; then
  echo "    해시가 다르다. 받은 파일이 손상됐다."
  echo "    기대: $WANT"
  echo "    실제: $GOT"
  exit 1
fi
echo "    정상."

echo "[3/3] 헤드셋에 설치 중..."
if ! command -v adb > /dev/null; then
  echo "    adb가 PATH에 없다. SideQuest로 Elementa.apk 를 끌어다 놓아도 된다."
  echo "    합쳐진 파일: $PWD/Elementa.apk"
  exit 0
fi
adb install -r Elementa.apk

echo
echo '끝났다. 헤드셋 라이브러리에서 우상단 필터를 "알 수 없는 출처"로 바꿔라.'
