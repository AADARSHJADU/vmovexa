import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../widgets/custom_button.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_l10n.dart';
import '../controllers/driver_create_work_order_controller.dart';

class DriverCreateWorkOrderView extends GetView<DriverCreateWorkOrderController> {
  const DriverCreateWorkOrderView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            _buildTopAppBar(p),

            // Form Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Assigned Bus Cockpit Card
                    _buildAssignedBusCard(p),
                    const SizedBox(height: 20),

                    // Issue Category Selection
                    _buildIssueCategorySection(p),
                    const SizedBox(height: 20),

                    // Urgency Level Selection
                    _buildUrgencySection(p),
                    const SizedBox(height: 20),

                    // Issue Description Field
                    _buildDescriptionField(p),
                    const SizedBox(height: 16),

                    // Instructions Field (Optional)
                    _buildInstructionsField(p),
                    const SizedBox(height: 28),

                    // Submit Button
                    Obx(() {
                      return CustomButton(
                        text: 'submit_work_order_btn'.tr,
                        prefixIcon: const Icon(Icons.send_rounded, size: 18, color: Colors.white),
                        isLoading: controller.isSubmitting.value,
                        onTap: controller.submitWorkOrder,
                      );
                    }),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppBar(DriverPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const CustomBackButton(),
          Expanded(
            child: Text(
              'request_technician_title'.tr,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.2,
              ),
            ),
          ),
          const SizedBox(width: 40), // Balance back button
        ],
      ),
    );
  }

  Widget _buildAssignedBusCard(DriverPalette p) {
    return Obx(() {
      if (controller.isLoadingProfile.value) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.border),
            boxShadow: p.cardShadows,
          ),
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.gradientBlue),
              ),
            ),
          ),
        );
      }

      final hasBus = controller.hasAssignedBus.value;
      final bus = controller.assignedBusNumber.value;
      final fleet = controller.assignedFleetName.value;
      final depot = controller.assignedDepotName.value;

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: hasBus ? p.indigo.withValues(alpha: 0.4) : p.amber.withValues(alpha: 0.4),
            width: 1.2,
          ),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: hasBus ? AppTheme.primaryGradient : null,
                color: hasBus ? null : p.amberPillBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                hasBus ? Icons.directions_bus_rounded : Icons.warning_amber_rounded,
                color: hasBus ? Colors.white : p.amberText,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasBus ? bus : 'no_vehicle_assigned_warning'.tr,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasBus ? '$fleet • $depot' : 'contact_fleet_manager'.tr,
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (hasBus)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: p.greenPillBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'active'.tr,
                  style: TextStyle(
                    color: p.greenText,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildIssueCategorySection(DriverPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'select_issue_category'.tr,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Obx(() {
          final selected = controller.selectedIssueCategory.value;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: controller.issueCategories.map((cat) {
              final isSelected = selected == cat;
              return InkWell(
                onTap: () => controller.selectCategory(cat),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : p.cardBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : p.border,
                    ),
                  ),
                  child: Text(
                    _getCategoryLabel(cat),
                    style: TextStyle(
                      color: isSelected ? Colors.white : p.textSecondary,
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }

  Widget _buildUrgencySection(DriverPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'urgency_level'.tr,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Obx(() {
          final selected = controller.selectedUrgency.value;
          return Column(
            children: controller.urgencyOptions.map((opt) {
              final isSelected = selected == opt['value'];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => controller.selectUrgency(opt['value']!),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppTheme.primaryGradient : null,
                      color: isSelected ? null : p.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? Colors.transparent : p.border,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                      boxShadow: isSelected ? null : p.cardShadows,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _getUrgencyLabel(opt['value']!, opt['label']!),
                          style: TextStyle(
                            color: isSelected ? Colors.white : p.textPrimary,
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white.withValues(alpha: 0.2) : p.subtleOverlay,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            DriverL10n.localizeLabel(opt['badge']!),
                            style: TextStyle(
                              color: isSelected ? Colors.white : p.textSecondary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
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
      ],
    );
  }

  Widget _buildDescriptionField(DriverPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'issue_description_label'.tr,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.border),
            boxShadow: p.cardShadows,
          ),
          child: TextField(
            controller: controller.descriptionController,
            maxLines: 4,
            style: TextStyle(color: p.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'issue_description_hint'.tr,
              hintStyle: TextStyle(color: p.textSecondary, fontSize: 12),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInstructionsField(DriverPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'technician_instructions_label'.tr,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.border),
            boxShadow: p.cardShadows,
          ),
          child: TextField(
            controller: controller.instructionsController,
            maxLines: 2,
            style: TextStyle(color: p.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'technician_instructions_hint'.tr,
              hintStyle: TextStyle(color: p.textSecondary, fontSize: 12),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }

  String _getCategoryLabel(String cat) {
    switch (cat) {
      case 'Engine / Mechanical':
        return 'wo_cat_engine_mech'.tr;
      case 'Brakes / Steering':
        return 'wo_cat_brakes_steering'.tr;
      case 'Electrical / Battery':
        return 'wo_cat_electrical_battery'.tr;
      case 'Tyres / Wheels':
      case 'Tires / Suspension':
        return 'wo_cat_tyres_wheels'.tr;
      case 'Body / Exterior Damage':
        return 'wo_cat_body_exterior'.tr;
      case 'Air Conditioning / HVAC':
      case 'HVAC / AC System':
        return 'wo_cat_ac_hvac'.tr;
      case 'GPS / Tracking Device':
        return 'wo_cat_gps_device'.tr;
      case 'Display Screen / Media':
      case 'Fare Validator / Display Unit':
        return 'wo_cat_display_media'.tr;
      case 'Fuel System':
        return 'wo_cat_fuel_system'.tr;
      case 'Lights / Signals':
        return 'wo_cat_lights_signals'.tr;
      case 'Doors / Windows':
        return 'wo_cat_doors_windows'.tr;
      case 'Seats / Interior':
        return 'wo_cat_seats_interior'.tr;
      case 'Other':
      case 'Other General Maintenance':
        return 'wo_cat_other'.tr;
      default:
        return cat;
    }
  }

  String _getUrgencyLabel(String value, String fallback) {
    switch (value) {
      case 'critical':
        return 'wo_urgency_critical'.tr;
      case 'high':
        return 'wo_urgency_high'.tr;
      case 'normal':
        return 'wo_urgency_normal'.tr;
      case 'low':
        return 'wo_urgency_low'.tr;
      default:
        return fallback;
    }
  }
}
