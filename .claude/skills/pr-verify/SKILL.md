---
name: pr-verify
description: PR 을 올리기 전에 바뀐 기능을 로컬 기기(iOS 시뮬레이터·Android 에뮬레이터·실기기)에서 시나리오대로 직접 실행해 동작을 확인하고, 그 과정을 녹화한 MP4·미리보기 GIF·단계별 캡처를 붙여 draft PR 을 만듭니다. 리뷰 봇 지적을 처리한 뒤 Ready for review 로 바꾸는 데까지 이어집니다. 사람이 /pr-verify 로 부를 때만 씁니다.
argument-hint: "[PR 번호 (이미 만든 PR 의 본문 갱신·봇 리뷰 처리부터 이어갈 때)]"
disable-model-invocation: true
allowed-tools: Bash(flutter devices *) Bash(dart run ${CLAUDE_SKILL_DIR}/scripts/verify.dart *)
---

# /pr-verify — 기기에서 직접 돌려 보고 증거를 붙여 PR 올리기

목적은 리뷰어가 보기 전에 **바뀐 기능이 실제 기기에서 끝까지 동작하는지** 에이전트가 직접 눌러 확인하는 것입니다. MP4 는 그 증거입니다. 시나리오가 하나라도 실패하면 PR 을 만들지 않고 원인부터 보고합니다.

팀 규칙(브랜치·커밋·PR 제목 형식, PR 진행 순서, 코드 컨벤션, AI 작업 규칙)은 저장소 루트 `CLAUDE.md` 에 있고, 이 스킬은 그 규칙을 따릅니다. 여기에는 PR 을 만들 때만 필요한 내용을 적습니다. 특히: 워터마크 금지, 게시 전 사람 승인, push 는 본인 포크에만, 검증하려고 `lib/` 코드를 고치지 않기.

`$ARGUMENTS` 에 PR 번호가 있으면 그 PR 을 이어서 처리합니다. 본문에 검증 영상이 없으면 3~9단계로 본문을 갱신하고, 있으면 10단계(봇 리뷰 처리)부터 합니다. 없으면 현재 브랜치로 새 PR 을 만듭니다.

## 0. 준비물 (처음 한 번)

- `integration_test` 는 `pubspec.yaml` 개발 의존성에 들어 있습니다.
- Android 녹화: `adb`(Android SDK platform-tools)가 PATH 에 있어야 합니다.
- `ffmpeg` 가 있으면 MP4 를 줄이고 GIF 를 만듭니다(macOS `brew install ffmpeg`, Windows `winget install ffmpeg`). 없으면 원본 MP4 만 씁니다.

## 1. PR 규칙 확인

```bash
git fetch upstream develop
git log --oneline upstream/develop..HEAD
git diff --stat upstream/develop...HEAD
```

- 바뀐 파일이 data / domain / presentation 중 **한 층**에만 있는지, 커밋이 1개인지(리뷰 반영 커밋은 회차당 1개), 브랜치 이름이 `<type>/#<이슈>-<설명>` 인지 확인합니다.
- 어긋나면 멈추고 사람에게 알립니다. 임의로 커밋을 합치거나 나누지 않습니다.
- 앞 PR 에 기대는 PR 인지 확인합니다. 그렇다면 봇 리뷰를 처리한 뒤에도 앞 PR 이 머지될 때까지 draft 로 둡니다.

## 2. 정적 검사

