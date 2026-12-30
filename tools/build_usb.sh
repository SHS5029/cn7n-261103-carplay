#!/bin/sh
# usb/ 를 배포 묶음으로 만든다: dist/ 에 넣기용·되돌리기용·소스 zip과 SHA256SUMS. 맥 숨김 파일(._*, .DS_Store)은 넣지 않는다
# 시각, 순서, 권한을 고정해, 같은 소스로 만들면 언제 어디서 만들어도 같은 zip이 나온다(받은 zip을 SHA256SUMS로 확인할 수 있게)
set -e
cd "$(dirname "$0")/.."
VER=$(sed -n 's/^VER=//p' usb/NEMESIS.sh)
for f in usb/README.txt README.md; do grep -q "$VER" $f || { echo "$f 에 버전 $VER 가 없음"; exit 1; }; done
(cd usb/kp-map/map && while read -r m f; do [ "$(md5 -q "$f")" = "$m" ] || { echo "MAP.md5와 다름: $f"; exit 1; }; done < ../MAP.md5)
[ "$(ls usb/kp-map/map | wc -l | tr -d ' ')" = "$(wc -l < usb/kp-map/MAP.md5 | tr -d ' ')" ] || { echo "MAP.md5에 없는 파일이 있음"; exit 1; }
for f in MAP STOCK; do grep -q "$(md5 -q usb/kp-map/$f.md5)" usb/NEMESIS.sh || { echo "NEMESIS.sh에 적힌 $f.md5의 값이 다름"; exit 1; }; done
! grep -rl "$(printf '\r')" usb || { echo "CR 줄바꿈이 있음"; exit 1; }
rm -rf dist; mkdir -p dist/install/kp-map/map
for f in NEMESIS.data NEMESIS.sh README.txt kp-map/MAP.md5 kp-map/STOCK.md5; do cat "usb/$f" > "dist/install/$f"; done
for f in usb/kp-map/map/*.json; do cat "$f" > "dist/install/kp-map/map/${f##*/}"; done
cat LICENSE > dist/install/LICENSE.txt; cat NOTICE.md > dist/install/NOTICE.txt
cp -R dist/install dist/undo; echo "이 파일이 있으면 되돌리기로 동작합니다." > dist/undo/UNDO
mkdir -p dist/source/tests
cp -R README.md DEVELOPMENT.md NOTICE.md LICENSE .gitignore usb tools dist/source/
for f in run.sh kp-boot.sh mock.py UsedPoints.java shims data last-run.txt; do cp -R "tests/$f" dist/source/tests/; done
find dist \( -name .DS_Store -o -name '._*' \) -exec rm -f {} +
chmod -R u=rwX,go=rX dist
export COPYFILE_DISABLE=1 TZ=UTC
for k in install undo source; do
  find dist/$k -exec touch -t 202612300000 {} +
  (cd dist/$k && find . -type f | LC_ALL=C sort | zip -X -q "../cn7n-261103-carplay-$VER-$k.zip" -@)
done
rm -rf dist/source
(cd dist && shasum -a 256 *.zip | tee SHA256SUMS)
