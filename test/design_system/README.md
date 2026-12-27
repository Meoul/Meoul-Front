# 디자인 시스템 골든 테스트

공용 컴포넌트의 크기, 간격, 색상과 상태별 모양은 [포롱](https://www.figma.com/design/0l1Tckx1vBoVaEr6M0bJSd/머울?node-id=2476-7142&m=dev)의 실제 화면과 대조한다.
토큰 정의는 [디자인 시스템 Re](https://www.figma.com/design/0l1Tckx1vBoVaEr6M0bJSd/머울?node-id=1966-14839&m=dev)를 참고한다.

## 검증 범위

[골든 테스트](golden_test.dart)는 공용 컴포넌트 **15종**과 기존 아이콘을 검증한다.
8개 그룹마다 라이트·다크 이미지를 한 장씩 생성하므로 기준 이미지는 총 **16장**이다.
파일명은 `inputs_light.png`, `inputs_dark.png`처럼 그룹명 뒤에 테마를 붙인다.

| 그룹 | 검증 대상 |
| --- | --- |
| `icons` | 기존 아이콘 전체(`MeoulIcons.values`) |
| `buttons` | `MeoulButton`, `MeoulIconButton` |
| `inputs` | `MeoulTextField`, `MeoulSelectField`, `MeoulSearchField` |
| `controls` | `MeoulOptionChip`, `MeoulRadio`, `MeoulBadge`, `MeoulDatePlace` |
| `tracks` | `MeoulTrackRow` |
| `tabs` | `MeoulSegmentTab`, `MeoulBottomTabBar` |
| `nav_bar` | `MeoulNavBar` |
| `chips` | `MeoulTimerChip`, `MeoulCandyChip` |

선택한 곡 카드(C2), 유료 꾸미기 옵션(C3·D4), 음악 재생 UI(B5·E2-b)는 각 feature에서 다룬다.
곡 목록의 앨범 이미지는 네트워크에 의존하지 않도록 테스트용 그라데이션으로 고정했다.

## macOS 기준 이미지 생성과 검토

Flutter 3.47.6 stable과 앱에 포함된 Pretendard, Inter, SVG를 사용한다.
저장소 루트에서 `flutter test`를 실행하면 위젯 동작과 두 테마의 렌더링을 검증한다.
macOS에서는 `test/design_system/goldens/`의 기준 이미지와 픽셀도 비교한다.

기준 이미지를 처음 만들거나 의도적으로 디자인을 변경했을 때만 아래 명령으로 갱신한다.

```sh
flutter test --update-goldens test/design_system/golden_test.dart
```

변경된 PNG를 포롱 시안과 대조하고 아래 명령으로 다시 비교한다.
검토한 기준 이미지는 컴포넌트와 같은 PR에 포함한다.

```sh
flutter test test/design_system/golden_test.dart
```

### macOS 기기가 없는 경우

기준 이미지가 없거나 다르면 PR의 [Design system goldens](../../.github/workflows/design-system-goldens.yml) 워크플로에서 비교가 실패한다.
후보 이미지를 생성해도 해당 실행의 실패 상태는 유지된다.

1. 후보 이미지 생성이 끝나면 실행 결과에서 `meoul-goldens-macos` 아티팩트를 내려받는다.
2. 압축을 풀고 `goldens/`의 후보 이미지를 포롱 시안과 대조한다. `failures/`가 있으면 차이 이미지도 확인한다.
3. 검토한 PNG만 `test/design_system/goldens/`에 반영하고 같은 PR에서 다음 비교가 통과하는지 확인한다.

## Windows와 Linux에서 미리보기

아래 두 명령은 각각 `build/golden_preview/`에 이미지를 생성하고 같은 환경에서 다시 비교한다.
이 경로는 Git에서 제외된다. 미리보기 이미지를 macOS 기준 이미지로 사용하지 않는다.

```sh
flutter test --update-goldens test/design_system/golden_test.dart
flutter test --dart-define=MEOUL_GOLDEN_PREVIEW=true test/design_system/golden_test.dart
```
