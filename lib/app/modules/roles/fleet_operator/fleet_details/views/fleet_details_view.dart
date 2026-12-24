import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/models/fleet_models.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/widgets/custom_back_button.dart';
import 'package:vmovexa/app/widgets/custom_button.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_l10n_helper.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../controllers/fleet_details_controller.dart';

class FleetDetailsView extends GetView<FleetDetailsController> {
  const FleetDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        controller.backToFleetList();
      },
      child: Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: Obx(() {
            final isLoading = controller.isLoading.value;
            final fleet = controller.fleet.value;

            if (isLoading && fleet == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: p.blue),
                    const SizedBox(height: 16),
                    Text(
                      'loading_fleet_profile'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              );
            }

            if (fleet == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline_rounded, color: p.textMuted, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        'fleet_not_found'.tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      CustomButton(
                        text: 'back_to_fleet_list'.tr,
                        onTap: controller.backToFleetList,
                        width: 180,
                        height: 42,
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: [
                // Top Bar
                _buildTopBar(context, p, fleet),

                // Main Scrollable Content
                Expanded(
                  child: RefreshIndicator(
                    color: p.blue,
                    backgroundColor: p.cardBg,
                    onRefresh: () async {
                      await controller.loadFleetDetails();
                      await controller.loadAssignedVehicles();
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Profile Banner Card
                          _buildProfileBanner(context, p, fleet),
                          const SizedBox(height: 16),

                          // 2. Tab Navigation Bar
                          _buildTabBar(p),
                          const SizedBox(height: 18),

                          // 3. Tab Contents
                          Obx(() {
                            final tab = controller.activeTab.value;
                            if (tab == 'vehicles') {
                              return _buildVehiclesTab(context, p, fleet);
                            } else if (tab == 'activity') {
                              return _buildActivityTab(p, fleet);
                            }
                            return _buildOverviewTab(context, p, fleet);
                          }),

                          const SizedBox(height: 28),

                          // 4. Back to Fleet List Link
                          Center(
                            child: GestureDetector(
                              onTap: controller.backToFleetList,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.arrow_back, color: p.blue, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    'back_to_fleet_list'.tr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.blue,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  // ---------------- 1. Top Bar ----------------
  Widget _buildTopBar(BuildContext context, FleetOpPalette p, FleetDetailModel fleet) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomBackButton(onTap: controller.backToFleetList),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'fleet_details_title'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(Icons.edit_outlined, color: p.iconPrimary, size: 22),
            tooltip: 'edit_fleet_profile_tooltip'.tr,
            onPressed: controller.goToEditFleet,
          ),
        ],
      ),
    );
  }

  // ---------------- 2. Profile Banner Card ----------------
  Widget _buildProfileBanner(BuildContext context, FleetOpPalette p, FleetDetailModel fleet) {
    final status = fleet.status.toLowerCase();
    final isPending = status == 'pending_approval';
    final isActive = status == 'active';

    Color statusBg = p.greenPillBg;
    Color statusBorder = p.green.withValues(alpha: 0.35);
    Color statusColor = p.green;

    if (isPending) {
      statusBg = p.amberPillBg;
      statusBorder = p.amber.withValues(alpha: 0.35);
      statusColor = p.amberText;
    } else if (!isActive) {
      statusBg = p.redPillBg;
      statusBorder = p.red.withValues(alpha: 0.35);
      statusColor = p.red;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo & Main Info Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo Box
              _buildAvatarBox(p, fleet),
              const SizedBox(width: 14),

              // Title & Status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fleet.name,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${FleetL10n.designationLabel(fleet.designation)} · ${FleetL10n.departmentLabel(fleet.department)}',
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: statusBorder),
                          ),
                          child: Text(
                            status.replaceAll('_', ' ').toUpperCase(),
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          fleet.code,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 11,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 14),

          // Action Buttons Bar (Matching Admin Panel)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Edit Fleet Profile Button
              Container(
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.gradientPink.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: controller.goToEditFleet,
                  icon: const Icon(Icons.edit, size: 14, color: Colors.white),
                  label: Text('edit_fleet'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                ),
              ),

              // Admin Approve / Reject actions
              if (isPending && controller.isPlatformAdmin.value) ...[
                ElevatedButton.icon(
                  onPressed: controller.approveFleet,
                  icon: const Icon(Icons.check_circle_outline, size: 14, color: Colors.white),
                  label: Text('approve_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => controller.showRejectDialog(context),
                  icon: Icon(Icons.cancel_outlined, size: 14, color: p.red),
                  label: Text('reject_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: p.red)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    side: BorderSide(color: p.red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],

              // Pending review notice for non-platform admin
              if (isPending && !controller.isPlatformAdmin.value)
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: p.amberPillBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.amber.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.access_time_rounded, color: p.amberText, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        'pending_review'.tr,
                        style: TextStyle(color: p.amberText, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),

              // Status Toggle (Activate / Suspend)
              if (!isPending)
                OutlinedButton.icon(
                  onPressed: () => controller.toggleStatus(isActive ? 'suspended' : 'active'),
                  icon: Icon(
                    isActive ? Icons.pause_circle_outline : Icons.play_circle_outline,
                    size: 14,
                    color: isActive ? p.amberText : p.green,
                  ),
                  label: Text(
                    isActive ? 'suspend_fleet'.tr : 'activate_fleet'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isActive ? p.amberText : p.green,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    side: BorderSide(
                      color: isActive ? p.amber : p.green,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarBox(FleetOpPalette p, FleetDetailModel fleet) {
    final avatarUrl = fleet.logoUrl.trim();
    if (avatarUrl.isNotEmpty) {
      final resolved = ApiConstants.resolveFileUrl(avatarUrl);
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: p.fieldBg,
            border: Border.all(color: p.cardBorder),
          ),
          child: Image.network(
            resolved,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildFallbackAvatar(fleet),
          ),
        ),
      );
    }
    return _buildFallbackAvatar(fleet);
  }

  Widget _buildFallbackAvatar(FleetDetailModel fleet) {
    final letter = fleet.name.isNotEmpty ? fleet.name.substring(0, 1).toUpperCase() : 'F';
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: Text(
          letter,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ---------------- 3. Tab Bar ----------------
  Widget _buildTabBar(FleetOpPalette p) {
    return Obx(() {
      final currentTab = controller.activeTab.value;
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: p.fieldBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.cardBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildTabItem(
                p: p,
                label: 'tab_overview'.tr,
                icon: Icons.dashboard_outlined,
                isSelected: currentTab == 'overview',
                onTap: () => controller.switchTab('overview'),
              ),
            ),
            Expanded(
              child: _buildTabItem(
                p: p,
                label: 'tab_vehicles'.tr,
                icon: Icons.directions_bus_outlined,
                badgeCount: controller.assignedVehicles.length,
                isSelected: currentTab == 'vehicles',
                onTap: () => controller.switchTab('vehicles'),
              ),
            ),
            Expanded(
              child: _buildTabItem(
                p: p,
                label: 'tab_activity'.tr,
                icon: Icons.history_rounded,
                isSelected: currentTab == 'activity',
                onTap: () => controller.switchTab('activity'),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTabItem({
    required FleetOpPalette p,
    required String label,
    required IconData icon,
    int? badgeCount,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.gradientPink.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: isSelected ? Colors.white : p.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : p.textSecondary,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            if (badgeCount != null && badgeCount > 0) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white24 : p.elevatedBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badgeCount.toString(),
                  style: TextStyle(color: isSelected ? Colors.white : p.textPrimary, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------- 4. Tab 1: Overview ----------------
  Widget _buildOverviewTab(BuildContext context, FleetOpPalette p, FleetDetailModel fleet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4 Stat Metric Cards (Admin Panel Grid)
        _buildStatCardsGrid(p, fleet),
        const SizedBox(height: 18),

        // Quick Actions Row
        _buildQuickActionsRow(p),
        const SizedBox(height: 18),

        // Fleet Operational Scope & Description Card
        _buildDescriptionCard(p, fleet),
        const SizedBox(height: 18),

        // Contact Person & Lead Operator Grid
        _buildContactGrid(p, fleet),
        const SizedBox(height: 18),

        // Depot & Operational Scope Grid
        _buildOperationsGrid(p, fleet),
        const SizedBox(height: 18),

        // Verification & Legal KYC Documents Section
        _buildKycDocumentsSection(context, p, fleet),
      ],
    );
  }

  Widget _buildStatCardsGrid(FleetOpPalette p, FleetDetailModel fleet) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.5,
      children: [
        _buildKpiCard(
          p: p,
          title: 'assigned_depot_caps'.tr,
          value: fleet.depotName,
          subtitle: fleet.location,
          iconColor: p.blueText,
        ),
        _buildKpiCard(
          p: p,
          title: 'bus_fleet_quota_caps'.tr,
          value: 'buses_count_label'.trParams({'count': '${fleet.assignedBuses}'}),
          subtitle: 'allocated_assets_sub'.tr,
          iconColor: p.greenText,
        ),
        _buildKpiCard(
          p: p,
          title: 'driver_shift_team_caps'.tr,
          value: 'drivers_count_label'.trParams({'count': '${fleet.activeDriversCount}'}),
          subtitle: 'managed_crew_sub'.tr,
          iconColor: p.purpleText,
        ),
        _buildKpiCard(
          p: p,
          title: 'kyc_verification_caps'.tr,
          value: 'docs_count_label'.trParams({'count': '${fleet.documents.length}'}),
          subtitle: 'legal_compliance_sub'.tr,
          iconColor: p.amberText,
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required FleetOpPalette p,
    required String title,
    required String value,
    required String subtitle,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder, width: 1.1),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsRow(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'quick_operations'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildQuickActionCircle(
                p: p,
                title: 'add_vehicle'.tr,
                icon: Icons.directions_bus_filled_rounded,
                onTap: controller.goToAddVehicle,
              ),
              _buildQuickActionCircle(
                p: p,
                title: 'add_driver'.tr,
                icon: Icons.person_add_alt_1_rounded,
                onTap: controller.goToAddDriver,
              ),
              _buildQuickActionCircle(
                p: p,
                title: 'assign_gps'.tr,
                icon: Icons.sensors_rounded,
                onTap: controller.goToAssignGps,
              ),
              _buildQuickActionCircle(
                p: p,
                title: 'edit_fleet'.tr,
                icon: Icons.edit_note_rounded,
                onTap: controller.goToEditFleet,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCircle({
    required FleetOpPalette p,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryButtonBlue.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(color: p.textPrimary, fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(FleetOpPalette p, FleetDetailModel fleet) {
    final desc = fleet.description.trim().isNotEmpty
        ? fleet.description
        : 'fleet_default_scope_desc'.tr;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.bluePillBg.withValues(alpha: p.isDark ? 0.2 : 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.blue.withValues(alpha: 0.25), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.description_outlined, color: p.blueText, size: 16),
              const SizedBox(width: 8),
              Text(
                'fleet_scope_description_caps'.tr,
                style: TextStyle(
                  color: p.blueSoftText,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            desc,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactGrid(FleetOpPalette p, FleetDetailModel fleet) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_circle_outlined, color: p.textSecondary, size: 18),
              const SizedBox(width: 8),
              Text(
                'contact_lead_operator_caps'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildInfoRow(p, 'contact_person_label'.tr, fleet.contactPerson.isNotEmpty ? fleet.contactPerson : fleet.name),
          Divider(color: p.divider, height: 16),
          _buildInfoRow(p, 'email_address_label'.tr, fleet.email.isNotEmpty ? fleet.email : '—'),
          Divider(color: p.divider, height: 16),
          _buildInfoRow(p, 'phone_number_label'.tr, fleet.phone.isNotEmpty ? fleet.phone : '—'),
          Divider(color: p.divider, height: 16),
          _buildInfoRow(p, 'classification_label'.tr, FleetL10n.fleetTypeLabel(fleet.fleetType)),
          Divider(color: p.divider, height: 16),
          _buildInfoRow(p, 'designation_title_label'.tr, FleetL10n.designationLabel(fleet.designation)),
          Divider(color: p.divider, height: 16),
          _buildInfoRow(p, 'department_label'.tr, FleetL10n.departmentLabel(fleet.department)),
          Divider(color: p.divider, height: 16),
          _buildInfoRow(p, 'timezone_label'.tr, fleet.timeZone),
          Divider(color: p.divider, height: 16),
          _buildInfoRow(p, 'primary_hub_label'.tr, fleet.location),
        ],
      ),
    );
  }

  Widget _buildOperationsGrid(FleetOpPalette p, FleetDetailModel fleet) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.alt_route_rounded, color: p.blueText, size: 18),
              const SizedBox(width: 8),
              Text(
                'depot_operations_scope_caps'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildInfoRow(p, 'assigned_depot_label'.tr, fleet.depotName),
          Divider(color: p.divider, height: 16),
          _buildInfoRow(p, 'fleet_category_label'.tr, FleetL10n.fleetTypeLabel(fleet.fleetType)),
          Divider(color: p.divider, height: 16),
          _buildInfoRow(p, 'assigned_buses_label'.tr, '${fleet.assignedBuses} ${'buses_unit'.tr}'),
          Divider(color: p.divider, height: 16),
          _buildInfoRow(p, 'active_drivers_label'.tr, '${fleet.activeDriversCount} ${'drivers'.tr}'),
          Divider(color: p.divider, height: 16),
          _buildInfoRow(p, 'working_shifts_label'.tr, FleetL10n.formatClockString(fleet.workingHours)),
          Divider(color: p.divider, height: 16),
          _buildInfoRow(p, 'account_status_label'.tr, FleetL10n.statusLabel(fleet.status).toUpperCase()),
        ],
      ),
    );
  }

  Widget _buildInfoRow(FleetOpPalette p, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: p.textSecondary, fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildKycDocumentsSection(BuildContext context, FleetOpPalette p, FleetDetailModel fleet) {
    final docs = fleet.documents;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.verified_outlined, color: p.purpleText, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'verification_legal_kyc_caps'.tr,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Text(
                '${docs.length} ${'attached_suffix'.tr}',
                style: TextStyle(color: p.textMuted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (docs.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.cardBorder),
              ),
              child: Text(
                'no_fleet_kyc_docs'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textMuted, fontSize: 11, height: 1.4),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: docs.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (ctx, idx) {
                final d = docs[idx];
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: p.purplePillBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.file_present_rounded, color: p.purpleText, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'kyc_attached_verified'.tr,
                              style: TextStyle(color: p.green, fontSize: 10, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      if (d.url.isNotEmpty)
                        TextButton(
                          onPressed: () => _showDocumentDialog(context, p, d),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text('view_file'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.blue, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  void _showDocumentDialog(BuildContext context, FleetOpPalette p, FleetDocumentModel doc) {
    final fullUrl = ApiConstants.resolveFileUrl(doc.url);
    Get.dialog(
      Dialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      doc.category,
                      style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: p.iconSecondary, size: 20),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 280),
                  color: p.fieldBg,
                  child: Image.network(
                    fullUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(30.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.insert_drive_file_outlined, color: p.textMuted, size: 40),
                            const SizedBox(height: 8),
                            Text('compliance_doc_preview'.tr, style: TextStyle(color: p.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'uploaded_at_label'.trParams({'date': doc.uploadedAt}),
                style: TextStyle(color: p.textMuted, fontSize: 10, fontFamily: 'monospace'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- 5. Tab 2: Assigned Vehicles ----------------
  Widget _buildVehiclesTab(BuildContext context, FleetOpPalette p, FleetDetailModel fleet) {
    return Obx(() {
      final isLoading = controller.isLoadingVehicles.value;
      final vehicles = controller.assignedVehicles;

      if (isLoading && vehicles.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: CircularProgressIndicator(color: p.blue),
          ),
        );
      }

      if (vehicles.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.cardBorder, width: 1.2),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.directions_bus_rounded, color: p.blueText, size: 30),
              ),
              const SizedBox(height: 16),
              Text(
                'no_vehicles_bound_fleet'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'allocate_bind_buses_desc'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textSecondary, fontSize: 12, height: 1.4),
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'allocate_vehicle_unit_btn'.tr,
                onTap: controller.goToAddVehicle,
                width: 200,
                height: 44,
              ),
            ],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'assigned_transit_units_count'.trParams({'count': '${vehicles.length}'}),
                style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ElevatedButton.icon(
                  onPressed: controller.goToAddVehicle,
                  icon: const Icon(Icons.add, size: 14, color: Colors.white),
                  label: Text('add_vehicle'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: vehicles.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (ctx, idx) {
              final v = vehicles[idx];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.cardBorder),
                  boxShadow: p.cardShadows,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          v.registrationNumber,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.greenPillBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            v.status.toUpperCase(),
                            style: TextStyle(color: p.greenText, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${v.make} ${v.model}'.trim().isNotEmpty ? '${v.make} ${v.model}' : 'commercial_transit_bus'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 11),
                    ),
                    const SizedBox(height: 10),
                    Divider(color: p.divider, height: 1),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${'driver_label'.tr}: ${v.assignedDriverName ?? 'unassigned'.tr}',
                          style: TextStyle(color: p.textMuted, fontSize: 11),
                        ),
                        Text(
                          '${'fuel_label'.tr}: ${v.fuelType.toUpperCase()}',
                          style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.bold),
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
    });
  }

  // ---------------- 6. Tab 3: Activity Logs ----------------
  Widget _buildActivityTab(FleetOpPalette p, FleetDetailModel fleet) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'operational_audit_trail_caps'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                '${'id_prefix_label'.tr}: ${fleet.id}',
                style: TextStyle(color: p.textMuted, fontSize: 10, fontFamily: 'monospace'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Log entry 1: Initialized
          _buildActivityItem(
            p: p,
            title: 'fleet_op_initialized_title'.tr,
            description: 'fleet_op_initialized_desc'.trParams({
              'code': fleet.code,
              'depot': fleet.depotName,
              'buses': '${fleet.assignedBuses}',
            }),
            timestamp: fleet.createdAt.isNotEmpty ? fleet.createdAt : 'initial_setup_label'.tr,
            icon: Icons.app_registration_rounded,
            iconColor: p.blueText,
          ),
          const SizedBox(height: 14),

          // Log entry 2: Status
          _buildActivityItem(
            p: p,
            title: fleet.status.toLowerCase() == 'active'
                ? 'fleet_op_active_title'.tr
                : '${'status'.tr}: ${fleet.status.toUpperCase()}',
            description: fleet.status.toLowerCase() == 'active'
                ? 'fleet_op_active_desc'.tr
                : 'fleet_record_state_desc'.trParams({'state': fleet.status.replaceAll('_', ' ')}),
            timestamp: 'current_state_label'.tr,
            icon: fleet.status.toLowerCase() == 'active' ? Icons.check_circle_rounded : Icons.info_outline_rounded,
            iconColor: fleet.status.toLowerCase() == 'active' ? p.green : p.amberText,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem({
    required FleetOpPalette p,
    required String title,
    required String description,
    required String timestamp,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 3),
                Text(description, style: TextStyle(color: p.textSecondary, fontSize: 11, height: 1.3)),
                const SizedBox(height: 4),
                Text(timestamp, style: TextStyle(color: p.textMuted, fontSize: 10, fontFamily: 'monospace')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
