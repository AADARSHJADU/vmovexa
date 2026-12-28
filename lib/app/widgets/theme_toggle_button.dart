import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';
import '../theme/theme_controller.dart';

class ThemeToggleButton extends StatelessWidget {
  final bool compact;

  const ThemeToggleButton({
    super.key,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(() {
      // Read reactive themeMode so Obx tracks changes reliably.
      final mode = themeController.themeMode.value;
      final isDark = mode == ThemeMode.system
          ? context.isAppDark
          : mode == ThemeMode.dark;
      final colors = isDark ? AppColorScheme.dark : AppColorScheme.light;

      return InkWell(
        onTap: themeController.toggleTheme,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 10,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: colors.pillBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.pillBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                size: 16,
                color: isDark ? const Color(0xFFFBBF24) : colors.accentPurple,
              ),
              if (!compact) ...[
                const SizedBox(width: 6),
                Text(
                  isDark ? 'theme_light'.tr : 'theme_dark'.tr,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}
