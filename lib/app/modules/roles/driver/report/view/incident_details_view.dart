import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/driver/report/controller/report_incident_controller.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../model/incident_type_model.dart';

class IncidentDetailsView extends GetView<ReportIncidentController> {
  const IncidentDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  _buildHeader(p),
                  const SizedBox(height: 16),
                  _buildStepper(p),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  _buildSectionHeader(
                    p: p,
                    title: 'driver_incident.step_1_title'.tr,
                    subtitle: 'driver_incident.step_1_sub'.tr,
                  ),
                  const SizedBox(height: 12),
                  _buildIncidentTypeGrid(p),
                  const SizedBox(height: 20),
                  _buildSectionLabel(p, 'defect_description'.tr, required: true),
                  const SizedBox(height: 10),
                  _buildDescriptionField(p),
                  const SizedBox(height: 20),
                  _buildContextSelectorsRow(p),
                  const SizedBox(height: 16),
                  _buildDateTimeCard(p),
                ],
              ),
            ),
            _buildFooterButtons(p),
          ],
        ),
      ),
    );
  }

  // ---------------- Header ----------------
  Widget _buildHeader(DriverPalette p) {
    return Row(
      children: [
        GestureDetector(
          onTap: controller.onCancel,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.border),
            ),
            child: Icon(Icons.arrow_back, color: p.iconPrimary, size: 18),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'report_incident'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                'driver_incident.hero_desc'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: p.redPillBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.red.withValues(alpha: 0.3)),
          ),
          child: Text(
            '${'driver_incident.step_indicator'.tr} 1 ${'driver_incident.of_4'.tr}',
            style: TextStyle(color: p.redText, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  // ---------------- 4-Step Stepper Bar ----------------
  Widget _buildStepper(DriverPalette p) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.border),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: List.generate(controller.stepLabels.length, (index) {
            final stepNumber = index + 1;
            final isActive = stepNumber == controller.currentStep.value;
            final isCompleted = stepNumber < controller.currentStep.value;
            final isLast = stepNumber == controller.stepLabels.length;

            return Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: (isActive || isCompleted) ? AppTheme.primaryGradient : null,
                            color: (isActive || isCompleted) ? null : p.fieldBg,
                            border: Border.all(
                              color: isActive ? Colors.transparent : (isCompleted ? Colors.transparent : p.borderStrong),
                              width: isActive ? 2 : 1,
                            ),
                            boxShadow: isActive
                                ? [
                                    BoxShadow(
                                      color: AppTheme.gradientBlue.withValues(alpha: 0.4),
                                      blurRadius: 8,
                                    ),
                                  ]
                                : null,
                          ),
                          child: isCompleted
                              ? const Icon(Icons.check, color: Colors.white, size: 14)
                              : Text(
                                  '$stepNumber',
                                  style: TextStyle(
                                    color: isActive ? Colors.white : p.textSubtle,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          controller.stepLabels[index],
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isActive ? p.textPrimary : (isCompleted ? p.textSecondary : p.textSubtle),
                            fontSize: 9.5,
                            fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: SizedBox(
                        width: 10,
                        child: Divider(
                          color: isCompleted ? AppTheme.gradientBlue : p.borderStrong,
                          thickness: 1.5,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({required DriverPalette p, required String title, required String subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(color: p.textMuted, fontSize: 11),
        ),
      ],
    );
  }


  Widget _buildSectionLabel(DriverPalette p, String text, {required bool required}) {
    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: p.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        children: required
            ? [
          TextSpan(
            text: ' *',
            style: TextStyle(color: p.redText),
          ),
        ]
            : const [],
      ),
    );
  }


  // ---------------- Incident type grid (8 Categories) ----------------
  Widget _buildIncidentTypeGrid(DriverPalette p) {
    return Obx(() {
      final selectedType = controller.selectedIncidentType.value;
      final error = controller.incidentTypeError.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: IncidentType.values.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (context, index) {
              final type = IncidentType.values[index];
              final isSelected = selectedType == type;

              return _IncidentTypeCard(
                type: type,
                isSelected: isSelected,
                onTap: () => controller.selectIncidentType(type),
              );
            },
          ),
          if (error != null && error.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              error,
              style: TextStyle(color: p.redText, fontSize: 10.5),
            ),
          ],
        ],
      );
    });
  }

  // ---------------- Description Field ----------------
  Widget _buildDescriptionField(DriverPalette p) {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: controller.descriptionError.value != null ? p.red : p.border,
          ),
          boxShadow: p.cardShadows,
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: controller.descriptionCtrl,
              maxLines: 4,
              maxLength: ReportIncidentController.descriptionMaxLen,
              style: TextStyle(color: p.textPrimary, fontSize: 12.5),
              decoration: InputDecoration(
                hintText: 'brief_desc_hint'.tr,
                hintStyle: TextStyle(color: p.textSubtle, fontSize: 12),
                border: InputBorder.none,
                counterText: '',
                contentPadding: EdgeInsets.zero,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${controller.descriptionLen.value}/${ReportIncidentController.descriptionMaxLen}',
                  style: TextStyle(color: p.textSubtle, fontSize: 10),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Weather & Road Type Row ----------------

  Widget _buildContextSelectorsRow(DriverPalette p) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Weather Conditions Dropdown
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 20,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: _buildSectionLabel(
                    p,
                    'driver_incident.weather_conditions'.tr,
                    required: false,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                    () => Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: p.border,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: controller.weatherConditions.value,
                      isExpanded: true,
                      dropdownColor: p.fieldBg,
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: p.textMuted,
                        size: 20,
                      ),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      items: controller.weatherOptions.map((opt) {
                        return DropdownMenuItem<String>(
                          value: opt,
                          child: Text(
                            _getWeatherLabel(opt),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          controller.weatherConditions.value = val;
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 10),

        // Road Type Dropdown
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 20,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: _buildSectionLabel(
                    p,
                    'driver_incident.road_type'.tr,
                    required: false,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                    () => Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: p.border,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: controller.roadType.value,
                      isExpanded: true,
                      dropdownColor: p.fieldBg,
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: p.textMuted,
                        size: 20,
                      ),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      items: controller.roadTypeOptions.map((opt) {
                        return DropdownMenuItem<String>(
                          value: opt,
                          child: Text(
                            _getRoadTypeLabel(opt),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          controller.roadType.value = val;
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  String _getWeatherLabel(String key) {
    switch (key) {
      case 'Heavy Rain':
        return 'driver_incident.weather_rain'.tr;
      case 'Fog / Smog':
        return 'driver_incident.weather_fog'.tr;
      case 'Night / Dark':
        return 'driver_incident.weather_night'.tr;
      case 'Storm / Wind':
        return 'driver_incident.weather_storm'.tr;
      case 'Clear':
      default:
        return 'driver_incident.weather_clear'.tr;
    }
  }

  String _getRoadTypeLabel(String key) {
    switch (key) {
      case 'Express Highway':
        return 'driver_incident.road_highway'.tr;
      case 'Flyover Bridge':
        return 'driver_incident.road_bridge'.tr;
      case 'Bus Stop Bay':
        return 'driver_incident.road_bus_bay'.tr;
      case 'Depot Junction':
        return 'driver_incident.road_depot'.tr;
      case 'City Street':
      default:
        return 'driver_incident.road_city_street'.tr;
    }
  }

  // ---------------- Date & Time Card ----------------
  Widget _buildDateTimeCard(DriverPalette p) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: p.bluePillBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.schedule_rounded, color: p.blueSoftText, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'date_time_num'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Obx(
                  () => Text(
                    controller.incidentDateTimeCombined,
                    style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: p.subtleOverlay,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'live_lock'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textSubtle, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Footer (Cancel + Next) ----------------

  Widget _buildFooterButtons(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(
          top: BorderSide(
            color: p.divider,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: controller.onCancel,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: p.border,
                  ),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.close,
                      color: p.textSecondary,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'cancel'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: controller.onStep1NextPressed,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.gradientBlue.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'driver_incident.next_location_media'.tr,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Incident type selection card
// =====================================================================
class _IncidentTypeCard extends StatelessWidget {
  final IncidentType type;
  final bool isSelected;
  final VoidCallback onTap;

  const _IncidentTypeCard({required this.type, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? (p.isDark ? const Color(0xFF1E1E2F) : p.bluePillBg)
                  : p.fieldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppTheme.gradientBlue : p.border,
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppTheme.gradientBlue.withValues(alpha: 0.3),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : p.subtleOverlay,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(type.icon, color: isSelected ? Colors.white : p.textMuted, size: 20),
                ),
                const SizedBox(height: 6),
                Text(
                  type.label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected ? p.textPrimary : p.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  type.description,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textSubtle, fontSize: 8),
                ),
              ],
            ),
          ),
          if (isSelected)
            Positioned(
              top: 5,
              right: 5,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 9),
              ),
            ),
        ],
      ),
    );
  }
}
