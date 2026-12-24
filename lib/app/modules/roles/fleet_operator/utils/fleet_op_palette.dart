import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/theme_controller.dart';

/// Theme-aware color palette for the Fleet Operator role flow.
/// Preserves the original dark palette in dark mode and provides a clean,
/// high-contrast slate/white palette in light mode.
@immutable
class FleetOpPalette {
  final bool isDark;

  const FleetOpPalette(this.isDark);

  static FleetOpPalette get current => FleetOpPalette(
        Get.isRegistered<ThemeController>() ? ThemeController.to.isDark : true,
      );

  // Core Surfaces
  Color get bg => isDark ? const Color(0xFF060709) : const Color(0xFFF8FAFC);
  Color get cardBg => isDark ? const Color(0xFF10121A) : const Color(0xFFFFFFFF);
  Color get cardAltBg => isDark ? const Color(0xFF151823) : const Color(0xFFF1F5F9);
  Color get fieldBg => isDark ? const Color(0xFF0D0E14) : const Color(0xFFF1F5F9);
  Color get inputBg => isDark ? const Color(0xFF0D0E14) : const Color(0xFFF8FAFC);
  Color get elevatedBg => isDark ? const Color(0xFF1C1F2E) : const Color(0xFFE2E8F0);
  Color get drawerBg => isDark ? const Color(0xFF0A0C14) : const Color(0xFFFFFFFF);
  Color get sheetBg => isDark ? const Color(0xFF10121A) : const Color(0xFFFFFFFF);
  Color get dialogBg => isDark ? const Color(0xFF10121A) : const Color(0xFFFFFFFF);
  Color get darkSurface => isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);

  // Borders & Dividers
  Color get border => isDark ? const Color(0xFF1C1F2E) : const Color(0xFFE2E8F0);
  Color get cardBorder => isDark ? const Color(0xFF1C1F2E) : const Color(0xFFE2E8F0);
  Color get inputBorder => isDark ? const Color(0xFF1A1C28) : const Color(0xFFCBD5E1);
  Color get borderStrong => isDark ? Colors.white24 : const Color(0xFFCBD5E1);
  Color get divider => isDark ? const Color(0xFF1C1F2E) : const Color(0xFFE2E8F0);
  Color get subtleOverlay => isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF1F5F9);
  Color get subtleBorder => isDark ? Colors.white10 : const Color(0xFFE2E8F0);
  Color get btnMutedBg => isDark ? Colors.white10 : const Color(0xFFF1F5F9);

  // Text
  Color get textPrimary => isDark ? Colors.white : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? const Color(0xFF9CA3AF) : const Color(0xFF334155);
  Color get textBody => isDark ? Colors.white70 : const Color(0xFF334155);
  Color get textMuted => isDark ? const Color(0xFF6B7280) : const Color(0xFF64748B);
  Color get textSubtle => isDark ? Colors.white38 : const Color(0xFF94A3B8);
  Color get textMono => isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155);
  Color get sectionHeader => isDark ? const Color(0xFF6B7280) : const Color(0xFF64748B);

  // Icons
  Color get iconPrimary => isDark ? Colors.white : const Color(0xFF0F172A);
  Color get iconSecondary => isDark ? Colors.white70 : const Color(0xFF475569);
  Color get iconMuted => isDark ? const Color(0xFF6B7280) : const Color(0xFF64748B);

  // Brand & Semantic Accents (contrast-tuned for light & dark)
  Color get indigo => isDark ? const Color(0xFF6366F1) : const Color(0xFF4F46E5);
  Color get indigoText => isDark ? const Color(0xFF818CF8) : const Color(0xFF4338CA);
  Color get indigoPillBg => isDark
      ? const Color(0xFF6366F1).withValues(alpha: 0.15)
      : const Color(0xFFEEF2FF);

  Color get blue => isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB);
  Color get blueText => isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8);
  Color get blueSoftText => isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E40AF);
  Color get bluePillBg => isDark
      ? const Color(0xFF3B82F6).withValues(alpha: 0.15)
      : const Color(0xFFDBEAFE);

  Color get lightBlue => isDark ? Colors.lightBlueAccent : const Color(0xFF0284C7);
  Color get cyan => isDark ? const Color(0xFF06B6D4) : const Color(0xFF0891B2);
  Color get cyanText => isDark ? const Color(0xFF22D3EE) : const Color(0xFF0E7490);
  Color get teal => isDark ? Colors.tealAccent : const Color(0xFF0D9488);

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
  Color get rose => isDark ? const Color(0xFFF43F5E) : const Color(0xFFE11D48);

  Color get purple => isDark ? const Color(0xFFA855F7) : const Color(0xFF9333EA);
  Color get purpleText => isDark ? const Color(0xFFC084FC) : const Color(0xFF7E22CE);
  Color get purplePillBg => isDark
      ? const Color(0xFFA855F7).withValues(alpha: 0.15)
      : const Color(0xFFF3E8FF);

  // Gradients & Shadows
  LinearGradient get alertsBannerGradient => isDark
      ? LinearGradient(
          colors: [
            const Color(0xFF1E1B4B).withValues(alpha: 0.8),
            const Color(0xFF0F172A).withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      : const LinearGradient(
          colors: [
            Color(0xFFEEF2FF),
            Color(0xFFE0E7FF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );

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

extension FleetOpPaletteContext on BuildContext {
  FleetOpPalette get flt => FleetOpPalette(isAppDark);
}
