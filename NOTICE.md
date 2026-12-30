# 출처와 라이선스

이 묶음(USB 스크립트, 지도, 도구, 시험)은 GNU AGPL-3.0으로 배포합니다. 전문은 LICENSE 파일(USB에서는 LICENSE.txt)에 있습니다.
USB에 든 것은 셸 스크립트와 JSON이라 그 자체가 소스입니다. 지도를 만드는 도구와 시험은 함께 배포하는 source 묶음과 https://github.com/SHS5029/cn7n-261103-carplay 에 있습니다.

| 쓴 것 | 저작권과 라이선스 | 어디에 썼나 |
|---|---|---|
| HMG-API 1.1.0, 2.0.0-beta.1 (https://github.com/Open-HMG/HMG-API) | VysseCodes와 기여자, AGPL-3.0 | 지도의 형식, 지점 이름, 261103 빌드의 이름표(PR #610). 2026-12-30에 1.1.0 형식으로 바꿔 아반떼 N용으로 묶음 |
| Korea Projection 1.8.2 (https://github.com/StopDragon/korea-projection) | StopDragon, AGPL-3.0 | NEMESIS.sh의 일부(busybox 찾기, 내비로 복사해 돌기, 설정 중인지 확인, 지도 복사)를 usb-modrollback/NEMESIS.sh와 svc/hotspot.sh에서 가져와 2026-12-30에 고침. 지도 확인 기록 파일의 이름과 규칙도 따름. tests/data는 이슈 #125에 공개된 Car Report에서 지도 부분만 뽑은 것 |
| NEMESIS, projection.carplay-aa (https://github.com/xwtk) | xwtk, AGPL-3.0 | USB 실행 형식을 따르고, 이름표를 대조하는 데 씀(코드는 들어 있지 않음) |

제조사의 파일이나 코드는 들어 있지 않습니다. 순정 파일은 md5 값으로만 비교합니다.
이 묶음은 위 프로젝트들과 현대자동차가 만들거나 보증한 것이 아니며, 어떤 보증도 없이 제공됩니다.
