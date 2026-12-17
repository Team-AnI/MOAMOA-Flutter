# MOAMOA Flutter 팀 공용 에이전트 규칙

팀원 모두가 같은 기준으로 작업하도록 AI 에이전트(Claude Code 등)가 읽는 규칙입니다.
개인 설정은 `CLAUDE.local.md` 에 두고, 커밋에 들어가지 않게 각자 로컬에서 챙깁니다.

## 프로젝트

- Flutter 앱(Dart SDK `^3.13.7`). 상태관리 Riverpod(Inline 선언), 모델 freezed·json_serializable, 통신 dio, 화면 이동 go_router.
- 구조는 Feature First + Layered Architecture 입니다. 자세한 내용은 `docs/ARCHITECTURE.md`.
  - `lib/features/<기능>/{presentation,domain,data}`, 공통 코드는 `lib/core`, 앱 설정·라우터·테마는 `lib/app`.
  - 의존 방향은 presentation → domain ← data 입니다. domain 은 Flutter·dio·HTTP 상태 코드를 모릅니다.

## 자주 쓰는 명령

| 명령 | 하는 일 |
| --- | --- |
| `make setup` | 개발 환경 점검, 의존성 설치, git hooks 설치 |
| `make gen` | 코드 생성(freezed·json_serializable). 결과 `.g.dart`·`.freezed.dart` 는 커밋합니다 |
| `make check` | CI 와 같은 검사(`dart format` 검사, `flutter analyze`, `flutter test`) |

- git hooks: `commit-msg` 가 브랜치의 이슈 번호를 커밋 제목 끝에 붙이고, `pre-push` 가 format·analyze 를 검사합니다(`PRE_PUSH_TEST=1` 이면 test 도).
- `scripts/start.sh`·`scripts/pr.sh`(`make start`·`make pr`)는 기준 브랜치가 `main` 으로 되어 있습니다. develop 작업은 아래 브랜치 규칙대로 직접 만들고 `gh pr create --base develop` 을 씁니다.

## 브랜치·커밋·PR

- 포크 방식입니다. `origin` 은 본인 포크, `upstream` 은 `Team-AnI/MOAMOA-Flutter`. 작업 브랜치는 `upstream/develop` 에서 만들고 PR 의 base 는 `develop` 입니다.
- 브랜치 이름: `<type>/#<이슈번호>-<영문-설명>` (type: `feature`·`fix`·`refactor`·`chore`·`docs`).
- 커밋·PR 제목: `<type>: <설명> (#이슈번호)`. type 은 `feat` `fix` `refactor` `style` `design` `test` `docs` `chore` `ci` `rename` `remove`. CI 가 PR 제목 형식을 검사합니다.
- PR 본문은 `.github/pull_request_template.md` 양식을 따르고, Assignee 는 본인으로 둡니다.
- 최종 리뷰어 규칙.
  1. PR 하나에 목적 하나. UI · 도메인 · 엔드포인트는 각각 다른 PR 로 올립니다. 엔드포인트도 하나씩 떼어도 동작하게 나눕니다.
  2. 처음 작업은 커밋 1개로 합칩니다. 이후 리뷰 반영은 지적 하나당 커밋 하나로 나눕니다. 리뷰어가 커밋 하나만 보고 그 지적이 어떻게 고쳐졌는지 알 수 있게 합니다.
  3. 앞 PR 이 머지돼야 진행되는 PR 은 draft 로 두고 본문에 "#N 머지 후 리뷰" 라고 적습니다.
- PR 을 만들기 전에 `git diff --stat upstream/develop...HEAD` 로 바뀐 파일이 한 층(data / domain / presentation)에만 있는지 확인합니다.
- 커밋하지 않는 것: `pubspec.lock`, 임시·디버그 코드, 개발용으로 고정한 값, 개인 파일(`CLAUDE.local.md` 등).

### PR 진행 순서

