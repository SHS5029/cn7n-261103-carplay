#!/system/bin/sh
# 아반떼 N(CN7N.KOR) 내비 261103: HMG-API 1.1.0에 훅 지도를 더하는 USB (NEMESIS type=execute, 정차 상태에서 한 번)
# 라이선스 AGPL-3.0. 일부는 Korea Projection 1.8.2(StopDragon)에서 가져와 고쳤다(NOTICE)
#
# 왜: 261103에서 제조사가 Iap2ServerApp의 이름을 바꿔(receiveConnect → B 등) HMG-API 1.1.0이 iAP2 지점 10개를 찾지 못한다.
#   그래서 Korea Projection 무선 모드가 아이폰과 블루투스 iAP2 세션을 열지 않고, 아이폰에 무선 카플레이 제안이 뜨지 않는다.
# 하는 일: 이 USB의 지도를 $HMGDATA/maps/$REL 에 넣고 HMG-API의 지도 확인(engine verify-map)을 돌린다. 실패하면 도로 뺀다.
#   /system, Korea Projection 파일, HMG-API 프로그램은 건드리지 않는다.
# USB 맨 위에 UNDO 파일이 있으면 되돌리기: 지도를 빼고, 차가 스스로 만드는 지도(engine map-car --write)로 돌아간다.
#   그냥 빼기만 하면 안 된다: HMG-API가 부팅 때 돌리는 map-car --local이 차의 전체 지도(local-map.json)를 빈 덧붙임으로 바꿔 놓아
#   훅이 모두 꺼진 채 남는다.
# 결과: USB의 kp-map/RESULT.txt 와 kp-map/log/. 실패하면 번호(아래 stop의 숫자)와 이유를 NEMESIS 실패 창에도 띄운다.
export PATH=/sbin:/vendor/bin:/system/sbin:/system/bin:/system/xbin:/data/nemesis/bin:$PATH
umask 077
VER=1.0.0
REL=hyundai/cn7n/kor/261103
# NEMESIS는 끝나는 번호를 보여 주지 않고 "Operation failed." 아래에 이 문구만 보여 준다
ui_error() { nemesis ui error "번호 $1: $2" >/dev/null 2>&1; }
D=${D:-/data/local/tmp/kp-map}
BB_SYS=${BB_SYS:-/system/bin/busybox}
KPD=${KPD:-/data/nemesis/apps/korea.projection}
BB_OWN=${BB_OWN:-$KPD/bin/busybox}
# busybox: 내비의 것, 없으면 Korea Projection에 든 것(hotspot.sh와 같은 순서)
if [ -z "$BB" ]; then
  if [ -x "$BB_SYS" ]; then BB=$BB_SYS
  elif "$BB_OWN" true >/dev/null 2>&1; then BB=$BB_OWN
  fi
