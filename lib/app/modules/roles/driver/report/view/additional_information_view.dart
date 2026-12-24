import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/driver/report/controller/report_incident_controller.dart';
import 'package:vmovexa/app/modules/roles/driver/report/model/incident_type_model.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';

class AdditionalInformationView extends GetView<ReportIncidentController> {
  const AdditionalInformationView({super.key});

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
                    title: 'driver_incident.step_3_title'.tr,
                    subtitle: 'driver_incident.step_3_sub'.tr,
                  ),
                  const SizedBox(height: 14),
                  _buildSectionLabel(p, 'driver_incident.severity_req'.tr, required: true),
                  const SizedBox(height: 8),
                  _buildSeverityGrid(p),
                  const SizedBox(height: 18),
                  _buildEmergencyMedicalBox(p),
                  const SizedBox(height: 18),
                  _buildPoliceAndTowingAssistance(p),
                  const SizedBox(height: 18),
                  _buildSectionLabel(p, 'driver_incident.who_affected'.tr, required: false),
                  const SizedBox(height: 8),
                  _buildAffectedPartiesGrid(p),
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
          onTap: controller.onStep3BackPressed,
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
            '${'driver_incident.step_indicator'.tr} 3 ${'driver_incident.of_4'.tr}',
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
      text: TextSpan(
        text: text,
        style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w700),
        children: required ? [TextSpan(text: ' *', style: TextStyle(color: p.redText))] : const [],
      ),
    );
  }

  // ---------------- Severity Grid (4 Options) ----------------
  Widget _buildSeverityGrid(DriverPalette p) {
    return Obx(
      () => GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.1,
        children: IncidentSeverity.values.map((sev) {
          final isSelected = controller.severity.value == sev;
          Color color;
          switch (sev) {
            case IncidentSeverity.critical:
              color = p.redText;
              break;
            case IncidentSeverity.high:
              color = p.isDark ? const Color(0xFFF97316) : const Color(0xFFEA580C);
              break;
            case IncidentSeverity.medium:
              color = p.amberText;
              break;
            case IncidentSeverity.low:
              color = p.greenText;
              break;
          }

          return GestureDetector(
            onTap: () => controller.setSeverity(sev),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? (p.isDark ? const Color(0xFF1E1E2F) : color.withValues(alpha: 0.1))
                    : p.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? color : p.border,
                  width: isSelected ? 1.5 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.2),
                          blurRadius: 8,
                        ),
                      ]
                    : p.cardShadows,
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          sev.label,
                          style: TextStyle(
                            color: isSelected ? p.textPrimary : p.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          sev.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textSubtle, fontSize: 9.5),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Icon(Icons.check_circle_rounded, color: color, size: 16),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ---------------- Emergency Medical & Casualties Box ----------------
  Widget _buildEmergencyMedicalBox(DriverPalette p) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.isDark
            ? const Color(0xFF7F1D1D).withValues(alpha: 0.15)
            : p.redPillBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.red.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.emergency_rounded, color: p.redText, size: 18),
              const SizedBox(width: 8),
              Text(
                'driver_incident.medical_details'.tr,
                style: TextStyle(color: p.redText, fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Counters Row (Fatalities & Injured)
          Row(
            children: [
              Expanded(
                child: _buildCounterCard(
                  p: p,
                  label: 'driver_incident.fatalities_label'.tr,
                  countRx: controller.deadCasualty,
                  accentColor: p.redText,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildCounterCard(
                  p: p,
                  label: 'driver_incident.injured_label'.tr,
                  countRx: controller.injuredCount,
                  accentColor: p.amberText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Admitted Hospital Name
          Text(
            'driver_incident.admitted_hospital'.tr,
            style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.border),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              controller: controller.hospitalNameCtrl,
              style: TextStyle(color: p.textPrimary, fontSize: 12),
              decoration: InputDecoration(
                hintText: 'driver_incident.admitted_hospital_ph'.tr,
                hintStyle: TextStyle(color: p.textSubtle, fontSize: 11),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Ambulance Assigned Toggle
          Obx(
            () => Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.border),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'driver_incident.ambulance_assigned'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => controller.ambulanceAssigned.value = !controller.ambulanceAssigned.value,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: controller.ambulanceAssigned.value ? const Color(0xFFDC2626) : p.subtleOverlay,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            controller.ambulanceAssigned.value ? 'driver_incident.yes'.tr : 'driver_incident.no'.tr,
                            style: TextStyle(
                              color: controller.ambulanceAssigned.value ? Colors.white : p.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (controller.ambulanceAssigned.value) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller.ambulanceTimingCtrl,
                      style: TextStyle(color: p.textPrimary, fontSize: 11.5),
                      decoration: InputDecoration(
                        hintText: 'driver_incident.ambulance_time_ph'.tr,
                        hintStyle: TextStyle(color: p.textSubtle, fontSize: 11),
                        filled: true,
                        fillColor: p.fieldBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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

  Widget _buildCounterCard({
    required DriverPalette p,
    required String label,
    required RxInt countRx,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  if (countRx.value > 0) countRx.value--;
                },
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: p.subtleOverlay,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.remove, color: p.iconPrimary, size: 16),
                ),
              ),
              Obx(
                () => Text(
                  '${countRx.value}',
                  style: TextStyle(color: accentColor, fontSize: 18, fontWeight: FontWeight.w900),
                ),
              ),
              GestureDetector(
                onTap: () => countRx.value++,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.add, color: accentColor, size: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------- Police & Towing Assistance ----------------
  Widget _buildPoliceAndTowingAssistance(DriverPalette p) {
    return Column(
      children: [
        // Police Notified
        Obx(
          () => Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.border),
              boxShadow: p.cardShadows,
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.local_police_outlined, color: p.blueSoftText, size: 18),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'driver_incident.police_notified_fir'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => controller.policeNotified.value = !controller.policeNotified.value,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: controller.policeNotified.value ? p.blue : p.subtleOverlay,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          controller.policeNotified.value ? 'driver_incident.yes'.tr : 'driver_incident.no'.tr,
                          style: TextStyle(
                            color: controller.policeNotified.value ? Colors.white : p.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (controller.policeNotified.value) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller.policeStationNameCtrl,
                    style: TextStyle(color: p.textPrimary, fontSize: 11.5),
                    decoration: InputDecoration(
                      hintText: 'driver_incident.police_fir_ph'.tr,
                      hintStyle: TextStyle(color: p.textSubtle, fontSize: 11),
                      filled: true,
                      fillColor: p.fieldBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Towing Assistance & Traffic Disruption Row

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Towing Assistance Toggle
            Expanded(
              child: Obx(
                    () => Container(
                  height: 80,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: p.border,
                    ),
                    boxShadow: p.cardShadows,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'driver_incident.towing_assistance'.tr,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'driver_incident.towing_request_hint'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textSubtle,
                                fontSize: 9,
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 5),

                      GestureDetector(
                        onTap: () {
                          controller.towingRequested.value =
                          !controller.towingRequested.value;
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: controller.towingRequested.value
                                ? const Color(0xFFD97706)
                                : p.subtleOverlay,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            controller.towingRequested.value
                                ? 'driver_incident.requested'.tr
                                : 'driver_incident.no'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: controller.towingRequested.value
                                  ? Colors.white
                                  : p.textSecondary,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(width: 10),

            // Traffic Disruption Dropdown
            Expanded(
              child: Obx(
                    () => Container(
                  height: 80,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: p.border,
                    ),
                    boxShadow: p.cardShadows,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'driver_incident.traffic_disruption_lvl'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textSubtle,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          height: 1.1,
                        ),
                      ),

                      const SizedBox(height: 2),

                      DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: controller.trafficDisruptionLevel.value,
                          isExpanded: true,
                          isDense: true,
                          menuMaxHeight: 300,
                          dropdownColor: p.fieldBg,
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: p.textMuted,
                            size: 18,
                          ),
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                          items: controller.trafficDisruptionOptions.map((opt) {
                            return DropdownMenuItem<String>(
                              value: opt,
                              child: Text(
                                _getTrafficDisruptionLabel(opt),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              controller.trafficDisruptionLevel.value = val;
                            }
                          },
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
    );
  }

  String _getTrafficDisruptionLabel(String key) {
    switch (key) {
      case 'minor_delay':
        return 'driver_incident.traffic_minor'.tr;
      case 'lane_blocked':
        return 'driver_incident.traffic_lane_blocked'.tr;
      case 'total_gridlock':
        return 'driver_incident.traffic_gridlock'.tr;
      case 'none':
      default:
        return 'driver_incident.traffic_none'.tr;
    }
  }

  // ---------------- Affected Parties (Chips) ----------------
  Widget _buildAffectedPartiesGrid(DriverPalette p) {
    return Obx(
      () => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: AffectedParty.values.map((party) {
          final isSelected = controller.affectedParties.contains(party);
          return GestureDetector(
            onTap: () => controller.toggleAffectedParty(party),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? p.blue : p.cardBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? p.blue : p.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSelected ? Icons.check : Icons.add,
                    color: isSelected ? Colors.white : p.textSubtle,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    party.label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : p.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ---------------- Footer Buttons ----------------
  Widget _buildFooterButtons(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(top: BorderSide(color: p.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: controller.onStep3BackPressed,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.border),
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'driver_incident.back_btn'.tr,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: controller.onStep3NextPressed,
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 8),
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
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'driver_incident.next_review'.tr,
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