1. PR 은 항상 **draft** 로 만듭니다.
2. 리뷰 봇(`gemini-code-assist`) 리뷰가 달리면 지적을 하나씩 검토합니다. 고칠 것은 지적 하나당 커밋 하나로 고치고, 고치지 않을 것은 이유를 답글로 남긴 뒤 봇 스레드를 resolve 합니다. 봇이 할당량 초과 등으로 리뷰하지 못하면 사람에게 알리고 진행 여부를 묻습니다.
3. 봇 지적을 다 처리하면 **Ready for review** 로 바꿉니다. 앞 PR 이 아직 머지되지 않았으면 draft 로 둡니다.
4. Ready 가 되면 CODEOWNERS(`@Team-AnI/moamoa-reviewers`)로 리뷰어가 자동 지정됩니다.
   - 중간 리뷰어: `@Team-AnI/moamoa-reviewers` 중 작성자를 뺀 FE 2명.
   - 최종 리뷰어: `SangWook16074`. 중간 리뷰어가 승인한 뒤 최종 리뷰어가 봅니다.
   - 문서(`.md`)만 바꾸는 PR 은 중간 리뷰어를 거치지 않고 최종 리뷰어에게 바로 리뷰를 요청합니다.
5. 리뷰 스레드에 고친 내용을 답할 때는 커밋 해시만 쓰지 않고 커밋 링크를 답니다. 예: `[1a2b3c4](https://github.com/Team-AnI/MOAMOA-Flutter/pull/<PR 번호>/commits/<커밋 전체 해시>) 에서 …`

## 코드 컨벤션

원문은 `docs/code-style-guide.md` 입니다. develop 에 없으면 `git show upstream/main:docs/code-style-guide.md` 로 봅니다. 새 클래스·Provider·ViewModel 을 쓰기 전에 원문을 다시 엽니다.

- 생성자 인자는 항상 이름 있는 `required` 입니다(private 위젯도 같음). 의존성은 초기화 리스트로 private 필드에 넣고, 인자 이름은 타입이 드러나게 씁니다.
  `NoticeRepositoryImpl({required NoticeRemoteDataSource noticeRemoteDataSource}) : _noticeRemoteDataSource = noticeRemoteDataSource;`
- Repository 인터페이스는 `abstract interface class`. UseCase 는 `XxxParams` + 추상 `Xxx` + `XxxImpl` 을 한 파일에 둡니다.
- Entity·Model·Request·State 는 freezed. 데이터 모델은 `data/models/*_model.dart`, 변환은 `extension XxxModelX { Xxx toEntity() }`.
- DataSource 인자는 `XxxRequest` 로 받습니다. 경로 변수는 `@JsonKey(includeToJson: false)`, 일부만 보내는 수정은 `@JsonKey(includeIfNull: false)`.
- `DioException` 은 Repository 구현체에서 도메인 예외로 바꿉니다. UseCase·ViewModel·화면은 dio 를 모릅니다. 화면에는 예외 객체가 아니라 메시지만 보여줍니다.
- Riverpod 은 코드 생성(`@riverpod`) 없이 Inline 으로 선언합니다. `pubspec.yaml` 에 `riverpod_generator` 가 있고 Makefile `gen` 설명에 riverpod 이 적혀 있어도 쓰지 않습니다. family 키는 freezed 값 객체로 받고(record typedef 금지), ViewModel 은 키 객체를 그대로 받습니다.
- 위젯
  - `_buildXxx()` 헬퍼 메서드 대신 위젯 클래스로 나눕니다. `build()` 가 50줄 또는 3~4 단계 중첩을 넘으면 나누되, 화면에서 한 단계만 나눕니다.
  - `build()` 안에서 값을 계산하지 않습니다. 표시용 문구·색은 extension getter 로 둡니다.
  - `ref` 로 읽을 수 있는 값은 위젯 인자로 받지 않습니다. 값만 넘기는 중간 위젯이나 상태 없는 `StatefulWidget` 은 만들지 않습니다.
- 파일 하나에 public 클래스 하나. import 는 `dart:` → `package:` → 상대 경로 순서, 그룹 사이 빈 줄. 문자열은 작은따옴표.
- 테스트는 직접 만든 Fake 를 씁니다(mocktail 사용 안 함). 모든 `test`·`testWidgets` 는 대상별 `group` 안에 두고, 설명은 한국어로 "조건 + 행동 + 기대 결과" 를 `~한다`·`~된다` 로 끝냅니다.