fi
# 도중에 USB가 빠져도 끝까지 돌도록 내비로 복사해 거기서 돈다
if [ -z "$U" ]; then
  export U=${0%/*} BB
  $BB rm -rf $D
  $BB mkdir -p $D/out $D/kp-map/map && $BB cp "$U"/kp-map/*.md5 $D/kp-map/ && $BB cp "$U"/kp-map/map/*.json $D/kp-map/map/ && $BB cp "$0" $D/run.sh \
    || { ui_error 9 "USB를 읽지 못했습니다. USB를 뺐다 다시 꽂아 주세요. 아무것도 바꾸지 않았습니다."; exit 9; }
  [ -f "$U/UNDO" ] && : > $D/UNDO
  # 작업 폴더가 USB면 USB를 뺄 때 vold가 이 셸을 죽일 수 있다
  cd /
  exec sh $D/run.sh
fi
HMGDATA=${HMGDATA:-/data/hmgapi}
BK=${BK:-/data/nemesis/backup/korea.projection}
KW=${KW:-/data/local/tmp/korea.projection}
PROC=${PROC:-/proc}
SYS=${SYS:-}
SRC=$D/kp-map
O=$D/out
MAP=$HMGDATA/maps/$REL
log() { echo "$(date '+%m-%d %H:%M:%S') $1" >> $O/run.log; }
copy_out() {
  while read -r _a _b _c; do
    [ "$_b" = "$U" ] || continue
    $BB mkdir -p "$U/kp-map/log" && $BB cp $O/* "$U/kp-map/log/" && $BB cp $O/RESULT.txt "$U/kp-map/RESULT.txt"
    return
  done < $PROC/mounts
}
# stop <번호> <문구>: 결과를 남기고 끝낸다. 0만 성공
stop() {
  log "결과 $1: $2"
  { echo "번호 $1"; echo "$2"; echo "USB 버전 $VER"; } > $O/RESULT.txt
  copy_out 2>/dev/null
  sync
  [ $1 = 0 ] || ui_error $1 "$2"
  exit $1
}
# 내비 화면에 잠깐 뜨는 안내(HMG-API 설치기와 같은 방법). 뒤에서 돌려 여기서 멈추지 않게 한다
toast() { am broadcast -a com.hkmc.intent.action.TOAST -e com.hkmc.intent.extra.TOAST_MESSAGE "$1" --ez com.hkmc.intent.extra.TOAST_POPUPSHOWING true >/dev/null 2>&1 & }
sum() { set -- $($BB md5sum < "$1" 2>/dev/null); echo "$1"; }
eng() { _o=$O/$1.txt; shift; hmgapid engine "$@" > $_o 2>&1; }
# Korea Projection의 지도 기록. 지도를 바꾸기 전에 지우고 확인을 통과한 뒤에 checked만 다시 남긴다. 그러면 도중에 전원이 꺼지거나
# HMG-API를 다시 설치해 지도가 사라져도, 다음 부팅에 Korea Projection이 지도를 다시 만들고 확인한다(hotspot.sh setup_hmgapi).
# automap.local: 차가 만든 지도가 있다고 믿는 기록, automap.bad·map.fail.hv: 확인 실패(있으면 무선 모드를 넣지 않음)
kp_forget() { $BB rm -f $BK/automap.checked $BK/automap.local; }
kp_checked() { $BB rm -f $BK/automap.bad $BK/map.fail.hv; [ -d $BK ] && echo ok > $BK/automap.checked; return 0; }
# 우리 지도를 빼고, 남은 지도(차가 스스로 만든 것)를 확인한다. 없으면 만든다
own_map() {
  $BB rm -rf $MAP
  eng verify-own verify-map || { eng map-car map-car --write && eng verify-own verify-map; } || return 1
  kp_checked
}

# 이 내비에는 busybox가 없어 Korea Projection에 든 것을 쓴다. 되돌리기는 Korea Projection을 지운 차에서도 되게 한다(내비의 rm·mkdir·cp면 충분)
[ -n "$BB" ] || [ -f $D/UNDO ] || stop 10 "busybox가 없습니다. Korea Projection 1.8.2가 설치돼 있는지 확인해 주세요. 아무것도 바꾸지 않았습니다."
P=$(getprop ro.build.product)
V=$($BB awk '$1 == "version" { print $2; exit }' $HMGDATA/installed.txt 2>/dev/null)
KP=$($BB awk -F= '$1 == "package-version" { sub(/\r$/, "", $2); print $2; exit }' $KPD/NEMESIS.data 2>/dev/null)
read -r UP _x < $PROC/uptime
log "USB $VER / 내비 $P / HMG-API ${V:-없음} / Korea Projection ${KP:-없음} / 켜진 지 ${UP%%.*}초 / $([ -f $D/UNDO ] && echo 되돌리기 || echo 넣기)"
log "Korea Projection 기록: $(echo $(ls $BK 2>/dev/null))"

if [ -f $D/UNDO ]; then
  toast "지도를 빼는 중입니다. 결과 창이 뜰 때까지 USB를 빼거나 시동을 끄지 마세요(최대 8분)."
else
  # 쓸 수 없는 차는 아래에서 기다리기 전에 바로 알린다
  case "$P" in
    CN7N.KOR.*.261103) ;;
    *) stop 14 "이 USB는 아반떼 N(CN7N.KOR) 내비 261103용입니다(지금 $P). 아무것도 바꾸지 않았습니다." ;;
  esac
  [ "$V" = 1.1.0 ] || stop 13 "HMG-API 1.1.0이 필요합니다(지금 ${V:-없음}). 아무것도 바꾸지 않았습니다."
  [ "$KP" = 1.8.2 ] || stop 17 "Korea Projection 1.8.2가 필요합니다(지금 ${KP:-없음}). 아무것도 바꾸지 않았습니다."
  toast "지도를 넣는 중입니다. 결과 창이 뜰 때까지 USB를 빼거나 시동을 끄지 마세요(최대 8분)."
fi
# 부팅 뒤 자동 작업(HMG-API 90초, Korea Projection 120초부터)이 여러 단계로 지도를 만들고 확인한다. 그 사이에 끼어들지 않게 5분까지 기다린다
while read -r UP _x < $PROC/uptime; [ "${UP%%.*}" -lt 300 ]; do sleep 5; done
hmgapid ping >/dev/null 2>&1 || stop 11 "HMG-API가 응답하지 않습니다. 아무것도 바꾸지 않았습니다."
if [ -f $KW/fix.pid ]; then
  set -- $(cat $KW/fix.pid)
  [ -n "$1" ] && [ -d $PROC/$1 ] && [ "$2" = "$(cat $PROC/sys/kernel/random/boot_id)" ] \
    && stop 12 "Korea Projection이 설정 중입니다. 3분 뒤 USB를 다시 꽂아 주세요. 아무것도 바꾸지 않았습니다."
fi
eng map-before map

if [ -f $D/UNDO ]; then
  kp_forget
  own_map || stop 21 "지도는 뺐지만 차의 지도를 다시 만들지 못해 HMG-API 훅이 꺼져 있습니다. kp-map/log 폴더를 보내 주세요."
  eng map-after map
  stop 0 "지도를 빼고 원래대로 돌렸습니다. 내비를 재부팅해 주세요."
fi

# 목록이 비거나 잘리면 아래 확인이 헛돌아 통과하므로 목록부터 본다(이 값이 맞는지는 tools/build_usb.sh가 확인)
[ "$(sum $SRC/MAP.md5) $(sum $SRC/STOCK.md5)" = "8d748a697df9dbea63001a3bf6b44cc8 578293c8918d31b9ee58543be65720f7" ] \
  || stop 15 "USB의 목록 파일이 손상됐습니다. USB를 다시 만들어 주세요. 아무것도 바꾸지 않았습니다."
while read -r _m _f; do
  [ "$(sum $SRC/map/$_f)" = $_m ] || stop 15 "USB의 지도 파일($_f)이 손상됐습니다. USB를 다시 만들어 주세요. 아무것도 바꾸지 않았습니다."
done < $SRC/MAP.md5
# 순정 파일이 지도를 만든 빌드와 같은가(HMG-API와 같은 기준: 지금 파일 또는 HMG-API의 순정 백업)
_bad=
while read -r _m _f; do
  [ "$(sum $SYS$_f)" = $_m ] || [ "$(sum $HMGDATA/stock$_f)" = $_m ] || _bad="$_bad ${_f##*/}"
