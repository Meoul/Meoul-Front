# 디자인 시스템 골든 테스트

공용 컴포넌트의 크기, 간격, 색상과 상태별 모양은 [Figma 화면 시안](https://www.figma.com/design/0l1Tckx1vBoVaEr6M0bJSd/머울?node-id=2476-7142&m=dev)과 대조한다.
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

## Ubuntu 기준 이미지 비교

기준 환경은 Ubuntu 24.04 x64와 Flutter 3.47.6 stable이다.
앱에 포함된 Pretendard, Inter, SVG를 사용하고 위젯 테마는 iOS로 유지한다.
CI에서 macOS 러너는 iOS 빌드와 배포에만 사용한다.

기본 CI의 `flutter test`는 위젯 동작과 두 테마의 렌더링을 검증한다.
[Design system goldens](../../.github/workflows/design-system-goldens.yml)에서는
`MEOUL_GOLDEN_BASELINE=true`를 지정해 `test/design_system/goldens/`의 PNG와 픽셀을 비교한다.
로컬에서 비교를 재현하려면 기준 환경을 갖춘 뒤 저장소 루트에서 다음 명령을 실행한다.

```sh
flutter test --dart-define=MEOUL_GOLDEN_BASELINE=true test/design_system/golden_test.dart
```

### 기준 이미지 갱신

의도한 디자인 변경이나 기준 환경 변경을 확인한 경우에만 Ubuntu에서 다음 명령을 실행한다.

```sh
flutter test --dart-define=MEOUL_GOLDEN_BASELINE=true --update-goldens test/design_system/golden_test.dart
```

변경된 PNG를 시안과 대조한 뒤 갱신 옵션 없이 다시 비교한다.
검토한 기준 이미지만 같은 PR에 포함한다.

### GitHub Actions에서 후보 이미지 받기

기준 이미지가 없거나 다르면 골든 워크플로가 실패한다.
후보 이미지를 생성해도 실패 상태는 유지되며 저장소에는 자동으로 반영되지 않는다.

1. 후보 이미지 생성이 끝나면 실행 결과에서 `meoul-goldens-ubuntu` 아티팩트를 내려받는다.
2. 압축을 풀고 `goldens/`의 후보 이미지를 시안과 대조한다. `failures/`가 있으면 차이 이미지도 확인한다.
3. 검토한 PNG만 `test/design_system/goldens/`에 반영하고 같은 PR에서 다음 비교가 통과하는지 확인한다.

## 로컬 미리보기

Windows, macOS, Linux 모두 아래 두 명령으로 미리보기를 생성하고 같은 환경에서 비교할 수 있다.
`MEOUL_GOLDEN_BASELINE` 없이 갱신하면 Git에서 제외된 `build/golden_preview/`에만 저장된다.
미리보기와 기준 이미지 옵션은 함께 사용할 수 없다.

```sh
flutter test --update-goldens test/design_system/golden_test.dart
flutter test --dart-define=MEOUL_GOLDEN_PREVIEW=true test/design_system/golden_test.dart
```
