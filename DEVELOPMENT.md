# 개발 문서

## 원인

- 내비 261103에서 제조사가 `Iap2ServerApp`의 이름을 난독화했다. 예: `receiveConnect` → `B`, `setDeviceSerial` → `f`, `Iap2InitInformationMsg` → `c`
- HMG-API 1.1.0은 원래 이름으로만 찾아서 39개 지점을 놓친다. Korea Projection(KP) 무선 모드 2.4.11이 쓰는 것은 그중 iAP2 지점뿐이다.
- 무선 모드는 이 지점이 없으면 아이폰과 블루투스 iAP2 세션을 열지 않는다. 그래서 아이폰에 무선 카플레이 제안이 뜨지 않는다.
  로그: `bridge: iap2.service.set_device_serial isn't mapped on this car, Bluetooth iAP2 session not requested`

KP 이슈에 공개된 261103 차 로그 20개에서, 아이폰을 연결한 모든 로그가 이 단계에서 멈췄다. 안드로이드 오토는 iAP2를 쓰지 않아 된다.
설명되지 않은 것이 하나 있다. #823(그랜저 하이브리드 261103, 아이폰)은 무선 연결됨으로 제보됐는데 로그가 없어 이유를 모른다.

## 지도의 출처

| 지점 | 출처 | 확인 |
|---|---|---|
| 354개 | 같은 빌드의 차가 스스로 만든 지도(KP 이슈 #125의 NX4HEV 2건, #785의 LX2PE) | 그 차들에서 `verify-map` 통과. HMG-API 2.0 지도와 354/354 일치 |
| iAP2 10개 | HMG-API 2.0.0-beta.1의 `maps/hyundai/nx4/kor/261103` (PR #610) | NEMESIS `projection.carplay-aa` 1.0.27의 261103 이름표와 일치(`B`, `C`, `f`, `c`) |
| 넣지 않은 29개 | 버튼 설정 27, 분할화면 1, 우측 화면 1 | 카플레이에 필요 없고, 261103 차들에서 꺼진 채로 확인된 상태라 그대로 둠 |

CN7N이 NX4와 같은 빌드라는 근거: HMG-API 2.0이 `CN7N.KOR.`을 이 지도의 차로 적고 있고, CN7N 260902(#661)의 순정 파일 18개도 NX4 빌드와 같다.
부분변경 모델(CN7NPE 261103, #62)은 18개 중 2개만 같아 쓸 수 없다.

## 차에서 확인한 것

- 2026-12-30, CN7N 261103 한 대(NEMESIS 1.18.0, HMG-API 1.1.0, KP 1.8.2, ipTIME AX900MINI): 지도 확인 통과(번호 0), 재부팅 뒤 아이폰 무선 카플레이 연결.
- 그 차는 핫스팟이 보이는데도 아이폰이 붙지 않다가, 아이폰의 그 Wi-Fi 세부 설정에서 "인터넷 접근 확인"을 켜자 붙었다. 이유는 확인하지 못했다.
- 차에서 성공한 것은 1.0.0 바로 앞 판이다. 지도 파일은 1.0.0과 같다. 1.0.0에서 더한 것(KP 버전 확인, 화면 안내, 확인 순서, 목록 파일 확인, busybox 없이 되돌리기)은 차 밖 시험만 했다.
- 아직 모르는 것: 다른 CN7N에서의 결과, 오래 썼을 때의 안정성.

## 차 밖 시험

가짜 CN7N 261103에 **진짜** HMG-API 1.1.0 엔진, KP 무선 모드 2.4.11, KP 1.8.2의 `setup_hmgapi`를 올리고 차와 같은 mksh R48로 배포물을 그대로 돌린다.

- 넣기 전: 무선 모드가 쓰는 54개 지점 중 6개 없음(증상 재현) → 넣은 뒤 0개
- 되돌리기, 지도 확인 실패, 다른 차·버전·손상된 USB, 부팅 직후 꽂기, 도중에 USB가 빠지거나 전원이 꺼진 경우
- 확인 도중 전원이 꺼지거나 HMG-API 1.1.0을 다시 설치한 경우: 다음 부팅에 KP가 스스로 회복
- 흉내 낸 것: 앱 클래스 확인(순정 파일이 없어 못 함), `map-car`, 화면 표시. 실제 확인은 차에서 `verify-map`이 한다.

## 다시 만들기 (macOS, git·JDK·python3)

```sh
tools/fetch.sh        # 처음 한 번: 원본을 정해 둔 판으로 src/에 받고 시험용 엔진과 셸을 만듦
tools/build_usb.sh    # dist/ 에 배포 묶음
tests/run.sh          # dist/ 를 시험
```

배포할 때는 `tests/run.sh > tests/last-run.txt`로 결과를 남기고 `tools/build_usb.sh`를 한 번 더 돌린다(소스 묶음에 시험 결과가 들어간다. 넣기용·되돌리기용 zip은 바뀌지 않는다).

지도만 다시 만들기(결과가 `usb/kp-map/map`과 같아야 한다):

```sh
python3 -I tools/make_map.py src/hmgapi-1.1.0 src/hmgapi-2.0 /tmp/map tests/data/map-car-261103.json
diff -r /tmp/map usb/kp-map/map
```

지도나 순정 파일 목록을 바꾸면 `MAP.md5`·`STOCK.md5`와, `NEMESIS.sh`에 적힌 두 목록의 md5도 바꿔야 한다. 맞지 않으면 `tools/build_usb.sh`가 멈춘다.

## 폴더

- `usb/` USB 원본. `NEMESIS.sh`가 모든 일을 한다. `kp-map/STOCK.md5`는 순정 파일, `MAP.md5`는 지도 파일의 md5
- `tools/` 원본 받기, 지도 만들기, 묶음 만들기
- `tests/` 차 밖 시험. `data/`는 공개 제보에서 지도 부분만 뽑은 것
