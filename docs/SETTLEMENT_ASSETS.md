# 정산 화면 SVG 리소스

기준은 Figma `P0 · 회비·정산 (Ready for dev)`의 정산 등록·납부 화면입니다. 원본 SVG의 크기·색을 유지합니다. 새 파일 5개와 기존 파일 3개를 사용합니다.

| 아이콘 | 파일 | 원본 크기 | Figma 노드 | 처리 |
|---|---|---|---|---|
| 닫기 | `assets/group/close.svg` | 20×20 | [468:1883](https://www.figma.com/design/dipwukM8kkC96pfOaqHvd3/?node-id=468-1883) | 기존 파일 재사용 |
| 연결 일정 | `assets/group/settlement_calendar_check.svg` | 20×20 | [468:1893](https://www.figma.com/design/dipwukM8kkC96pfOaqHvd3/?node-id=468-1893) | 원본 추가 |
| 연결 일정 잠금 | `assets/group/settlement_lock.svg` | 18×18 | [468:1898](https://www.figma.com/design/dipwukM8kkC96pfOaqHvd3/?node-id=468-1898) | 원본 추가 |
| 정산 대상 | `assets/group/settlement_users_three.svg` | 18×18 | [468:1909](https://www.figma.com/design/dipwukM8kkC96pfOaqHvd3/?node-id=468-1909) | 원본 추가 |
| 상세 진입 | `assets/group/chevron.svg` | 16×16 | [468:1912](https://www.figma.com/design/dipwukM8kkC96pfOaqHvd3/?node-id=468-1912) | 기존 파일 재사용 |
| 납부 기한 | `assets/group/settlement_calendar_blank.svg` | 18×18 | [468:1927](https://www.figma.com/design/dipwukM8kkC96pfOaqHvd3/?node-id=468-1927) | 원본 추가 |
| 입금 계좌 | `assets/group/settlement_bank.svg` | 20×20 | [468:2251](https://www.figma.com/design/dipwukM8kkC96pfOaqHvd3/?node-id=468-2251) | 원본 추가 |
| 뒤로가기 | `assets/group/back.svg` | 20×20 | [468:2229](https://www.figma.com/design/dipwukM8kkC96pfOaqHvd3/?node-id=468-2229) | 기존 파일 재사용 |

## 범위와 재사용

- 종료된 PR #108 의 정산 SVG 7개를 현재 Figma와 다시 비교했습니다. 7개 모두 원본과 일치하며, 이 중 3개는 기존 저장소 자산과도 바이트가 같아 중복 추가하지 않습니다.
- 현재 디자인의 연결 일정 잠금 아이콘(`468:1898`, 18px)도 원본으로 추가했습니다.
- 후속 UI 추출 시 기존 `settlement_x.svg` → `close.svg`, `settlement_caret_left.svg` → `back.svg`, `settlement_caret_right.svg` → `chevron.svg` 경로를 사용합니다. 이 리소스 PR은 화면·상태·API·라우팅을 연결하지 않습니다.
- `assets/group/`은 이미 pubspec에 등록돼 있습니다. SVG root 크기를 변경하지 않으며 후속 화면에서 위 노드의 원래 표시 크기를 유지합니다.

## 렌더링 확인

다음 명령은 제품 화면이 아닌 리소스 확인용 카탈로그를 렌더링합니다. 각 아이콘의 원본 크기와 확대 모습을 확인할 수 있습니다.

```sh
flutter test --no-pub scripts/capture_settlement_assets.dart --dart-define=SETTLEMENT_ASSETS_DIR=build/settlement_assets
```

![정산 리소스 렌더링](screenshots/settlement-assets/catalog.png)
