import 'package:vmovexa/app/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../../../../data/services/fleet_service.dart';
import '../../../../../data/constants/api_constants.dart';
import '../../../../../theme/app_theme.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/slot_eligibility.dart';
import '../../utils/fleet_l10n_helper.dart';

class DriverStaffController extends GetxController {
  final searchController = TextEditingController();
  final RxString selectedTab = 'All'.obs;
  final RxBool isLoading = false.obs;

  final RxList<DriverItemModel> drivers = <DriverItemModel>[].obs;
  final RxList<DriverItemModel> filteredDrivers = <DriverItemModel>[].obs;

  int get totalDriversCount => drivers.length;
  int get onDutyCount => drivers.where((d) => d.isOnDuty).length;
  int get pendingApprovalCount => drivers.where((d) => d.isPendingApproval).length;
  int get verifiedCount => drivers.where((d) => d.isVerified).length;
  int get dlExpiryAlertsCount => drivers.where((d) => d.dlStatus.toLowerCase().contains('expir')).length;
  int get complianceBlockedCount => drivers.where((d) => d.isComplianceBlocked || d.dlStatus.toLowerCase().contains('expired')).length;

  @override
  void onInit() {
    super.onInit();
    loadDrivers();
    searchController.addListener(_filterDrivers);
    ever(selectedTab, (_) => _filterDrivers());
  }

  Future<void> loadDrivers() async {
    isLoading.value = true;
    try {
      final res = await FleetService.to.getDrivers(limit: 100);
      if (res.success && res.data != null && res.data!.isNotEmpty) {
        drivers.assignAll(res.data!);
      } else {
        drivers.clear();
      }
    } catch (_) {
      drivers.clear();
    } finally {
      isLoading.value = false;
      _filterDrivers();
    }
  }

  void _filterDrivers() {
    final query = searchController.text.trim().toLowerCase();
    final tab = selectedTab.value;

    final results = drivers.where((d) {
      final name = d.name.toLowerCase();
      final phone = d.phone.toLowerCase();
      final dl = d.licenseNumber.toLowerCase();
      final badge = d.displayBadgeId.toLowerCase();
      final depot = d.displayDepot.toLowerCase();

      final matchesSearch = query.isEmpty ||
          name.contains(query) ||
          phone.contains(query) ||
          dl.contains(query) ||
          badge.contains(query) ||
          depot.contains(query);

      bool matchesTab = true;
      if (tab == 'On Duty') {
        matchesTab = d.isOnDuty;
      } else if (tab == 'Pending Approval') {
        matchesTab = d.isPendingApproval;
      } else if (tab == 'Verified') {
        matchesTab = d.isVerified;
      } else if (tab == 'DL Expiry Alerts') {
        matchesTab = d.dlStatus.toLowerCase().contains('expir');
      }

      return matchesSearch && matchesTab;
    }).toList();

    filteredDrivers.assignAll(results);
  }

  void selectTab(String tabName) {
    selectedTab.value = tabName;
  }

