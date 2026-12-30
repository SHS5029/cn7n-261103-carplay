#!/bin/sh
# 지도 만들기와 차 밖 시험에 쓰는 원본을 정해 둔 판으로 src/에 받고, 시험용 엔진과 셸을 만든다. 처음 한 번만(macOS, git·JDK 필요)
set -e
cd "$(dirname "$0")/.."
get() { # <폴더> <저장소> <커밋>
  [ -d "src/$1" ] && return
  rm -rf "src/$1.tmp"
  git init -q "src/$1.tmp"
  git -C "src/$1.tmp" fetch -q --depth 1 "https://github.com/$2.git" "$3"
  git -C "src/$1.tmp" -c advice.detachedHead=false checkout -q FETCH_HEAD
  mv "src/$1.tmp" "src/$1"
  echo "받음: src/$1 ($2 $3)"
}
mkdir -p src
get hmgapi-1.1.0 Open-HMG/HMG-API 03e6f251f9abb61b140ee46b4a29876ebd1de541       # v1.1.0
get hmgapi-2.0 Open-HMG/HMG-API a0d08c88af119ed3a34f9131009755457ff8f1d3         # v2.0.0-beta.1
get korea-projection StopDragon/korea-projection 8ac5bee20f4abf8f689a9b8d3243066c9bcf0a8b   # v1.8.2
get hmgapi-korea-build StopDragon/HMG-API 85263cc4db685c7142b178c8a94ae8a4f9abdee1          # KP 무선 모드 2.4.11의 소스
get mksh MirBSD/mksh d72db8f4794d77389701911b6bebcc730a95f786                    # R48b

if [ ! -d tests/host/classes/hmgapi ]; then
  mkdir -p tests/host/classes
  javac --release 8 -nowarn -d tests/host/classes src/hmgapi-1.1.0/core/runtime/java/hmgapi/engine/*.java
fi
if [ ! -x tests/host/mksh-build/mksh ]; then
  mkdir -p tests/host/mksh-build
  (cd tests/host/mksh-build
    CFLAGS='-O1 -w -U_FORTIFY_SOURCE -D_FORTIFY_SOURCE=0 -Wno-implicit-function-declaration -Wno-implicit-int -Wno-int-conversion' \
      sh ../../../src/mksh/Build.sh -r > build.log 2>&1)
fi
echo "준비됨: $(tests/host/mksh-build/mksh -c 'echo $KSH_VERSION')"