done < $SRC/STOCK.md5
[ -z "$_bad" ] || stop 16 "이 차의 순정 파일이 지도와 다릅니다:$_bad. 아무것도 바꾸지 않았습니다."

T=$HMGDATA/maps/.cn7n-tmp
$BB rm -rf $T
$BB mkdir -p $T ${MAP%/*} && $BB cp $SRC/map/*.json $T/ && $BB chmod -R 700 $T \
  || { $BB rm -rf $T; stop 18 "지도를 복사하지 못했습니다. 아무것도 바꾸지 않았습니다."; }
# sync: 옮긴 직후 전원이 꺼져도 빈 파일이 남지 않게(HMG-API 2.0 #470)
sync
kp_forget
# 이 자리는 HMG-API 1.1.0에 없다: 있으면 전에 넣은 우리 지도(깨졌을 수도 있음)이므로 바꾼다
$BB rm -rf $MAP
$BB mv $T $MAP
sync
log "지도 넣음: $REL"
# verify-map은 HMG-API가 고른 지도를 확인하므로 우리 것을 골랐는지도 본다
if eng verify-map verify-map && $BB grep -q "^map $REL: " $O/verify-map.txt; then
  kp_checked
  eng map-after map
  stop 0 "지도를 넣고 확인까지 통과했습니다. 내비를 재부팅해 주세요."
fi
if own_map; then stop 20 "지도 확인에 실패해 도로 뺐습니다. 넣기 전과 같습니다. kp-map/log 폴더를 보내 주세요."; fi
stop 21 "지도 확인에 실패해 뺐지만 HMG-API 훅이 꺼져 있습니다. kp-map/log 폴더를 보내 주세요."
