import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  group('MeoulSearchField', () {
    late TextEditingController controller;

    setUp(() {
      controller = TextEditingController();
      addTearDown(controller.dispose);
    });

    for (final variant in MeoulSearchFieldVariant.values) {
      group(variant.name, () {
        testWidgets('검색창 높이와 아이콘·입력 위치를 맞춘다', (tester) async {
          final search = find.byType(MeoulSearchField);
          final icons = find.byType(MeoulIcon);
          final floating = variant == MeoulSearchFieldVariant.floating;
          await tester.pumpWidget(
            testApp(
              MeoulSearchField(
                controller: controller,
                hintText: '검색',
                variant: variant,
              ),
            ),
          );
          await tester.pumpAndSettle();
          final origin = tester.getTopLeft(search);
          expect(tester.getSize(search), Size(353, floating ? 48 : 56));
          expect(tester.widget<MeoulIcon>(icons).icon, MeoulIcons.inputSearch);
          expect(
            tester.getRect(icons).shift(-origin),
            Rect.fromLTWH(16, floating ? 12 : 14, 24, 24),
          );
          expect(
            tester.getTopLeft(find.text('검색')) - origin,
            Offset(50, floating ? 13 : 17),
          );
          expect(find.byTooltip('입력 지우기'), findsNothing);

          controller.text = '뚝섬';
          await tester.pumpAndSettle();
          expect(
            tester.getTopLeft(find.byType(EditableText)) - origin,
            Offset(50, floating ? 13 : 17),
          );
          expect(
            tester.widget<MeoulIcon>(icons.last).icon,
            MeoulIcons.searchClear,
          );
          expect(
            tester.getRect(icons.last).shift(-origin),
            const Rect.fromLTWH(314, 16, 20, 20),
          );
          expect(
            tester.getSize(find.byType(MeoulIconButton)),
            const Size.square(44),
          );
          await tester.tap(find.byTooltip('입력 지우기'));
          await tester.pumpAndSettle();
          expect(controller.text, isEmpty);
        });

        testWidgets('좁은 화면에서 긴 검색어를 지워도 포커스와 검색 동작을 유지한다', (tester) async {
          final focus = FocusNode();
          addTearDown(focus.dispose);
          const query = '한강 뚝섬에서 함께 듣던 노래와 가수 이름 🎵';
          final changes = <String>[];
          final submissions = <String>[];
          await tester.pumpWidget(
            testApp(
              MediaQuery(
                data: const MediaQueryData(textScaler: TextScaler.linear(2)),
                child: MeoulSearchField(
                  controller: controller,
                  hintText: '노래나 아티스트 검색',
                  variant: variant,
                  focusNode: focus,
                  onChanged: changes.add,
                  onSubmitted: submissions.add,
                ),
              ),
              width: 240,
            ),
          );
          final field = find.byType(TextField);
          await tester.enterText(field, query);
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('입력 지우기'));
          await tester.pumpAndSettle();
          expect(focus.hasFocus, isTrue);
          expect(changes, [query, '']);
          expect(submissions, isEmpty);
          await tester.enterText(field, '뚝섬');
          await tester.testTextInput.receiveAction(TextInputAction.search);
          await tester.pumpAndSettle();
          expect(submissions, ['뚝섬']);
          expect(tester.takeException(), isNull);
        });
      });
    }

    for (final theme in [MeoulTheme.light, MeoulTheme.dark]) {
      final dark = theme.brightness == Brightness.dark;
      for (final variant in const [
        MeoulSearchFieldVariant.filled,
        MeoulSearchFieldVariant.outlined,
      ]) {
        testWidgets(
          '${variant.name} / ${theme.brightness.name} 배경과 입력 색을 적용한다',
          (tester) async {
            final outlined = variant == MeoulSearchFieldVariant.outlined;
            await tester.pumpWidget(
              MaterialApp(
                theme: theme,
                home: Scaffold(
                  body: Center(
                    child: MeoulSearchField(
                      controller: controller,
                      hintText: '노래나 아티스트 검색',
                      variant: variant,
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            final box = find
                .descendant(
                  of: find.byType(MeoulSearchField),
                  matching: find.byType(DecoratedBox),
                )
                .first;
            final decoration =
                tester.widget<DecoratedBox>(box).decoration as BoxDecoration;
            expect(
              decoration.borderRadius,
              BorderRadius.circular(outlined ? 18 : 16),
            );
            expect(decoration.boxShadow, MeoulEffects.searchField);
            if (outlined) {
              expect(
                decoration.color,
                dark ? const Color(0xFF_0E0C13) : Colors.white,
              );
              expect(
                decoration.border,
                Border.all(
                  color: dark
                      ? const Color(0xFF_4D4D4D)
                      : const Color(0xFF_E5E5E5),
                ),
              );
            } else {
              expect(decoration.color, const Color(0xFF_F2F2F2));
              expect(decoration.border, isNull);
            }
            expect(
              tester.widget<TextField>(find.byType(TextField)).style?.color,
              dark && outlined
                  ? const Color(0xFF_FAFAFA)
                  : const Color(0xFF_141414),
            );
          },
        );
      }
    }

    testWidgets('검색어 변경, 검색 제출, 외부 컨트롤러 변경과 지우기를 구분한다', (tester) async {
      final changes = <String>[];
      final submissions = <String>[];
      await tester.pumpWidget(
        testApp(
          MeoulSearchField(
            controller: controller,
            hintText: '장소 검색',
            onChanged: changes.add,
            onSubmitted: submissions.add,
          ),
        ),
      );
      final field = find.byType(TextField);
      expect(tester.getSize(field).height, 56);
      await tester.enterText(field, '뚝섬');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(submissions, ['뚝섬']);
      controller.clear();
      await tester.pump();
      expect(find.byTooltip('입력 지우기'), findsNothing);
      controller.text = '한강';
      await tester.pump();
      await tester.tap(find.byTooltip('입력 지우기'));
      await tester.pumpAndSettle();
      expect(changes, ['뚝섬', '']);
      expect(controller.text, isEmpty);
    });
  });
}
