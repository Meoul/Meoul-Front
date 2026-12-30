# Meoul-Front 에이전트 지침

## 프로젝트와 실행

- 머울의 Android·iOS Flutter 클라이언트다. 명령은 이 저장소 루트에서 실행한다.
- CI는 Flutter `3.47.6` stable을 사용한다. Dart SDK 제약은 `pubspec.yaml`의 `^3.10.0`을 따른다.
- 의존성 설정과 로컬 실행은 [README](README.md)를 따른다. `env.json`이 없을 때만 `env.example.json`을 복사한다.
- 코드 생성 대상이 바뀌면 `dart run build_runner build`를 실행한다. `*.g.dart`, `*.freezed.dart`는 직접 편집하지 않고 원본과 같은 커밋에 포함한다.

## 구조와 의존 방향

- `lib/app/`에서 앱 부트스트랩, 타입 라우트, 가드, 의존성 주입을 조립한다. feature 간 화면 이동은 앱 라우터로 연결한다.
- `core/`는 위치·권한·네트워크 같은 기술 인프라를 맡으며 머울의 기능 규칙을 담지 않는다.
- `design_system/`은 `core/util/`만 참조한다. `shared/`는 `core/`만 참조하며 공용 도메인 코드는 순수 Dart로 유지한다.
- 각 feature는 `design_system/`, `shared/`, `core/`를 사용할 수 있다. 다른 feature의 화면·컨트롤러·구현을 직접 import하지 않는다.
- feature 안에서는 `presentation → domain ← data` 방향을 지킨다. `presentation`은 `data`를 직접 import하지 않는다.
- `domain`은 순수 Dart로 유지하고 DTO는 `data/` 경계에서 엔티티로 변환한다.
- 여러 feature가 쓰는 엔티티·저장소 인터페이스·mock은 각각 `shared/entity/`, `shared/repository/`, `shared/data/`에 둔다. 전용 코드는 해당 feature에 둔다.
- 새 feature는 필요한 폴더만 만든다. 외부에서는 각 폴더의 공개 barrel을 `package:meoul/...` 경로로 import한다.
- 컨트롤러는 저장소 인터페이스를 호출한다. 여러 저장소를 묶거나 규칙을 판정할 때 UseCase를 둔다.
- mock과 실 API 구현의 선택은 `app/di/`에서 한다. mock으로 지연·실패·빈 결과를 재현할 수 있게 한다.
- 운영자 여부는 서버가 반환한 `User.role`로만 판단한다. H 그룹 화면 진입은 `app/router/guards.dart` 한 곳에서만 제한한다.
- 위젯에 `if (isAdmin)`을 두지 않는다. G1 설정의 관리자 섹션 노출 여부는 라우터 가드와 같은 `isAdminProvider` 하나로 결정한다.

## 화면과 코드

- 화면 작업은 이슈의 Figma 화면 ID에서 시작한다. 모양은 Hi-fi, 동작과 예외는 기능 명세서, API 경계는 API 명세서를 따른다.
- 시안과 명세가 엇갈리면 화면 ID와 동작 차이를 기록한다.
- `design_system/theme/`의 시맨틱 토큰과 공용 위젯을 먼저 사용한다. 화면에 색상·간격 리터럴을 두지 않는다.
- 화면 파일명은 `b5_resonance_screen.dart`처럼 Figma ID를 포함한다. 상태 변형은 컨트롤러에 둔다.
- 시트·모달은 `_sheet.dart`·`_modal.dart`로 구분하고 라우트를 주지 않는다.
- 파일명은 `snake_case.dart`, 폴더는 소문자 단수형, 클래스는 `UpperCamelCase`, 변수·함수는 `lowerCamelCase`를 사용한다.
- `const` 생성자와 `StatelessWidget`을 우선한다. 로그는 로거로 남기고, 주석은 코드에서 알기 어려운 이유만 짧게 적는다.

## 검증

- PR을 올리기 전에 아래 명령으로 로컬에서 미리 검증하고 결과를 보고한다.
- [CI](.github/workflows/ci.yml)는 `dev`·`main` 대상 PR을 열거나 열린 PR의 작업 브랜치에 커밋을 추가로 푸시할 때 자동 실행된다. 머지로 대상 브랜치가 갱신되면 `push` 이벤트로 다시 실행된다.

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

- 공용 컴포넌트의 골든 테스트와 검토한 기준 이미지는 같은 PR에 포함한다. 기준 이미지는 Ubuntu 24.04 x64와 Flutter 3.47.6에서 생성하고 비교한다. 기본 CI는 렌더링을 검증하고 [골든 워크플로](.github/workflows/design-system-goldens.yml)에서 픽셀을 비교한다. [골든 테스트 안내](test/design_system/README.md)를 따른다.

## 이슈와 PR

- 작업 전 [.github/ISSUE_TEMPLATE/](.github/ISSUE_TEMPLATE/)의 세 양식 중 하나로 이슈를 만든다.
  - [기능 개발](.github/ISSUE_TEMPLATE/feature.md) · [버그 수정](.github/ISSUE_TEMPLATE/bug.md) · [정리 작업](.github/ISSUE_TEMPLATE/chore.md)
- 이슈 제목은 `[Type] 제목` 형식으로 쓴다. 작업자 본인을 담당자로 지정하고 타입 라벨·영역 라벨·마일스톤을 붙인다.
- 이슈 하나에 브랜치 하나와 PR 하나를 연결한다.
- `dev`에서 `{type}/{issue-number}-{summary}`로 분기해 `dev`로 PR을 올린다. `main`은 배포 브랜치다.
  - 브랜치명 예시 `docs/4-agents-md`
- 커밋은 `{type}(#{issue-number}): {요약}` 한 줄로 쓴다. 타입은 소문자, 요약은 한국어 50자 이내로 쓰고 마침표는 생략한다.
  - 커밋 메시지 예시 `docs(#4): 프론트 AGENTS.md 추가`
- PR 제목은 `[Type] 작업 내용` 형식을 쓴다. [PR 템플릿](.github/PULL_REQUEST_TEMPLATE.md)에 맞춰 작성하고 PR 본문 상단의 ‘관련 이슈’ 섹션에 `Closes #이슈번호`를 넣는다.
- PR에도 관련 이슈와 같은 타입 라벨·영역 라벨·마일스톤을 붙인다.
- 화면 변경은 Before/After를 첨부하고, 구조 변경은 템플릿의 구조 체크리스트를 작성한다. CI 통과·사람 리뷰 승인 1명 이상·리뷰 대화 해결 후 머지한다.
