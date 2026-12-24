import 'package:flutter/material.dart';

class AppColors {
  // Legacy static dark constants preserved for un-migrated role modules.
  // New/migrated screens should read colors via `context.appColors`.
  static const Color background = Color(0xFF060709);
  static const Color cardBg = Color(0xFF10121A);
  static const Color cardBorder = Color(0xFF1C1F2E);
  static const Color inputBg = Color(0xFF0D0E14);
  static const Color inputBorder = Color(0xFF1A1C28);
  static const Color inputBorderFocused = Color(0xFF4F46E5);

  // Brand Gradients & Accents
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      Color(0xFF5A2EE5),
      Color(0xFF1E58F0),
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const Color primaryButtonBlue = Color(0xFF2563EB);
  static const Color accentPurple = Color(0xFF6D28D9);
  static const Color accentCyan = Color(0xFF06B6D4);
  static const Color accentGreen = Color(0xFF10B981);

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color textLink = Color(0xFF3B82F6);

  // UI Elements
  static const Color indicatorInactive = Color(0xFF374151);
  static const Color indicatorActive = Color(0xFF6366F1);
  static const Color socialBtnBg = Color(0xFF0D0F18);
  static const Color socialBtnBorder = Color(0xFF1C2030);
}

@immutable
class AppColorScheme extends ThemeExtension<AppColorScheme> {
  final Color background;
  final Color surface;
  final Color cardBg;
  final Color cardBorder;
  final Color cardAltBg;
  final Color cardAltBorder;
  final Color inputBg;
  final Color inputBorder;
  final Color inputBorderFocused;
  final Color sheetBg;
  final Color sheetBorder;
  final Color sheetItemBg;
  final Color sheetItemBorder;
  final Color dialogBg;
  final Color dialogBorder;
  final Color pillBg;
  final Color pillBorder;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textLink;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color indicatorInactive;
  final Color indicatorActive;
  final Color socialBtnBg;
  final Color socialBtnBorder;
  final Color primaryButtonBlue;
  final Color accentPurple;
  final Color accentCyan;
  final Color accentGreen;
  final Color accentBlue;
  final Color checkboxActiveBg;
  final Color checkboxActiveCheck;
  final Color dragHandle;
  final Color overlayBg;
  final Color shadowColor;

  const AppColorScheme({
    required this.background,
    required this.surface,
    required this.cardBg,
    required this.cardBorder,
    required this.cardAltBg,
    required this.cardAltBorder,
    required this.inputBg,
    required this.inputBorder,
    required this.inputBorderFocused,
    required this.sheetBg,
    required this.sheetBorder,
    required this.sheetItemBg,
    required this.sheetItemBorder,
    required this.dialogBg,
    required this.dialogBorder,
    required this.pillBg,
    required this.pillBorder,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textLink,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.indicatorInactive,
    required this.indicatorActive,
    required this.socialBtnBg,
    required this.socialBtnBorder,
    required this.primaryButtonBlue,
    required this.accentPurple,
    required this.accentCyan,
    required this.accentGreen,
    required this.accentBlue,
    required this.checkboxActiveBg,
    required this.checkboxActiveCheck,
    required this.dragHandle,
    required this.overlayBg,
    required this.shadowColor,
  });