## 상태관리 구조 원칙

- 서버 응답을 그대로 보여주는 화면이면 `FutureProvider` 를 씁니다. 처음 불러온다는 이유만으로 `AsyncNotifier` 를 쓰지 않습니다.
- 제출·삭제·읽음 처리 같은 동작은 Provider 단위로 따로 나눕니다.
- Provider 를 ViewModel 모양에 맞추느라 구조를 복잡하게 만들지 않습니다. 단순한 구조로 풀리는지부터 봅니다.

## 범위 기준

- P0 범위가 문서마다 다르면 PRD 7.1 → API 명세서 본문·후순위 표 → GitHub 마일스톤 순서로 확인합니다. Figma 의 `[P0]`·`[P1]` 라벨은 참고만 합니다.
- Figma 와 API 명세가 다르면 BE 명세를 따르고, PR 본문에 "Figma 와 다르게 둔 부분" 으로 적습니다.

## 화면 검증

- 화면 PR 은 앱을 실제 기기 화면에서 띄워 확인하고, Figma 와 상태별(빈 상태·오류·시트·팝업·데이터가 많을 때)로 대조합니다.
- 기기는 `flutter devices` 로 보고 기본값을 씁니다. macOS 는 실행 중인 iOS 시뮬레이터, Windows 는 실행 중인 Android 에뮬레이터입니다. 기본값에 맞는 기기가 없을 때만 사람에게 어느 기기로 할지 묻습니다. PR 본문에 확인한 기기 이름을 적습니다.
- 위젯 테스트 캡처는 상태바·안전영역이 없어 실제 기기에서만 생기는 문제를 놓칩니다. 예: 전체 높이 bottom sheet 는 `useSafeArea: true` 가 필요합니다.
- PR 본문의 📸 칸을 비우지 않습니다.

## 리뷰

- 실제 문제(버그·명세 위반·컨벤션 위반) 1~3개로 추립니다. 색 미세 차이·문구 같은 것은 빼거나 본문 한 줄로 둡니다.
- 버그가 없는지와 별도로 "왜 이 구조인지, 왜 이 객체를 넘기는지" 를 봅니다. 의존 방향, 레이어 위치, 객체 전달 방식, 책임 경계, Fake 로 바꿀 수 있는 경계인지.
- 코멘트는 질문형 + 대안 한 줄. 막을 버그가 없으면 Approve.
- 로컬에서 PR 을 받아 analyze·test 를 돌려 확인합니다. 기존 브랜치를 건드리지 않게 임시 `git worktree` 에서 합니다.

## AI 에이전트 작업 규칙

- 커밋·PR·코멘트에 AI 워터마크(`Co-Authored-By: Claude …`, "Generated with Claude Code", 세션 링크)를 넣지 않습니다.
- 사람이 요청하지 않은 수정·커밋·push 를 하지 않습니다. push 는 본인 포크(`origin`)에만 합니다.
- 브랜치를 합치지 않습니다(임시 worktree 나 `--no-commit` merge 포함). 빌드·테스트는 지정된 브랜치 그대로 합니다. 최신 develop 과의 충돌 확인은 `git merge-tree` 까지만 합니다.
- GitHub 이슈·PR·코멘트는 초안을 먼저 보여주고 승인받은 뒤 올립니다. 남의 리뷰 스레드를 임의로 resolve 하지 않습니다.
- 리뷰가 가리킨 것만 최소로 고칩니다. 같은 컨벤션 위반이 다른 파일에도 있으면 함께 맞춥니다.
- `git add -A`·`git add -f` 대신 파일을 지정해서 add 합니다.
- `flutter` 명령이 `pubspec.lock` 이나 `analysis_options.yaml` 을 바꾸면 커밋 전에 되돌립니다.
- 이메일·전화번호 같은 개인정보를 커밋·PR·코멘트에 쓰지 않습니다.
