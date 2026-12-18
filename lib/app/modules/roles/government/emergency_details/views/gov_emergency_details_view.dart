// lib/app/modules/roles/government/emergency_details/views/gov_emergency_details_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import 'package:vmovexa/app/modules/roles/government/dashboard/controllers/government_dashboard_controller.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controllers/gov_emergency_details_controller.dart';

class GovEmergencyDetailsView extends GetView<GovEmergencyDetailsController> {
  const GovEmergencyDetailsView({super.key});

  String _formatDate(DateTime? dt) =>
      GovernmentDashboardController.formatLocalizedDateTime(dt);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF131826),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Obx(() {
          final item = controller.broadcast.value;
          final code = item?.displayCode ?? 'emergency_broadcast'.tr;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'gov_emergency.details_title'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                code,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontFamily: 'monospace'),
              ),
            ],
          );
        }),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
            onPressed: () => controller.fetchDetails(),
            tooltip: 'common.refresh'.tr,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFFEF4444)),
          );
        }

        final b = controller.broadcast.value;
        if (b == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 36),
                ),
                const SizedBox(height: 16),
                Text(
                  'gov_emergency.not_found_title'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.arrow_back_rounded, size: 16),
                  label: Text('gov_emergency.back_to_list'.tr),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E293B),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Top Header Card
              _buildTopHeaderCard(b),
              const SizedBox(height: 16),

              // 2. Status Notice Banner
              _buildStatusNoticeBanner(b),
              const SizedBox(height: 16),

              // 3. Section 1: Transit Screen Override Visual
              _buildVisualCreativeSection(b),
              const SizedBox(height: 16),

              // 4. Section 2: Broadcast Details
              _buildBroadcastDetailsSection(b),
              const SizedBox(height: 16),

              // 5. Section 3: Targeting & Reach
              _buildTargetingAndReachSection(b),
              const SizedBox(height: 16),

              // 6. Section 4: Schedule & Auto-Expiry
              _buildScheduleSection(b),
              const SizedBox(height: 16),

              // 7. Section 5: Dispatch Protocols
              _buildDispatchProtocolsSection(b),
              const SizedBox(height: 16),

              // 8. Section 6: Official Issuing Authority & Audit
              _buildIssuingAuthoritySection(b),
              const SizedBox(height: 32),
            ],
          ),
        );
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // Top Header Card
  // ---------------------------------------------------------------------------
  Widget _buildTopHeaderCard(EmergencyBroadcastModel b) {
    final sevColor = b.severityColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131826),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E293B), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pills row: Code, Severity, Status
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Code Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Text(
                  b.displayCode,
                  style: const TextStyle(
                    color: Color(0xFFE2E8F0),
                    fontSize: 11,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Severity Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: sevColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: sevColor.withValues(alpha: 0.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.warning_amber_rounded, size: 13, color: sevColor),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${GovernmentDashboardController.localizedSeverity(b.severity).toUpperCase()} ${'gov_emergency.priority'.tr}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: sevColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Status Pill
              _buildStatusPill(b),
            ],
          ),
          const SizedBox(height: 14),

          // Headline
          Text(
            b.displayHeadline,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),

          // Subtitle (Issued by ...)
          Text(
            '${'gov_emergency.issued_by'.tr} ${GovernmentDashboardController.localizedAuthority(b)} · ${_formatDate(b.createdAt)}',
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFF1E293B), height: 1),
          const SizedBox(height: 14),

          // Action Controls Bar
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Back Button
              OutlinedButton.icon(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.arrow_back_rounded, size: 14),
                label: Text('gov_emergency.back_to_list'.tr),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFCBD5E1),
                  side: const BorderSide(color: Color(0xFF334155)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),

              // Edit Button (if canEdit)
              if (b.canEdit)
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => controller.navigateToEdit(),
                    icon: const Icon(Icons.edit_outlined, size: 14, color: Colors.white),
                    label: Text(
                      'gov_emergency.edit_broadcast'.tr,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B).withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_outline_rounded, size: 13, color: Color(0xFF64748B)),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${'gov_emergency.edit_locked'.tr} (${b.isApproved ? 'common.approved'.tr : (b.isLiveOverride ? 'gov_emergency.live_active'.tr : 'gov_emergency.terminated'.tr)})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),

              // Revoke Button (if live or approved)
              if (b.isLiveOverride || b.isApproved)
                ElevatedButton.icon(
                  onPressed: controller.isActionLoading.value ? null : controller.handleRevoke,
                  icon: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                  label: Text('gov_emergency.revoke_broadcast'.tr),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),

              // Delete Button (if not live and not approved)
              if (b.canDelete)
                OutlinedButton.icon(
                  onPressed: controller.isActionLoading.value ? null : controller.handleDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 14, color: Color(0xFFF43F5E)),
                  label: Text('gov_emergency.delete_broadcast'.tr),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFF43F5E),
                    side: BorderSide(color: const Color(0xFFF43F5E).withValues(alpha: 0.4)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(EmergencyBroadcastModel b) {
    if (b.isLiveOverride) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF10B981),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                'gov_emergency.live_active'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      );
    }
    if (b.isPendingApproval) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.schedule_rounded, size: 12, color: Color(0xFFF59E0B)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                'gov_emergency.pending_superadmin'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 10, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      );
    }
    if (b.isApproved) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_outline_rounded, size: 12, color: Color(0xFF3B82F6)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                'gov_emergency.approved_broadcast'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF3B82F6), fontSize: 10, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      );
    }
    if (b.isRevoked) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF43F5E).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF43F5E).withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.close_rounded, size: 12, color: Color(0xFFF43F5E)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                'gov_emergency.override_revoked'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFFF43F5E), fontSize: 10, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF64748B).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF64748B).withValues(alpha: 0.4)),
      ),
      child: Text(
        'gov_emergency.expired_broadcast'.tr,
        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10, fontWeight: FontWeight.w700),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Status Notice Banner
  // ---------------------------------------------------------------------------
  Widget _buildStatusNoticeBanner(EmergencyBroadcastModel b) {
    if (b.isLiveOverride) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFDC2626), Color(0xFF991B1B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFDC2626).withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'gov_emergency.active_preemption'.tr,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'gov_emergency.preemption_desc'.tr,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${'gov_emergency.auto_expires'.tr} ${GovernmentDashboardController.localizedDuration(b.displayDuration, autoExpireMinutes: b.autoExpireMinutes)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (b.isPendingApproval) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.schedule_rounded, color: Color(0xFFF59E0B), size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'gov_emergency.awaiting_clearance'.tr,
                    style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'gov_emergency.awaiting_clearance_desc'.tr,
                    style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 11, height: 1.35),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (b.isRevoked) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF43F5E).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF43F5E).withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            const Icon(Icons.close_rounded, color: Color(0xFFF43F5E), size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'gov_emergency.overridden_revoked'.tr,
                    style: const TextStyle(color: Color(0xFFFDA4AF), fontSize: 12.5, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${'gov_emergency.revoked_on_date'.tr} ${_formatDate(b.revokedAt)}. ${'gov_emergency.revoked_desc'.tr}',
                    style: const TextStyle(color: Color(0xFFF43F5E), fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (b.rejectionReason != null && b.rejectionReason!.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cancel_rounded, color: Color(0xFFEF4444), size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'gov_emergency.superadmin_rejection'.tr,
                    style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              b.rejectionReason!,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  // ---------------------------------------------------------------------------
  // Section 1: Transit Screen Override Visual
  // ---------------------------------------------------------------------------
  Widget _buildVisualCreativeSection(EmergencyBroadcastModel b) {
    final mediaItems = b.allMediaItems;
    final totalMedia = mediaItems.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131826),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.image_outlined, color: Color(0xFFEF4444), size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'gov_emergency.transit_screen_override_visual'.tr.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        totalMedia > 0 ? '$totalMedia ${'gov_emergency.creative_assets_count'.tr}' : 'gov_emergency.no_media_badge'.tr,
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 16:9 Screen Simulation Container + Interactive Play/Open Controls
          Obx(() {
            final activeIdx = controller.selectedMediaIndex.value.clamp(0, totalMedia > 0 ? totalMedia - 1 : 0);
            final activeItem = totalMedia > 0 ? mediaItems[activeIdx] : null;
            final activeUrl = (activeItem?['mediaUrl'] ?? '').toString().trim();
            final lowerUrl = activeUrl.toLowerCase();
            final rawType = (activeItem?['mediaType'] ?? 'image').toString().toLowerCase();
            final ytId = activeUrl.isNotEmpty ? controller.extractYouTubeId(activeUrl) : null;
            final isVideo = rawType == 'video' ||
                lowerUrl.endsWith('.mp4') ||
                lowerUrl.endsWith('.webm') ||
                lowerUrl.endsWith('.mov') ||
                lowerUrl.endsWith('.avi') ||
                lowerUrl.endsWith('.mkv');
            final isPdf = rawType == 'pdf' || lowerUrl.endsWith('.pdf');
            final isImage = ytId == null &&
                !isVideo &&
                !isPdf &&
                (rawType == 'image' ||
                    lowerUrl.endsWith('.png') ||
                    lowerUrl.endsWith('.jpg') ||
                    lowerUrl.endsWith('.jpeg') ||
                    lowerUrl.endsWith('.webp') ||
                    lowerUrl.endsWith('.gif'));

            final String badgeType = ytId != null
                ? 'gov_emergency.badge_youtube'.tr
                : (isVideo
                    ? 'gov_campaign_video'.tr
                    : (isPdf
                        ? 'gov_campaign_pdf'.tr
                        : (isImage
                            ? 'gov_campaign_image'.tr
                            : (rawType == 'url'
                                ? 'gov_campaign_url'.tr
                                : 'gov_emergency.badge_media'.tr))));

            void onActivateMedia() {
              if (activeUrl.isEmpty) return;
              if (isImage) {
                _openFullImageDialog(activeUrl);
              } else {
                controller.handleOpenUrl(activeUrl);
              }
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: activeUrl.isNotEmpty ? onActivateMedia : null,
                  child: Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF334155), width: 1.2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Media Render
                          if (activeUrl.isNotEmpty && ytId != null)
                            Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  'https://img.youtube.com/vi/$ytId/hqdefault.jpg',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(color: const Color(0xFF0F172A)),
                                ),
                                Container(color: Colors.black.withValues(alpha: 0.4)),
                                Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 52,
                                        height: 52,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEF4444).withValues(alpha: 0.9),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 32),
                                      ),
                                      const SizedBox(height: 8),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        child: Text(
                                          GovernmentDashboardController.localizedMediaName(
                                            activeItem?['name'],
                                            'gov_emergency.fallback_youtube_video',
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          else if (activeUrl.isNotEmpty && isImage)
                            Image.network(
                              activeUrl,
                              fit: BoxFit.contain,
                              loadingBuilder: (_, child, prog) {
                                if (prog == null) return child;
                                return const Center(child: CircularProgressIndicator(color: Color(0xFFEF4444)));
                              },
                              errorBuilder: (_, _, _) => Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.broken_image_outlined, color: Color(0xFF64748B), size: 36),
                                    const SizedBox(height: 6),
                                    Text(
                                      GovernmentDashboardController.localizedMediaName(
                                        activeItem?['name'],
                                        'gov_emergency.fallback_advisory_visual',
                                      ),
                                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else if (activeUrl.isNotEmpty && isVideo)
                            Container(
                              color: const Color(0xFF0F172A),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 54,
                                      height: 54,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEF4444).withValues(alpha: 0.22),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: const Color(0xFFEF4444), width: 1.5),
                                      ),
                                      child: const Icon(Icons.play_arrow_rounded, color: Color(0xFFEF4444), size: 34),
                                    ),
                                    const SizedBox(height: 8),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      child: Text(
                                        GovernmentDashboardController.localizedMediaName(
                                          activeItem?['name'],
                                          'gov_emergency.fallback_motion_video',
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${activeItem?['displayDurationSec'] ?? 15} ${'gov_emergency.sec'.tr}',
                                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else if (activeUrl.isNotEmpty && isPdf)
                            Container(
                              color: const Color(0xFF0F172A),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.picture_as_pdf_outlined, color: Color(0xFFEF4444), size: 40),
                                    const SizedBox(height: 6),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      child: Text(
                                        GovernmentDashboardController.localizedMediaName(
                                          activeItem?['name'],
                                          'gov_emergency.fallback_advisory_doc',
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else if (activeUrl.isNotEmpty)
                            Container(
                              color: const Color(0xFF0F172A),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.link_rounded, color: Color(0xFF38BDF8), size: 38),
                                    const SizedBox(height: 6),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      child: Text(
                                        GovernmentDashboardController.localizedMediaName(
                                          activeItem?['name'],
                                          'gov_emergency.fallback_online_media',
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            Container(
                              color: const Color(0xFF0F172A),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.hide_image_outlined, color: Color(0xFF64748B), size: 36),
                                    const SizedBox(height: 6),
                                    Text(
                                      'gov_emergency.no_media_badge'.tr,
                                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          // Top Media Badge
                          Positioned(
                            top: 10,
                            left: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Text(
                                totalMedia > 0 ? '${activeIdx + 1} / $totalMedia · $badgeType' : 'standby'.tr.toUpperCase(),
                                style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),

                          // Top-right Fullscreen / Open affordance for active media
                          if (activeUrl.isNotEmpty)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.7),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.white24),
                                ),
                                child: Icon(
                                  isImage
                                      ? Icons.fullscreen_rounded
                                      : ((isVideo || ytId != null) ? Icons.play_arrow_rounded : Icons.open_in_new_rounded),
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),

                          // Emergency Helpline Banner Overlay at Bottom
                          if (b.emergencyNumber != null && b.emergencyNumber!.trim().isNotEmpty)
                            Positioned(
                              bottom: 12,
                              left: 16,
                              right: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDC2626),
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.5),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.phone_in_talk_rounded, size: 16, color: Colors.white),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        '${'gov_emergency.emergency_colon'.tr} ${b.emergencyNumber!.trim()}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Campaign-Detail style Action Button below preview (Video Play / Open PDF / Watch YT / Visit Link)
                if (activeUrl.isNotEmpty && !isImage) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E293B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: Color(0xFF334155)),
                        ),
                      ),
                      icon: Icon(
                        isVideo
                            ? Icons.play_circle_fill_rounded
                            : (isPdf
                                ? Icons.picture_as_pdf_rounded
                                : Icons.link_rounded),
                        color: isVideo
                            ? const Color(0xFF60A5FA)
                            : (isPdf ? const Color(0xFFEF4444) : const Color(0xFF38BDF8)),
                        size: 18,
                      ),
                      label: Text(
                        isVideo
                            ? 'play_open_video_btn'.tr
                            : (isPdf
                                ? 'gov_campaign_details.open_pdf'.tr
                                : (ytId != null ? 'gov_campaign_details.watch_yt'.tr : 'gov_campaign_details.visit_link'.tr)),
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () => controller.handleOpenUrl(activeUrl),
                    ),
                  ),
                ],
              ],
            );
          }),

          // Multiple Media Selector Chips
          if (totalMedia > 1) ...[
            const SizedBox(height: 12),
            Obx(() {
              final currentIdx = controller.selectedMediaIndex.value;
              return SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: totalMedia,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (ctx, i) {
                    final item = mediaItems[i];
                    final isSelected = currentIdx == i;
                    final chipUrl = (item['mediaUrl'] ?? '').toString().toLowerCase();
                    final chipType = (item['mediaType'] ?? '').toString().toLowerCase();
                    final chipIsYt = controller.extractYouTubeId(chipUrl) != null;
                    final chipIsVideo = chipType == 'video' ||
                        chipUrl.endsWith('.mp4') ||
                        chipUrl.endsWith('.webm') ||
                        chipUrl.endsWith('.mov') ||
                        chipUrl.endsWith('.avi') ||
                        chipUrl.endsWith('.mkv');
                    final chipIsPdf = chipType == 'pdf' || chipUrl.endsWith('.pdf');
                    final chipIcon = chipIsYt
                        ? Icons.play_circle_fill_rounded
                        : (chipIsVideo
                            ? Icons.videocam_rounded
                            : (chipIsPdf
                                ? Icons.picture_as_pdf_rounded
                                : (chipType == 'url' ? Icons.link_rounded : Icons.image_rounded)));
                    return GestureDetector(
                      onTap: () => controller.selectedMediaIndex.value = i,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFDC2626).withValues(alpha: 0.2) : const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? const Color(0xFFDC2626) : const Color(0xFF334155),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              chipIcon,
                              size: 14,
                              color: isSelected ? const Color(0xFFFCA5A5) : const Color(0xFF94A3B8),
                            ),
                            const SizedBox(width: 6),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 165),
                              child: Text(
                                '${i + 1}. ${GovernmentDashboardController.localizedMediaName(item['name'], 'asset_fallback_prefix')}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '· ${item['displayDurationSec'] ?? 15} ${'gov_emergency.sec'.tr}',
                              maxLines: 1,
                              style: TextStyle(
                                color: isSelected ? const Color(0xFFFCA5A5) : const Color(0xFF64748B),
                                fontSize: 10,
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
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Section 2: Broadcast Details
  // ---------------------------------------------------------------------------
  Widget _buildBroadcastDetailsSection(EmergencyBroadcastModel b) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131826),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.campaign_outlined, color: Color(0xFFEF4444), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'gov_emergency.broadcast_details'.tr.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Headline
          Text(
            'gov_emergency.headline'.tr.toUpperCase(),
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
          ),
          const SizedBox(height: 4),
          Text(
            b.displayHeadline,
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),

          // Message Content
          if (b.message != null && b.message!.isNotEmpty) ...[
            Text(
              'gov_emergency.message_content'.tr.toUpperCase(),
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: Text(
                b.message!,
                style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 12.5, height: 1.45),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Ticker Marquee Preview
          if (b.tickerText != null && b.tickerText!.isNotEmpty) ...[
            Text(
              'gov_emergency.bottom_ticker'.tr.toUpperCase(),
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFDC2626),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7F1D1D),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'gov_emergency.urgent'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      b.tickerText!,
                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontFamily: 'monospace', fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Helpline
          if (b.emergencyNumber != null && b.emergencyNumber!.isNotEmpty)
            Row(
              children: [
                const Icon(Icons.phone_in_talk_rounded, color: Color(0xFFEF4444), size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${'gov_emergency.emergency_colon'.tr} ${b.emergencyNumber}',
                    style: const TextStyle(color: Color(0xFFEF4444), fontSize: 13, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Section 3: Targeting & Reach
  // ---------------------------------------------------------------------------
  Widget _buildTargetingAndReachSection(EmergencyBroadcastModel b) {
    final geofences = b.geofences ?? [];
    final hasGeofences = geofences.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131826),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.radar_rounded, color: Color(0xFFEF4444), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'gov_emergency.targeting_and_reach'.tr.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          _buildKeyValueRow(
            'gov_emergency.broadcast_scope_label'.tr,
            b.targetScope == 'all' ? 'gov_emergency.entire_transit_network'.tr : 'gov_emergency.selected_corridors_fleets'.tr,
          ),
          const Divider(color: Color(0xFF1E293B), height: 16),

          _buildKeyValueRow(
            'gov_emergency.target_area_label'.tr,
            GovernmentDashboardController.localizedEmergencyTargetArea(b),
          ),
          const Divider(color: Color(0xFF1E293B), height: 16),

          _buildKeyValueRow(
            'gov_emergency.affected_displays_label'.tr,
            '${b.affectedBusesCount} ${b.targetScope == 'all' ? 'gov_emergency.all_online_displays'.tr : 'gov_emergency.targeted_screens'.tr}',
            valueColor: const Color(0xFF10B981),
          ),

          // Interactive Map if geofences present
          if (hasGeofences) ...[
            const SizedBox(height: 14),
            Container(
              height: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(
                      geofences[0].latitude ?? 22.7196,
                      geofences[0].longitude ?? 75.8577,
                    ),
                    initialZoom: 12.0,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.vmovexa.app',
                    ),
                    CircleLayer(
                      circles: geofences
                          .where((g) => g.latitude != null && g.longitude != null)
                          .map((g) => CircleMarker(
                                point: LatLng(g.latitude!, g.longitude!),
                                radius: g.radiusM.toDouble(),
                                useRadiusInMeter: true,
                                color: const Color(0xFFEF4444).withValues(alpha: 0.25),
                                borderColor: const Color(0xFFEF4444),
                                borderStrokeWidth: 2,
                              ))
                          .toList(),
                    ),
                    MarkerLayer(
                      markers: geofences
                          .where((g) => g.latitude != null && g.longitude != null)
                          .map((g) => Marker(
                                point: LatLng(g.latitude!, g.longitude!),
                                width: 32,
                                height: 32,
                                child: const Icon(
                                  Icons.location_pin,
                                  color: Color(0xFFEF4444),
                                  size: 32,
                                ),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Geofence Items List
            ...geofences.map((g) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF1E293B)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.location_on_outlined, color: Color(0xFFEF4444), size: 16),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              g.label.isNotEmpty ? g.label : 'gov_create.geofence_zone'.tr,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            if (g.address.isNotEmpty)
                              Text(g.address, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text(
                                'gov_emergency.lat_lng_radius'.trParams({
                                  'lat': g.latitude?.toStringAsFixed(4) ?? '0.0',
                                  'lng': g.longitude?.toStringAsFixed(4) ?? '0.0',
                                  'km': g.radiusKm.toStringAsFixed(1),
                                }),
                                style: const TextStyle(color: Color(0xFF64748B), fontSize: 9.5, fontFamily: 'monospace')),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Section 4: Schedule & Auto-Expiry
  // ---------------------------------------------------------------------------
  Widget _buildScheduleSection(EmergencyBroadcastModel b) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131826),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule_rounded, color: Color(0xFFF59E0B), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'gov_emergency.schedule_and_auto_expiry'.tr.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          _buildKeyValueRow(
            'gov_emergency.auto_expire_duration_label'.tr,
            GovernmentDashboardController.localizedDuration(
              b.displayDuration,
              autoExpireMinutes: b.autoExpireMinutes,
            ),
          ),
          const Divider(color: Color(0xFF1E293B), height: 16),

          _buildKeyValueRow('gov_emergency.submitted_at_label'.tr, _formatDate(b.createdAt)),

          if (b.expiresAt != null) ...[
            const Divider(color: Color(0xFF1E293B), height: 16),
            _buildKeyValueRow('gov_emergency.auto_expiry_at_label'.tr, _formatDate(b.expiresAt)),
          ],

          if (b.approvedAt != null) ...[
            const Divider(color: Color(0xFF1E293B), height: 16),
            _buildKeyValueRow('gov_emergency.approved_at_label'.tr, _formatDate(b.approvedAt), valueColor: const Color(0xFF10B981)),
          ],

          if (b.revokedAt != null) ...[
            const Divider(color: Color(0xFF1E293B), height: 16),
            _buildKeyValueRow('gov_emergency.revoked_at_label'.tr, _formatDate(b.revokedAt), valueColor: const Color(0xFFF43F5E)),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Section 5: Dispatch Protocols
  // ---------------------------------------------------------------------------
  Widget _buildDispatchProtocolsSection(EmergencyBroadcastModel b) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131826),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shield_outlined, color: Color(0xFF3B82F6), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'gov_emergency.dispatch_protocols'.tr.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          _buildKeyValueRow(
            'gov_emergency.push_notifications_label'.tr,
            b.pushNotification ? 'gov_emergency.dispatched_fleet_crew'.tr : 'common.disabled'.tr,
            valueColor: b.pushNotification ? const Color(0xFF10B981) : const Color(0xFF64748B),
          ),
          const Divider(color: Color(0xFF1E293B), height: 16),

          _buildKeyValueRow(
            'gov_emergency.siren_sound_label'.tr,
            b.sirenSound ? 'gov_emergency.high_decibel_siren'.tr : 'gov_emergency.silent_preemption'.tr,
            valueColor: b.sirenSound ? const Color(0xFFEF4444) : const Color(0xFF64748B),
          ),
          const Divider(color: Color(0xFF1E293B), height: 16),

          _buildKeyValueRow(
            'gov_emergency.audio_chime_label'.tr,
            b.audioChime ? 'gov_emergency.audible_chime_on'.tr : 'common.off'.tr,
            valueColor: b.audioChime ? const Color(0xFF10B981) : const Color(0xFF64748B),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Section 6: Official Issuing Authority & Audit
  // ---------------------------------------------------------------------------
  Widget _buildIssuingAuthoritySection(EmergencyBroadcastModel b) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131826),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_outlined, color: Color(0xFFEF4444), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'gov_emergency.official_issuing_authority_and_audit'.tr.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.business_rounded, color: Color(0xFFEF4444), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      GovernmentDashboardController.localizedAuthority(b),
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      (b.agencyDepartment != null &&
                              b.agencyDepartment!.isNotEmpty &&
                              b.agencyDepartment != 'Civil Defense & Transit Oversight')
                          ? b.agencyDepartment!
                          : 'gov_emergency.civil_defense_oversight'.tr,
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (b.creatorName != null && b.creatorName!.isNotEmpty) ...[
            const Divider(color: Color(0xFF1E293B), height: 16),
            _buildKeyValueRow(
              'gov_emergency.created_by_label'.tr,
              '${b.creatorName}${b.creatorEmail != null ? ' (${b.creatorEmail})' : ''}',
            ),
          ],

          if (b.approverName != null && b.approverName!.isNotEmpty) ...[
            const Divider(color: Color(0xFF1E293B), height: 16),
            _buildKeyValueRow(
              'gov_emergency.reviewed_by_label'.tr,
              b.approverName!,
              valueColor: const Color(0xFF10B981),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildKeyValueRow(String label, String value, {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: valueColor ?? Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  void _openFullImageDialog(String url) {
    if (url.isEmpty) return;
    Get.dialog(
      Dialog(
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              child: InteractiveViewer(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Icon(Icons.broken_image_outlined, color: Colors.white54, size: 42),
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Get.back(),
              child: Text('close'.tr, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