  static const AppColorScheme dark = AppColorScheme(
    background: Color(0xFF060709),
    surface: Color(0xFF10121A),
    cardBg: Color(0xFF10121A),
    cardBorder: Color(0xFF1C1F2E),
    cardAltBg: Color(0xFF141622),
    cardAltBorder: Color(0xFF1F2235),
    inputBg: Color(0xFF0D0E14),
    inputBorder: Color(0xFF1A1C28),
    inputBorderFocused: Color(0xFF4F46E5),
    sheetBg: Color(0xFF13131F),
    sheetBorder: Color(0xFF28283E),
    sheetItemBg: Color(0xFF1A1A2A),
    sheetItemBorder: Color(0xFF25253A),
    dialogBg: Color(0xFF1E293B),
    dialogBorder: Color(0xFF334155),
    pillBg: Color(0xFF1B1B2A),
    pillBorder: Color(0xFF28283E),
    divider: Color(0xFF1E202F),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF9CA3AF),
    textMuted: Color(0xFF6B7280),
    textLink: Color(0xFF3B82F6),
    iconPrimary: Color(0xFFFFFFFF),
    iconSecondary: Color(0xFF9CA3AF),
    indicatorInactive: Color(0xFF374151),
    indicatorActive: Color(0xFF6366F1),
    socialBtnBg: Color(0xFF0D0F18),
    socialBtnBorder: Color(0xFF1C2030),
    primaryButtonBlue: Color(0xFF2563EB),
    accentPurple: Color(0xFF6D28D9),
    accentCyan: Color(0xFF06B6D4),
    accentGreen: Color(0xFF10B981),
    accentBlue: Color(0xFF60A5FA),
    checkboxActiveBg: Color(0xFFFFFFFF),
    checkboxActiveCheck: Color(0xFF000000),
    dragHandle: Color(0x3DFFFFFF),
    overlayBg: Color(0xFF0F172A),
    shadowColor: Color(0x73000000),
  );

  static const AppColorScheme light = AppColorScheme(
    background: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    cardBg: Color(0xFFFFFFFF),
    cardBorder: Color(0xFFE2E8F0),
    cardAltBg: Color(0xFFF1F5F9),
    cardAltBorder: Color(0xFFE2E8F0),
    inputBg: Color(0xFFFFFFFF),
    inputBorder: Color(0xFFCBD5E1),
    inputBorderFocused: Color(0xFF4F46E5),
    sheetBg: Color(0xFFFFFFFF),
    sheetBorder: Color(0xFFE2E8F0),
    sheetItemBg: Color(0xFFF8FAFC),
    sheetItemBorder: Color(0xFFE2E8F0),
    dialogBg: Color(0xFFFFFFFF),
    dialogBorder: Color(0xFFE2E8F0),
    pillBg: Color(0xFFFFFFFF),
    pillBorder: Color(0xFFCBD5E1),
    divider: Color(0xFFE2E8F0),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    textLink: Color(0xFF2563EB),
    iconPrimary: Color(0xFF0F172A),
    iconSecondary: Color(0xFF475569),
    indicatorInactive: Color(0xFFCBD5E1),
    indicatorActive: Color(0xFF4F46E5),
    socialBtnBg: Color(0xFFFFFFFF),
    socialBtnBorder: Color(0xFFE2E8F0),
    primaryButtonBlue: Color(0xFF2563EB),
    accentPurple: Color(0xFF6D28D9),
    accentCyan: Color(0xFF0891B2),
    accentGreen: Color(0xFF059669),
    accentBlue: Color(0xFF2563EB),
    checkboxActiveBg: Color(0xFF2563EB),
    checkboxActiveCheck: Color(0xFFFFFFFF),
    dragHandle: Color(0xFFCBD5E1),
    overlayBg: Color(0xFFFFFFFF),
    shadowColor: Color(0x140F172A),
  );

  @override
  AppColorScheme copyWith({
    Color? background,
    Color? surface,
    Color? cardBg,
    Color? cardBorder,
    Color? cardAltBg,
    Color? cardAltBorder,
    Color? inputBg,
    Color? inputBorder,
    Color? inputBorderFocused,
    Color? sheetBg,
    Color? sheetBorder,
    Color? sheetItemBg,
    Color? sheetItemBorder,
    Color? dialogBg,
    Color? dialogBorder,
    Color? pillBg,
    Color? pillBorder,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textLink,
    Color? iconPrimary,
    Color? iconSecondary,
    Color? indicatorInactive,
    Color? indicatorActive,
    Color? socialBtnBg,
    Color? socialBtnBorder,
    Color? primaryButtonBlue,
    Color? accentPurple,
    Color? accentCyan,
    Color? accentGreen,
    Color? accentBlue,
    Color? checkboxActiveBg,
    Color? checkboxActiveCheck,
    Color? dragHandle,
    Color? overlayBg,
    Color? shadowColor,
  }) {
    return AppColorScheme(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      cardBg: cardBg ?? this.cardBg,
      cardBorder: cardBorder ?? this.cardBorder,
      cardAltBg: cardAltBg ?? this.cardAltBg,
      cardAltBorder: cardAltBorder ?? this.cardAltBorder,
      inputBg: inputBg ?? this.inputBg,
      inputBorder: inputBorder ?? this.inputBorder,
      inputBorderFocused: inputBorderFocused ?? this.inputBorderFocused,
      sheetBg: sheetBg ?? this.sheetBg,
      sheetBorder: sheetBorder ?? this.sheetBorder,
      sheetItemBg: sheetItemBg ?? this.sheetItemBg,
      sheetItemBorder: sheetItemBorder ?? this.sheetItemBorder,
      dialogBg: dialogBg ?? this.dialogBg,
      dialogBorder: dialogBorder ?? this.dialogBorder,
      pillBg: pillBg ?? this.pillBg,
      pillBorder: pillBorder ?? this.pillBorder,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textLink: textLink ?? this.textLink,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      iconSecondary: iconSecondary ?? this.iconSecondary,
      indicatorInactive: indicatorInactive ?? this.indicatorInactive,
      indicatorActive: indicatorActive ?? this.indicatorActive,
      socialBtnBg: socialBtnBg ?? this.socialBtnBg,
      socialBtnBorder: socialBtnBorder ?? this.socialBtnBorder,
      primaryButtonBlue: primaryButtonBlue ?? this.primaryButtonBlue,
      accentPurple: accentPurple ?? this.accentPurple,
      accentCyan: accentCyan ?? this.accentCyan,
      accentGreen: accentGreen ?? this.accentGreen,
      accentBlue: accentBlue ?? this.accentBlue,
      checkboxActiveBg: checkboxActiveBg ?? this.checkboxActiveBg,
      checkboxActiveCheck: checkboxActiveCheck ?? this.checkboxActiveCheck,
      dragHandle: dragHandle ?? this.dragHandle,
      overlayBg: overlayBg ?? this.overlayBg,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  AppColorScheme lerp(ThemeExtension<AppColorScheme>? other, double t) {
    if (other is! AppColorScheme) return this;
    return AppColorScheme(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      cardAltBg: Color.lerp(cardAltBg, other.cardAltBg, t)!,
      cardAltBorder: Color.lerp(cardAltBorder, other.cardAltBorder, t)!,
      inputBg: Color.lerp(inputBg, other.inputBg, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      inputBorderFocused: Color.lerp(inputBorderFocused, other.inputBorderFocused, t)!,
      sheetBg: Color.lerp(sheetBg, other.sheetBg, t)!,
      sheetBorder: Color.lerp(sheetBorder, other.sheetBorder, t)!,
      sheetItemBg: Color.lerp(sheetItemBg, other.sheetItemBg, t)!,
      sheetItemBorder: Color.lerp(sheetItemBorder, other.sheetItemBorder, t)!,
      dialogBg: Color.lerp(dialogBg, other.dialogBg, t)!,
      dialogBorder: Color.lerp(dialogBorder, other.dialogBorder, t)!,
      pillBg: Color.lerp(pillBg, other.pillBg, t)!,
      pillBorder: Color.lerp(pillBorder, other.pillBorder, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textLink: Color.lerp(textLink, other.textLink, t)!,
      iconPrimary: Color.lerp(iconPrimary, other.iconPrimary, t)!,
      iconSecondary: Color.lerp(iconSecondary, other.iconSecondary, t)!,
      indicatorInactive: Color.lerp(indicatorInactive, other.indicatorInactive, t)!,
      indicatorActive: Color.lerp(indicatorActive, other.indicatorActive, t)!,
      socialBtnBg: Color.lerp(socialBtnBg, other.socialBtnBg, t)!,
      socialBtnBorder: Color.lerp(socialBtnBorder, other.socialBtnBorder, t)!,
      primaryButtonBlue: Color.lerp(primaryButtonBlue, other.primaryButtonBlue, t)!,
      accentPurple: Color.lerp(accentPurple, other.accentPurple, t)!,
      accentCyan: Color.lerp(accentCyan, other.accentCyan, t)!,
      accentGreen: Color.lerp(accentGreen, other.accentGreen, t)!,
      accentBlue: Color.lerp(accentBlue, other.accentBlue, t)!,
      checkboxActiveBg: Color.lerp(checkboxActiveBg, other.checkboxActiveBg, t)!,
      checkboxActiveCheck: Color.lerp(checkboxActiveCheck, other.checkboxActiveCheck, t)!,
      dragHandle: Color.lerp(dragHandle, other.dragHandle, t)!,
      overlayBg: Color.lerp(overlayBg, other.overlayBg, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
    );
  }
}

extension AppColorSchemeContext on BuildContext {
  AppColorScheme get appColors =>
      Theme.of(this).extension<AppColorScheme>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppColorScheme.dark
          : AppColorScheme.light);

  bool get isAppDark => Theme.of(this).brightness == Brightness.dark;
}
