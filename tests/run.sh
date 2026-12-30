#!/bin/bash
# 차 밖 시험(macOS): 가짜 CN7N 261103 + 진짜 HMG-API 1.1.0 엔진 + 진짜 KP 무선 모드 2.4.11 + mksh R48(안드로이드 4.4의 셸)
# dist/ 의 배포물 그대로를 시험한다. 먼저 tools/fetch.sh(처음 한 번), tools/build_usb.sh
cd "$(dirname "$0")/.." || exit 1
export V1=$PWD/src/hmgapi-1.1.0 REPORT=$PWD/tests/data/map-car-261103.json TESTS=$PWD/tests CLASSES=$PWD/tests/host/classes
KPR=$PWD/src/korea-projection MODSRC=$PWD/src/hmgapi-korea-build/mods/wireless-carplay-aa/src
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
mkdir -p "$W/bin"; cp tests/shims/* "$W/bin/"; chmod 755 "$W"/bin/*; cp tests/host/mksh-build/mksh "$W/bin/sh"
export PATH=$W/bin:$PATH
javac -cp "$CLASSES" -d "$CLASSES" tests/UsedPoints.java || exit 1
fail=0; n=0
ok() { n=$((n + 1)); if [ "$2" = "$3" ]; then echo "ok    $1"; else echo "FAIL  $1: 기대 [$2] 실제 [$3]"; fail=1; fi; }
has() { n=$((n + 1)); case "$3" in *"$2"*) echo "ok    $1" ;; *) echo "FAIL  $1: [$2]가 없음: $3"; fail=1 ;; esac; }
hasnt() { n=$((n + 1)); case "$3" in *"$2"*) echo "FAIL  $1: [$2]가 있음"; fail=1 ;; *) echo "ok    $1" ;; esac; }
# 새 차와 새 USB. 인자: md5를 바꿀 순정 파일(없으면 정상)
car() {
  export MOCK=$W/car; rm -rf "$MOCK" "$W/usb"; mkdir -p "$MOCK/bk" "$MOCK/kw" "$MOCK/kp" "$MOCK/proc/sys/kernel/random"
  echo package-version=1.8.2 > "$MOCK/kp/NEMESIS.data"
  python3 -I tests/mock.py car "$MOCK" "$V1" "$REPORT" $1
  echo boot-1 > "$MOCK/proc/sys/kernel/random/boot_id"; echo "900.12 1.0" > "$MOCK/proc/uptime"
  echo "/dev/block/vold/8:1 $W/usb vfat rw 0 0" > "$MOCK/proc/mounts"
  cp -R dist/install "$W/usb"
  # 맥에서 복사하면 생기는 숨김 파일
  echo x > "$W/usb/._NEMESIS.sh"; echo x > "$W/usb/kp-map/map/._car.json"
}
usb() { (cd "$W/usb"; MOCK=$MOCK BB=${BBX-$W/bin/busybox} BB_SYS=/none BB_OWN=/none HMGDATA=$MOCK/data/hmgapi BK=$MOCK/bk KW=$MOCK/kw KPD=$MOCK/kp PROC=$MOCK/proc SYS=$MOCK D=$MOCK/tmp/kp-map "$W/bin/sh" "$W/usb/NEMESIS.sh" > "$MOCK/stdout.txt" 2>&1); rc=$?; }
map() { hmgapid engine map 2>&1; }
used() { java -cp "$CLASSES" UsedPoints "$MOCK" "$KPR/hmgapi-mod/wireless-carplay-aa/mod.json" "$MODSRC" "$MOCK/data/hmgapi/maps/points.txt"; }
tree() { (cd "$MOCK/data/hmgapi" && find . -type f ! -name md5-cache.json ! -path './public/*' -exec md5 {} + | sort | md5 -q); }
bk() { (cd "$MOCK/bk" && find . -type f -exec md5 {} + | sort | md5 -q); }   # Korea Projection의 기록
OURS=data/hmgapi/maps/hyundai/cn7n/kor/261103
echo "셸: $("$W/bin/sh" -c 'echo $KSH_VERSION')"

echo "--- 넣기 전(지금 261103 차들의 상태)"
car; m=$(map)
has "차의 지도: 훅 켜짐, 39개 빠짐" "hooks on, 39 point(s) not mapped" "$m"
u=$(used); echo "      $u" | tail -1
has "무선 모드가 쓰는 iAP2 지점이 빠져 있음(원인 재현)" "iap2.service.set_device_serial" "$u"

echo "--- 넣기"
usb; ok "끝나는 번호 0" 0 $rc; ok "실패 문구 없음" no "$([ -e "$MOCK/ui.error" ] && echo yes || echo no)"
has "기다려 달라는 안내를 띄움" "지도를 넣는 중입니다" "$(cat "$MOCK/am.txt")"
has "RESULT.txt" "확인까지 통과" "$(cat "$W/usb/kp-map/RESULT.txt")"
m=$(map); has "우리 지도로 훅 켜짐, 무관한 29개만 빠짐" "for Avante N (kor 261103), hooks on, 29 point(s) not mapped" "$m"
u=$(used); has "무선 모드가 쓰는 지점이 모두 있음" "unmapped=0" "$u"; echo "      $u" | tail -1
hasnt "맥 숨김 파일이 차에 안 들어감" "._" "$(ls -a "$MOCK/$OURS")"
ok "지도 파일 12개" 12 "$(ls "$MOCK/$OURS" | wc -l | tr -d ' ')"
has "기록이 USB에 남음" "364 of 364" "$(cat "$W/usb/kp-map/log/verify-map.txt")"
hmgapid engine map-car --local --if-needed > /dev/null   # 다음 부팅에 HMG-API가 하는 일
m=$(map); has "재부팅 뒤에도(HMG-API의 map-car --local 뒤) 그대로" "for Avante N (kor 261103), hooks on, 29" "$m"
usb; ok "다시 꽂아도 0(같은 결과)" 0 $rc

echo "--- 진짜 엔진에 진짜 무선 모드 2.4.11 설치(동글 차)"
i=$(hmgapid engine install "$KPR/nemesis-pkg/korea.projection/hmgapi/wireless-carplay-aa.zip" 2>&1); r=$?; ok "모드 설치" 0 $r; [ $r = 0 ] || echo "$i"
p=$(hmgapid engine plan 2>&1); hasnt "계획: 훅을 못 거는 이유 없음" "won't load" "$p"; hasnt "계획: 훅 꺼짐 경고 없음" "hooks are off" "$p"
ap=$(hmgapid engine apply 2>&1); r=$?; ok "모드 적용" 0 $r; [ $r = 0 ] || echo "$ap"
has "적용 뒤에도 훅 켜짐" "for Avante N (kor 261103), hooks on, 29" "$(map)"

echo "--- 되돌리기"
rm -rf "$W/usb"; cp -R dist/undo "$W/usb"; usb; ok "끝나는 번호 0" 0 $rc
ok "지도가 없어짐" no "$([ -e "$MOCK/$OURS" ] && echo yes || echo no)"
m=$(map); has "차의 지도로 돌아와 훅 켜짐(39개 빠짐)" "mapped on this car), hooks on, 39 point(s) not mapped" "$m"
usb; ok "두 번 되돌려도 0" 0 $rc
car; usb; hmgapid engine map-car --local > /dev/null; rm -rf "$MOCK/$OURS"
has "(참고) 지도만 지우면 훅이 모두 꺼진 채 남음 → UNDO가 필요한 이유" "hooks are off" "$(map)"
: > "$W/usb/UNDO"; usb; has "그 상태도 UNDO USB로 회복" "hooks on, 39" "$(map)"
car; usb; rm -r "$MOCK/kp" "$MOCK/bk" "$W/usb"; cp -R dist/undo "$W/usb"; BBX=; usb; unset BBX; ok "Korea Projection을 지운 차(busybox 없음)에서도 0" 0 $rc
ok "  지도가 없어짐" no "$([ -e "$MOCK/$OURS" ] && echo yes || echo no)"; has "  훅 켜짐" "hooks on, 39" "$(map)"; has "  결과가 USB에 남음" "번호 0" "$(cat "$W/usb/kp-map/RESULT.txt")"

echo "--- 지도 확인 실패"
car; echo iap2.service.receive_connect > "$MOCK/failmap"; usb; ok "끝나는 번호 20" 20 $rc; has "화면에 번호와 이유" "번호 20: " "$(cat "$MOCK/ui.error")"
ok "지도를 도로 뺌" no "$([ -e "$MOCK/$OURS" ] && echo yes || echo no)"
has "넣기 전 상태로 훅 켜짐" "hooks on, 39 point(s) not mapped" "$(map)"
has "실패한 지점이 기록에 남음" "FAILED iap2.service.receive_connect" "$(cat "$W/usb/kp-map/log/verify-map.txt")"

echo "--- 바꾸지 않아야 하는 경우"
same() { echo ok > "$MOCK/bk/automap.checked"; t="$(tree) $(bk)"; usb; ok "$1: 번호 $2" $2 $rc; ok "$1: 그대로" "$t" "$(tree) $(bk)"; has "  화면에 번호와 이유" "번호 $2: " "$(cat "$MOCK/ui.error" 2>/dev/null)"; }
car; rm -r "$W/usb/kp-map/map"; same "USB를 읽지 못함" 9
car /system/app/Iap2ServerApp.odex; same "순정 파일이 다른 빌드" 16; has "  어느 파일인지 알림" "Iap2ServerApp.odex" "$(cat "$W/usb/kp-map/RESULT.txt")"
car /system/framework/framework.odex; same "프레임워크가 다른 빌드" 16
car; sed -i '' s/CN7N.KOR/CN7PE.KOR/ "$MOCK/props.txt"; same "다른 차" 14
car; sed -i '' s/261103/270115/ "$MOCK/props.txt"; same "다른 펌웨어" 14
car; rm -r "$MOCK/kp"; same "Korea Projection 없음" 17
car; echo package-version=1.8.1 > "$MOCK/kp/NEMESIS.data"; same "Korea Projection 1.8.1" 17
car; sed -i '' s/CN7N.KOR/CN7NPE.KOR/ "$MOCK/props.txt"; echo "40.00 1.0" > "$MOCK/proc/uptime"; (sleep 7; echo "301.00 1.0" > "$MOCK/proc/uptime") & s=$SECONDS; same "부분변경 차(CN7NPE)에 부팅 직후" 14
ok "  5분을 기다리지 않고 바로 알림" yes "$([ $((SECONDS - s)) -lt 6 ] && echo yes || echo no)"; ok "  넣는 중이라는 안내 없음" no "$([ -e "$MOCK/am.txt" ] && echo yes || echo no)"; wait
car; echo "version 2.0.0" > "$MOCK/data/hmgapi/installed.txt"; same "HMG-API 2.0" 13
car; : > "$MOCK/down"; same "HMG-API 응답 없음" 11
car; echo "40.00 1.0" > "$MOCK/proc/uptime"; (sleep 7; cp "$MOCK/engine-calls.txt" "$MOCK/early.txt" 2>/dev/null; echo "301.00 1.0" > "$MOCK/proc/uptime") & usb; ok "부팅 직후에 꽂아도 5분까지 기다려 성공" 0 $rc; ok "  기다리는 동안 HMG-API를 건드리지 않음" no "$([ -s "$MOCK/early.txt" ] && echo yes || echo no)"
car; mkdir "$MOCK/proc/777"; echo "777 boot-1" > "$MOCK/kw/fix.pid"; same "Korea Projection 설정 중" 12
car; echo "777 boot-0" > "$MOCK/kw/fix.pid"; mkdir "$MOCK/proc/777"; usb; ok "지난 부팅의 fix.pid는 막지 않음" 0 $rc
car; echo x >> "$W/usb/kp-map/map/iap2.json"; same "USB 지도 손상" 15
car; rm "$W/usb/kp-map/MAP.md5" "$W/usb/kp-map/map/themesettings.json"; same "지도 파일과 목록이 함께 빠진 USB" 15
car /system/app/Iap2ServerApp.odex; : > "$W/usb/kp-map/STOCK.md5"; same "순정 파일 목록이 빈 USB" 15
car; chmod 500 "$MOCK/data/hmgapi/maps"; same "지도 폴더에 못 씀" 18; chmod 700 "$MOCK/data/hmgapi/maps"
car; BBX=; same "busybox 없음" 10; unset BBX; has "  결과가 USB에 남음" "번호 10" "$(cat "$W/usb/kp-map/RESULT.txt")"

echo "--- 그 밖"
car; echo x > "$MOCK/bk/automap.bad"; echo x > "$MOCK/bk/map.fail.hv"; usb; ok "예전 지도 실패 기록을 지움" "0 automap.checked" "$rc $(ls "$MOCK/bk" | tr '\n' ' ' | sed 's/ $//')"
hasnt "작업 폴더가 USB가 아님" "$W/usb " "$(cat "$MOCK/engine-calls.txt")"
car; rm -r "$MOCK/bk"; usb; ok "Korea Projection 기록 폴더가 없어도 됨" 0 $rc
car; mkdir -p "$MOCK/$OURS"; for f in dist/install/kp-map/map/*.json; do : > "$MOCK/$OURS/${f##*/}"; done
has "빈 파일로 깨진 지도가 남은 차: 훅 꺼짐" "can't read the hook map" "$(map)"; usb; ok "  USB를 다시 꽂으면 회복" 0 $rc; has "  훅 켜짐" "hooks on, 29" "$(map)"
car; : > "$MOCK/proc/mounts"; usb; ok "도중에 USB가 빠져도 끝까지 함" 0 $rc; ok "  빠진 USB 자리에 쓰지 않음" no "$([ -e "$W/usb/kp-map/RESULT.txt" ] && echo yes || echo no)"
car; mkdir -p "$MOCK/$OURS"; cp usb/kp-map/map/*.json "$MOCK/$OURS/"; has "복사 뒤 확인 전에 꺼진 차: 훅 꺼짐" "hooks off" "$(map)"; usb; has "  USB를 다시 꽂으면 회복" "hooks on, 29" "$(map)"
echo "--- 진짜 Korea Projection 1.8.2의 부팅 자동 설정(setup_hmgapi)과 함께"
sed 's/^export PATH=.*/:/' "$KPR/nemesis-pkg/korea.projection/svc/hotspot.sh" > "$W/hotspot.sh"
kp() { DONGLE=$1 MOCK=$MOCK HOTSPOT=$W/hotspot.sh BB=$W/bin/busybox HMGDATA=$MOCK/data/hmgapi BK=$MOCK/bk KP_HMG=$KPR/nemesis-pkg/korea.projection/hmgapi "$W/bin/sh" tests/kp-boot.sh 2>&1; }
MODJ=data/hmgapi/mods/wireless-carplay-aa/mod.json
car; rm "$MOCK/data/hmgapi/state/local-map.json" "$MOCK/data/hmgapi/state/map-check.json"
k=$(kp 0); has "동글 없이 첫 부팅: 차의 지도를 만들어 확인" "지도 확인 통과" "$k"; has "  내장 Wi-Fi 없음에서 멈춤(지금 사용자 차)" "Wi-Fi 부품이 없" "$k"
has "  훅은 켜지고 39개 빠짐" "hooks on, 39" "$(map)"
usb; ok "USB로 지도 넣기" 0 $rc
hmgapid engine map-car --local --if-needed > /dev/null; k=$(kp 1); echo "$k" | sed 's/^/      /'
has "재부팅 + 동글: KP가 무선 모드를 설치·적용" "무선 모드 적용함" "$k"; ok "  모드 2.4.11 있음" yes "$([ -f "$MOCK/$MODJ" ] && echo yes)"
hasnt "  KP가 우리 지도를 다시 만들거나 빼지 않음" "지도를 만" "$k"; has "  우리 지도 그대로, 훅 켜짐" "for Avante N (kor 261103), hooks on, 29" "$(map)"; has "  무선 모드 지점 모두 있음" "unmapped=0" "$(used)"
t=$(tree); k=$(kp 1); ok "그다음 부팅: 바뀌는 것 없음" "$t" "$(tree)"
: > "$W/usb/UNDO"; usb; k=$(kp 1); has "되돌린 뒤 부팅: 차의 지도로 훅 켜짐" "hooks on, 39" "$(map)"; hasnt "  KP가 실패로 보지 않음" "실패" "$k"
car; rm "$MOCK/data/hmgapi/state/local-map.json" "$MOCK/data/hmgapi/state/map-check.json"; usb; ok "KP가 아직 지도를 안 만든 차에 USB 먼저" 0 $rc; k=$(kp 1); has "  KP가 우리 지도를 확인하고 이어서 설치" "무선 모드 적용함" "$k"; has "  훅 켜짐" "hooks on, 29" "$(map)"
echo "--- 나쁜 때에 꺼져도 Korea Projection이 다음 부팅에 스스로 회복"
own() { rm -f "$MOCK/data/hmgapi/state/local-map.json" "$MOCK/data/hmgapi/state/map-check.json"; kp 0 > /dev/null; }   # KP가 지도를 만들어 둔 차
car; own; : > "$MOCK/poweroff"; usb; ok "지도 확인을 시작할 때 전원 꺼짐" 137 $rc; has "  훅 꺼짐" "hooks off" "$(map)"
hmgapid engine map-car --local > /dev/null; k=$(kp 0); has "  다음 부팅에 KP가 우리 지도를 확인" "지도 확인 통과" "$k"; has "  훅 켜짐" "for Avante N (kor 261103), hooks on, 29" "$(map)"
car; own; usb; hmgapid engine map-car --local > /dev/null; rm -rf "$MOCK/data/hmgapi/maps/hyundai/cn7n"; has "HMG-API 재설치로 지도가 지워진 차: 훅 꺼짐" "hooks are off" "$(map)"
k=$(kp 0); has "  다음 부팅에 KP가 차의 지도를 다시 만듦" "지도 확인 통과" "$k"; has "  훅 켜짐" "hooks on, 39" "$(map)"
car; own; usb; hmgapid engine map-car --local > /dev/null; : > "$MOCK/mapcar-fail"; : > "$W/usb/UNDO"; usb; ok "되돌리다 지도 만들기 실패: 번호 21" 21 $rc; rm "$MOCK/mapcar-fail"
k=$(kp 0); has "  다음 부팅에 KP가 다시 만듦" "지도 확인 통과" "$k"; has "  훅 켜짐" "hooks on, 39" "$(map)"
echo; [ $fail = 0 ] && echo "모두 통과 (${n}개)" || echo "실패 있음"
exit $fail
