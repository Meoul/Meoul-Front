import 'package:flutter/material.dart';

@immutable
class MeoulColors extends ThemeExtension<MeoulColors> {
  const MeoulColors({
    required this.bgSurface,
    required this.bgSunken,
    required this.bgInverse,
    required this.bgControl,
    required this.borderSubtle,
    required this.borderDefault,
    required this.borderStrong,
    required this.borderBrand,
    required this.brandPrimary,
    required this.brandPressed,
    required this.brandSubtle,
    required this.brandOn,
    required this.brandBlack,
    required this.brandSecondary,
    required this.brandSecondarySubtle,
    required this.accentTeal,
    required this.buttonTinted,
    required this.buttonPrimaryPressed,
    required this.buttonSecondaryPressed,
    required this.buttonGhostPressed,
    required this.buttonDisabledLabel,
    required this.stepButtonDisabledBackground,
    required this.compactSegmentBackground,
    required this.tabBarTintedBackground,
    required this.tabBarSelected,
    required this.tabBarInactive,
    required this.tabBarBorder,
    required this.radioBorder,
    required this.searchFilledBackground,
    required this.searchFloatingBackground,
    required this.searchFloatingBorder,
    required this.textPrimaryOnDark,
    required this.textDisabledOnDark,
    required this.timerChipForeground,
    required this.candyChipBackground,
    required this.candyChipForeground,
    required this.candyChargeBackground,
    required this.candyChargeOnGlass,
    required this.trackRowSelectedBackground,
    required this.trackRowSelectedBorder,
    required this.trackRowHighlight,
    required this.textSecondaryOnLight,
    required this.contentMuted,
    required this.datePlaceForeground,
    required this.fillStrong,
    required this.fillOnStrong,
    required this.glassTint,
    required this.glassEdge,
    required this.glassActive,
    required this.glassOnDark,
    required this.glassClear,
    required this.glassSurface,
    required this.glassFrost,
    required this.mapGround,
    required this.mapRoad,
    required this.mapBlock,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.textInverse,
    required this.textBrand,
    required this.feedbackSuccess,
    required this.feedbackWarning,
    required this.feedbackInfo,
    required this.feedbackDangerStrong,
    required this.feedbackDanger,
    required this.feedbackDangerSoft,
  });

  final Color bgSurface;
  final Color bgSunken;
  final Color bgInverse;
  final Color bgControl;
  final Color borderSubtle;
  final Color borderDefault;
  final Color borderStrong;
  final Color borderBrand;
  final Color brandPrimary;
  final Color brandPressed;
  final Color brandSubtle;
  final Color brandOn;
  final Color brandBlack;
  final Color brandSecondary;
  final Color brandSecondarySubtle;
  final Color accentTeal;
  final Color buttonTinted;
  final Color buttonPrimaryPressed;
  final Color buttonSecondaryPressed;
  final Color buttonGhostPressed;
  final Color buttonDisabledLabel;
  final Color stepButtonDisabledBackground;
  final Color compactSegmentBackground;
  final Color tabBarTintedBackground;
  final Color tabBarSelected;
  final Color tabBarInactive;
  final Color tabBarBorder;
  final Color radioBorder;
  final Color searchFilledBackground;
  final Color searchFloatingBackground;
  final Color searchFloatingBorder;
  final Color textPrimaryOnDark;
  final Color textDisabledOnDark;
  final Color timerChipForeground;
  final Color candyChipBackground;
  final Color candyChipForeground;
  final Color candyChargeBackground;
  final Color candyChargeOnGlass;
  final Color trackRowSelectedBackground;
  final Color trackRowSelectedBorder;
  final Color trackRowHighlight;
  final Color textSecondaryOnLight;
  final Color contentMuted;
  final Color datePlaceForeground;
  final Color fillStrong;
  final Color fillOnStrong;
  final Color glassTint;
  final Color glassEdge;
  final Color glassActive;
  final Color glassOnDark;
  final Color glassClear;
  final Color glassSurface;
  final Color glassFrost;
  final Color mapGround;
  final Color mapRoad;
  final Color mapBlock;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textDisabled;
  final Color textInverse;
  final Color textBrand;
  final Color feedbackSuccess;
  final Color feedbackWarning;
  final Color feedbackInfo;
  final Color feedbackDangerStrong;
  final Color feedbackDanger;
  final Color feedbackDangerSoft;

