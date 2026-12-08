# 회비 목록 UI 확인

- 구성원: [Figma 468:2144](https://www.figma.com/design/dipwukM8kkC96pfOaqHvd3/모아모아?node-id=468-2144)
- 관리자: [Figma 468:2429](https://www.figma.com/design/dipwukM8kkC96pfOaqHvd3/모아모아?node-id=468-2429)

요약·다음 일정 안내·정산 기록을 그리는 UI입니다. 서버 조회, 금액·집계 계산, 목록 선택·정렬, 권한 판단, 실제 납부·이동은 호출자가 연결합니다. 샘플 금액·이름·문구는 테스트 fixture에만 있습니다.

## 로컬 QA

저장소 루트에서 실행합니다.

```sh
flutter test --no-pub test/features/settlement/presentation/settlement_list_view_test.dart
flutter test --no-pub scripts/capture_settlement_list.dart
flutter analyze --no-pub
```

첫 명령은 버튼 콜백·비활성·빈 목록·표시 값 교체·320px/글자 2배/긴 문구를 확인합니다. 두 번째 명령은 앱 테마·Pretendard·SVG를 적용한 구성원/관리자 393px·320px PNG 네 장을 이 폴더에 만듭니다. PNG 저장은 일반 기능 테스트와 분리했습니다.

Figma 원본은 393×852입니다. Flutter 캡처는 이번 변경 범위인 본문 393×788(또는 320×788)입니다. 하단 64px의 기존 앱 탭은 다시 만들지 않았습니다. Figma와 같은 393px에서 본문의 배치·색·아이콘·간격을 대조했고, 글자 렌더링의 픽셀 완전 일치를 보장하는 golden test는 아닙니다.

`SettlementListView`는 비동기 상태를 소유하지 않습니다. 조회 중/실패 화면은 후속 연결에서 공통 로딩·오류 위젯으로 처리합니다. 빈 목록의 문구·동작도 호출자가 `emptyState`로 제공합니다. 정기 회비 설정 등 Figma에서 숨겨진 화면과 디자인이 미확정된 정책은 이번 UI에 추가하지 않았습니다.

앱 라우팅에는 아직 연결하지 않았으므로 일반 앱 실행만으로 이 UI에 진입하지는 않습니다. 위 검증은 실서버나 시뮬레이터 수동 QA가 아닌 로컬 위젯 자동화입니다.
