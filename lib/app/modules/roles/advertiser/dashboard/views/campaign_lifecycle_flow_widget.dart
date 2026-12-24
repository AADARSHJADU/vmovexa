import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_palette.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controllers/advertiser_dashboard_controller.dart';

class CampaignLifecycleFlowWidget extends StatelessWidget {
  final AdvertiserDashboardController controller;

  const CampaignLifecycleFlowWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final p = context.adv;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Accent Line
          Container(
            height: 3,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
          ),

          // Header + Collapsible Toggle
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                     /* Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.4)),
                            ),
                            child: Text('vmovexa_dooh_engine'.tr,
                              style: TextStyle(
                                color: Color(0xFF818CF8),
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'end_to_end_campaign_flow'.tr,
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                          ),
                        ],
                      ),*/
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: p.indigoPillBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: p.indigo.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Text(
                              'vmovexa_dooh_engine'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.indigoText,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          Text(
                            'end_to_end_campaign_flow'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.textMuted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'campaign_approval_lifecycle'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Obx(() => GestureDetector(
                      onTap: controller.toggleDiagram,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: p.fieldBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: p.cardBorder),
                        ),
                        child: Text(
                          controller.showDiagram.value ? 'hide_diagram'.tr : 'show_diagram'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.indigoText,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )),
              ],
            ),
          ),

          // 2 Engine Tabs (Visual Pipeline & Roles & Actions - matching Admin Panel)
          Obx(() {
            if (!controller.showDiagram.value) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tab Switcher Pills
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildTabButton(p, 'pipeline', 'visual_pipeline_tab'.tr, Icons.rocket_launch_outlined),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildTabButton(p, 'roles', 'roles_actions_tab'.tr, Icons.person_outline_rounded),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Tab Content Body
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  child: _buildActiveTabContent(p),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTabButton(AdvertiserPalette p, String key, String label, IconData icon) {
    return Obx(() {
      final isSelected = controller.activeLifecycleTab.value == key;
      return GestureDetector(
        onTap: () => controller.setLifecycleTab(key),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            gradient: isSelected ? AppTheme.primaryGradient : null,
            color: isSelected ? null : p.fieldBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? Colors.transparent : p.cardBorder,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: isSelected ? Colors.white : p.textMuted),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected ? Colors.white : p.textSecondary,
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildActiveTabContent(AdvertiserPalette p) {
    switch (controller.activeLifecycleTab.value) {
      case 'roles':
        return _buildRolesTab(p);
      case 'pipeline':
      default:
        return _buildVisualPipelineTab(p);
    }
  }

  // ==========================================
  // TAB 1: VISUAL PIPELINE
  // ==========================================
  Widget _buildVisualPipelineTab(AdvertiserPalette p) {
    final steps = [
      {
        'id': 1,
        'title': 'lc_step1_title'.tr,
        'role': 'commercial_advertiser'.tr,
        'action': 'lc_step1_action'.tr,
        'statusLabel': 'status_under_review'.tr,
        'paymentLabel': 'unpaid'.tr,
        'icon': Icons.campaign_rounded,
        'color': const Color(0xFF3B82F6),
        'api': 'POST /campaigns',
        'notification': 'lc_step1_notif'.tr,
        'details': [
          'lc_step1_d1'.tr,
          'lc_step1_d2'.tr,
          'lc_step1_d3'.tr,
          'lc_step1_d4'.tr,
        ],
      },
      {
        'id': 2,
        'title': 'lc_step2_title'.tr,
        'role': 'platform_super_admin'.tr,
        'action': 'lc_step2_action'.tr,
        'statusLabel': 'status_approved'.tr,
        'paymentLabel': 'unpaid'.tr,
        'icon': Icons.verified_user_rounded,
        'color': const Color(0xFF8B5CF6),
        'api': 'POST /campaigns/:id/verify',
        'notification': 'lc_step2_notif'.tr,
        'details': [
          'lc_step2_d1'.tr,
          'lc_step2_d2'.tr,
          'lc_step2_d3'.tr,
          'lc_step2_d4'.tr,
        ],
      },
      {
        'id': 3,
        'title': 'lc_step3_title'.tr,
        'role': 'lc_step3_role'.tr,
        'action': 'lc_step3_action'.tr,
        'statusLabel': 'status_approved'.tr,
        'paymentLabel': '${'unpaid'.tr} → ${'paid_status_label'.tr}',
        'icon': Icons.share_rounded,
        'color': const Color(0xFF10B981),
        'api': 'POST /campaigns/:id/share-payment-link',
        'notification': 'lc_step3_notif'.tr,
        'details': [
          'lc_step3_d1'.tr,
          'lc_step3_d2'.tr,
          'lc_step3_d3'.tr,
          'lc_step3_d4'.tr,
        ],
      },
      {
        'id': 4,
        'title': 'lc_step4_title'.tr,
        'role': 'lc_step4_role'.tr,
        'action': 'lc_step4_action'.tr,
        'statusLabel': 'status_approved'.tr,
        'paymentLabel': 'paid_status_label'.tr,
        'icon': Icons.check_circle_rounded,
        'color': const Color(0xFFF59E0B),
        'api': 'POST /campaigns/:id/confirm-payment',
        'notification': 'lc_step4_notif'.tr,
        'details': [
          'lc_step4_d1'.tr,
          'lc_step4_d2'.tr,
          'lc_step4_d3'.tr,
          'lc_step4_d4'.tr,
        ],
      },
      {
        'id': 5,
        'title': 'lc_step5_title'.tr,
        'role': 'lc_step5_role'.tr,
        'action': 'lc_step5_action'.tr,
        'statusLabel': 'live_paused_status'.tr,
        'paymentLabel': 'paid_status_label'.tr,
        'icon': Icons.play_arrow_rounded,
        'color': const Color(0xFF06B6D4),
        'api': 'POST /campaigns/:id/start & /stop',
        'notification': 'lc_step5_notif'.tr,
        'details': [
          'lc_step5_d1'.tr,
          'lc_step5_d2'.tr,
          'lc_step5_d3'.tr,
          'lc_step5_d4'.tr,
        ],
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 5 Horizontal Cards (Scrollable)
        SizedBox(
          height: 145,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: steps.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final step = steps[index];
              final stepId = step['id'] as int;
              final color = step['color'] as Color;

              return Obx(() {
                final isSelected = controller.selectedPipelineStep.value == stepId;

                return GestureDetector(
                  onTap: () => controller.selectPipelineStep(stepId),
                  child: Container(
                    width: 180,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (p.isDark ? const Color(0xFF1E293B) : p.violetPillBg)
                          : p.fieldBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? p.violet : p.cardBorder,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: p.violet.withValues(alpha: 0.2),
                                blurRadius: 10,
                                spreadRadius: 1,
                              )
                            ]
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(step['icon'] as IconData, color: color, size: 16),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isSelected ? p.violet : p.elevatedBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  isSelected ? 'active_badge'.tr : '${'step_prefix'.tr} $stepId',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : p.textMuted,
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step['title'] as String,
                              style: TextStyle(
                                color: isSelected ? p.textPrimary : p.textBody,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              step['action'] as String,
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 9.5,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                step['role'] as String,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Icon(Icons.arrow_forward_rounded, color: p.indigoText, size: 12),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              });
            },
          ),
        ),

        const SizedBox(height: 12),

        // Expanded Step Details Card
        Obx(() {
          final selId = controller.selectedPipelineStep.value;
          final step = steps.firstWhere((s) => s['id'] == selId, orElse: () => steps[0]);
          final color = step['color'] as Color;
          final details = step['details'] as List<String>;

          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with status badges
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(step['icon'] as IconData, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${'stage_prefix'.tr} $selId: ${step['title']}',
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${'primary_actor_prefix'.tr} ${step['role']}',
                            style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Status & Payment badges row
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.cardBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: p.cardBorder),
                      ),
                      child: Text(
                        '${'status_label'.tr}: ${step['statusLabel']}'.toUpperCase(),
                        style: TextStyle(color: p.amberText, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.cardBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: p.cardBorder),
                      ),
                      child: Text(
                        '${'payment_prefix'.tr}: ${step['paymentLabel']}'.toUpperCase(),
                        style: TextStyle(color: p.greenText, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Highlights Checklist
                Text(
                  'system_workflow_highlights'.tr,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Column(
                  children: details.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle_rounded, color: p.greenText, size: 14),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item,
                              style: TextStyle(color: p.textBody, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 10),
                Divider(color: p.cardBorder, height: 1),
                const SizedBox(height: 10),

                // Triggered API Endpoint
                Row(
                  children: [
                    Text('api_trigger_label'.tr, style: TextStyle(color: p.textMuted, fontSize: 10)),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: p.fieldBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: p.cardBorder),
                        ),
                        child: Text(
                          step['api'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.greenText,
                            fontFamily: 'monospace',
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Automated Dispatch
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.notifications_active_outlined, color: p.indigoText, size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        step['notification'] as String,
                        style: TextStyle(color: p.textSecondary, fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ==========================================
  // TAB 2: ROLES & RESPONSIBILITIES
  // ==========================================
  Widget _buildRolesTab(AdvertiserPalette p) {
    return Column(
      children: [
        _buildRoleCard(
          p,
          title: 'commercial_advertiser'.tr,
          badge: 'lc_role1_badge'.tr,
          badgeColor: p.blueText,
          icon: Icons.campaign_rounded,
          accentGradient: const [Color(0xFF3B82F6), Color(0xFF6366F1)],
          items: [
            'lc_role1_i1'.tr,
            'lc_role1_i2'.tr,
            'lc_role1_i3'.tr,
            'lc_role1_i4'.tr,
            'lc_role1_i5'.tr,
            'lc_role1_i6'.tr,
          ],
        ),
        const SizedBox(height: 10),
        _buildRoleCard(
          p,
          title: 'platform_super_admin'.tr,
          badge: 'lc_role2_badge'.tr,
          badgeColor: p.violetText,
          icon: Icons.shield_outlined,
          accentGradient: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
          items: [
            'lc_role2_i1'.tr,
            'lc_role2_i2'.tr,
            'lc_role2_i3'.tr,
            'lc_role2_i4'.tr,
            'lc_role2_i5'.tr,
          ],
        ),
        const SizedBox(height: 10),
        _buildRoleCard(
          p,
          title: 'transit_screen_iot_node'.tr,
          badge: 'lc_role3_badge'.tr,
          badgeColor: p.greenText,
          icon: Icons.directions_bus_rounded,
          accentGradient: const [Color(0xFFF59E0B), Color(0xFF10B981)],
          items: [
            'lc_role3_i1'.tr,
            'lc_role3_i2'.tr,
            'lc_role3_i3'.tr,
            'lc_role3_i4'.tr,
          ],
        ),
      ],
    );
  }

  Widget _buildRoleCard(
    AdvertiserPalette p, {
    required String title,
    required String badge,
    required Color badgeColor,
    required IconData icon,
    required List<Color> accentGradient,
    required List<String> items,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Accent line
          Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: accentGradient),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: accentGradient),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badge,
                              style: TextStyle(color: badgeColor, fontSize: 8.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Column(
                  children: items.map((it) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('•', style: TextStyle(color: badgeColor, fontSize: 14, height: 1.1)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(it, style: TextStyle(color: p.textBody, fontSize: 10.5)),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