  @override
  MeoulColors copyWith({
    Color? bgSurface,
    Color? bgSunken,
    Color? bgInverse,
    Color? bgControl,
    Color? borderSubtle,
    Color? borderDefault,
    Color? borderStrong,
    Color? borderBrand,
    Color? brandPrimary,
    Color? brandPressed,
    Color? brandSubtle,
    Color? brandOn,
    Color? brandBlack,
    Color? brandSecondary,
    Color? brandSecondarySubtle,
    Color? accentTeal,
    Color? buttonTinted,
    Color? buttonPrimaryPressed,
    Color? buttonSecondaryPressed,
    Color? buttonGhostPressed,
    Color? buttonDisabledLabel,
    Color? stepButtonDisabledBackground,
    Color? compactSegmentBackground,
    Color? tabBarTintedBackground,
    Color? tabBarSelected,
    Color? tabBarInactive,
    Color? tabBarBorder,
    Color? radioBorder,
    Color? searchFilledBackground,
    Color? searchFloatingBackground,
    Color? searchFloatingBorder,
    Color? textPrimaryOnDark,
    Color? textDisabledOnDark,
    Color? timerChipForeground,
    Color? candyChipBackground,
    Color? candyChipForeground,
    Color? candyChargeBackground,
    Color? candyChargeOnGlass,
    Color? trackRowSelectedBackground,
    Color? trackRowSelectedBorder,
    Color? trackRowHighlight,
    Color? textSecondaryOnLight,
    Color? contentMuted,
    Color? datePlaceForeground,
    Color? fillStrong,
    Color? fillOnStrong,
    Color? glassTint,
    Color? glassEdge,
    Color? glassActive,
    Color? glassOnDark,
    Color? glassClear,
    Color? glassSurface,
    Color? glassFrost,
    Color? mapGround,
    Color? mapRoad,
    Color? mapBlock,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textDisabled,
    Color? textInverse,
    Color? textBrand,
    Color? feedbackSuccess,
    Color? feedbackWarning,
    Color? feedbackInfo,
    Color? feedbackDangerStrong,
    Color? feedbackDanger,
    Color? feedbackDangerSoft,
  }) {
    return MeoulColors(
      bgSurface: bgSurface ?? this.bgSurface,
      bgSunken: bgSunken ?? this.bgSunken,
      bgInverse: bgInverse ?? this.bgInverse,
      bgControl: bgControl ?? this.bgControl,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderDefault: borderDefault ?? this.borderDefault,
      borderStrong: borderStrong ?? this.borderStrong,
      borderBrand: borderBrand ?? this.borderBrand,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandPressed: brandPressed ?? this.brandPressed,
      brandSubtle: brandSubtle ?? this.brandSubtle,
      brandOn: brandOn ?? this.brandOn,
      brandBlack: brandBlack ?? this.brandBlack,
      brandSecondary: brandSecondary ?? this.brandSecondary,
      brandSecondarySubtle: brandSecondarySubtle ?? this.brandSecondarySubtle,
      accentTeal: accentTeal ?? this.accentTeal,
      buttonTinted: buttonTinted ?? this.buttonTinted,
      buttonPrimaryPressed: buttonPrimaryPressed ?? this.buttonPrimaryPressed,
      buttonSecondaryPressed:
          buttonSecondaryPressed ?? this.buttonSecondaryPressed,
      buttonGhostPressed: buttonGhostPressed ?? this.buttonGhostPressed,
      buttonDisabledLabel: buttonDisabledLabel ?? this.buttonDisabledLabel,
      stepButtonDisabledBackground:
          stepButtonDisabledBackground ?? this.stepButtonDisabledBackground,
      compactSegmentBackground:
          compactSegmentBackground ?? this.compactSegmentBackground,
      tabBarTintedBackground:
          tabBarTintedBackground ?? this.tabBarTintedBackground,
      tabBarSelected: tabBarSelected ?? this.tabBarSelected,
      tabBarInactive: tabBarInactive ?? this.tabBarInactive,
      tabBarBorder: tabBarBorder ?? this.tabBarBorder,
      radioBorder: radioBorder ?? this.radioBorder,
      searchFilledBackground:
          searchFilledBackground ?? this.searchFilledBackground,
      searchFloatingBackground:
          searchFloatingBackground ?? this.searchFloatingBackground,
      searchFloatingBorder: searchFloatingBorder ?? this.searchFloatingBorder,
      textPrimaryOnDark: textPrimaryOnDark ?? this.textPrimaryOnDark,
      textDisabledOnDark: textDisabledOnDark ?? this.textDisabledOnDark,
      timerChipForeground: timerChipForeground ?? this.timerChipForeground,
      candyChipBackground: candyChipBackground ?? this.candyChipBackground,
      candyChipForeground: candyChipForeground ?? this.candyChipForeground,
      candyChargeBackground:
          candyChargeBackground ?? this.candyChargeBackground,
      candyChargeOnGlass: candyChargeOnGlass ?? this.candyChargeOnGlass,
      trackRowSelectedBackground:
          trackRowSelectedBackground ?? this.trackRowSelectedBackground,
      trackRowSelectedBorder:
          trackRowSelectedBorder ?? this.trackRowSelectedBorder,
      trackRowHighlight: trackRowHighlight ?? this.trackRowHighlight,
      textSecondaryOnLight: textSecondaryOnLight ?? this.textSecondaryOnLight,
      contentMuted: contentMuted ?? this.contentMuted,
      datePlaceForeground: datePlaceForeground ?? this.datePlaceForeground,
      fillStrong: fillStrong ?? this.fillStrong,
      fillOnStrong: fillOnStrong ?? this.fillOnStrong,
      glassTint: glassTint ?? this.glassTint,
      glassEdge: glassEdge ?? this.glassEdge,
      glassActive: glassActive ?? this.glassActive,
      glassOnDark: glassOnDark ?? this.glassOnDark,
      glassClear: glassClear ?? this.glassClear,
      glassSurface: glassSurface ?? this.glassSurface,
      glassFrost: glassFrost ?? this.glassFrost,
      mapGround: mapGround ?? this.mapGround,
      mapRoad: mapRoad ?? this.mapRoad,
      mapBlock: mapBlock ?? this.mapBlock,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textDisabled: textDisabled ?? this.textDisabled,
      textInverse: textInverse ?? this.textInverse,
      textBrand: textBrand ?? this.textBrand,
      feedbackSuccess: feedbackSuccess ?? this.feedbackSuccess,
      feedbackWarning: feedbackWarning ?? this.feedbackWarning,
      feedbackInfo: feedbackInfo ?? this.feedbackInfo,
      feedbackDangerStrong: feedbackDangerStrong ?? this.feedbackDangerStrong,
      feedbackDanger: feedbackDanger ?? this.feedbackDanger,
      feedbackDangerSoft: feedbackDangerSoft ?? this.feedbackDangerSoft,
    );
  }

