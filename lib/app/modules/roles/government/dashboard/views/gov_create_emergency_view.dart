import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/widgets/custom_text_field.dart';
import '../controllers/government_dashboard_controller.dart';

class GovCreateEmergencyView extends GetView<GovernmentDashboardController> {
  const GovCreateEmergencyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: const Color(0xFF131826),
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'gov_emergency.create_title'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'gov_emergency.create_subtitle'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10,
              ),
            ),
          ],
        ),
        actions: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.5), width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'gov_emergency.channel_active'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFFCA5A5),
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Hero Alert Warning Card (Matching Admin Panel GovEmergencyBroadcastPage)
            _buildHeroWarningCard(),
            const SizedBox(height: 20),

            // 2. Alert Broadcast Headline * with live /100 chars counter
            _buildHeadlineSection(),
            const SizedBox(height: 18),

            // 3. Emergency Number (optional) with overlay hint
            _buildEmergencyNumberSection(),
            const SizedBox(height: 18),

            // 4. Severity Level (4 selectable cards matching Admin Panel)
            _buildSeveritySection(),
            const SizedBox(height: 22),

            // 5. Upload Creative Assets or Video URL (EmergencyCreativeEditor & Gallery)
            _buildCreativeEditorSection(context),
            const SizedBox(height: 22),

            // 6. Broadcast Target Scope (All Screens vs Specific Routes & Vehicles)
            _buildTargetScopeSection(),
            const SizedBox(height: 20),

            // 7. Settings Toggles (Push Notification & Auto-Expire)
            _buildSettingsToggles(context),
            const SizedBox(height: 26),

            // 8. Big Submit CTA Button with SuperAdmin note
            _buildSubmitSection(),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 1. HERO WARNING CARD
  // ==========================================
  Widget _buildHeroWarningCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFEF4444).withValues(alpha: 0.2),
            const Color(0xFFEF4444).withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEF4444).withValues(alpha: 0.5),
          width: 1.4,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444).withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.6), width: 1.2),
            ),
            child: Center(
              child: SvgPicture.asset(
                'assets/icons/active-alert.svg',
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(Color(0xFFEF4444), BlendMode.srcIn),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'gov_emergency.high_priority_transmitter'.tr,
                  style: const TextStyle(
                    color: Color(0xFFEF4444),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'gov_emergency.hero_warning_desc_exact'.tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 2. HEADLINE SECTION
  // ==========================================
  Widget _buildHeadlineSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Icon(Icons.title_rounded, color: Color(0xFFEF4444), size: 16),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'gov_emergency.headline_label'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Text(' *', style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Obx(() => Text(
                  '${controller.headlineCharLength.value}${'gov_emergency.chars_100'.tr}',
                  style: const TextStyle(color: Colors.white54, fontSize: 11, fontFamily: 'monospace'),
                )),
          ],
        ),
        const SizedBox(height: 8),
        CustomTextField(
          hintText: 'gov_emergency.headline_placeholder_exact'.tr,
          controller: controller.alertHeadlineController,
          maxLines: 2,
          inputFormatters: [LengthLimitingTextInputFormatter(100)],
        ),
      ],
    );
  }

  // ==========================================
  // 3. EMERGENCY NUMBER SECTION
  // ==========================================
  Widget _buildEmergencyNumberSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.phone_in_talk_rounded, color: Color(0xFFEF4444), size: 16),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'gov_emergency.emergency_number_label'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'gov_emergency.optional'.tr,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
            ),
          ],
        ),
        const SizedBox(height: 8),
        CustomTextField(
          hintText: 'gov_emergency.emergency_number_placeholder'.tr,
          controller: controller.emergencyNumberController,
          inputFormatters: [LengthLimitingTextInputFormatter(40)],
        ),
        const SizedBox(height: 4),
        Text(
          'gov_emergency.emergency_number_hint'.tr,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
        ),
      ],
    );
  }

  // ==========================================
  // 4. SEVERITY LEVEL (4 SELECTABLE CARDS)
  // ==========================================
  Widget _buildSeveritySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/icons/fleet_operator_icons/securityA.svg',
              width: 16,
              height: 16,
              colorFilter: const ColorFilter.mode(Color(0xFFEF4444), BlendMode.srcIn),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'gov_emergency.severity'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Obx(() {
          final currentSev = controller.selectedSeverity.value;
          return GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.85,
            children: [
              _buildSeverityCard(
                level: 'Critical',
                title: 'critical'.tr,
                desc: 'gov_emergency.full_screen_flash'.tr,
                iconData: Icons.notifications_active_rounded,
                iconColor: const Color(0xFFEF4444),
                isSelected: currentSev == 'Critical',
                onTap: () => controller.selectedSeverity.value = 'Critical',
              ),
              _buildSeverityCard(
                level: 'High',
                title: 'high'.tr,
                desc: 'gov_emergency.top_banner_override'.tr,
                iconData: Icons.warning_amber_rounded,
                iconColor: const Color(0xFFF59E0B),
                isSelected: currentSev == 'High',
                onTap: () => controller.selectedSeverity.value = 'High',
              ),
              _buildSeverityCard(
                level: 'Medium',
                title: 'medium'.tr,
                desc: 'gov_emergency.ticker_scroll'.tr,
                iconData: Icons.campaign_rounded,
                iconColor: const Color(0xFF3B82F6),
                isSelected: currentSev == 'Medium',
                onTap: () => controller.selectedSeverity.value = 'Medium',
              ),
              _buildSeverityCard(
                level: 'Low',
                title: 'low'.tr,
                desc: 'gov_emergency.standard_loop'.tr,
                iconData: Icons.info_outline_rounded,
                iconColor: const Color(0xFF94A3B8),
                isSelected: currentSev == 'Low',
                onTap: () => controller.selectedSeverity.value = 'Low',
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildSeverityCard({
    required String level,
    required String title,
    required String desc,
    required IconData iconData,
    required Color iconColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? iconColor.withValues(alpha: 0.12) : AppColors.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? iconColor : AppColors.cardBorder,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(iconData, color: iconColor, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? iconColor : Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 8.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 5. UPLOAD CREATIVE ASSETS OR VIDEO URL
  // ==========================================
  Widget _buildCreativeEditorSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'gov_emergency.upload_assets_or_url'.tr,
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'gov_emergency.attach_multiple_hint'.tr,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 10, height: 1.3),
          ),
          const SizedBox(height: 14),

          // 5 Filter Tabs (All Creatives, Image, Video, PDF Document, URL)
          _buildCreativeTypeFilterTabs(),
          const SizedBox(height: 14),

          // Upload Box or URL Input Box based on active tab
          Obx(() {
            if (controller.activeCreativeTab.value == 'URL') {
              return _buildUrlInputBox();
            } else {
              return _buildUploadPickerBox();
            }
          }),
          const SizedBox(height: 16),

          // Attached Creative Assets Gallery
          Obx(() {
            if (controller.mediaItems.isEmpty) return const SizedBox.shrink();
            return _buildAttachedGallery();
          }),

          // Transit Screen Media Preview (16:9 Black Screen + Emergency Number Overlay)
          const SizedBox(height: 16),
          _buildTransitScreenPreview(),
        ],
      ),
    );
  }

  Widget _buildCreativeTypeFilterTabs() {
    final tabs = [
      {'key': 'All', 'label': 'gov_emergency.all_creatives'.tr, 'icon': Icons.folder_open_rounded},
      {'key': 'Image', 'label': 'gov_emergency.type_image'.tr, 'icon': Icons.image_rounded},
      {'key': 'Video', 'label': 'gov_emergency.type_video'.tr, 'icon': Icons.videocam_rounded},
      {'key': 'PDF', 'label': 'gov_emergency.type_pdf'.tr, 'icon': Icons.picture_as_pdf_rounded},
      {'key': 'URL', 'label': 'gov_emergency.type_url'.tr, 'icon': Icons.link_rounded},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Obx(() {
        final active = controller.activeCreativeTab.value;
        return Row(
          children: tabs.map((t) {
            final isSelected = active == t['key'];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => controller.activeCreativeTab.value = t['key'] as String,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : AppColors.cardBorder,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(t['icon'] as IconData, color: isSelected ? Colors.white : Colors.white70, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        t['label'] as String,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontSize: 10.5,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      }),
    );
  }

  Widget _buildUrlInputBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'gov_emergency.youtube_web_url_label'.tr,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller.mediaUrlInputController,
            style: const TextStyle(color: Colors.white, fontSize: 12),
            decoration: InputDecoration(
              hintText: 'gov_emergency.paste_url_ph'.tr,
              hintStyle: const TextStyle(color: Colors.white38, fontSize: 11),
              filled: true,
              fillColor: const Color(0xFF1E293B),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: controller.addWebMediaUrl,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      'gov_emergency.add_to_creatives'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadPickerBox() {
    return GestureDetector(
      onTap: () => controller.pickCreativeMedia(controller.activeCreativeTab.value),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.18),
            width: 1.4,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cloud_upload_outlined, color: Colors.white70, size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              'gov_emergency.upload_assets_multi'.tr,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'gov_emergency.drag_drop_files'.tr,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
            ),
            const SizedBox(height: 6),
            Text(
              'gov_emergency.upload_limits'.tr,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 8.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // ATTACHED CREATIVE ASSETS GALLERY
  // ==========================================
  Widget _buildAttachedGallery() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '${'gov_emergency.attached_creative_assets'.tr} (${controller.mediaItems.length})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'gov_emergency.preview_ready_badge'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF34D399), fontSize: 8.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            GestureDetector(
              onTap: () => controller.pickCreativeMedia(
                controller.activeCreativeTab.value == 'URL' ? 'All' : controller.activeCreativeTab.value,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  'gov_emergency.add_more_files'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            GestureDetector(
              onTap: controller.clearAllCreatives,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.4)),
                ),
                child: Text(
                  'gov_emergency.clear_all'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFFF87171), fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: controller.mediaItems.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, idx) {
            final item = controller.mediaItems[idx];
            final isSelected = controller.selectedPreviewIndex.value == idx;
            return Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF1E293B) : Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? const Color(0xFF3B82F6) : AppColors.cardBorder,
                  width: isSelected ? 1.4 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Thumbnail or Icon
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: item.type == 'Image' && item.localPath != null
                            ? Image.file(
                                File(item.localPath!),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.image, color: Colors.white54, size: 20),
                              )
                            : Icon(
                                item.type == 'Video'
                                    ? Icons.videocam_rounded
                                    : item.type == 'PDF'
                                        ? Icons.picture_as_pdf_rounded
                                        : Icons.link_rounded,
                                color: item.type == 'Video'
                                    ? const Color(0xFF6366F1)
                                    : item.type == 'PDF'
                                        ? const Color(0xFFEF4444)
                                        : const Color(0xFF3B82F6),
                                size: 22,
                              ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${GovernmentDashboardController.localizedMediaType(item.type)} · ${GovernmentDashboardController.localizedMediaSize(item.size)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 18),
                        onPressed: () => controller.removeCreativeItem(item.id),
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.only(left: 6),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                '${'gov_emergency.seq'.tr} ${idx + 1}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 6),
                            SizedBox(
                              width: 40,
                              height: 28,
                              child: TextField(
                                keyboardType: TextInputType.number,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                                decoration: InputDecoration(
                                  contentPadding: EdgeInsets.zero,
                                  filled: true,
                                  fillColor: const Color(0xFF0F172A),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide.none),
                                ),
                                controller: TextEditingController(text: item.displayDurationSec.toString())
                                  ..selection = TextSelection.collapsed(offset: item.displayDurationSec.toString().length),
                                onSubmitted: (val) {
                                  final n = int.tryParse(val) ?? 15;
                                  controller.updateCreativeDuration(item.id, n);
                                },
                              ),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'gov_emergency.sec'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Preview toggle button
                      Flexible(
                        child: GestureDetector(
                          onTap: () => controller.selectedPreviewIndex.value = idx,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF3B82F6) : Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isSelected) const Icon(Icons.check_circle_rounded, color: Colors.white, size: 12),
                                if (isSelected) const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    isSelected ? 'gov_emergency.viewing'.tr : 'gov_emergency.preview'.tr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : Colors.white70,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // ==========================================
  // TRANSIT SCREEN MEDIA PREVIEW (16:9 Black Screen Simulator)
  // ==========================================
  Widget _buildTransitScreenPreview() {
    return Obx(() {
      final items = controller.mediaItems;
      final selectedIdx = controller.selectedPreviewIndex.value;
      final active = items.isNotEmpty && selectedIdx < items.length ? items[selectedIdx] : null;
      final emgNumber = controller.emergencyNumberController.text.trim();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  'gov_emergency.media_preview_title'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
              ),
              if (active != null)
                Flexible(
                  flex: 0,
                  child: Text(
                    ' • ${selectedIdx + 1} / ${items.length}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.2),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Media Content
                  if (active == null)
                    Center(
                      child: Text(
                        'gov_emergency.attach_to_preview'.tr,
                        style: const TextStyle(color: Colors.white38, fontSize: 11),
                      ),
                    )
                  else if (active.type == 'Image' && active.localPath != null)
                    Image.file(
                      File(active.localPath!),
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Center(
                        child: Icon(Icons.image, color: Colors.white38, size: 36),
                      ),
                    )
                  else if (active.url != null && active.url!.isNotEmpty && (active.type == 'Image'))
                    Image.network(
                      active.url!,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Center(
                        child: Icon(Icons.image, color: Colors.white38, size: 36),
                      ),
                    )
                  else
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            active.type == 'Video'
                                ? Icons.play_circle_fill_rounded
                                : active.type == 'PDF'
                                    ? Icons.picture_as_pdf_rounded
                                    : Icons.open_in_browser_rounded,
                            color: Colors.white70,
                            size: 42,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            active.name,
                            style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                  // Floating Emergency Helpline Overlay Banner at Bottom-Center
                  if (emgNumber.isNotEmpty)
                    Positioned(
                      bottom: 12,
                      left: 16,
                      right: 16,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC2626),
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.5),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            '${'gov_emergency.emergency_colon'.tr} $emgNumber',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  // ==========================================
  // 6. TARGET BROADCAST SCOPE & ROUTE PICKER
  // ==========================================
  Widget _buildTargetScopeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/icons/tower.svg',
              width: 18,
              height: 18,
              colorFilter: const ColorFilter.mode(Color(0xFFEF4444), BlendMode.srcIn),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'gov_emergency.target_scope'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 2 Radio Cards: All Screens vs Geofence Targeting
        Obx(() {
          final isAll = controller.targetAllScreens.value;
          return Column(
            children: [
              _buildScopeOptionCard(
                title: 'gov_emergency.all_screens_opt'.tr,
                subtitle: 'gov_emergency.all_screens_desc'.tr,
                iconData: Icons.public_rounded,
                isSelected: isAll,
                onTap: () => controller.targetAllScreens.value = true,
              ),
              const SizedBox(height: 10),
              _buildScopeOptionCard(
                title: 'gov_emergency.location_based'.tr,
                subtitle: 'gov_emergency.location_based_desc'.tr,
                iconData: Icons.radar_rounded,
                isSelected: !isAll,
                onTap: () {
                  controller.targetAllScreens.value = false;
                  if (controller.emergencyGeofences.isEmpty) {
                    controller.addEmergencyGeofence();
                  }
                },
              ),
            ],
          );
        }),

        // Geofence Radius Picker (Expanded when Geofence Targeting is chosen)
        Obx(() {
          if (controller.targetAllScreens.value) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 14),
            child: _buildEmergencyGeofenceSection(),
          );
        }),
      ],
    );
  }

  Widget _buildScopeOptionCard({
    required String title,
    required String subtitle,
    required IconData iconData,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEF4444).withValues(alpha: 0.12) : AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFFEF4444) : AppColors.cardBorder,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFEF4444).withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(iconData, color: isSelected ? const Color(0xFFEF4444) : Colors.white70, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? const Color(0xFFEF4444) : Colors.white38,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // EMERGENCY GEOFENCE TARGETING SECTION (Location Based)
  // ==========================================
  Widget _buildEmergencyGeofenceSection() {
    return Obx(() {
      final preview = controller.emergencyTargetingPreview.value;
      final isLoading = controller.isLoadingEmergencyPreview.value;

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF131826),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Search a location (Places search)
            Text(
              'geofence_search'.tr,
              style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: TextField(
                controller: controller.locationSearchController,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                onChanged: (v) => controller.onLocationSearchChanged(v),
                decoration: InputDecoration(
                  hintText: 'geofence_search_placeholder'.tr,
                  hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
                  suffixIcon: Obx(() {
                    if (controller.isSearchingLocation.value) {
                      return const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFEF4444)),
                        ),
                      );
                    }
                    if (controller.locationSearchController.text.isNotEmpty) {
                      return IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 18),
                        onPressed: () {
                          controller.locationSearchController.clear();
                          controller.locationPredictions.clear();
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
            ),

            // Predictions Dropdown
            Obx(() {
              final places = controller.locationPredictions;
              if (places.isEmpty) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF334155)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: places.length,
                  separatorBuilder: (_, _) => const Divider(color: Color(0xFF334155), height: 1),
                  itemBuilder: (context, i) {
                    final p = places[i];
                    return InkWell(
                      onTap: () => controller.selectPlacePrediction(p),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            const Icon(Icons.place_outlined, color: Color(0xFFF87171), size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (p.formattedAddress.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      p.formattedAddress,
                                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
            const SizedBox(height: 14),

            // 2. Interactive Map (FlutterMap with CircleLayer & MarkerLayer)
            Container(
              height: 260,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder),
              ),
              clipBehavior: Clip.antiAlias,
              child: Obx(() {
                final currentFences = controller.emergencyGeofences;
                final currentIdx = controller.activeEmergencyGeofenceIndex.value;
                final curActive = controller.activeEmergencyGeofence;
                final centerLat = (curActive != null && curActive.latitude != null) ? curActive.latitude! : 22.7196;
                final centerLng = (curActive != null && curActive.longitude != null) ? curActive.longitude! : 75.8577;

                final circles = <CircleMarker>[];
                final markers = <Marker>[];

                for (int i = 0; i < currentFences.length; i++) {
                  final f = currentFences[i];
                  if (f.latitude != null && f.longitude != null) {
                    final isSelected = i == currentIdx;
                    final latLng = LatLng(f.latitude!, f.longitude!);

                    circles.add(
                      CircleMarker(
                        point: latLng,
                        radius: f.radiusM.toDouble(),
                        useRadiusInMeter: true,
                        color: isSelected
                            ? const Color(0xFFEF4444).withValues(alpha: 0.18)
                            : const Color(0xFF64748B).withValues(alpha: 0.08),
                        borderColor: isSelected ? const Color(0xFFEF4444) : const Color(0xFF64748B),
                        borderStrokeWidth: isSelected ? 2.5 : 1.5,
                      ),
                    );

                    markers.add(
                      Marker(
                        point: latLng,
                        width: 38,
                        height: 38,
                        child: GestureDetector(
                          onTap: () => controller.setActiveEmergencyGeofence(i),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: isSelected ? AppTheme.primaryGradient : null,
                              color: isSelected ? null : const Color(0xFF64748B),
                              border: Border.all(color: Colors.white, width: 2.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                }

                return FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(centerLat, centerLng),
                    initialZoom: 13.0,
                    onTap: (_, point) {
                      controller.selectMapCoordinates(point.latitude, point.longitude);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.vmovexa.app',
                    ),
                    CircleLayer(circles: circles),
                    MarkerLayer(markers: markers),
                  ],
                );
              }),
            ),
            const SizedBox(height: 14),

            // 3. Radius (km) & Add location Row
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'geofence_radius_km'.tr,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Obx(() {
                              final active = controller.activeEmergencyGeofence;
                              final km = active != null ? active.radiusKm : 2.0;
                              return Text(
                                '${km.toStringAsFixed(1)} ${'km_short'.tr} (${active?.radiusM ?? 2000} ${'unit_m'.tr})',
                                style: const TextStyle(color: Color(0xFFF87171), fontSize: 11, fontWeight: FontWeight.w600),
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      // + Add location button with AppTheme.primaryGradient
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 165),
                        child: InkWell(
                          onTap: () => controller.addEmergencyGeofence(),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFEF4444).withValues(alpha: 0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.add_location_alt_rounded, color: Colors.white, size: 16),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    '+ ${'geofence_add_location'.tr}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Obx(() {
                    final active = controller.activeEmergencyGeofence;
                    final currentKm = active != null ? active.radiusKm : 2.0;
                    return SliderTheme(
                      data: SliderTheme.of(Get.context!).copyWith(
                        trackHeight: 3,
                        activeTrackColor: const Color(0xFFEF4444),
                        inactiveTrackColor: const Color(0xFF334155),
                        thumbColor: const Color(0xFFF87171),
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                      ),
                      child: Slider(
                        value: currentKm.clamp(0.1, 50.0),
                        min: 0.1,
                        max: 50.0,
                        divisions: 499,
                        onChanged: (v) {
                          controller.updateActiveRadiusKm(v);
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 4. Enter coordinates (lat, long) collapsible
            Obx(() {
              final isExpanded = controller.isCoordinatesExpanded.value;
              return Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => controller.isCoordinatesExpanded.toggle(),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  const Icon(Icons.pin_drop_outlined, color: AppColors.textMuted, size: 18),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'geofence_enter_coordinates'.tr,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                              color: AppColors.textMuted,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isExpanded) ...[
                      const Divider(color: Color(0xFF1E293B), height: 1),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'geofence_latitude'.tr,
                                    style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 6),
                                  _buildCoordTextField(
                                    controller: controller.latitudeInputController,
                                    hint: 'gov_emergency.lat_range_hint'.tr,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                    onChanged: (v) {
                                      final d = double.tryParse(v);
                                      controller.updateActiveCoordinates(d, controller.activeEmergencyGeofence?.longitude);
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'geofence_longitude'.tr,
                                    style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 6),
                                  _buildCoordTextField(
                                    controller: controller.longitudeInputController,
                                    hint: 'gov_emergency.lng_range_hint'.tr,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                    onChanged: (v) {
                                      final d = double.tryParse(v);
                                      controller.updateActiveCoordinates(controller.activeEmergencyGeofence?.latitude, d);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
            const SizedBox(height: 14),

            // 5. Locations (N) / Selected locations list
            Obx(() {
              final locFences = controller.emergencyGeofences;
              final curActiveIdx = controller.activeEmergencyGeofenceIndex.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${'geofence_campaign_locations'.tr} (${locFences.length})',
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (locFences.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Center(
                        child: Text(
                          'geofence_no_locations'.tr,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                        ),
                      ),
                    )
                  else
                    ...locFences.asMap().entries.map((entry) {
                      final index = entry.key;
                      final fence = entry.value;
                      final isSelected = index == curActiveIdx;
                      final name = fence.label.isNotEmpty
                          ? fence.label
                          : '${'geofence_selected_location'.tr} ${index + 1}';
                      final radiusText = fence.isValid
                          ? '${fence.radiusKm.toStringAsFixed(1)} ${'km_short'.tr}'
                          : 'geofence_complete_location'.tr;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFEF4444).withValues(alpha: 0.12) : const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? const Color(0xFFEF4444) : AppColors.cardBorder,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: InkWell(
                          onTap: () => controller.setActiveEmergencyGeofence(index),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    gradient: isSelected ? AppTheme.primaryGradient : null,
                                    color: isSelected ? null : const Color(0xFF1E293B),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: TextStyle(
                                          color: isSelected ? Colors.white : Colors.white70,
                                          fontSize: 12,
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        fence.address.isNotEmpty
                                            ? '${fence.address} · $radiusText'
                                            : '${fence.latitude != null ? '${fence.latitude?.toStringAsFixed(4)}, ${fence.longitude?.toStringAsFixed(4)}' : 'geofence_complete_location'.tr} · $radiusText',
                                        style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 96),
                                  child: InkWell(
                                    onTap: () => controller.removeEmergencyGeofence(index),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 16),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              'geofence_remove'.tr,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(color: Color(0xFFF87171), fontSize: 11, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              );
            }),

            const SizedBox(height: 14),

            // 6. Live Targeting Preview Card matching Admin Panel
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF334155), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.radar_rounded, color: Color(0xFFEF4444), size: 16),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'geofence_preview_title'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 110),
                        child: InkWell(
                          onTap: isLoading ? null : () => controller.fetchEmergencyTargetingPreview(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 12,
                                    height: 12,
                                    child: CircularProgressIndicator(strokeWidth: 1.5, color: Color(0xFFEF4444)),
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.refresh_rounded, color: Color(0xFFF87171), size: 12),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          'common.refresh'.tr,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Color(0xFFF87171), fontSize: 10, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (preview != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('geofence_eligible'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
                                const SizedBox(height: 4),
                                Text('${preview.eligibleDevices}', style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 15, fontWeight: FontWeight.bold)),
                                Text('${preview.supportedDevices} ${'geofence_supported'.tr}', style: const TextStyle(color: AppColors.textMuted, fontSize: 8.5)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('geofence_inside'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
                                const SizedBox(height: 4),
                                Text('${preview.insideVehicles}', style: const TextStyle(color: Color(0xFF34D399), fontSize: 15, fontWeight: FontWeight.bold)),
                                Text('${preview.outsideVehicles} ${'geofence_outside'.tr}', style: const TextStyle(color: AppColors.textMuted, fontSize: 8.5)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (preview.vehicles.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text('geofence_active_vehicles'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      ...preview.vehicles.take(5).map((v) => Container(
                            margin: const EdgeInsets.only(bottom: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(
                                        v.state == 'inside' ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                        color: v.state == 'inside' ? const Color(0xFF34D399) : AppColors.textMuted,
                                        size: 13,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          v.busNumber,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  v.distanceM > 0
                                      ? 'gov_emergency.km_away'.trParams({'km': (v.distanceM / 1000).toStringAsFixed(1)})
                                      : _localizedVehicleState(v.state),
                                  style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Center(
                        child: Text(
                          isLoading ? 'gov_emergency.evaluating_reach'.tr : 'gov_emergency.add_loc_refresh_preview'.tr,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildCoordTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white, fontSize: 13),
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
      ),
    );
  }

  // ==========================================
  // 7. SETTINGS TOGGLES (PUSH NOTIFICATION & AUTO-EXPIRE)
  // ==========================================
  Widget _buildSettingsToggles(BuildContext context) {
    return Column(
      children: [
        // Push notification switch
        Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder, width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/fleet_operator_icons/notification.svg',
                          width: 18,
                          height: 18,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'gov_emergency.send_push_notification'.tr,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'gov_emergency.notify_crew'.tr,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 8.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: controller.sendPushNotification.value,
                    onChanged: (val) => controller.sendPushNotification.value = val,
                    activeTrackColor: const Color(0xFFEF4444),
                    activeThumbColor: Colors.white,
                    inactiveTrackColor: Colors.grey.shade700,
                    inactiveThumbColor: Colors.white,
                    trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
                  ),
                ],
              ),
            )),
        const SizedBox(height: 10),

        // Auto Expire Alert Duration
        GestureDetector(
          onTap: () => _showDurationPicker(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder, width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      SvgPicture.asset('assets/icons/clock.svg', width: 18, height: 18),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'gov_emergency.auto_expire_alert'.tr,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'gov_emergency.resume_regular'.tr,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 8.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 110),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Obx(() => Text(
                                GovernmentDashboardController.localizedDuration(
                                  controller.autoExpireAlert.value,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFEF4444),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              )),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 13),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // 8. SUBMIT BUTTON & PRECEDENCE FOOTNOTE
  // ==========================================
  Widget _buildSubmitSection() {
    return Column(
      children: [
        Obx(() => Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: controller.isBroadcasting.value ? null : controller.broadcastEmergencyAlert,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: controller.isBroadcasting.value
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              controller.isBroadcasting.value
                                  ? 'gov_emergency.transmitting'.tr
                                  : 'gov_emergency.submit_for_superadmin'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            )),
        const SizedBox(height: 8),
        Text(
          'gov_emergency.override_precedence_note'.tr,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  void _showDurationPicker(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF131826),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'gov_emergency.auto_expire_alert'.tr,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            ...['2 Hours', '6 Hours', '12 Hours', '24 Hours'].map((dur) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  GovernmentDashboardController.localizedDuration(dur),
                  style: const TextStyle(color: Colors.white, fontSize: 12.5),
                ),
                trailing: controller.autoExpireAlert.value == dur
                    ? const Icon(Icons.check_rounded, color: Color(0xFFEF4444), size: 18)
                    : null,
                onTap: () {
                  controller.autoExpireAlert.value = dur;
                  Get.back();
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  String _localizedVehicleState(String state) {
    switch (state.trim().toLowerCase()) {
      case 'inside':
        return 'geofence_state_inside'.tr;
      case 'outside':
        return 'geofence_state_outside'.tr;
      case 'gps_unavailable':
        return 'geofence_state_gps_unavailable'.tr;
      default:
        return state;
    }
  }
}
