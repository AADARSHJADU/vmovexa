import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../../utils/driver_l10n.dart';
import '../model/help_support_models.dart';

class VideoAcademySheet extends StatelessWidget {
  final DriverVideoAcademy academy;

  const VideoAcademySheet({super.key, required this.academy});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: p.sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.only(top: 16, left: 20, right: 20, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: p.dragHandle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.bluePillBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: p.blue.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        DriverL10n.localizeHelpFallback(academy.badge),
                        style: TextStyle(
                          color: p.blueText,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DriverL10n.localizeHelpFallback(academy.title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DriverL10n.localizeHelpFallback(academy.description),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textMuted, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.close, color: p.textMuted, size: 22),
                onPressed: () => Get.back(),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Videos List
          Expanded(
            child: ListView.separated(
              itemCount: academy.videos.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final video = academy.videos[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.borderStrong),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: p.subtleOverlay,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        _getVideoCategoryLabel(video.category).toUpperCase(),
                                        style: const TextStyle(
                                          color: AppTheme.gradientPink,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '•  ${DriverL10n.localizeHelpFallback(video.duration)}',
                                      style: TextStyle(color: p.textSubtle, fontSize: 10),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: p.greenPillBg,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        DriverL10n.localizeHelpFallback(video.level),
                                        style: TextStyle(
                                          color: p.greenText,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DriverL10n.localizeHelpFallback(video.title),
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DriverL10n.localizeHelpFallback(video.desc),
                                  style: TextStyle(color: p.textSecondary, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (video.chapters.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: p.cardBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'key_walkthrough_steps'.tr,
                                style: TextStyle(
                                  color: p.textSecondary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              ...video.chapters.map(
                                (ch) => Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '✓ ',
                                        style: TextStyle(color: p.greenText, fontSize: 10, fontWeight: FontWeight.bold),
                                      ),
                                      Expanded(
                                        child: Text(
                                          DriverL10n.localizeHelpFallback(ch),
                                          style: TextStyle(color: p.textMuted, fontSize: 10.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getVideoCategoryLabel(String cat) {
    switch (cat.toLowerCase()) {
      case 'training':
        return 'video_cat_training'.tr;
      case 'getting started':
        return 'video_cat_getting_started'.tr;
      case 'navigation':
        return 'video_cat_navigation'.tr;
      case 'emergency sos':
        return 'video_cat_emergency_sos'.tr;
      case 'shift end':
        return 'video_cat_shift_end'.tr;
      default:
        return cat;
    }
  }
}
