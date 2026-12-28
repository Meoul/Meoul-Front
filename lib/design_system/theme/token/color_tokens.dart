import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/extension/meoul_colors.dart';

abstract final class ColorTokens {
  static const main900 = Color(0xFF_56190C);
  static const main800 = Color(0xFF_6E200F);
  static const main700 = Color(0xFF_932B14);
  static const main600 = Color(0xFF_B8361A);
  static const main500 = Color(0xFF_C43A1B);
  static const main400 = Color(0xFF_DD411F);
  static const main300 = Color(0xFF_F54822);
  static const main200 = Color(0xFF_FCC6BA);
  static const main100 = Color(0xFF_FEE4DE);
  static const main50 = Color(0xFF_FEEDE9);

  static const secondary900 = Color(0xFF_002A2E);
  static const secondary800 = Color(0xFF_00363B);
  static const secondary700 = Color(0xFF_00484F);
  static const secondary600 = Color(0xFF_005A62);
  static const secondary500 = Color(0xFF_006069);
  static const secondary400 = Color(0xFF_006C76);
  static const secondary300 = Color(0xFF_007883);
  static const secondary200 = Color(0xFF_B0D5D9);
  static const secondary100 = Color(0xFF_D9EBEC);
  static const secondary50 = Color(0xFF_E6F2F3);

  static const neutral900 = Color(0xFF_141414);
  static const neutral850 = Color(0xFF_212121);
  static const neutral800 = Color(0xFF_2E2E2E);
  static const neutral700 = Color(0xFF_4D4D4D);
  static const neutral600 = Color(0xFF_6B6B6B);
  static const neutral500 = Color(0xFF_8C8C8C);
  static const neutral400 = Color(0xFF_B2B2B2);
  static const neutral300 = Color(0xFF_D1D1D1);
  static const neutral200 = Color(0xFF_E5E5E5);
  static const neutral100 = Color(0xFF_F2F2F2);
  static const neutral50 = Color(0xFF_FAFAFA);

  static const success = Color(0xFF_2E9E57);
  static const warning = Color(0xFF_E8912A);
  static const info = Color(0xFF_3B7FC4);
  static const dangerStrong = Color(0xFF_C1352A);
  static const danger = Color(0xFF_F02C1A);
  static const dangerSoft = Color(0xFF_F26B5E);

  static const white = Color(0xFF_FFFFFF);
  static const paper = Color(0xFF_FCFAF7);
  static const darkSurface = Color(0xFF_0E0C13);

  static const _buttonTinted = Color(0xFF_1C1C1E);
  static const _buttonPrimaryPressed = Color(0xFF_3A3A3C);
  static const _buttonSecondaryPressed = Color(0x33_767680);
  static const _stepButtonDisabled = Color(0x33_F2F2F2);
  static const _tabBarSelected = Color(0xB8_14141A);
  static const _searchFloatingBackground = Color(0xD1_FFFFFF);
  static const _searchFloatingBorder = Color(0xE6_FFFFFF);
  static const _coolGray = Color(0xFF_F3F2F7);
  static const _accentTeal = Color(0xFF_46D8C8);

  static const _glassOnDark = Color(0x12_FFFFFF);
  static const _glassClear = Color(0x1A_FFFFFF);
  static const _glassSurface = Color(0x29_FFFFFF);
  static const _glassFrost = Color(0x1F_767680);

