import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/theme_controller.dart';

/// Theme-aware color palette for the Driver role flow.
/// Preserves the original dark palette in dark mode and provides a clean,
/// high-contrast slate/white palette in light mode.
@immutable
class DriverPalette {
  final bool isDark;

  const DriverPalette(this.isDark);

  static DriverPalette get current => DriverPalette(
        Get.isRegistered<ThemeController>() ? ThemeController.to.isDark : true,
      );

  // Core Surfaces
  Color get bg => isDark ? const Color(0xFF0B0B14) : const Color(0xFFF8FAFC);
  Color get cardBg => isDark ? const Color(0xFF15151F) : const Color(0xFFFFFFFF);
  Color get fieldBg => isDark ? const Color(0xFF1B1B27) : const Color(0xFFF1F5F9);
  Color get elevatedBg => isDark ? const Color(0xFF1F2030) : const Color(0xFFE2E8F0);
  Color get drawerBg => isDark ? const Color(0xFF0F101A) : const Color(0xFFFFFFFF);
  Color get drawerSurface => isDark ? const Color(0xFF161726) : const Color(0xFFF8FAFC);
  Color get sheetBg => isDark ? const Color(0xFF151522) : const Color(0xFFFFFFFF);
  Color get dialogBg => isDark ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF);

  // Borders & Dividers
  Color get border => isDark ? const Color(0x14FFFFFF) : const Color(0xFFE2E8F0);
  Color get borderStrong => isDark ? const Color(0x1FFFFFFF) : const Color(0xFFCBD5E1);
  Color get divider => isDark ? const Color(0x14FFFFFF) : const Color(0xFFE2E8F0);
  Color get subtleOverlay => isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF1F5F9);

  // Text
  Color get textPrimary => isDark ? Colors.white : const Color(0xFF0F172A);
  Color get textSecondary => isDark ? Colors.white70 : const Color(0xFF334155);
  Color get textMuted => isDark ? Colors.white54 : const Color(0xFF64748B);
  Color get textSubtle => isDark ? Colors.white38 : const Color(0xFF94A3B8);
  Color get textMono => isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155);
  Color get navTitle => isDark ? const Color(0xFFE4E4E7) : const Color(0xFF1E293B);
  Color get sectionHeader => isDark ? const Color(0xFF71717A) : const Color(0xFF64748B);

  // Icons
  Color get iconPrimary => isDark ? Colors.white : const Color(0xFF0F172A);
  Color get iconSecondary => isDark ? Colors.white70 : const Color(0xFF475569);
  Color get iconMuted => isDark ? Colors.white54 : const Color(0xFF64748B);

  // Brand & Semantic Accents (contrast-tuned for light & dark)
  Color get blue => const Color(0xFF3F7BF5);
  Color get blueText => isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
  Color get blueSoftText => isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8);
  Color get bluePillBg => isDark ? const Color(0xFF1E3A8A).withValues(alpha: 0.5) : const Color(0xFFDBEAFE);

  Color get indigo => const Color(0xFF6366F1);
  Color get indigoText => isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5);
  Color get purple => const Color(0xFFB042FF);
  Color get purpleText => isDark ? const Color(0xFFC084FC) : const Color(0xFF7C3AED);

  Color get green => isDark ? const Color(0xFF10B981) : const Color(0xFF059669);
  Color get greenText => isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
  Color get greenPillBg => isDark ? const Color(0xFF064E3B).withValues(alpha: 0.55) : const Color(0xFFD1FAE5);

  Color get amber => isDark ? const Color(0xFFF59E0B) : const Color(0xFFD97706);
  Color get amberText => isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
  Color get amberPillBg => isDark ? const Color(0xFF78350F).withValues(alpha: 0.5) : const Color(0xFFFEF3C7);
  Color get amberBannerBg => isDark ? const Color(0xFF2A1C0E) : const Color(0xFFFFFBEB);
  Color get amberBannerSub => isDark ? Colors.white70 : const Color(0xFF78350F);

  Color get red => isDark ? const Color(0xFFEF4444) : const Color(0xFFDC2626);
  Color get redText => isDark ? const Color(0xFFF87171) : const Color(0xFFB91C1C);
  Color get redPillBg => isDark ? const Color(0xFF7F1D1D).withValues(alpha: 0.45) : const Color(0xFFFEE2E2);

  Color get cyan => isDark ? const Color(0xFF06B6D4) : const Color(0xFF0891B2);
  Color get cyanText => isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);

  Color get cardShadow => isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0xFF0F172A).withValues(alpha: 0.06);
  List<BoxShadow>? get cardShadows => isDark
      ? null
      : [BoxShadow(color: cardShadow, blurRadius: 10, offset: const Offset(0, 4))];
  Color get dragHandle => isDark ? Colors.white24 : const Color(0xFFCBD5E1);
}

extension DriverPaletteContext on BuildContext {
  DriverPalette get drv => DriverPalette(isAppDark);
}
