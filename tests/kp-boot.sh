# KP 1.8.2의 hotspot.sh를 함수만 불러(HOTSPOT_LIB=1) 부팅 때 자동 설정 setup_hmgapi를 그대로 돌린다. run.sh가 mksh로 부른다.
# 바꾸는 것: 로그·알림은 화면으로, 차 하드웨어를 보는 것(동글·Wi-Fi 칩·순정 핫스팟·pm)만 정해 준 값으로. DONGLE=1이면 동글 차
HOTSPOT_LIB=1
W=$MOCK/kw
. "$HOTSPOT"
log() { echo "log: $1"; }
notice() { LAST_MSG=${1#Korea Projection: }; echo "notice: $LAST_MSG"; }
pnotice() { notice "$1"; }
ptrack() { :; }
prog() { :; }
stock_ap_on() { return 1; }
pm() { :; }
dg_car() { [ "$DONGLE" = 1 ]; }
dg_builtin_off() { return 1; }
wake_wifi() { : > $BK/wifi.nopart; return 1; }
setup_hmgapi
echo "끝: $LAST_MSG"