  Future<void> toggleDutyStatus(DriverItemModel driver, String newStatus) async {
    try {
      final res = await FleetService.to.updateDriverStatus(driver.id, newStatus);
      if (res.success) {
        Get.snackbar(
          'status_updated'.tr,
          'driver_duty_status_set'.trParams({'name': driver.name, 'status': newStatus.toUpperCase()}),
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await loadDrivers();
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_update_duty_status'.tr,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> verifyDriverKYC(DriverItemModel driver) async {
    try {
      final res = await FleetService.to.verifyDriverDocuments(driver.id);
      if (res.success) {
        Get.snackbar(
          'kyc_verified_title'.tr,
          'driver_docs_verified_msg'.trParams({'name': driver.name}),
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await loadDrivers();
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_verify_driver'.tr,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void confirmDeleteDriver(DriverItemModel driver) {
    final p = FleetOpPalette.current;
    Get.dialog(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.border),
        ),
        title: Text(
          'delete_driver_profile'.tr,
          style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Text(
          '${'delete_driver_confirm'.tr}\n("${driver.name}" - ${driver.displayBadgeId})',
          style: TextStyle(color: p.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await _executeDeleteDriver(driver);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('delete_driver'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _executeDeleteDriver(DriverItemModel driver) async {
    try {
      final res = await FleetService.to.deleteDriver(driver.id);
      if (res.success) {
        Get.snackbar(
          'driver_deleted_title'.tr,
          'driver_removed_success_msg'.trParams({'name': driver.name}),
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await loadDrivers();
      } else {
        Get.snackbar(
          'delete_failed_title'.tr,
          res.message ?? 'could_not_delete_driver'.tr,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> goToAddDriver() async {
    final result = await Get.toNamed(Routes.ADD_DRIVER);
    if (result == true) {
      await loadDrivers();
    }
  }

  Future<void> goToEditDriver(DriverItemModel driver) async {
    final result = await Get.toNamed(Routes.ADD_DRIVER, arguments: driver);
    if (result == true) {
      await loadDrivers();
    }
  }

  Future<void> goToDriverDetails(DriverItemModel driver) async {
    final result = await Get.toNamed(Routes.DRIVER_DETAILS, arguments: driver);
    if (result == true) {
      await loadDrivers();
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}

class DriverStaffListView extends StatelessWidget {
  const DriverStaffListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DriverStaffController());
    final p = context.flt;

    return Container(
      color: p.bg,
      child: Column(
        children: [
          // Top Header Bar
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            child: Row(
              children: [
                // Drivers Roster Title
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.badge_outlined,
                        color: p.green,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'drivers_roster'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Onboard Driver Button
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF9333EA)
                            .withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: controller.goToAddDriver,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.person_add_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'onboard_driver'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 4-Card Stats Strip (Matching AdminDriversPage.jsx)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Obx(
              () => Row(
                children: [
                  Expanded(
                    child: _buildStatCard(p, 'total_roster'.tr, '${controller.totalDriversCount}', p.textPrimary),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildStatCard(p, 'verified'.tr, '${controller.verifiedCount}', p.green),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildStatCard(p, 'expiring_pend'.tr, '${controller.pendingApprovalCount + controller.dlExpiryAlertsCount}', p.amber),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildStatCard(p, 'suspended'.tr, '${controller.complianceBlockedCount}', p.red),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Search Input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.inputBorder, width: 1.2),
              ),
              child: TextField(
                controller: controller.searchController,
                style: TextStyle(color: p.textPrimary, fontSize: 13),
                decoration: InputDecoration(
                  icon: Icon(Icons.search_rounded, color: p.textSecondary, size: 20),
                  hintText: 'search_drivers_hint'.tr,
                  hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),

          // Filter Tab Pills (Matching AdminDriversPage.jsx)
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Obx(
              () => Row(
                children: [
                  _buildTabPill(p, controller, 'all'.tr, controller.totalDriversCount, tabKey: 'All'),
                  _buildTabPill(p, controller, 'on_duty'.tr, controller.onDutyCount, tabKey: 'On Duty'),
                  _buildTabPill(p, controller, 'pending'.tr, controller.pendingApprovalCount, tabKey: 'Pending Approval'),
                  _buildTabPill(p, controller, 'verified'.tr, controller.verifiedCount, tabKey: 'Verified'),
                  _buildTabPill(p, controller, 'dl_expiry_alerts'.tr, controller.dlExpiryAlertsCount, tabKey: 'DL Expiry Alerts'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Driver Cards List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(child: CircularProgressIndicator(color: p.green));
              }

              if (controller.filteredDrivers.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_off_outlined, size: 48, color: p.textSubtle),
                      const SizedBox(height: 12),
                      Text(
                        'no_drivers_roster'.tr,
                        style: TextStyle(color: p.textMuted, fontSize: 14),
                      ),
                      const SizedBox(height: 14),
                      CustomButton(
                        text: 'add_first_driver'.tr,
                        prefixIcon: const Icon(Icons.add, size: 16, color: Colors.white),
                        onTap: controller.goToAddDriver,
                        width: 200,
                        height: 42,
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.loadDrivers,
                color: p.green,
                backgroundColor: p.cardBg,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: controller.filteredDrivers.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final driver = controller.filteredDrivers[index];
                    return _buildDriverCard(context, p, controller, driver);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(FleetOpPalette p, String label, String count, Color countColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.cardBorder, width: 1.1),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(color: p.textMuted, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 0.4),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            count,
            style: TextStyle(color: countColor, fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTabPill(FleetOpPalette p, DriverStaffController controller, String label, int count, {String? tabKey}) {
    final key = tabKey ?? label;
    final isSelected = controller.selectedTab.value == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => controller.selectTab(key),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: isSelected ? AppTheme.primaryGradient : null,
            color: isSelected ? null : p.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? Colors.transparent : p.cardBorder,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.gradientPink.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : p.cardShadows,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : p.textSecondary,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white.withValues(alpha: 0.25) : p.inputBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: isSelected ? Colors.white : p.textMuted,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDriverCard(BuildContext context, FleetOpPalette p, DriverStaffController controller, DriverItemModel d) {
    final dElig = SlotEligibility.evaluateDriverItem(d);
    Color dutyColor = p.textMuted;
    if (d.isOnDuty) {
      dutyColor = p.blue;
    } else if (dElig.eligible) {
      dutyColor = p.green;
    } else if (d.isPendingApproval) {
      dutyColor = p.amber;
    } else if (d.isComplianceBlocked || dElig.isKycRejected) {
      dutyColor = p.red;
    }

    final avatarUrl = ApiConstants.resolveFileUrl(d.avatarUrl);

    return InkWell(
      onTap: () => controller.goToDriverDetails(d),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Avatar + Details + Badges
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar with Duty status dot
                Stack(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.greenPillBg,
                        border: Border.all(color: p.green.withValues(alpha: 0.4), width: 1.5),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: avatarUrl.isNotEmpty
                          ? Image.network(
                              avatarUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => _buildAvatarInitial(p, d),
                            )
                          : _buildAvatarInitial(p, d),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: dutyColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: p.cardBg, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),

                // Name & Badge ID
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Badge ID + Blood Group
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: p.bluePillBg,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: p.blue.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Text(
                                d.displayBadgeId,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.blueText,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          ),

                          if (d.bloodGroup.isNotEmpty) ...[
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '• ${d.bloodGroup}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.redText,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),

                      const SizedBox(height: 3),

                      // Driver Name
                      Text(
                        d.name,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 2),

                      // Phone Number
                      Row(
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 12,
                            color: p.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              d.phone.isNotEmpty ? d.phone : '—',
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Duty & KYC Badges (unified with SlotEligibility / DriverEligibilityBadges.jsx)
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      DriverEligibilityBadgeRow(eligibility: dElig, compact: true),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Middle Info Strip: DL Number & Depot / Shift
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.inputBorder, width: 1),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('dl_number_caps'.tr, style: TextStyle(color: p.textMuted, fontSize: 8, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 1),
                        Text(
                          d.licenseNumber,
                          style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 26, color: p.cardBorder),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('depot_and_shift_caps'.tr, style: TextStyle(color: p.textMuted, fontSize: 8, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 1),
                        Text(
                          '${d.displayDepot} • ${FleetL10n.shiftLabel(d.displayShift.split('(')[0].trim())}',
                          style: TextStyle(color: p.textBody, fontSize: 10, fontWeight: FontWeight.w500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Bottom Info: Rating, Assigned Bus & 3-Dot Action Menu
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 15, color: Color(0xFFFBBF24)),
                      const SizedBox(width: 3),
                      Text(
                        d.rating.toStringAsFixed(1),
                        style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: d.assignedVehicleReg != null ? p.indigoPillBg : p.subtleOverlay,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: d.assignedVehicleReg != null
                                  ? p.indigo.withValues(alpha: 0.4)
                                  : p.subtleBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.directions_bus_rounded,
                                size: 11,
                                color: d.assignedVehicleReg != null ? p.indigoText : p.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  d.displayBus,
                                  style: TextStyle(
                                    color: d.assignedVehicleReg != null ? p.indigoText : p.textMuted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // 3-Dot Action Menu (Matching AdminDriversPage.jsx)
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, color: p.iconSecondary, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  color: p.dialogBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: p.border),
                  ),
                  onSelected: (action) {
                    if (action == 'view') {
                      controller.goToDriverDetails(d);
                    } else if (action == 'edit') {
                      controller.goToEditDriver(d);
                    } else if (action == 'available') {
                      controller.toggleDutyStatus(d, 'available');
                    } else if (action == 'off_duty') {
                      controller.toggleDutyStatus(d, 'off_duty');
                    } else if (action == 'verify') {
                      controller.verifyDriverKYC(d);
                    } else if (action == 'delete') {
                      controller.confirmDeleteDriver(d);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'view',
                      child: Row(
                        children: [
                          Icon(Icons.remove_red_eye_outlined, color: p.cyanText, size: 16),
                          const SizedBox(width: 8),
                          Text('view_kyc_dossier'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 12)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, color: p.textSecondary, size: 16),
                          const SizedBox(width: 8),
                          Text('edit_roster_details'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 12)),
                        ],
                      ),
                    ),
                    if (!d.isAvailable)
                      PopupMenuItem(
                        value: 'available',
                        child: Row(
                          children: [
                            Icon(Icons.check_circle_outline_rounded, color: p.greenText, size: 16),
                            const SizedBox(width: 8),
                            Text('set_active_available'.tr, style: TextStyle(color: p.greenText, fontSize: 12)),
                          ],
                        ),
                      ),
                    if (d.isAvailable || d.isOnDuty)
                      PopupMenuItem(
                        value: 'off_duty',
                        child: Row(
                          children: [
                            Icon(Icons.pause_circle_outline_rounded, color: p.textSecondary, size: 16),
                            const SizedBox(width: 8),
                            Text('set_off_duty'.tr, style: TextStyle(color: p.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                    if (!d.isVerified)
                      PopupMenuItem(
                        value: 'verify',
                        child: Row(
                          children: [
                            Icon(Icons.verified_outlined, color: p.teal, size: 16),
                            const SizedBox(width: 8),
                            Text('verify_driver_kyc'.tr, style: TextStyle(color: p.teal, fontSize: 12)),
                          ],
                        ),
                      ),
                    const PopupMenuDivider(height: 6),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, color: p.redText, size: 16),
                          const SizedBox(width: 8),
                          Text('delete_driver'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.redText, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarInitial(FleetOpPalette p, DriverItemModel d) {
    return Center(
      child: Text(
        d.name.isNotEmpty ? d.name[0].toUpperCase() : 'D',
        style: TextStyle(color: p.greenText, fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}
