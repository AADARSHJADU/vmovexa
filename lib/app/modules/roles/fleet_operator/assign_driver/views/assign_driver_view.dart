import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/slot_eligibility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../controllers/assign_driver_controller.dart';
import '../../add_driver/controllers/add_driver_controller.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../widgets/custom_button.dart';

class AssignDriverView extends GetView<AssignDriverController> {
  const AssignDriverView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: CustomBackButton(),
                  ),
                  Text(
                    'assign_driver'.tr,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),


            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Vehicle Info context card
                    _buildVehicleContextCard(p),
                    const SizedBox(height: 24),

                    Text(
                      'select_driver'.tr,
                      style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'choose_available_driver_msg'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 16),

                    // Search & Filter Row
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 52,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: p.inputBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: p.inputBorder, width: 1.2),
                            ),
                            child: TextField(
                              controller: controller.searchController,
                              style: TextStyle(color: p.textPrimary, fontSize: 14),
                              decoration: InputDecoration(
                                icon: Icon(Icons.search_rounded, color: p.textSecondary, size: 20),
                                hintText: 'search_driver_hint'.tr,
                                hintStyle: TextStyle(color: p.textMuted, fontSize: 14),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          height: 52,
                          width: 52,
                          decoration: BoxDecoration(
                            color: p.cardBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: p.cardBorder, width: 1.2),
                            boxShadow: p.cardShadows,
                          ),
                          child: IconButton(
                            icon: Icon(Icons.filter_list_rounded, color: p.iconPrimary, size: 20),
                            onPressed: () {},
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Tabs (All / Available / Assigned matching AssignDriverPage.jsx)
                    Obx(
                      () => Container(
                        padding: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: p.divider, width: 1.2)),
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildTabItem(
                                p,
                                '${'all'.tr} (${controller.allCount.toString().padLeft(2, '0')})',
                                controller.selectedTab.value == 'All',
                                () => controller.switchTab('All'),
                              ),
                              const SizedBox(width: 10),
                              _buildTabItem(
                                p,
                                '${'available_tab'.tr} (${controller.availableCount.toString().padLeft(2, '0')})',
                                controller.selectedTab.value == 'Available',
                                () => controller.switchTab('Available'),
                              ),
                              const SizedBox(width: 10),
                              _buildTabItem(
                                p,
                                '${'assigned_tab'.tr} (${controller.assignedCount.toString().padLeft(2, '0')})',
                                controller.selectedTab.value == 'Assigned',
                                () => controller.switchTab('Assigned'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Drivers List with synchronous reactive map
                    Obx(() {
                      if (controller.isLoading.value) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: CircularProgressIndicator(color: p.indigo),
                          ),
                        );
                      }

                      // Explicitly access selectedDriver.value so this Obx always rebuilds when selection changes
                      final _ = controller.selectedDriver.value;

                      if (controller.filteredDrivers.isEmpty) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: p.cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: p.cardBorder, width: 1.2),
                            boxShadow: p.cardShadows,
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.person_off_outlined, color: p.textMuted, size: 36),
                              const SizedBox(height: 10),
                              Text(
                                controller.searchPattern.value.isNotEmpty
                                    ? 'eligibility.no_drivers_matching'.trParams({
                                        'query': controller.searchPattern.value,
                                      })
                                    : 'eligibility.no_drivers_in_tab'.tr,
                                style: TextStyle(color: p.textSecondary, fontSize: 13),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: controller.filteredDrivers.map((driver) {
                          return _buildDriverCard(p, driver);
                        }).toList(),
                      );
                    }),
                    const SizedBox(height: 16),

                    // No Available Drivers prompt card / Add Driver Helper
                    _buildNoDriversCard(p),
                    const SizedBox(height: 28),

                    // Confirm Assignment Button
                    Obx(
                      () => CustomButton(
                        text: controller.isSubmitting.value ? 'assigning'.tr : 'assign_driver'.tr,
                        isLoading: controller.isSubmitting.value,
                        prefixIcon: controller.isSubmitting.value
                            ? null
                            : const Icon(Icons.assignment_ind_outlined, color: Colors.white, size: 18),
                        onTap: () {
                          if (!controller.isSubmitting.value) {
                            controller.confirmAssignment();
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleContextCard(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Vehicle Icon Container
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: p.indigoPillBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.indigo.withValues(alpha: 0.25), width: 1.2),
                ),
                child: Center(
                  child: ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [
                        Color(0xFF3B82F6),
                        Color(0xFF8B5CF6),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(bounds),
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: SvgPicture.asset('assets/icons/bus11.svg'),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${'vehicle_label'.tr} ${controller.vehicleName}',
                      style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    if (controller.vehicleStatus != null && controller.vehicleStatus!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      EligibilityTagPill(
                        label: SlotEligibility.evaluateVehicle(controller.vehicleStatus).tag,
                        tone: SlotEligibility.evaluateVehicle(controller.vehicleStatus).tone,
                        showDot: true,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildVehicleInfoDetail(p, 'type'.tr, controller.vehicleType, _buildGradientIcon(Icons.directions_bus_outlined, size: 18)),
              _buildDivider(p),
              _buildVehicleInfoDetail(p, 'fleet'.tr, controller.fleetName, _buildGradientIcon(Icons.business_rounded, size: 18)),
              _buildDivider(p),
              _buildVehicleStatusDetail(p, 'status'.tr, 'active'.tr),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(FleetOpPalette p, String label, bool isSelected, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: isSelected ? AppTheme.primaryGradient : null,
            color: isSelected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? Colors.transparent : p.cardBorder,
              width: 1.0,
            ),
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
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : p.textSecondary,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDriverCard(FleetOpPalette p, DriverModel driver) {
    return Obx(() {
      final isSelected = controller.isDriverSelected(driver);
      final elig = driver.eligibility;
      final isEligible = elig.eligible;
      return Opacity(
        opacity: isEligible ? 1.0 : 0.78,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: isSelected ? p.indigoPillBg : p.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? p.indigo : p.cardBorder,
              width: isSelected ? 1.8 : 1.2,
            ),
            boxShadow: p.cardShadows,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => controller.selectDriver(driver),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: p.indigoPillBg,
                              backgroundImage: (driver.avatarUrl != null && driver.avatarUrl!.isNotEmpty)
                                  ? NetworkImage(driver.avatarUrl!)
                                  : null,
                              child: (driver.avatarUrl == null || driver.avatarUrl!.isEmpty)
                                  ? Text(
                                      driver.name.isNotEmpty ? driver.name.substring(0, 1).toUpperCase() : 'D',
                                      style: TextStyle(color: p.purpleText, fontWeight: FontWeight.bold, fontSize: 16),
                                    )
                                  : null,
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: isEligible ? p.green : p.amber,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: p.bg, width: 1.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                driver.name,
                                style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${driver.empId} • ${driver.dlNo}',
                                style: TextStyle(color: p.textSecondary, fontSize: 10.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${'license_expiry'.tr}: ${driver.dlExpiry}',
                                style: TextStyle(color: p.textMuted, fontSize: 10),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: isEligible ? () => controller.selectDriver(driver) : null,
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: !isEligible
                                  ? p.borderStrong
                                  : (isSelected ? p.green : p.purple),
                            ),
                            backgroundColor: isSelected
                                ? p.greenPillBg
                                : Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            minimumSize: Size.zero,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isSelected) ...[
                                Icon(Icons.check, color: p.greenText, size: 13),
                                const SizedBox(width: 4),
                              ],
                              Text(
                                !isEligible
                                    ? 'eligibility.unavailable'.tr
                                    : (isSelected ? 'selected'.tr : 'assign'.tr),
                                style: TextStyle(
                                  color: !isEligible
                                      ? p.textMuted
                                      : (isSelected ? p.greenText : p.textPrimary),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DriverEligibilityBadgeRow(eligibility: elig, compact: true),
                    if (!isEligible && elig.reason != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: p.amberText, size: 14),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              elig.reason!,
                              style: TextStyle(
                                color: p.amberText,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildNoDriversCard(FleetOpPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/icons/fleet_operator_icons/add_driver_illustration.png',
            width: 74,
            height: 74,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'no_available_drivers_title'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'add_driver_assign_msg'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 11),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: controller.goToAddDriver,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: p.purple),
                        backgroundColor: p.purplePillBg,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      child: Text('+ ${'add_driver'.tr}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 16),
                    TextButton(
                      onPressed: controller.skipForNow,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'skip_for_now'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradientIcon(IconData icon, {double size = 12}) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => const LinearGradient(
        colors: [
          Color(0xFF3B82F6),
          Color(0xFF8B5CF6),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds),
      child: Icon(
        icon,
        size: size,
        color: Colors.white,
      ),
    );
  }

  Widget _buildVehicleInfoDetail(FleetOpPalette p, String label, String value, Widget icon) {
    return Expanded(
      child: Row(
        children: [
          icon,
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: p.textMuted, fontSize: 10),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleStatusDetail(FleetOpPalette p, String label, String status) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: p.textMuted, fontSize: 10),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: p.green, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                status,
                style: TextStyle(color: p.greenText, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(FleetOpPalette p) {
    return Container(
      height: 24,
      width: 1.2,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: p.divider,
    );
  }
}