`make check` (Windows 에 make 가 없으면 `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, `flutter test`). 실패하면 멈춥니다.

## 3. 기기 고르기

`flutter devices` 로 목록을 보여주고 **사람에게 어느 기기로 할지 묻습니다.** 임의로 고르지 않습니다.
- 녹화·캡처가 되는 기기: iOS 시뮬레이터, Android 에뮬레이터·실기기.
- iOS 실기기·데스크톱·웹은 테스트만 돌고 영상이 남지 않습니다. 그래도 쓰겠다고 하면 PR 본문에 "영상 없음" 을 적습니다.

## 4. 검증 시나리오 표 만들기

diff 와 연결된 이슈를 보고 바뀐 기능을 사람이 누르는 순서대로 적습니다.

| # | 화면·상태 | 할 동작 | 기대 결과 |
| --- | --- | --- | --- |
| 1 | 투표 만들기 (빈 상태) | 아무것도 입력하지 않고 저장 | 빈 항목마다 오류 문구 |

- 기대 결과의 기준은 PRD 7.1 → API 명세서 → Figma 순서입니다. Figma 와 API 명세가 다르면 명세를 따르고, 그 부분을 PR 본문 "리뷰 요청 사항" 에 "Figma 와 다르게 둔 부분" 으로 적습니다.
- 정상 흐름과 함께 빈 상태·오류·권한(관리자/구성원)·경계값처럼 이 PR 이 다루는 상태를 넣습니다.
- 표를 사람에게 보여주고 빠진 단계가 없는지 확인받은 뒤 다음으로 갑니다.

## 5. 시나리오 테스트 쓰기

[templates/pr_verify_test.dart.tmpl](templates/pr_verify_test.dart.tmpl) 을 `integration_test/pr_verify_test.dart` 로 복사해 표의 단계대로 채웁니다. 이 파일은 `.gitignore` 에 있어 커밋되지 않습니다.

- 화면이 라우터에 연결돼 있으면 앱 전체를, 아니면 그 화면을 `MaterialApp(theme: AppTheme.light, home: ...)` 으로 바로 띄웁니다. `go_router` 를 쓰는 화면은 `MaterialApp.router` 에 임시 `GoRouter` 를 넣습니다.
- 서버 대신 `test/features/<기능>/fakes/` 의 Fake 를 `ProviderScope` override 로 넣습니다(상대 경로 import). 서버 연결 PR 을 실서버로 보려면 사람에게 테스트 계정과 주소를 받고 `--dart-define` 을 넘깁니다.
- 같은 시나리오 안에서 데이터(Fake·역할)를 바꿔 화면을 다시 띄울 때는 `ProviderScope(key: UniqueKey(), ...)` 로 새 컨테이너를 만듭니다. 그냥 다시 `pumpWidget` 하면 이전 Provider 상태가 남아 바꾼 데이터가 보이지 않습니다.
- 단계마다 `_step(act:, check:)` 를 씁니다. `check` 의 `expect` 가 실제 검증입니다. 화면 모양만 찍고 넘어가지 않습니다.
- `group`·`testWidgets` 설명은 팀 테스트 컨벤션대로 한국어 "조건 + 행동 + 기대 결과" 를 `~한다`·`~된다` 로 끝냅니다. 캡처 이름(`_step` 의 두 번째 인자)은 시나리오 표의 화면·상태와 맞춥니다.
- 검증하려고 `lib/` 에 key 를 추가하는 등 제품 코드를 고치지 않습니다. 텍스트·아이콘·위젯 타입으로 찾습니다.

## 6. 실행·녹화

```bash
dart run ${CLAUDE_SKILL_DIR}/scripts/verify.dart --device <기기 id> --name <PR번호 또는 브랜치> [-- --dart-define=...]
```

- 처음 실행은 앱 빌드 때문에 몇 분 걸립니다. 녹화는 테스트가 `PR_VERIFY_RECORD_START` 를 출력할 때 시작하므로 빌드 시간은 영상에 들어가지 않습니다.
- 결과는 `build/pr-media/<이름>/` 의 `result.json` 에 모입니다(`verify.mp4`, `preview.gif`, `shots/`, `flutter_test.log`).
- **실패하면 여기서 멈춥니다.** 실패한 단계, 기대와 실제, 로그 위치를 사람에게 보고합니다. 시나리오를 고쳤다면 고친 내용이 파일에 들어갔는지 확인한 뒤 다시 돌립니다. 테스트를 느슨하게 고쳐 통과시키지 않습니다.

## 7. 결과 눈으로 확인

`shots/` 의 캡처를 한 장씩 열어 표의 기대 결과·Figma 와 맞는지 봅니다. 상태바·안전영역과 겹침, 잘린 글자, 시트 높이처럼 `expect` 로 못 잡는 것을 여기서 찾습니다. 어긋난 곳은 PR 본문의 "리뷰 요청 사항" 에 적거나 사람에게 먼저 알립니다.

## 8. PR 제목·본문 초안

- 제목: `<type>: <설명> (#이슈번호)`. type 은 이슈 제목 앞의 `[FEAT]`·`[FIX]`·`[DESIGN]`·`[DOCS]`·`[CHORE]` 등을 소문자로 바꾼 것을 기본으로 합니다.
- 라벨·마일스톤은 연결된 이슈와 같게 붙입니다(`gh issue view <번호> --json labels,milestone`). Assignee 는 본인.
- 본문은 `.github/pull_request_template.md` 의 칸을 모두 채웁니다.
  - **📌 관련 이슈**: `close #이슈`. 한 이슈를 여러 PR 로 나눠 올리면 마지막 PR 만 `close` 하고, 나머지는 `- #이슈 (나눠 올리는 PR 중 하나라 닫지 않습니다)`.
  - **✨ 작업 내용**: 무엇을 왜 바꿨는지, 어느 층(data / domain / presentation)인지. 앞 PR 에 기대면 맨 위에 `> #N 머지 후 리뷰 부탁드립니다.` 를 적습니다.
  - **📸 스크린샷**: 아래 형식. 이 단계에서는 로컬 파일 경로로 둡니다.
  - **💬 리뷰 요청 사항**: 고민한 점, Figma 와 다르게 둔 부분, 이번에 확인하지 못한 것(한계).
  - **✅ 체크리스트**: 실제로 한 것만 체크합니다.

```markdown
## 📸 스크린샷 (UI 변경 시)
검증 기기: <기기 이름> · 데이터: <Fake | 실서버>

| 미리보기 | 영상 |
| :---: | --- |
| <img src="<preview.gif 주소>" width="260"> | [검증 영상 MP4](<verify.mp4 주소>) |

### 검증 시나리오
| # | 동작 | 기대 결과 | 결과 |
| --- | --- | --- | --- |
| 1 | ... | ... | ✅ |

<details><summary>단계별 캡처</summary>

| 01-... | 02-... |
| :---: | :---: |
| <img src="<캡처 주소>" width="220"> | <img src="<캡처 주소>" width="220"> |

</details>
```

초안(제목·본문·라벨)과 `preview.gif` 를 사람에게 보여주고 **"올려줘" 같은 명시적 승인**을 받습니다.

## 9. 미디어 올리기 + draft PR 만들기 (승인 뒤)

```bash
dart run ${CLAUDE_SKILL_DIR}/scripts/publish.dart --name <6번과 같은 이름>
```

- 본인 포크(`origin`)의 `pr-media` 브랜치에 올리고 파일별 raw 주소를 출력합니다. 작업 브랜치는 바뀌지 않습니다. 출력된 주소로 본문의 로컬 경로를 바꿉니다.
- 새 PR 은 **항상 draft** 로 만듭니다.
  `gh pr create -R Team-AnI/MOAMOA-Flutter --base develop --head <포크 owner>:<브랜치> --draft --title "<제목>" --body-file <본문> --assignee @me --label <라벨> --milestone "<마일스톤>"`
- 이미 있는 PR 이면 `gh pr edit <번호> -R Team-AnI/MOAMOA-Flutter --body-file <본문>`.
- GitHub 본문에서 바로 재생되는 영상이 필요하면, 사람이 PR 웹 편집창에 `verify.mp4` 를 끌어다 놓으면 됩니다(10MB 이하).

## 10. 봇 리뷰 처리 → Ready for review

리뷰 봇(`gemini-code-assist`)은 PR 을 만든 뒤 몇 분 안에 리뷰를 남깁니다.

```bash
gh api repos/Team-AnI/MOAMOA-Flutter/pulls/<번호>/comments --jq '.[] | select(.user.login | startswith("gemini")) | {id, path, line, body}'
gh api repos/Team-AnI/MOAMOA-Flutter/issues/<번호>/comments --jq '.[] | select(.user.login | startswith("gemini")) | .body'
```

- 아직 리뷰가 없으면 사람에게 알리고 멈춥니다. 나중에 `/pr-verify <번호>` 로 이어갑니다. 봇이 할당량 초과로 리뷰하지 못했다는 댓글이 있으면 사람에게 진행 여부를 묻습니다.
- 지적마다 코드를 열어 실제 문제인지 확인합니다. 봇은 Dart 최신 문법(예: `?value` null-aware 요소)을 오류로 잘못 보는 경우가 있습니다.
  - 고칠 것: 모두 모아 **커밋 1개**로 고치고 2·6단계 검사를 다시 통과시킵니다.
  - 고치지 않을 것: 근거(코드 위치, 명세, 테스트)를 짧게 정리합니다.
- 답글 초안(지적별 "고침 + 커밋 해시" 또는 "고치지 않는 이유")을 사람에게 보여주고 승인받은 뒤, push 하고 답글을 달고 봇 스레드를 resolve 합니다. 사람 리뷰어 스레드는 resolve 하지 않습니다.
- 봇 지적을 다 처리했고 앞 PR 에 기대지 않으면 사람에게 확인받고 `gh pr ready <번호> -R Team-AnI/MOAMOA-Flutter` 로 Ready for review 로 바꿉니다. CODEOWNERS 로 리뷰어가 자동 지정됩니다(중간 리뷰어 = 작성자를 뺀 FE 2명, 최종 리뷰어 = `SangWook16074`).
- 앞 PR 이 아직 머지되지 않았으면 draft 로 두고, 그렇다고 보고합니다.

## 11. 정리

- `integration_test/pr_verify_test.dart` 는 지웁니다(다시 검증할 일이 남았으면 사람에게 묻고 둡니다).
- `flutter` 명령이 바꾼 `pubspec.lock`·`analysis_options.yaml` 과, iOS 빌드가 자동으로 고친 `ios/Runner.xcodeproj/project.pbxproj`(최소 iOS 버전 등)처럼 PR 과 무관한 `ios/`·`android/` 변경은 되돌립니다.
- `git status` 에 PR 과 무관한 변경이 남지 않았는지 확인하고, 결과(PR 주소, draft/Ready 상태, 통과한 단계 수, 영상 주소, 남은 봇 지적)를 짧게 보고합니다.
