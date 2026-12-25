import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/theme_controller.dart';

/// Theme-aware color palette for the Finance Officer role flow.
/// Preserves the dark surfaces (`0xFF0B0B14`, `0xFF0B0F19`, `0xFF0F172A`,
/// `0xFF15151F`, `0xFF1E293B`) in dark mode and maps them to a crisp,
/// high-contrast slate/white palette in light mode.
@immutable
class FinPalette {
  final bool isDark;

  const FinPalette(this.isDark);

  static FinPalette get current => FinPalette(
        Get.isRegistered<ThemeController>() ? ThemeController.to.isDark : true,
      );

  // Core Surfaces
  Color get bg => isDark ? const Color(0xFF0B0B14) : const Color(0xFFF8FAFC);
  Color get bgAlt => isDark ? const Color(0xFF0B0F19) : const Color(0xFFF8FAFC);
  Color get bgNavy => isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
  Color get cardBg => isDark ? const Color(0xFF15151F) : const Color(0xFFFFFFFF);
  Color get cardAltBg => isDark ? const Color(0xFF13131F) : const Color(0xFFFFFFFF);
  Color get cardSlateBg => isDark ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF);
  Color get cardNavyBg => isDark ? const Color(0xFF151D2E) : const Color(0xFFFFFFFF);
  Color get cardInnerBg => isDark ? const Color(0xFF1B1B2A) : const Color(0xFFF1F5F9);
  Color get unreadCardBg => isDark ? const Color(0xFF191B2E) : const Color(0xFFEEF2FF);
  Color get fieldBg => isDark ? const Color(0xFF1B1B27) : const Color(0xFFF1F5F9);
  Color get inputBg => isDark ? const Color(0xFF0D1424) : const Color(0xFFF8FAFC);
  Color get elevatedBg => isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
  Color get drawerBg => isDark ? const Color(0xFF0F172A) : const Color(0xFFFFFFFF);
  Color get drawerHeaderBg => isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
  Color get navBg => isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF);
  Color get sheetBg => isDark ? const Color(0xFF15151F) : const Color(0xFFFFFFFF);
  Color get dialogBg => isDark ? const Color(0xFF15151F) : const Color(0xFFFFFFFF);
  Color get darkSurface => isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
  Color get badgeNeutralBg => isDark ? const Color(0xFF262638) : const Color(0xFFE2E8F0);

  // Borders & Dividers
  Color get border => isDark ? const Color(0xFF262638) : const Color(0xFFE2E8F0);
  Color get borderSubtle => isDark ? const Color(0x14FFFFFF) : const Color(0xFFE2E8F0);
  Color get borderGlass => isDark ? const Color(0x24FFFFFF) : const Color(0xFFE2E8F0);
  Color get cardBorder => isDark ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0);
  Color get slateBorder => isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
  Color get inputBorder => isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
  Color get divider => isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
  Color get subtleOverlay => isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF1F5F9);
  Color get subtleBorder => isDark ? Colors.white12 : const Color(0xFFE2E8F0);
  Color get btnMutedBg => isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);

  // Text
  Color get textPrimary => isDark ? Colors.white : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
  Color get textBody => isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155);
  Color get textMuted => isDark ? const Color(0xFF64748B) : const Color(0xFF64748B);
  Color get textSubtle => isDark ? Colors.white38 : const Color(0xFF64748B);
  Color get textFaint => isDark ? Colors.white54 : const Color(0xFF64748B);
  Color get textLight70 => isDark ? Colors.white70 : const Color(0xFF475569);

  // Icons
  Color get iconPrimary => isDark ? Colors.white : const Color(0xFF0F172A);
  Color get iconSecondary => isDark ? Colors.white70 : const Color(0xFF475569);
  Color get iconMuted => isDark ? const Color(0xFF64748B) : const Color(0xFF64748B);

  // Brand & Semantic Accents (contrast-tuned for light & dark)
  Color get purple => isDark ? const Color(0xFFB042FF) : const Color(0xFF9333EA);
  Color get purpleText => isDark ? const Color(0xFFC084FC) : const Color(0xFF7E22CE);
  Color get purplePillBg => isDark
      ? const Color(0xFFB042FF).withValues(alpha: 0.14)
      : const Color(0xFFF3E8FF);

  Color get indigo => isDark ? const Color(0xFF6366F1) : const Color(0xFF4F46E5);
  Color get indigoText => isDark ? const Color(0xFF818CF8) : const Color(0xFF4338CA);
  Color get indigoSoftText => isDark ? const Color(0xFFA5B4FC) : const Color(0xFF4338CA);
  Color get indigoPillBg => isDark
      ? const Color(0xFF6366F1).withValues(alpha: 0.15)
      : const Color(0xFFEEF2FF);

  Color get violet => isDark ? const Color(0xFF8B5CF6) : const Color(0xFF7C3AED);
  Color get violetText => isDark ? const Color(0xFFA78BFA) : const Color(0xFF6D28D9);
  Color get violetPillBg => isDark
      ? const Color(0xFF8B5CF6).withValues(alpha: 0.15)
      : const Color(0xFFF3E8FF);

  Color get blue => isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB);
  Color get blueText => isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8);
  Color get blueSoftText => isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E40AF);
  Color get bluePillBg => isDark
      ? const Color(0xFF3B82F6).withValues(alpha: 0.15)
      : const Color(0xFFDBEAFE);

  Color get cyan => isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);
  Color get cyanText => isDark ? const Color(0xFF38BDF8) : const Color(0xFF0369A1);
  Color get cyanPillBg => isDark
      ? const Color(0xFF38BDF8).withValues(alpha: 0.15)
      : const Color(0xFFE0F2FE);

  Color get green => isDark ? const Color(0xFF10B981) : const Color(0xFF059669);
  Color get greenText => isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
  Color get greenPillBg => isDark
      ? const Color(0xFF10B981).withValues(alpha: 0.15)
      : const Color(0xFFD1FAE5);

  Color get amber => isDark ? const Color(0xFFF59E0B) : const Color(0xFFD97706);
  Color get amberText => isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
  Color get amberPillBg => isDark
      ? const Color(0xFFF59E0B).withValues(alpha: 0.15)
      : const Color(0xFFFEF3C7);

  Color get red => isDark ? const Color(0xFFEF4444) : const Color(0xFFDC2626);
  Color get redText => isDark ? const Color(0xFFF87171) : const Color(0xFFB91C1C);
  Color get redPillBg => isDark
      ? const Color(0xFFEF4444).withValues(alpha: 0.15)
      : const Color(0xFFFEE2E2);

  Color get pink => isDark ? const Color(0xFFEC4899) : const Color(0xFFDB2777);
  Color get pinkText => isDark ? const Color(0xFFF472B6) : const Color(0xFFBE185D);
  Color get pinkPillBg => isDark
      ? const Color(0xFFEC4899).withValues(alpha: 0.15)
      : const Color(0xFFFCE7F3);

  // Shadows & Handles
  Color get cardShadow => isDark
      ? Colors.black.withValues(alpha: 0.25)
      : const Color(0xFF0F172A).withValues(alpha: 0.06);

  List<BoxShadow>? get cardShadows => isDark
      ? null
      : [
          BoxShadow(
            color: cardShadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ];

  Color get dragHandle => isDark ? Colors.white24 : const Color(0xFFCBD5E1);

  /// Adaptive theme wrapper for `showDatePicker` / `showTimePicker`.
  ThemeData pickerTheme(BuildContext context) {
    final base = isDark ? ThemeData.dark() : ThemeData.light();
    return base.copyWith(
      colorScheme: (isDark ? const ColorScheme.dark() : const ColorScheme.light()).copyWith(
        primary: indigo,
        onPrimary: Colors.white,
        surface: cardBg,
        onSurface: textPrimary,
      ),
      dialogTheme: DialogThemeData(backgroundColor: dialogBg),
    );
  }
}

extension FinancePaletteContext on BuildContext {
  FinPalette get fin => FinPalette(isAppDark);
}
