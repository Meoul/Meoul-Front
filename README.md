<p align="center"><img src="assets/images/app_logo.png" width="120" alt="MEOUL" /></p>

# Meoul-Front

> 머문 곳에는 여운이 남고, 여운은 울림이 되어 닿는다.

머울의 Flutter 클라이언트입니다.

## 시작하기

```bash
flutter pub get
cp env.example.json env.json
flutter run --dart-define-from-file=env.json
```

| 항목 | 버전 |
| --- | --- |
| Flutter | 3.47.6 (stable) |
| Dart | 3.13 이상 |

## 코드 생성

go_router의 타입 라우트, Riverpod의 Provider, Freezed 모델이나 JSON 변환을 정의한 원본을 변경하면 다음 명령을 실행합니다.

```bash
dart run build_runner build
```

작업 중 변경 사항을 자동으로 반영하려면 `dart run build_runner watch`를 사용합니다.
CI에서는 코드를 생성하지 않으므로 원본과 함께 `*.g.dart`, `*.freezed.dart`의 변경 사항도 커밋합니다.

## 폴더 구조

```
lib/
├── main.dart
├── app/             앱 진입, 라우터, 의존성 조립
├── core/            기능과 무관한 기반 (설정, 네트워크, 저장소, 에러, 유틸)
├── design_system/   디자인 토큰과 공용 컴포넌트
├── features/        기능 단위 폴더
│   └── {feature}/
│       ├── data/
│       ├── domain/
│       └── presentation/
└── shared/          여러 기능이 함께 쓰는 위젯, 엔티티, 유틸
```

의존 방향

- feature끼리 직접 import하지 않는다. 같이 써야 하면 `shared`로 올린다
- `presentation`은 `data`를 직접 import하지 않는다
- `domain`에는 Flutter import가 없다
- `design_system`은 feature를 모른다
- 화면 코드에 색상, 간격 리터럴을 쓰지 않고 토큰을 쓴다

## 작업 규칙

| 항목 | 규칙 |
| --- | --- |
| 브랜치 | `main` 배포, `dev` 개발 통합(기본). 작업은 `{type}/{이슈번호}-{요약}`으로 `dev`에서 분기 |
| 커밋 | `{type}(#{이슈번호}): {요약}` 한 줄, 한국어 |
| 이슈 | 템플릿 3종(기능 개발, 버그 수정, 정리 작업) 중 하나, 라벨 필수 |
| PR | 제목 `[Type] 작업 내용`, 본문 맨 위 `Closes #이슈번호` |
| 타입 | `feat` `fix` `refactor` `docs` `chore` `test` `ci` |

라벨은 타입 하나와 영역 하나를 함께 붙입니다. 예: 화면 구현은 `feature` + `screen`.

올리기 전에 아래가 통과해야 합니다. CI도 같은 검사를 돌립니다.

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

PR을 열면 CodeRabbit이 한국어로 리뷰합니다.

이슈는 노션 작업 보드에 자동으로 올라갑니다. 이슈를 만들면 '할 일', 브랜치를 파거나 PR을 열면 '진행 중', PR이 머지돼 이슈가 닫히면 '완료'가 됩니다. 이슈에 마일스톤을 달면 노션 마일스톤 진행률에 함께 잡힙니다.