  @override
  MeoulColors lerp(MeoulColors? other, double t) {
    if (other == null) return this;

    Color blend(Color from, Color to) => Color.lerp(from, to, t)!;

    return MeoulColors(
      bgSurface: blend(bgSurface, other.bgSurface),
      bgSunken: blend(bgSunken, other.bgSunken),
      bgInverse: blend(bgInverse, other.bgInverse),
      bgControl: blend(bgControl, other.bgControl),
      borderSubtle: blend(borderSubtle, other.borderSubtle),
      borderDefault: blend(borderDefault, other.borderDefault),
      borderStrong: blend(borderStrong, other.borderStrong),
      borderBrand: blend(borderBrand, other.borderBrand),
      brandPrimary: blend(brandPrimary, other.brandPrimary),
      brandPressed: blend(brandPressed, other.brandPressed),
      brandSubtle: blend(brandSubtle, other.brandSubtle),
      brandOn: blend(brandOn, other.brandOn),
      brandBlack: blend(brandBlack, other.brandBlack),
      brandSecondary: blend(brandSecondary, other.brandSecondary),
      brandSecondarySubtle: blend(
        brandSecondarySubtle,
        other.brandSecondarySubtle,
      ),
      accentTeal: blend(accentTeal, other.accentTeal),
      buttonTinted: blend(buttonTinted, other.buttonTinted),
      buttonPrimaryPressed: blend(
        buttonPrimaryPressed,
        other.buttonPrimaryPressed,
      ),
      buttonSecondaryPressed: blend(
        buttonSecondaryPressed,
        other.buttonSecondaryPressed,
      ),
      buttonGhostPressed: blend(buttonGhostPressed, other.buttonGhostPressed),
      buttonDisabledLabel: blend(
        buttonDisabledLabel,
        other.buttonDisabledLabel,
      ),
      stepButtonDisabledBackground: blend(
        stepButtonDisabledBackground,
        other.stepButtonDisabledBackground,
      ),
      compactSegmentBackground: blend(
        compactSegmentBackground,
        other.compactSegmentBackground,
      ),
      tabBarTintedBackground: blend(
        tabBarTintedBackground,
        other.tabBarTintedBackground,
      ),
      tabBarSelected: blend(tabBarSelected, other.tabBarSelected),
      tabBarInactive: blend(tabBarInactive, other.tabBarInactive),
      tabBarBorder: blend(tabBarBorder, other.tabBarBorder),
      radioBorder: blend(radioBorder, other.radioBorder),
      searchFilledBackground: blend(
        searchFilledBackground,
        other.searchFilledBackground,
      ),
      searchFloatingBackground: blend(
        searchFloatingBackground,
        other.searchFloatingBackground,
      ),
      searchFloatingBorder: blend(
        searchFloatingBorder,
        other.searchFloatingBorder,
      ),
      textPrimaryOnDark: blend(textPrimaryOnDark, other.textPrimaryOnDark),
      textDisabledOnDark: blend(textDisabledOnDark, other.textDisabledOnDark),
      timerChipForeground: blend(
        timerChipForeground,
        other.timerChipForeground,
      ),
      candyChipBackground: blend(
        candyChipBackground,
        other.candyChipBackground,
      ),
      candyChipForeground: blend(
        candyChipForeground,
        other.candyChipForeground,
      ),
      candyChargeBackground: blend(
        candyChargeBackground,
        other.candyChargeBackground,
      ),
      candyChargeOnGlass: blend(candyChargeOnGlass, other.candyChargeOnGlass),
      trackRowSelectedBackground: blend(
        trackRowSelectedBackground,
        other.trackRowSelectedBackground,
      ),
      trackRowSelectedBorder: blend(
        trackRowSelectedBorder,
        other.trackRowSelectedBorder,
      ),
      trackRowHighlight: blend(trackRowHighlight, other.trackRowHighlight),
      textSecondaryOnLight: blend(
        textSecondaryOnLight,
        other.textSecondaryOnLight,
      ),
      contentMuted: blend(contentMuted, other.contentMuted),
      datePlaceForeground: blend(
        datePlaceForeground,
        other.datePlaceForeground,
      ),
      fillStrong: blend(fillStrong, other.fillStrong),
      fillOnStrong: blend(fillOnStrong, other.fillOnStrong),
      glassTint: blend(glassTint, other.glassTint),
      glassEdge: blend(glassEdge, other.glassEdge),
      glassActive: blend(glassActive, other.glassActive),
      glassOnDark: blend(glassOnDark, other.glassOnDark),
      glassClear: blend(glassClear, other.glassClear),
      glassSurface: blend(glassSurface, other.glassSurface),
      glassFrost: blend(glassFrost, other.glassFrost),
      mapGround: blend(mapGround, other.mapGround),
      mapRoad: blend(mapRoad, other.mapRoad),
      mapBlock: blend(mapBlock, other.mapBlock),
      textPrimary: blend(textPrimary, other.textPrimary),
      textSecondary: blend(textSecondary, other.textSecondary),
      textTertiary: blend(textTertiary, other.textTertiary),
      textDisabled: blend(textDisabled, other.textDisabled),
      textInverse: blend(textInverse, other.textInverse),
      textBrand: blend(textBrand, other.textBrand),
      feedbackSuccess: blend(feedbackSuccess, other.feedbackSuccess),
      feedbackWarning: blend(feedbackWarning, other.feedbackWarning),
      feedbackInfo: blend(feedbackInfo, other.feedbackInfo),
      feedbackDangerStrong: blend(
        feedbackDangerStrong,
        other.feedbackDangerStrong,
      ),
      feedbackDanger: blend(feedbackDanger, other.feedbackDanger),
      feedbackDangerSoft: blend(feedbackDangerSoft, other.feedbackDangerSoft),
    );
  }
}
