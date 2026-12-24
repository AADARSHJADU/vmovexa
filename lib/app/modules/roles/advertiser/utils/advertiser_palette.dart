import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/theme_controller.dart';

/// Theme-aware color palette for the Advertiser role flow.
/// Preserves the original dark palette in dark mode and provides a clean,
/// high-contrast slate/white palette in light mode.
@immutable
class AdvertiserPalette {
  final bool isDark;

  const AdvertiserPalette(this.isDark);

  static AdvertiserPalette get current => AdvertiserPalette(
        Get.isRegistered<ThemeController>() ? ThemeController.to.isDark : true,
      );

  // Core Surfaces
  Color get bg => isDark ? const Color(0xFF060709) : const Color(0xFFF8FAFC);
  Color get cardBg => isDark ? const Color(0xFF10121A) : const Color(0xFFFFFFFF);
  Color get cardAltBg => isDark ? const Color(0xFF151823) : const Color(0xFFF1F5F9);
  Color get fieldBg => isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
  Color get inputBg => isDark ? const Color(0xFF0D0E14) : const Color(0xFFF8FAFC);
  Color get elevatedBg => isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
  Color get drawerBg => isDark ? const Color(0xFF0F172A) : const Color(0xFFFFFFFF);
  Color get sheetBg => isDark ? const Color(0xFF10121A) : const Color(0xFFFFFFFF);
  Color get dialogBg => isDark ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF);
  Color get darkSurface => isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);

  // Borders & Dividers
  Color get border => isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
  Color get cardBorder => isDark ? const Color(0xFF1C1F2E) : const Color(0xFFE2E8F0);
  Color get inputBorder => isDark ? const Color(0xFF1A1C28) : const Color(0xFFCBD5E1);
  Color get borderStrong => isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
  Color get divider => isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
  Color get subtleOverlay => isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF1F5F9);
  Color get subtleBorder => isDark ? Colors.white12 : const Color(0xFFE2E8F0);
  Color get btnMutedBg => isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);

  // Text
  Color get textPrimary => isDark ? Colors.white : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
  Color get textBody => isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155);
  Color get textMuted => isDark ? const Color(0xFF64748B) : const Color(0xFF64748B);
  Color get textSubtle => isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8);
  Color get sectionHeader => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  // Icons
  Color get iconPrimary => isDark ? Colors.white : const Color(0xFF0F172A);
  Color get iconSecondary => isDark ? Colors.white70 : const Color(0xFF475569);
  Color get iconMuted => isDark ? const Color(0xFF64748B) : const Color(0xFF64748B);

  // Brand & Semantic Accents (contrast-tuned for light & dark)
  Color get indigo => isDark ? const Color(0xFF6366F1) : const Color(0xFF4F46E5);
  Color get indigoText => isDark ? const Color(0xFF818CF8) : const Color(0xFF4338CA);
  Color get indigoPillBg => isDark
      ? const Color(0xFF6366F1).withValues(alpha: 0.15)
      : const Color(0xFFEEF2FF);

  Color get violet => isDark ? const Color(0xFF8B5CF6) : const Color(0xFF7C3AED);
  Color get violetText => isDark ? const Color(0xFFA78BFA) : const Color(0xFF6D28D9);
  Color get violetPillBg => isDark
      ? const Color(0xFF8B5CF6).withValues(alpha: 0.15)
      : const Color(0xFFF3E8FF);

  Color get purple => isDark ? const Color(0xFFA855F7) : const Color(0xFF9333EA);
  Color get purpleText => isDark ? const Color(0xFFC084FC) : const Color(0xFF7E22CE);
  Color get purplePillBg => isDark
      ? const Color(0xFFA855F7).withValues(alpha: 0.15)
      : const Color(0xFFF3E8FF);

  Color get blue => isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB);
  Color get blueText => isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8);
  Color get blueSoftText => isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E40AF);
  Color get bluePillBg => isDark
      ? const Color(0xFF3B82F6).withValues(alpha: 0.15)
      : const Color(0xFFDBEAFE);

  Color get cyan => isDark ? const Color(0xFF06B6D4) : const Color(0xFF0891B2);
  Color get cyanText => isDark ? const Color(0xFF22D3EE) : const Color(0xFF0E7490);
  Color get cyanPillBg => isDark
      ? const Color(0xFF06B6D4).withValues(alpha: 0.15)
      : const Color(0xFFCFFAFE);

  Color get teal => isDark ? const Color(0xFF14B8A6) : const Color(0xFF0D9488);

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
        primary: violet,
        onPrimary: Colors.white,
        surface: cardBg,
        onSurface: textPrimary,
      ),
      dialogTheme: DialogThemeData(backgroundColor: dialogBg),
    );
  }
}

extension AdvertiserPaletteContext on BuildContext {
  AdvertiserPalette get adv => AdvertiserPalette(isAppDark);
}