  static const light = MeoulColors(
    bgSurface: white,
    bgSunken: Color(0xFF_F7F6F9),
    bgInverse: darkSurface,
    bgControl: neutral100,
    borderSubtle: neutral100,
    borderDefault: neutral200,
    borderStrong: neutral400,
    borderBrand: main300,
    brandPrimary: main300,
    brandPressed: main400,
    brandSubtle: main100,
    brandOn: white,
    brandBlack: neutral900,
    brandSecondary: secondary300,
    brandSecondarySubtle: secondary50,
    accentTeal: _accentTeal,
    buttonTinted: _buttonTinted,
    buttonPrimaryPressed: _buttonPrimaryPressed,
    buttonSecondaryPressed: _buttonSecondaryPressed,
    buttonGhostPressed: neutral50,
    buttonDisabledLabel: neutral400,
    stepButtonDisabledBackground: _stepButtonDisabled,
    compactSegmentBackground: neutral50,
    // 8비트 알파로 반올림하지 않고 불투명도 10%를 유지한다.
    tabBarTintedBackground: Color.fromRGBO(0xFF, 0xFF, 0xFF, 0.1),
    tabBarSelected: _tabBarSelected,
    tabBarInactive: neutral600,
    tabBarBorder: white,
    radioBorder: neutral300,
    searchFilledBackground: neutral100,
    searchFloatingBackground: _searchFloatingBackground,
    searchFloatingBorder: _searchFloatingBorder,
    textPrimaryOnDark: neutral50,
    textDisabledOnDark: neutral700,
    timerChipForeground: secondary400,
    candyChipBackground: _coolGray,
    candyChipForeground: main600,
    candyChargeBackground: main500,
    candyChargeOnGlass: neutral50,
    trackRowSelectedBackground: _coolGray,
    trackRowSelectedBorder: main200,
    trackRowHighlight: main50,
    textSecondaryOnLight: neutral600,
    contentMuted: neutral500,
    datePlaceForeground: neutral500,
    fillStrong: neutral900,
    fillOnStrong: white,
    glassTint: white,
    glassEdge: white,
    glassActive: Color(0xFF_000000),
    glassOnDark: _glassOnDark,
    glassClear: _glassClear,
    glassSurface: _glassSurface,
    glassFrost: _glassFrost,
    mapGround: Color(0xFF_F4F2EE),
    mapRoad: Color(0xFF_EAE7E1),
    mapBlock: Color(0xCC_FFFFFF),
    textPrimary: neutral900,
    textSecondary: neutral600,
    textTertiary: neutral600,
    textDisabled: neutral400,
    textInverse: white,
    textBrand: main500,
    feedbackSuccess: success,
    feedbackWarning: warning,
    feedbackInfo: info,
    feedbackDangerStrong: dangerStrong,
    feedbackDanger: danger,
    feedbackDangerSoft: dangerSoft,
  );

  static const dark = MeoulColors(
    bgSurface: darkSurface,
    bgSunken: Color(0xFF_1A1722),
    bgInverse: white,
    bgControl: neutral800,
    borderSubtle: neutral800,
    borderDefault: neutral700,
    borderStrong: neutral600,
    borderBrand: main300,
    brandPrimary: main300,
    brandPressed: main400,
    brandSubtle: main900,
    brandOn: white,
    brandBlack: neutral900,
    brandSecondary: secondary200,
    brandSecondarySubtle: secondary900,
    accentTeal: _accentTeal,
    buttonTinted: _buttonTinted,
    buttonPrimaryPressed: _buttonPrimaryPressed,
    buttonSecondaryPressed: _buttonSecondaryPressed,
    buttonGhostPressed: neutral800,
    buttonDisabledLabel: neutral400,
    stepButtonDisabledBackground: _stepButtonDisabled,
    compactSegmentBackground: neutral800,
    tabBarTintedBackground: Color(0x33_0E0C13),
    tabBarSelected: _tabBarSelected,
    tabBarInactive: neutral600,
    tabBarBorder: white,
    radioBorder: neutral300,
    searchFilledBackground: neutral100,
    searchFloatingBackground: _searchFloatingBackground,
    searchFloatingBorder: _searchFloatingBorder,
    textPrimaryOnDark: neutral50,
    textDisabledOnDark: neutral700,
    timerChipForeground: secondary400,
    candyChipBackground: _coolGray,
    candyChipForeground: main600,
    candyChargeBackground: main500,
    candyChargeOnGlass: neutral50,
    trackRowSelectedBackground: _coolGray,
    trackRowSelectedBorder: main200,
    trackRowHighlight: main50,
    textSecondaryOnLight: neutral600,
    contentMuted: neutral500,
    datePlaceForeground: white,
    fillStrong: neutral50,
    fillOnStrong: neutral900,
    glassTint: Color(0xFF_1A1A1F),
    glassEdge: Color(0xFF_6B6B73),
    glassActive: white,
    glassOnDark: _glassOnDark,
    glassClear: _glassClear,
    glassSurface: _glassSurface,
    glassFrost: _glassFrost,
    mapGround: Color(0xFF_16141C),
    mapRoad: Color(0xFF_221F2A),
    mapBlock: Color(0xFF_1D1A25),
    textPrimary: neutral50,
    textSecondary: neutral400,
    textTertiary: neutral500,
    textDisabled: neutral700,
    textInverse: white,
    textBrand: main200,
    feedbackSuccess: success,
    feedbackWarning: warning,
    feedbackInfo: info,
    feedbackDangerStrong: dangerStrong,
    feedbackDanger: danger,
    feedbackDangerSoft: dangerSoft,
  );
}
