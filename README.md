# 아반떼 N 261103 아이폰 무선 카플레이 지도 1.0.0

내비를 **261103**으로 업데이트한 **아반떼 N(CN7N)** 에서, [Korea Projection](https://github.com/StopDragon/korea-projection) 1.8.2를 써도 **아이폰 무선 카플레이가 뜨지 않는 문제**를 고치는 USB입니다. 차에서 한 번만 실행하면 됩니다.

> **비공식 개인 제작물입니다.** 현대자동차, Korea Projection, HMG-API, NEMESIS와 관련이 없습니다. 내비를 개조하는 일이라 결과는 본인 책임입니다. 이 USB의 문제를 그쪽 프로젝트에 문의하지 말아 주세요.

## 이런 분께 필요합니다

- 내비를 261103으로 올린 뒤부터 아이폰 무선 카플레이가 안 된다.
- Korea Projection 화면은 초록색 "무선 프로젝션 준비됨"인데, 아이폰에 카플레이를 쓸지 묻는 창이 뜨지 않는다.

무선 안드로이드 오토만 쓰신다면 필요 없습니다.

## 설치 전 확인

| 항목 | 필요한 것 |
|---|---|
| 차 | 아반떼 N **부분변경 전**(CN7N, 2021~2023년식) |
| 내비 버전 | `CN7N.KOR.….261103` (설정 → 일반 → SW 정보/업데이트) |
| NEMESIS | 1.17.2 이상 |
| HMG-API | **1.1.0** (2.0은 안 됩니다) |
| Korea Projection | **1.8.2** |
| Wi-Fi | 내비에 들어 있거나, Korea Projection이 [지원하는 USB 동글](https://github.com/StopDragon/korea-projection#usb-wi-fi-동글) |

**부분변경 모델(CN7N PE)은 내비 프로그램이 달라서 쓸 수 없습니다.** USB가 차, 버전, 순정 파일을 직접 확인하고, 하나라도 다르면 아무것도 바꾸지 않고 멈춥니다.

지금까지 차에서 확인된 것은 **한 대**입니다: CN7N 261103, NEMESIS 1.18.0, HMG-API 1.1.0, Korea Projection 1.8.2, ipTIME AX900MINI (2026-12-30). 그 차에서 돌린 것은 1.0.0 바로 앞 판입니다. 넣는 지도는 같고, 1.0.0에서 더한 확인 절차와 화면 안내는 컴퓨터에서만 시험했습니다.

## 설치

### 1. 준비

1. [NEMESIS](https://github.com/xwtk/hmg_nemesis) → [HMG-API 1.1.0](https://github.com/Open-HMG/HMG-API/releases/tag/v1.1.0) → [Korea Projection 1.8.2](https://github.com/StopDragon/korea-projection/releases/tag/v1.8.2) 순서로 설치합니다. 처음이면 [Korea Projection 설치 가이드](https://github.com/StopDragon/korea-projection/blob/main/docs/install-guide.md)를 따라 하세요. 가이드에는 HMG-API가 "1.1.0 이상"이라고 적혀 있지만 **꼭 1.1.0**을 설치해야 합니다.
2. 동글을 쓰는 차는 NEMESIS Manager → My Packages → **Korea Projection: Wireless for Korean Cars** → **Launch** 화면의 "고급"에서 **USB Wi-Fi 동글 사용**을 켭니다.
3. 같은 화면 맨 위가 초록색 **"무선 프로젝션 준비됨"** 인지 확인합니다. 아니라면 화면의 안내부터 따라 해 주세요.

### 2. USB 만들기

1. [`cn7n-261103-carplay-1.0.0-install.zip`](https://github.com/SHS5029/cn7n-261103-carplay/releases/download/v1.0.0/cn7n-261103-carplay-1.0.0-install.zip)을 받습니다. 초록색 **Code** 버튼이나 "Source code"로 받는 zip은 USB용이 아닙니다.
2. USB 메모리를 **FAT32**로 포맷합니다. **안에 있던 내용은 모두 지워집니다.**
   - Windows: 32GB 이하 USB를 쓰세요. 더 큰 USB는 FAT32로 포맷되지 않을 수 있습니다.
   - Mac: 디스크 유틸리티 → 지우기 → 포맷 **MS-DOS(FAT)**, 방식 **마스터 부트 레코드**
3. zip을 풀고, **안에 든 것을 모두** USB 맨 위에 복사합니다. 폴더째 넣으면 차가 알아보지 못합니다.

```
USB
├─ NEMESIS.data
├─ NEMESIS.sh
├─ README.txt
├─ LICENSE.txt
├─ NOTICE.txt
└─ kp-map
```

### 3. 차에서 실행하기 (정차한 상태에서)

1. 동글이 꽂혀 있으면 시동을 끄고 뺍니다. 동글 사용 설정은 켜 둔 채로 괜찮습니다.
2. 시동을 걸고 내비 화면이 뜨면 USB를 꽂습니다. 실행할지 묻는 영어 창이 뜨면 60초 안에 **Run**을 누릅니다(NEMESIS 1.17은 **Yes**).
3. 결과 창이 뜰 때까지 그대로 둡니다. 시동을 걸고 바로 꽂았다면 **5~8분**, 내비가 켜진 지 5분이 지났다면 1~3분쯤 걸립니다. 화면에 변화가 없어도 진행 중이니 **USB를 빼거나 시동을 끄지 마세요.**
4. **Operation completed successfully**가 나오면 성공입니다. USB를 뺍니다. 동글을 쓰는 차는 시동을 끄고 동글을 꽂은 뒤 다시 시동을 겁니다.
5. 시동을 건 지 3분이 지나면 Korea Projection의 Launch 화면에서 **[재부팅]** 을 누릅니다. 더 일찍 누르면 잠시 뒤 다시 누르라고 나올 수 있습니다. 시동만 껐다 켜면 지도가 적용되지 않을 수 있습니다.

### 4. 아이폰 연결하기

1. 예전 등록을 지웁니다.
   - 아이폰: 설정 → Bluetooth에서 차 옆의 ⓘ → 이 기기 지우기. 설정 → 일반 → CarPlay에도 차가 있으면 지웁니다.
   - 차: 설정 → 기기 연결 → 기기 연결 → 기기 삭제
2. 내비에서 설정 → 기기 연결 → 기기 연결 → **신규 추가**를 누릅니다. 창을 열어 둔 채 아이폰의 Bluetooth 목록에서 차를 고릅니다.
3. 아이폰에 카플레이를 쓸지 묻는 창이 뜨면 허용합니다.
4. 내비에서 **전체 메뉴 → Apple CarPlay**를 누릅니다. 연결돼도 화면이 저절로 넘어가지는 않습니다.

## 잘 안 될 때

| 증상 | 해결 방법 |
|---|---|
| USB를 꽂아도 창이 안 뜸 | FAT32인지, 파일이 USB 맨 위에 있는지 확인하고, 내비 화면이 다 뜬 뒤 뺐다가 다시 꽂으세요. |
| **Operation failed** | 바로 아래에 번호와 이유가 나옵니다. [결과 번호](#결과-번호)를 보세요. |
| 아이폰 Bluetooth 목록에 차가 없음 | 내비의 **신규 추가** 창이 열려 있는 동안에만 보입니다. |
| **차 Wi-Fi(`Hyundai_…`)가 보이는데 아이폰이 안 붙음** | 아이폰 설정 → Wi-Fi → 그 네트워크의 ⓘ에서 **"인터넷 접근 확인"** 을 켜 보세요. 확인된 차에서는 이렇게 해결됐습니다. iOS 버전에 따라 이름이 다를 수 있습니다. |
| 전체 메뉴가 "폰 프로젝션"에서 "Apple CarPlay"로 안 바뀜 | 아직 연결되지 않은 상태입니다. 아이폰 설정 → 일반 → CarPlay에서 차를 누르고 1분쯤 기다려 보세요. 그래도 안 되면 위의 Wi-Fi 항목을 확인하세요. |
| My Packages에 Korea Projection이 두 개 | 정상입니다. **둘 다 필요하니 지우지 마세요.** |
| 노란색 "Compatibility unconfirmed" | 정상입니다. Korea Projection이 260902용으로 표시돼 있어서 나옵니다. |
| 폰 프로젝션 설정에 "등록된 기기가 없습니다" | 정상입니다. 순정 무선 연결이 아니라서 비어 있습니다. |

### 결과 번호

| 번호 | 뜻 | 할 일 |
|---|---|---|
| 9 | USB를 읽지 못함 | `kp-map` 폴더까지 모두 복사했는지 확인하고 다시 꽂기 |
| 10 | busybox 없음 | Korea Projection 1.8.2 설치 확인 |
| 11 | HMG-API가 응답하지 않음 | 재부팅하고 다시 꽂기 |
| 12 | Korea Projection이 설정 중 | 3분 뒤 다시 꽂기 |
| 13 | HMG-API가 1.1.0이 아님 | HMG-API 1.1.0 설치 |
| 14 | 차종이나 내비 버전이 다름 | 이 차에는 쓸 수 없음 |
| 15 | USB 파일이 손상됨 | USB 다시 만들기 |
| 16 | 순정 파일이 다름 | 창에 나온 파일을 바꾸는 다른 패키지나 모드가 있는지 확인 |
| 17 | Korea Projection이 1.8.2가 아님 | Korea Projection 1.8.2 설치 |
| 18 | 지도를 내비에 복사하지 못함 | 재부팅하고 다시 꽂기. 계속되면 아래 "문의"로 알려 주세요 |
| 20 | 지도가 이 차와 맞지 않음 | 넣기 전으로 되돌렸으니 그대로 써도 됨. 아래 "문의"로 알려 주세요 |
| 21 | 지도를 뺐지만 HMG-API 기능이 꺼짐 | 재부팅하고 5분 기다린 뒤 한 번 더 재부팅하면 Korea Projection이 다시 켬. 아래 "문의"로 알려 주세요 |

9~18번은 **차에 아무것도 바뀌지 않은 상태**입니다.

## 되돌리기

[`cn7n-261103-carplay-1.0.0-undo.zip`](https://github.com/SHS5029/cn7n-261103-carplay/releases/download/v1.0.0/cn7n-261103-carplay-1.0.0-undo.zip)을 같은 방법으로 USB에 넣어 실행하고 내비를 재부팅합니다. 지도를 넣기 전 상태로 돌아갑니다. Korea Projection을 먼저 지운 차에서도 됩니다.

- **그 USB를 다시 넣기용으로 쓰려면** 포맷하거나 USB에 있는 `UNDO` 파일을 지우세요. 이 파일이 있으면 계속 되돌리기로 동작합니다.
- 동글을 쓰는 동안 유선 카플레이가 안 되는 것은 이 지도 때문이 아닙니다. Korea Projection 화면의 "고급"에서 동글 사용을 끄면 됩니다.

## 알아 두실 점

- **HMG-API를 1.1.0에서 올리지 마세요.** 이 지도와 Korea Projection 1.8.2는 1.1.0용입니다. 1.1.0을 다시 설치하면 지도가 지워지니, 그때는 이 USB를 다시 실행하세요.
- **내비를 261103보다 새 버전으로 업데이트하면** 이 지도는 쓰이지 않습니다. 새 버전용 지도가 따로 필요합니다.
- Korea Projection은 2026-12-28에 [개발이 끝났습니다](https://github.com/StopDragon/korea-projection). 제작자는 NEMESIS용 `wireless.projection`·`projection.carplay-aa` 패키지로 옮기는 방법을 안내하고 있습니다. 그 패키지를 쓰면 이 USB는 필요 없습니다. Korea Projection과 함께 설치할 수는 없습니다.

## 이 USB가 차에서 하는 일

- HMG-API가 읽는 지도 폴더 하나(`/data/hmgapi/maps/hyundai/cn7n/kor/261103`)를 넣고, HMG-API의 확인 기능으로 이 차와 맞는지 검사합니다. 맞지 않으면 스스로 뺍니다.
- Korea Projection이 남긴 지도 확인 기록을 새 지도에 맞게 고칩니다.
- 작업 폴더 `/data/local/tmp/kp-map`을 만듭니다.
- 순정 시스템 파일과 Korea Projection·HMG-API 프로그램은 바꾸지 않고, 인터넷에 접속하지 않습니다.

## 문의

[이슈](https://github.com/SHS5029/cn7n-261103-carplay/issues)에 USB의 `kp-map/RESULT.txt`와 `kp-map/log` 폴더 안의 파일을 함께 올려 주세요. 내비 버전, 설치된 패키지 버전, 지도 확인 결과만 들어 있고 차대번호, 비밀번호, 휴대폰 정보는 없습니다. 번호 9는 USB에 기록이 남지 않으니 화면 사진을 올려 주세요.

## 라이선스

[AGPL-3.0](LICENSE)입니다. 지도와 이름표는 [HMG-API](https://github.com/Open-HMG/HMG-API)에서, 스크립트 일부는 [Korea Projection](https://github.com/StopDragon/korea-projection)에서 왔습니다. 자세한 출처는 [NOTICE.md](NOTICE.md), 원인과 만드는 방법은 [DEVELOPMENT.md](DEVELOPMENT.md)에 있습니다.
