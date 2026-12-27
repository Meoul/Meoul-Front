# 디자인 시스템 테스트

Flutter 3.47.6 stable과 앱에 포함된 Pretendard, Inter, SVG를 사용한다.
`flutter test`는 모든 환경에서 위젯 동작과 두 테마의 렌더링을 검증한다.
macOS에서는 `goldens/`의 기준 이미지와 픽셀도 비교한다.

## 기준 이미지 생성과 검토

macOS에서 처음 생성하거나 의도적으로 디자인을 변경할 때 실행한다.

```sh
flutter test --update-goldens test/design_system/golden_test.dart
flutter test test/design_system/golden_test.dart
```

[디자인 시스템 Re](https://www.figma.com/design/0l1Tckx1vBoVaEr6M0bJSd/머울?node-id=1966-14839&m=dev)와
[Hi-fi Re](https://www.figma.com/design/0l1Tckx1vBoVaEr6M0bJSd/머울?node-id=1764-7035&m=dev)를 대조하고
검토한 PNG를 컴포넌트와 같은 PR에 포함한다. 앨범 이미지는 네트워크에 의존하지 않도록 테스트용 그라데이션으로 고정했다.

macOS 기기가 없으면 디자인 시스템 관련 PR의 **Design system goldens** 실행 결과를 이용한다.
기준 이미지가 없거나 다르면 비교가 실패하고 `meoul-goldens-macos`에 후보 이미지와 가능한 경우 차이 이미지를 남긴다.
압축을 푼 뒤 `goldens/`에서 검토한 파일만 `test/design_system/goldens/`에 반영한다.
다음 PR 실행에서 비교를 통과해야 한다.

## Windows와 Linux에서 미리보기

아래 두 명령은 각각 `build/golden_preview/`에 이미지를 생성하고 같은 환경에서 다시 비교한다.
이 경로는 Git에서 제외된다.

```sh
flutter test --update-goldens test/design_system/golden_test.dart
flutter test --dart-define=MEOUL_GOLDEN_PREVIEW=true test/design_system/golden_test.dart
```
