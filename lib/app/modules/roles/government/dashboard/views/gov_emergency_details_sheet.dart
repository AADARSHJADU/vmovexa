import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/modules/roles/government/utils/gov_palette.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import '../controllers/government_dashboard_controller.dart';

class GovEmergencyDetailsSheet extends StatelessWidget {
  final EmergencyBroadcastModel broadcast;

  const GovEmergencyDetailsSheet({
    super.key,
    required this.broadcast,
  });

  static void show(BuildContext context, EmergencyBroadcastModel item) {
    Get.toNamed(Routes.GOV_EMERGENCY_DETAILS, arguments: item);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.gov;
    final controller = Get.find<GovernmentDashboardController>();
    final isAct = broadcast.isLiveOverride;
    final sevColor = broadcast.severityColor;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: p.sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: p.isDark ? Colors.black.withValues(alpha: 0.6) : Colors.black.withValues(alpha: 0.14),
            blurRadius: 24,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 8),
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: p.dragHandle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isAct ? p.redPillBg : p.subtleOverlay,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isAct ? p.red.withValues(alpha: 0.5) : p.cardBorder,
                      width: 1.2,
                    ),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/critical.svg',
                      width: 22,
                      height: 22,
                      colorFilter: ColorFilter.mode(
                        isAct ? p.redText : p.iconSecondary,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        broadcast.displayHeadline,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            broadcast.displayCode,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.textMuted,
                              fontSize: 10.5,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          _buildStatusBadge(p, broadcast),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: Icon(Icons.close_rounded, color: p.iconSecondary, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          Divider(color: p.cardBorder, height: 1),

          // Scrollable Body
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Severity & Scope Badges Bar
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: sevColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: sevColor.withValues(alpha: 0.4), width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.warning_amber_rounded, size: 12, color: sevColor),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                '${GovernmentDashboardController.localizedSeverity(broadcast.severity).toUpperCase()} ${'severity_badge'.tr}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: sevColor,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: p.bluePillBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: p.blue.withValues(alpha: 0.35), width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.gps_fixed_rounded, size: 11, color: p.blueText),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                GovernmentDashboardController.localizedEmergencyScope(broadcast),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.blueText,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Issuing Authority
                  _buildSectionHeader(p, 'gov_emergency.details_authority'.tr, Icons.account_balance_outlined),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.cardBorder, width: 1),
                      boxShadow: p.cardShadows,
                    ),
                    child: Text(
                      (broadcast.authority != null &&
                              broadcast.authority!.isNotEmpty &&
                              broadcast.authority != 'Government Authority')
                          ? broadcast.authority!
                          : (broadcast.authority == 'Government Authority'
                              ? 'government'.tr
                              : 'state_transit_dept'.tr),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Alert Message Content
                  _buildSectionHeader(p, 'gov_emergency.message_label'.tr, Icons.campaign_rounded),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: p.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.cardBorder, width: 1),
                      boxShadow: p.cardShadows,
                    ),
                    child: Text(
                      broadcast.message?.isNotEmpty == true
                          ? broadcast.message!
                          : (broadcast.bodyText ?? 'no_description_provided'.tr),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Attached Media (if any)
                  if (broadcast.mediaUrl != null && broadcast.mediaUrl!.isNotEmpty) ...[
                    _buildSectionHeader(p, 'gov_emergency.attached_media'.tr, Icons.image_outlined),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        height: 160,
                        decoration: BoxDecoration(
                          color: p.cardBg,
                          border: Border.all(color: p.cardBorder),
                        ),
                        child: Image.network(
                          broadcast.resolvedMediaUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Center(
                            child: Icon(Icons.broken_image_rounded, color: p.textMuted, size: 36),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Details Grid: Timing & Scope
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          p,
                          'gov_emergency.details_created_at'.tr,
                          broadcast.createdAt != null
                              ? GovernmentDashboardController.formatLocalizedDateTime(broadcast.createdAt)
                              : '—',
                          Icons.schedule_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildInfoCard(
                          p,
                          'gov_emergency.details_expiry'.tr,
                          GovernmentDashboardController.localizedDuration(
                            broadcast.displayDuration,
                            autoExpireMinutes: broadcast.autoExpireMinutes,
                          ),
                          Icons.timelapse_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          p,
                          'gov_emergency.buses_affected'.tr,
                          'gov_emergency.displays_active_count'.trParams({
                            'count': '${broadcast.affectedBusesCount}',
                          }),
                          Icons.directions_bus_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildInfoCard(
                          p,
                          'gov_emergency.details_helpline'.tr,
                          broadcast.emergencyNumber?.isNotEmpty == true
                              ? broadcast.emergencyNumber!
                              : '112 / 108',
                          Icons.phone_in_talk_rounded,
                          isPhone: broadcast.emergencyNumber?.isNotEmpty == true,
                        ),
                      ),
                    ],
                  ),
                  if (broadcast.isGeofence && broadcast.geofences?.isNotEmpty == true) ...[
                    const SizedBox(height: 16),
                    _buildSectionHeader(p, 'gov_emergency.targeting_geofences'.tr, Icons.radar_rounded),
                    const SizedBox(height: 6),
                    ...(broadcast.geofences ?? []).map((g) => Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: p.cardBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.cardBorder),
                            boxShadow: p.cardShadows,
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.location_on_rounded, color: p.redText, size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      g.label.isNotEmpty ? g.label : 'gov_create.geofence_zone'.tr,
                                      style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      g.address.isNotEmpty
                                          ? g.address
                                          : '${g.latitude?.toStringAsFixed(4) ?? '0.0'}, ${g.longitude?.toStringAsFixed(4) ?? '0.0'}',
                                      style: TextStyle(color: p.textMuted, fontSize: 10),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: p.redPillBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${g.radiusKm.toStringAsFixed(1)} ${'km_short'.tr}',
                                  style: TextStyle(color: p.redText, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                  const SizedBox(height: 24),

                  // Revoke / Delete Actions
                  if (broadcast.isRevocable && broadcast.id != null) ...[
                    Container(
                      width: double.infinity,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFEF4444).withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Get.back();
                          _showRevokeConfirmDialog(controller, broadcast);
                        },
                        icon: const Icon(Icons.cancel_outlined, color: Colors.white, size: 16),
                        label: Text(
                          'gov_emergency.revoke_broadcast'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],

                  if (broadcast.canDelete && broadcast.id != null) ...[
                    Container(
                      width: double.infinity,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.red.withValues(alpha: 0.6), width: 1.2),
                      ),
                      child: TextButton.icon(
                        onPressed: () {
                          Get.back();
                          _showDeleteConfirmDialog(controller, broadcast);
                        },
                        icon: Icon(Icons.delete_outline_rounded, color: p.redText, size: 16),
                        label: Text(
                          'gov_emergency.delete_broadcast'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.redText,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(GovPalette p, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 14, color: p.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(GovPalette p, String label, String value, IconData icon, {bool isPhone = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder, width: 1),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: p.textMuted),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(color: p.textMuted, fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: isPhone
                ? () {
                    final uri = Uri.parse('tel:$value');
                    launchUrl(uri);
                  }
                : null,
            child: Text(
              value,
              style: TextStyle(
                color: isPhone ? p.blueText : p.textPrimary,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                decoration: isPhone ? TextDecoration.underline : TextDecoration.none,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(GovPalette p, EmergencyBroadcastModel item) {
    if (item.isLiveOverride) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: p.greenPillBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: p.green.withValues(alpha: 0.5), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, color: p.greenText, size: 6),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                'status_live_override'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.greenText,
                  fontSize: 8.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }
    if (item.isPendingApproval) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: p.amberPillBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'status_pending_review'.tr,
          style: TextStyle(
            color: p.amberText,
            fontSize: 8.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    if (item.isApproved) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: p.bluePillBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'status_approved'.tr,
          style: TextStyle(
            color: p.blueText,
            fontSize: 8.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    if (item.isRevoked) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: p.redPillBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'status_revoked'.tr,
          style: TextStyle(
            color: p.redText,
            fontSize: 8.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: p.subtleOverlay,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'status_expired'.tr,
        style: TextStyle(
          color: p.textMuted,
          fontSize: 8.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showRevokeConfirmDialog(GovernmentDashboardController controller, EmergencyBroadcastModel item) {
    final p = GovPalette.current;
    Get.defaultDialog(
      title: 'gov_emergency.confirm_revoke_title'.tr,
      titleStyle: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
      middleText: 'gov_emergency.confirm_revoke_desc'.tr,
      middleTextStyle: TextStyle(color: p.textSecondary, fontSize: 12),
      backgroundColor: p.dialogBg,
      textConfirm: 'gov_emergency.revoke_broadcast'.tr,
      textCancel: 'common.cancel'.tr,
      confirmTextColor: Colors.white,
      cancelTextColor: p.textMuted,
      buttonColor: p.red,
      onConfirm: () {
        Get.back();
        if (item.id != null) {
          controller.revokeEmergencyAlert(item.id!);
        }
      },
    );
  }

  void _showDeleteConfirmDialog(GovernmentDashboardController controller, EmergencyBroadcastModel item) {
    final p = GovPalette.current;
    Get.defaultDialog(
      title: 'gov_emergency.confirm_delete_title'.tr,
      titleStyle: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
      middleText: 'gov_emergency.confirm_delete_desc'.tr,
      middleTextStyle: TextStyle(color: p.textSecondary, fontSize: 12),
      backgroundColor: p.dialogBg,
      textConfirm: 'gov_emergency.delete_broadcast'.tr,
      textCancel: 'common.cancel'.tr,
      confirmTextColor: Colors.white,
      cancelTextColor: p.textMuted,
      buttonColor: p.red,
      onConfirm: () {
        Get.back();
        if (item.id != null) {
          controller.deleteEmergencyBroadcast(item.id!);
        }
      },
    );
  }
}
