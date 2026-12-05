import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../../data/constants/api_constants.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../widgets/location_autocomplete_field.dart';
import '../controllers/emergency_incidents_controller.dart';

class ReportIncidentView extends GetView<EmergencyIncidentsController> {
  const ReportIncidentView({super.key});

  String _getCategoryLabel(String cat) {
    switch (cat) {
      case 'ALL':
        return 'all_incidents'.tr;
      case 'Accident':
        return 'incident_accident'.tr;
      case 'Breakdown':
        return 'incident_breakdown'.tr;
      case 'Road Condition':
        return 'incident_road_condition'.tr;
      case 'Traffic Issue':
        return 'incident_traffic_issue'.tr;
      case 'Safety Concern':
        return 'incident_safety_concern'.tr;
      case 'Passenger Issue':
        return 'incident_passenger_issue'.tr;
      case 'Infrastructure':
        return 'incident_infrastructure'.tr;
      case 'Other':
        return 'incident_other'.tr;
      default:
        return cat;
    }
  }

  String _getSeverityLabel(String sev) {
    switch (sev.toLowerCase()) {
      case 'low':
        return 'low'.tr.toUpperCase();
      case 'medium':
        return 'medium'.tr.toUpperCase();
      case 'high':
        return 'high'.tr.toUpperCase();
      case 'critical':
        return 'critical'.tr.toUpperCase();
      default:
        return sev.toUpperCase();
    }
  }

  String _getStatusLabel(String? status) {
    final s = (status ?? 'open').trim().toLowerCase();
    switch (s) {
      case 'open':
        return 'incident_status_open'.tr;
      case 'reported':
        return 'incident_status_reported'.tr;
      case 'contacted':
        return 'incident_status_contacted'.tr;
      case 'investigating':
        return 'incident_status_investigating'.tr;
      case 'recovering':
        return 'incident_status_recovering'.tr;
      case 'resolved':
        return 'incident_status_resolved'.tr;
      case 'closed':
        return 'incident_status_closed'.tr;
      default:
        return s.toUpperCase();
    }
  }

  String _getWeatherLabel(String? w) {
    if (w == null || w.isEmpty) return 'weather_clear'.tr;
    switch (w.toLowerCase()) {
      case 'clear':
        return 'weather_clear'.tr;
      case 'rainy':
      case 'rainy / wet':
        return 'weather_rainy'.tr;
      case 'fog':
      case 'fog / low visibility':
        return 'weather_fog'.tr;
      case 'storm':
      case 'storm / high wind':
        return 'weather_storm'.tr;
      case 'heat':
      case 'extreme heat':
        return 'weather_heat'.tr;
      default:
        return w;
    }
  }

  String _getRoadTypeLabel(String? r) {
    if (r == null || r.isEmpty) return 'road_city_street'.tr;
    switch (r.toLowerCase()) {
      case 'city street':
        return 'road_city_street'.tr;
      case 'highway':
      case 'highway / expressway':
        return 'road_highway'.tr;
      case 'transit corridor':
      case 'transit corridor / bus lane':
        return 'road_transit_corridor'.tr;
      case 'intersection':
      case 'intersection / junction':
        return 'road_intersection'.tr;
      case 'bridge':
      case 'bridge / flyover':
        return 'road_bridge'.tr;
      case 'depot':
      case 'depot / station yard':
        return 'road_depot'.tr;
      default:
        return r;
    }
  }

  String _getAffectedPartyLabel(String party) {
    switch (party.toLowerCase()) {
      case 'passengers':
        return 'party_passengers'.tr;
      case 'driver':
        return 'party_driver'.tr;
      case 'vehicle':
        return 'party_vehicle'.tr;
      case 'infrastructure':
        return 'party_infrastructure'.tr;
      case 'other':
        return 'party_other'.tr;
      default:
        return party;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<EmergencyIncidentsController>()) {
      Get.put(EmergencyIncidentsController());
    }

    if (controller.vehiclesList.isEmpty && !controller.isResourcesLoading.value) {
      controller.loadReportResources();
    }

    return Obx(() {
      final canPopDirectly =
          controller.isSuccessState.value || controller.currentStep.value <= 1;

      return PopScope(
        canPop: canPopDirectly,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) {
            if (controller.isSuccessState.value) {
              controller.resetReportForm();
            }
            return;
          }
          if (controller.currentStep.value > 1) {
            controller.goToPreviousStep();
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: controller.isSuccessState.value
                ? _buildSuccessView(context)
                : Column(
                    children: [
                      _buildTopAppBar(),
                      _buildStepperNavBar(),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (controller.currentStep.value == 1)
                                _buildStep1TypeAndResources(),
                              if (controller.currentStep.value == 2)
                                _buildStep2GpsLocation(),
                              if (controller.currentStep.value == 3)
                                _buildStep3MedicalAndSeverity(),
                              if (controller.currentStep.value == 4)
                                _buildStep4MediaAndSubmit(context),
                              const SizedBox(height: 36),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      );
    });
  }

  // ==========================================
  // TOP BAR & STEPPER HEADER
  // ==========================================

  Widget _buildTopAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          CustomBackButton(
            onTap: () {
              if (controller.currentStep.value > 1) {
                controller.goToPreviousStep();
              } else {
                controller.resetReportForm();
                Get.back();
              }
            },
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'report_emergency_incident'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'view_incidents_log'.tr,
            child: InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: const Icon(
                  Icons.list_alt_rounded,
                  size: 16,
                  color: Color(0xFFF87171),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Obx(() {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.gradientBlue.withValues(alpha: 0.2),
                    AppTheme.gradientPink.withValues(alpha: 0.2),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.gradientPink.withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                'step_num_of_total'.trParams({
                  'step': controller.currentStep.value.toString(),
                }),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStepperNavBar() {
    final steps = [
      {'step': 1, 'title': 'step1_nav_title'.tr, 'desc': 'step1_nav_desc'.tr},
      {'step': 2, 'title': 'step2_nav_title'.tr, 'desc': 'step2_nav_desc'.tr},
      {'step': 3, 'title': 'step3_nav_title'.tr, 'desc': 'step3_nav_desc'.tr},
      {'step': 4, 'title': 'step4_nav_title'.tr, 'desc': 'step4_nav_desc'.tr},
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Obx(() {
        final activeStep = controller.currentStep.value;

        return Row(
          children: steps.map((s) {
            final sNum = s['step'] as int;
            final isCurrent = activeStep == sNum;
            final isCompleted = activeStep > sNum;

            Color bgColor = Colors.transparent;
            Color borderColor = AppColors.inputBorder;
            Color textColor = Colors.white60;

            if (isCompleted) {
              bgColor = const Color(0xFF10B981).withValues(alpha: 0.12);
              borderColor = const Color(0xFF10B981).withValues(alpha: 0.4);
              textColor = const Color(0xFF34D399);
            } else if (isCurrent) {
              borderColor = AppTheme.gradientPink.withValues(alpha: 0.7);
              textColor = Colors.white;
            }

            return Expanded(
              child: GestureDetector(
                onTap: () => controller.goToStep(sNum),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isCurrent ? null : bgColor,
                    gradient: isCurrent
                        ? LinearGradient(
                            colors: [
                              AppTheme.gradientBlue.withValues(alpha: 0.22),
                              AppTheme.gradientPink.withValues(alpha: 0.22),
                            ],
                          )
                        : null,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: borderColor,
                      width: isCurrent ? 1.4 : 1.0,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? null
                              : isCompleted
                                  ? const Color(0xFF10B981)
                                  : Colors.white12,
                          gradient: isCurrent ? AppTheme.primaryGradient : null,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: isCompleted
                              ? const Icon(
                                  Icons.check,
                                  size: 13,
                                  color: Colors.white,
                                )
                              : Text(
                                  '$sNum',
                                  style: TextStyle(
                                    color: isCurrent
                                        ? Colors.white
                                        : Colors.white60,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s['title'] as String,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 9.5,
                          fontWeight:
                              isCurrent ? FontWeight.bold : FontWeight.w500,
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

  // ==========================================
  // STEP 1: TYPE & TARGET RESOURCES
  // ==========================================

  Widget _buildStep1TypeAndResources() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'step1_header_title'.tr,
          subtitle: 'step1_header_sub'.tr,
        ),
        const SizedBox(height: 14),

        // Vehicle & Driver Box
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Involved Vehicle (Bus)
              Text(
                'involved_vehicle_bus'.tr,
                style: TextStyle(
                  color: Colors.grey.shade300,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Obx(() {
                if (controller.isResourcesLoading.value) {
                  return LinearProgressIndicator(
                    color: AppTheme.gradientPink,
                    backgroundColor: AppColors.inputBg,
                  );
                }

                final rawVehId = controller.reportVehicleId.value ?? '';
                final vehExists = rawVehId.isNotEmpty &&
                    controller.vehiclesList.any((v) => v.id == rawVehId);
                final effectiveVehValue = vehExists ? rawVehId : '';

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.inputBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: effectiveVehValue,
                      dropdownColor: const Color(0xFF1E293B),
                      hint: Text(
                        'unassigned_general_incident'.tr,
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      isExpanded: true,
                      style: const TextStyle(color: Colors.white, fontSize: 12.5),
                      items: [
                        DropdownMenuItem<String>(
                          value: '',
                          child: Text(
                            'unassigned_general_incident'.tr,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        ...controller.vehiclesList.map((v) {
                          final drv = controller.getAssignedDriverForVehicle(v);
                          final drvText = drv != null
                              ? ' (${'driver_with_name'.trParams({'name': drv.name})})'
                              : ' (${'no_assigned_driver_paren'.tr})';
                          final vehicleModelLabel =
                              '${v.make} ${v.model}'.trim().isNotEmpty
                                  ? '${v.make} ${v.model}'.trim()
                                  : (v.vehicleType.isNotEmpty
                                      ? v.vehicleType
                                      : 'incident_bus_unit'.tr);
                          return DropdownMenuItem<String>(
                            value: v.id,
                            child: Text(
                              '${v.registrationNumber} — $vehicleModelLabel$drvText',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          );
                        }),
                      ],
                      onChanged: (val) {
                        controller.onReportVehicleChanged(
                          val == null || val.isEmpty ? null : val,
                        );
                      },
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),

              // Assigned Driver (Disabled & scoped until vehicle selected, matching Admin Panel)
              Text(
                'assigned_driver'.tr,
                style: TextStyle(
                  color: Colors.grey.shade300,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Obx(() {
                final selectedVeh = controller.selectedVehicle;
                final hasVehicle = selectedVeh != null;
                final assigned = controller.assignedDriverForSelectedVeh;
                final scoped = controller.scopedDriversForSelectedVeh;
                final others = controller.otherScopedDriversForSelectedVeh;

                final items = <DropdownMenuItem<String>>[
                  DropdownMenuItem<String>(
                    value: '',
                    child: Text(
                      hasVehicle
                          ? 'unassigned_outside_driver'.tr
                          : 'select_vehicle_first'.tr,
                      style: TextStyle(
                        fontSize: 12,
                        color: hasVehicle ? Colors.white : Colors.grey.shade400,
                      ),
                    ),
                  ),
                ];

                if (hasVehicle) {
                  if (assigned != null) {
                    items.add(
                      DropdownMenuItem<String>(
                        value: '__hdr_assigned',
                        enabled: false,
                        child: Text(
                          '⭐ ${'assigned_driver_for_bus'.tr} ${selectedVeh.registrationNumber}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.gradientPink,
                          ),
                        ),
                      ),
                    );
                    items.add(
                      DropdownMenuItem<String>(
                        value: assigned.id,
                        child: Text(
                          '⭐ ${assigned.name}${assigned.empId.isNotEmpty ? " (${assigned.empId})" : ""} [${'auto_linked_prefix'.tr.replaceAll(':', '').trim()}]',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }

                  if (scoped.isEmpty && assigned == null) {
                    items.add(
                      DropdownMenuItem<String>(
                        value: '__empty_scoped',
                        enabled: false,
                        child: Text(
                          'no_verified_drivers_for_vehicle'.tr,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.amber.shade300,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    );
                  }

                  if (others.isNotEmpty) {
                    items.add(
                      DropdownMenuItem<String>(
                        value: '__hdr_others',
                        enabled: false,
                        child: Text(
                          assigned != null
                              ? 'other_drivers_in_fleet'.tr
                              : 'drivers_in_vehicle_fleet'.tr,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ),
                    );
                    for (final d in others) {
                      final busTag = d.assignedVehicleReg != null &&
                              d.assignedVehicleReg!.isNotEmpty
                          ? ' (${'incident_bus_unit'.tr}: ${d.assignedVehicleReg})'
                          : '';
                      items.add(
                        DropdownMenuItem<String>(
                          value: d.id,
                          child: Text(
                            '${d.name}${d.empId.isNotEmpty ? " (${d.empId})" : ""}$busTag',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      );
                    }
                  }
                }

                final rawDrvId = controller.reportDriverId.value ?? '';
                final drvValid = hasVehicle &&
                    rawDrvId.isNotEmpty &&
                    items.any((i) => i.enabled && i.value == rawDrvId);
                final effectiveDrvValue = drvValid ? rawDrvId : '';

                return Opacity(
                  opacity: hasVehicle ? 1.0 : 0.55,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.inputBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: effectiveDrvValue,
                        dropdownColor: const Color(0xFF1E293B),
                        isExpanded: true,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                        ),
                        items: items,
                        onChanged: hasVehicle
                            ? (val) {
                                if (val == null || val.startsWith('__')) return;
                                controller.onReportDriverChanged(
                                  val.isEmpty ? null : val,
                                );
                              }
                            : null,
                      ),
                    ),
                  ),
                );
              }),

              // Auto-linked Confirmation Card
              Obx(() {
                final v = controller.selectedVehicle;
                if (v == null) return const SizedBox.shrink();

                final assigned = controller.assignedDriverForSelectedVeh;
                final isReliefOverridden = assigned != null &&
                    controller.reportDriverId.value != null &&
                    controller.reportDriverId.value!.isNotEmpty &&
                    controller.reportDriverId.value != assigned.id;

                if (assigned != null) {
                  return Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.gradientBlue.withValues(alpha: 0.14),
                          AppTheme.gradientPink.withValues(alpha: 0.14),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppTheme.gradientPink.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 12,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    height: 1.4,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'auto_linked_prefix'.tr,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'bus_regularly_operated_by'.trParams({
                                        'bus': v.registrationNumber,
                                        'driver':
                                            '${assigned.name}${assigned.empId.isNotEmpty ? " (${assigned.empId})" : ""}',
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (isReliefOverridden)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B)
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFF59E0B)
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              'relief_driver_overridden'.tr,
                              style: const TextStyle(
                                color: Color(0xFFFBBF24),
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                } else {
                  return Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: Color(0xFFFBBF24),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                height: 1.4,
                              ),
                              children: [
                                TextSpan(
                                  text: 'no_primary_driver_prefix'.tr,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFFDE68A),
                                  ),
                                ),
                                TextSpan(
                                  text: 'no_primary_driver_desc'.trParams({
                                    'bus': v.registrationNumber,
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Incident Category Grid (8 Categories)
        Text(
          'incident_category_req'.tr,
          style: TextStyle(
            color: Colors.grey.shade300,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        _buildCategoryGrid(),
        const SizedBox(height: 16),

        // Description (Required)
        Text(
          '${'incident_description'.tr} *',
          style: TextStyle(
            color: Colors.grey.shade300,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller.reportDescriptionCtrl,
          maxLines: 3,
          style: const TextStyle(color: Colors.white, fontSize: 12.5),
          decoration: InputDecoration(
            hintText: 'describe_incident_blockages_hint'.tr,
            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 11.5),
            filled: true,
            fillColor: AppColors.inputBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.inputBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.inputBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppTheme.gradientPink,
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(height: 16),

        // Affected Entities / Parties (Multi-select chips)
        Text(
          'affected_entities_parties'.tr,
          style: TextStyle(
            color: Colors.grey.shade300,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: controller.affectedOptions.map((opt) {
              final isSelected = controller.affectedParties.contains(opt);
              return GestureDetector(
                onTap: () => controller.toggleAffectedParty(opt),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : AppColors.inputBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.gradientPink.withValues(alpha: 0.7)
                          : AppColors.inputBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isSelected ? '✓ ' : '+ ',
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey.shade400,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _getAffectedPartyLabel(opt),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey.shade300,
                          fontSize: 11.5,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        }),
        const SizedBox(height: 24),

        // Continue Button
        Align(
          alignment: Alignment.centerRight,
          child: _buildGradientButton(
            onPressed: () => controller.goToNextStep(),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            child: Text(
              'continue_to_gps_location'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryGrid() {
    final categories = [
      {
        'id': 'Accident',
        'label': 'incident_accident'.tr,
        'desc': 'cat_accident_desc'.tr,
        'icon': Icons.car_crash_rounded,
        'color': const Color(0xFFEF4444),
      },
      {
        'id': 'Breakdown',
        'label': 'incident_breakdown'.tr,
        'desc': 'cat_breakdown_desc'.tr,
        'icon': Icons.build_circle_rounded,
        'color': const Color(0xFFF59E0B),
      },
      {
        'id': 'Road Condition',
        'label': 'incident_road_condition'.tr,
        'desc': 'cat_road_condition_desc'.tr,
        'icon': Icons.alt_route_rounded,
        'color': AppTheme.gradientBlue,
      },
      {
        'id': 'Traffic Issue',
        'label': 'incident_traffic_issue'.tr,
        'desc': 'cat_traffic_issue_desc'.tr,
        'icon': Icons.traffic_rounded,
        'color': const Color(0xFFA855F7),
      },
      {
        'id': 'Passenger Issue',
        'label': 'incident_passenger_issue'.tr,
        'desc': 'cat_passenger_issue_desc'.tr,
        'icon': Icons.personal_injury_rounded,
        'color': const Color(0xFF6366F1),
      },
      {
        'id': 'Infrastructure',
        'label': 'incident_infrastructure'.tr,
        'desc': 'cat_infrastructure_desc'.tr,
        'icon': Icons.domain_rounded,
        'color': const Color(0xFF14B8A6),
      },
      {
        'id': 'Safety Concern',
        'label': 'incident_safety_concern'.tr,
        'desc': 'cat_safety_concern_desc'.tr,
        'icon': Icons.shield_rounded,
        'color': const Color(0xFFF43F5E),
      },
      {
        'id': 'Other',
        'label': 'incident_other'.tr,
        'desc': 'cat_other_desc'.tr,
        'icon': Icons.description_rounded,
        'color': const Color(0xFF94A3B8),
      },
    ];

    return Obx(() {
      final selected = controller.reportIncidentType.value;

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 2.3,
        ),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final c = categories[index];
          final cId = c['id'] as String;
          final isSelected = selected == cId;
          final color = c['color'] as Color;

          return GestureDetector(
            onTap: () => controller.reportIncidentType.value = cId,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? null : AppColors.cardBg,
                gradient: isSelected
                    ? LinearGradient(
                        colors: [
                          AppTheme.gradientBlue.withValues(alpha: 0.18),
                          AppTheme.gradientPink.withValues(alpha: 0.18),
                        ],
                      )
                    : null,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.gradientPink.withValues(alpha: 0.8)
                      : AppColors.cardBorder,
                  width: isSelected ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isSelected ? null : AppColors.inputBg,
                      gradient: isSelected ? AppTheme.primaryGradient : null,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      c['icon'] as IconData,
                      size: 18,
                      color: isSelected ? Colors.white : color,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c['label'] as String,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.grey.shade200,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          c['desc'] as String,
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 9.5,
                          ),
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
        },
      );
    });
  }

  // ==========================================
  // STEP 2: GPS LOCATION & MAP PIN
  // ==========================================

  Widget _buildStep2GpsLocation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'step2_header_title'.tr,
          subtitle: 'step2_header_sub'.tr,
        ),
        const SizedBox(height: 10),
        Obx(() {
          return ElevatedButton.icon(
            onPressed: controller.isDetectingGps.value
                ? null
                : () => controller.detectCurrentGps(),
            icon: controller.isDetectingGps.value
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(
                    Icons.my_location_rounded,
                    size: 15,
                    color: Colors.white,
                  ),
            label: Text(
              controller.isDetectingGps.value
                  ? 'detecting_gps'.tr
                  : 'auto_detect_gps'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF059669),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }),
        const SizedBox(height: 14),

        // Google Places Autocomplete Search Box
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: LocationAutocompleteField(
            label: 'search_scene_location_label'.tr,
            hint: 'search_scene_location_hint'.tr,
            controller: controller.reportLocationCtrl,
            addressController: controller.reportAddressCtrl,
            cityController: controller.reportCityCtrl,
            stateController: controller.reportStateCtrl,
            pincodeController: controller.reportPincodeCtrl,
            latController: controller.reportLatitudeCtrl,
            lngController: controller.reportLongitudeCtrl,
            accentColor: AppTheme.gradientPink,
            showCoordsToggle: false,
            editCoordsLabel: 'edit_coords'.tr,
            hideCoordsLabel: 'hide_coords'.tr,
            latitudeLabel: 'latitude_label'.tr,
            longitudeLabel: 'longitude_label'.tr,
            onPlaceSelected: controller.onReportPlaceSelected,
          ),
        ),
        const SizedBox(height: 14),

        // Interactive GPS Map Box (with Map / Satellite switcher)
        _buildInteractiveMapBox(),
        const SizedBox(height: 14),

        // Structured Address & Coordinates Container (Admin DriverAddressPicker parity)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Street Address
              Text(
                '${'street_address_label'.tr} *',
                style: TextStyle(
                  color: Colors.grey.shade300,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: controller.reportAddressCtrl,
                onChanged: (val) {
                  if (val.trim().isNotEmpty &&
                      controller.reportLocationCtrl.text.trim().isEmpty) {
                    controller.reportLocationCtrl.text = val;
                  }
                },
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'street_address_scene_hint'.tr,
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                  ),
                  filled: true,
                  fillColor: AppColors.inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.inputBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppTheme.gradientPink),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // City & State
              Row(
                children: [
                  Expanded(
                    child: _buildMiniTextField(
                      label: '${'city_label'.tr} *',
                      hint: 'e_g_city'.tr,
                      ctrl: controller.reportCityCtrl,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMiniTextField(
                      label: '${'state_label'.tr} *',
                      hint: 'e_g_state'.tr,
                      ctrl: controller.reportStateCtrl,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Pincode & Country
              Row(
                children: [
                  Expanded(
                    child: _buildMiniTextField(
                      label: '${'lbl_pincode'.tr} *',
                      hint: 'e_g_pincode'.tr,
                      ctrl: controller.reportPincodeCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 10,
                      monospace: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMiniTextField(
                      label: 'country_label'.tr,
                      hint: 'country_india'.tr,
                      ctrl: controller.reportCountryCtrl,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Prominent Landmark
              _buildMiniTextField(
                label: 'prominent_landmark'.tr,
                hint: 'prominent_landmark_hint'.tr,
                ctrl: controller.reportLandmarkCtrl,
              ),
              const SizedBox(height: 12),

              // Latitude & Longitude
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'latitude_label'.tr,
                          style: TextStyle(
                            color: Colors.grey.shade300,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: controller.reportLatitudeCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          onChanged: (val) {
                            final lat = double.tryParse(val.trim());
                            if (lat != null) {
                              controller.reportLatitude.value = lat;
                              final lng =
                                  controller.reportLongitude.value ?? 78.9629;
                              controller.moveMapTo(lat, lng);
                            }
                          },
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontFamily: 'monospace',
                          ),
                          decoration: InputDecoration(
                            hintText: 'e_g_lat'.tr,
                            hintStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 11,
                            ),
                            filled: true,
                            fillColor: AppColors.inputBg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.inputBorder,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppTheme.gradientPink,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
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
                          'longitude_label'.tr,
                          style: TextStyle(
                            color: Colors.grey.shade300,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: controller.reportLongitudeCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          onChanged: (val) {
                            final lng = double.tryParse(val.trim());
                            if (lng != null) {
                              controller.reportLongitude.value = lng;
                              final lat =
                                  controller.reportLatitude.value ?? 20.5937;
                              controller.moveMapTo(lat, lng);
                            }
                          },
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontFamily: 'monospace',
                          ),
                          decoration: InputDecoration(
                            hintText: 'e_g_lng'.tr,
                            hintStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 11,
                            ),
                            filled: true,
                            fillColor: AppColors.inputBg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.inputBorder,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppTheme.gradientPink,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Weather & Road Type
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'weather_condition_label'.tr,
                          style: TextStyle(
                            color: Colors.grey.shade300,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Obx(() {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: AppColors.inputBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.inputBorder),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value:
                                    controller.reportWeatherConditions.value,
                                dropdownColor: const Color(0xFF1E293B),
                                isExpanded: true,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                ),
                                items: controller.weatherOptions.map((w) {
                                  return DropdownMenuItem<String>(
                                    value: w,
                                    child: Text(
                                      _getWeatherLabel(w),
                                      style: const TextStyle(fontSize: 11.5),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    controller.reportWeatherConditions.value =
                                        val;
                                  }
                                },
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'road_type_label'.tr,
                          style: TextStyle(
                            color: Colors.grey.shade300,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Obx(() {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: AppColors.inputBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.inputBorder),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: controller.reportRoadType.value,
                                dropdownColor: const Color(0xFF1E293B),
                                isExpanded: true,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                ),
                                items: controller.roadTypeOptions.map((r) {
                                  return DropdownMenuItem<String>(
                                    value: r,
                                    child: Text(
                                      _getRoadTypeLabel(r),
                                      style: const TextStyle(fontSize: 11.5),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    controller.reportRoadType.value = val;
                                  }
                                },
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Navigation Buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => controller.goToPreviousStep(),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.cardBorder),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  '← ${'back'.tr}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildGradientButton(
                onPressed: () => controller.goToNextStep(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                child: Text(
                  'continue_to_medical_severity'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMiniTextField({
    required String label,
    required String hint,
    required TextEditingController ctrl,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    bool monospace = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade300,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          maxLength: maxLength,
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontFamily: monospace ? 'monospace' : null,
          ),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 11),
            filled: true,
            fillColor: AppColors.inputBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.inputBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppTheme.gradientPink),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // STEP 2: INTERACTIVE GPS MAP COMPONENT
  // ==========================================

  Widget _buildInteractiveMapBox() {
    return Obx(() {
      final hasCoords = controller.reportLatitude.value != null &&
          controller.reportLongitude.value != null;
      final lat = controller.reportLatitude.value ?? 20.5937;
      final lng = controller.reportLongitude.value ?? 78.9629;
      final isSatellite = controller.reportMapStyle.value == 'satellite';

      return Container(
        height: 250,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            FlutterMap(
              mapController: controller.mapController,
              options: MapOptions(
                initialCenter: LatLng(lat, lng),
                initialZoom: hasCoords ? 14.5 : 5.0,
                minZoom: 3.0,
                maxZoom: 18.0,
                onTap: (tapPosition, point) {
                  controller.setLocationFromCoordinates(
                    point.latitude,
                    point.longitude,
                  );
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: isSatellite
                      ? 'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}'
                      : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.vmovexa.app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(lat, lng),
                      width: 52,
                      height: 52,
                      child: GestureDetector(
                        onTap: () => controller.moveMapTo(lat, lng),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFEF4444)
                                    .withValues(alpha: 0.25),
                              ),
                            ),
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Top-Left Badge: Coordinates / Hint
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      hasCoords
                          ? Icons.location_on_rounded
                          : Icons.touch_app_rounded,
                      color: hasCoords
                          ? const Color(0xFFEF4444)
                          : AppTheme.gradientPink,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      hasCoords
                          ? 'lat_lng_short'.trParams({
                              'lat': lat.toStringAsFixed(5),
                              'lng': lng.toStringAsFixed(5),
                            })
                          : 'tap_map_to_set_location'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom-Left: Map / Satellite Toggle (Admin DriverAddressPicker parity)
            Positioned(
              bottom: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildMapStyleChip(
                      label: 'map_view_label'.tr,
                      selected: !isSatellite,
                      onTap: () => controller.reportMapStyle.value = 'roadmap',
                    ),
                    const SizedBox(width: 4),
                    _buildMapStyleChip(
                      label: 'satellite_view_label'.tr,
                      selected: isSatellite,
                      onTap: () =>
                          controller.reportMapStyle.value = 'satellite',
                    ),
                  ],
                ),
              ),
            ),

            // Top-Right Controls: Recenter, Zoom In, Zoom Out
            Positioned(
              top: 10,
              right: 10,
              child: Column(
                children: [
                  _buildMapControlButton(
                    icon: Icons.my_location_rounded,
                    tooltip: 'recenter_to_pin'.tr,
                    onTap: () => controller.recenterMapToPin(),
                  ),
                  const SizedBox(height: 6),
                  _buildMapControlButton(
                    icon: Icons.add_rounded,
                    tooltip: 'zoom_in'.tr,
                    onTap: () => controller.zoomInMap(),
                  ),
                  const SizedBox(height: 6),
                  _buildMapControlButton(
                    icon: Icons.remove_rounded,
                    tooltip: 'zoom_out'.tr,
                    onTap: () => controller.zoomOutMap(),
                  ),
                ],
              ),
            ),

            // Reverse Geocoding Status
            if (controller.isReverseGeocoding.value)
              Positioned(
                top: 48,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.gradientPink.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.gradientPink,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'fetching_address'.tr,
                        style: TextStyle(
                          color: Colors.grey.shade300,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Bottom-Right Hint
            if (!controller.isReverseGeocoding.value)
              Positioned(
                bottom: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.touch_app_outlined,
                        color: Colors.white70,
                        size: 11,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'tap_map_to_set_pin'.tr,
                        style: TextStyle(
                          color: Colors.grey.shade300,
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildMapStyleChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          gradient: selected ? AppTheme.primaryGradient : null,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white70,
            fontSize: 10.5,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildMapControlButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A).withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 4,
              ),
            ],
          ),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
      ),
    );
  }

  // ==========================================
  // STEP 3: MEDICAL, CASUALTIES & SEVERITY
  // ==========================================

  Widget _buildStep3MedicalAndSeverity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'step3_header_title'.tr,
          subtitle: 'step3_header_sub'.tr,
        ),
        const SizedBox(height: 14),

        // Severity Selector (4 Cards)
        Text(
          'emergency_severity_level'.tr,
          style: TextStyle(
            color: Colors.grey.shade300,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        _buildSeverityGrid(),
        const SizedBox(height: 16),

        // Casualties Block (Red Tinted Card)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFEF4444).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFEF4444).withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'fatalities_dead_casualties'.tr,
                          style: const TextStyle(
                            color: Color(0xFFFCA5A5),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Obx(() {
                          return Row(
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.remove_circle_outline,
                                  color: Colors.grey,
                                  size: 22,
                                ),
                                onPressed: () {
                                  if (controller.reportCasualtyCount.value > 0) {
                                    controller.reportCasualtyCount.value--;
                                  }
                                },
                              ),
                              Text(
                                controller.reportCasualtyCount.value.toString(),
                                style: const TextStyle(
                                  color: Color(0xFFEF4444),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  color: Color(0xFFEF4444),
                                  size: 22,
                                ),
                                onPressed: () =>
                                    controller.reportCasualtyCount.value++,
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'injured_persons_count'.tr,
                          style: const TextStyle(
                            color: Color(0xFFFCD34D),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Obx(() {
                          return Row(
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.remove_circle_outline,
                                  color: Colors.grey,
                                  size: 22,
                                ),
                                onPressed: () {
                                  if (controller.reportInjuredCount.value > 0) {
                                    controller.reportInjuredCount.value--;
                                  }
                                },
                              ),
                              Text(
                                controller.reportInjuredCount.value.toString(),
                                style: const TextStyle(
                                  color: Color(0xFFF59E0B),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  color: Color(0xFFF59E0B),
                                  size: 22,
                                ),
                                onPressed: () =>
                                    controller.reportInjuredCount.value++,
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Admitted Hospital Name
              Text(
                'admitted_hospital_name'.tr,
                style: TextStyle(
                  color: Colors.grey.shade300,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: controller.reportHospitalCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'hospital'.tr,
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                  ),
                  filled: true,
                  fillColor: AppColors.inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.inputBorder),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Emergency Assistance Dispatch Checklist
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'emergency_dispatch_checklist'.tr,
                style: TextStyle(
                  color: Colors.grey.shade300,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              // Ambulance
              Obx(() {
                return Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'ambulance_dispatched_label'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      activeThumbColor: const Color(0xFFEF4444),
                      value: controller.reportAmbulanceAssigned.value,
                      onChanged: (val) =>
                          controller.reportAmbulanceAssigned.value = val,
                    ),
                    if (controller.reportAmbulanceAssigned.value)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TextField(
                          controller: controller.reportAmbulanceTimingCtrl,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                          decoration: InputDecoration(
                            hintText: 'ambulance_timing_hint'.tr,
                            hintStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 11,
                            ),
                            filled: true,
                            fillColor: AppColors.inputBg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.inputBorder,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),

              // Police
              Obx(() {
                return Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'police_notified_label'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      activeThumbColor: AppTheme.gradientPink,
                      value: controller.reportPoliceNotified.value,
                      onChanged: (val) =>
                          controller.reportPoliceNotified.value = val,
                    ),
                    if (controller.reportPoliceNotified.value)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TextField(
                          controller: controller.reportPoliceStationCtrl,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                          decoration: InputDecoration(
                            hintText: 'police_station_hint'.tr,
                            hintStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 11,
                            ),
                            filled: true,
                            fillColor: AppColors.inputBg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.inputBorder,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),

              // Towing
              Obx(() {
                return SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'towing_crane_requested_label'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'towing_crane_sub'.tr,
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 10),
                  ),
                  activeThumbColor: const Color(0xFF10B981),
                  value: controller.reportTowingRequested.value,
                  onChanged: (val) =>
                      controller.reportTowingRequested.value = val,
                );
              }),
              // const SizedBox(height: 8),
              //
              // // Traffic Disruption Level Dropdown
              // Text(
              //   'traffic_disruption_level'.tr,
              //   style: TextStyle(
              //     color: Colors.grey.shade300,
              //     fontSize: 12,
              //     fontWeight: FontWeight.w600,
              //   ),
              // ),
              // const SizedBox(height: 6),
              // Obx(() {
              //   return Container(
              //     padding: const EdgeInsets.symmetric(horizontal: 12),
              //     decoration: BoxDecoration(
              //       color: AppColors.inputBg,
              //       borderRadius: BorderRadius.circular(10),
              //       border: Border.all(color: AppColors.inputBorder),
              //     ),
              //     child: DropdownButtonHideUnderline(
              //       child: DropdownButton<String>(
              //         value: controller.reportTrafficDisruption.value,
              //         dropdownColor: const Color(0xFF1E293B),
              //         isExpanded: true,
              //         style: const TextStyle(color: Colors.white, fontSize: 12),
              //         items: [
              //           DropdownMenuItem(
              //             value: 'none',
              //             child: Text(
              //               'traffic_normal'.tr,
              //               style: const TextStyle(fontSize: 12),
              //             ),
              //           ),
              //           DropdownMenuItem(
              //             value: 'minor_delay',
              //             child: Text(
              //               'traffic_minor_delay'.tr,
              //               style: const TextStyle(fontSize: 12),
              //             ),
              //           ),
              //           DropdownMenuItem(
              //             value: 'lane_blocked',
              //             child: Text(
              //               'traffic_lane_blocked'.tr,
              //               style: const TextStyle(fontSize: 12),
              //             ),
              //           ),
              //           DropdownMenuItem(
              //             value: 'total_gridlock',
              //             child: Text(
              //               'traffic_total_gridlock'.tr,
              //               style: const TextStyle(fontSize: 12),
              //             ),
              //           ),
              //         ],
              //         onChanged: (val) {
              //           if (val != null) {
              //             controller.reportTrafficDisruption.value = val;
              //           }
              //         },
              //       ),
              //     ),
              //   );
              // }),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Navigation Buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => controller.goToPreviousStep(),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.cardBorder),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  '← ${'back'.tr}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildGradientButton(
                onPressed: () => controller.goToNextStep(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                child: Text(
                  'continue_to_media_submit'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSeverityGrid() {
    final severities = [
      {
        'id': 'low',
        'label': _getSeverityLabel('low'),
        'desc': 'sev_low_desc'.tr,
        'color': const Color(0xFF10B981),
      },
      {
        'id': 'medium',
        'label': _getSeverityLabel('medium'),
        'desc': 'sev_medium_desc'.tr,
        'color': const Color(0xFFF59E0B),
      },
      {
        'id': 'high',
        'label': _getSeverityLabel('high'),
        'desc': 'sev_high_desc'.tr,
        'color': const Color(0xFFF97316),
      },
      {
        'id': 'critical',
        'label': _getSeverityLabel('critical'),
        'desc': 'sev_critical_desc'.tr,
        'color': const Color(0xFFEF4444),
      },
    ];

    return Obx(() {
      final selected = controller.reportSeverity.value.toLowerCase();

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 2.3,
        ),
        itemCount: severities.length,
        itemBuilder: (context, index) {
          final s = severities[index];
          final sId = s['id'] as String;
          final isSelected = selected == sId;
          final color = s['color'] as Color;

          return GestureDetector(
            onTap: () => controller.reportSeverity.value = sId,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color:
                    isSelected ? color.withValues(alpha: 0.15) : AppColors.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? color : AppColors.cardBorder,
                  width: isSelected ? 1.6 : 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s['label'] as String,
                        style: TextStyle(
                          color:
                              isSelected ? Colors.white : Colors.grey.shade300,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s['desc'] as String,
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 9.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  // ==========================================
  // STEP 4: MEDIA EVIDENCE, CONTACT & SUBMIT
  // ==========================================

  Widget _buildStep4MediaAndSubmit(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'step4_header_title'.tr,
          subtitle: 'step4_header_sub'.tr,
        ),
        const SizedBox(height: 14),

        // Photo Evidence Section
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(() {
                    return Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: const Icon(
                            Icons.photo_camera_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'photo_evidence_count'.trParams({
                            'count': controller.reportPhotos.length.toString(),
                          }),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    );
                  }),
                  Obx(() {
                    return _buildGradientButton(
                      onPressed: controller.isUploadingPhoto.value
                          ? null
                          : () => controller.pickPhoto(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      borderRadius: 8,
                      child: Text(
                        controller.isUploadingPhoto.value
                            ? 'uploading_photo'.tr
                            : 'add_photo_plus'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 10),

              Obx(() {
                if (controller.isUploadingPhoto.value) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.gradientPink,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                }

                if (controller.reportPhotos.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: AppColors.inputBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.inputBorder,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'no_scene_photos_uploaded'.tr,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: controller.reportPhotos.length,
                  itemBuilder: (ctx, idx) {
                    final photoUrl = controller.reportPhotos[idx];
                    final resolved = ApiConstants.resolveFileUrl(photoUrl);
                    final isNetwork = resolved.startsWith('http://') ||
                        resolved.startsWith('https://');

                    return Stack(
                      children: [
                        GestureDetector(
                          onTap: () => _showPhotoPreviewDialog(
                            context,
                            photoUrl,
                            idx,
                            controller.reportPhotos.length,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: double.infinity,
                              height: double.infinity,
                              color: Colors.black26,
                              child: isNetwork
                                  ? Image.network(
                                      resolved,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => const Icon(
                                        Icons.broken_image,
                                        color: Colors.grey,
                                      ),
                                    )
                                  : Image.file(
                                      File(photoUrl),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => const Icon(
                                        Icons.broken_image,
                                        color: Colors.grey,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 4,
                          top: 4,
                          child: GestureDetector(
                            onTap: () => controller.removePhoto(idx),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: Color(0xFFEF4444),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Video Evidence Section
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(() {
                    return Row(
                      children: [
                        const Icon(
                          Icons.videocam_rounded,
                          color: Color(0xFFA855F7),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'video_recordings_count'.trParams({
                            'count': controller.reportVideos.length.toString(),
                          }),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    );
                  }),
                  Obx(() {
                    return ElevatedButton(
                      onPressed: controller.isUploadingVideo.value
                          ? null
                          : () => controller.pickVideo(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFA855F7),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        controller.isUploadingVideo.value
                            ? 'uploading_photo'.tr
                            : 'add_video'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 10),

              Obx(() {
                if (controller.isUploadingVideo.value) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFA855F7),
                        strokeWidth: 2,
                      ),
                    ),
                  );
                }

                if (controller.reportVideos.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: AppColors.inputBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: Center(
                      child: Text(
                        'no_videos_attached'.tr,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 2.2,
                  ),
                  itemCount: controller.reportVideos.length,
                  itemBuilder: (ctx, idx) {
                    final videoUrl = controller.reportVideos[idx];

                    return Stack(
                      children: [
                        GestureDetector(
                          onTap: () => _showVideoPreviewDialog(
                            context,
                            videoUrl,
                            idx,
                            controller.reportVideos.length,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFA855F7)
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: Color(0xFFA855F7),
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'video_item_title'.trParams({
                                          'num': (idx + 1).toString(),
                                        }),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'tap_to_view'.tr,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.grey.shade400,
                                          fontSize: 9.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          right: 4,
                          top: 4,
                          child: GestureDetector(
                            onTap: () => controller.removeVideo(idx),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: Color(0xFFEF4444),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Immediate Action & Contact Phone
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'immediate_action_taken_scene'.tr,
                style: TextStyle(
                  color: Colors.grey.shade300,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: controller.reportImmediateActionCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'immediate_action_evacuated_hint'.tr,
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                  ),
                  filled: true,
                  fillColor: AppColors.inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.inputBorder),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Text(
                'on_scene_contact_phone'.tr,
                style: TextStyle(
                  color: Colors.grey.shade300,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: controller.reportContactPhoneCtrl,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'contact_phone_hint'.tr,
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                  ),
                  filled: true,
                  fillColor: AppColors.inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.inputBorder),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Dispatch Broadcast Summary Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.gradientBlue.withValues(alpha: 0.14),
                AppTheme.gradientPink.withValues(alpha: 0.14),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppTheme.gradientPink.withValues(alpha: 0.4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'dispatch_broadcast_summary'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Obx(() {
                final loc = controller.reportLocationCtrl.text.trim().isNotEmpty
                    ? controller.reportLocationCtrl.text.trim()
                    : (controller.reportAddressCtrl.text.trim().isNotEmpty
                        ? controller.reportAddressCtrl.text.trim()
                        : (controller.reportLandmarkCtrl.text.trim().isNotEmpty
                            ? controller.reportLandmarkCtrl.text.trim()
                            : 'gps_coordinated'.tr));

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'category_colon'.trParams({
                              'cat': _getCategoryLabel(
                                controller.reportIncidentType.value,
                              ),
                            }),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'severity_colon'.trParams({
                              'sev': _getSeverityLabel(
                                controller.reportSeverity.value,
                              ),
                            }),
                            style: const TextStyle(
                              color: Color(0xFFF87171),
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'casualties_summary_line'.trParams({
                              'dead': controller.reportCasualtyCount.value
                                  .toString(),
                              'injured': controller.reportInjuredCount.value
                                  .toString(),
                            }),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'scene_colon'.trParams({'scene': loc}),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Navigation & Submit
        Row(
          children: [
            Expanded(
              flex: 2,
              child: OutlinedButton(
                onPressed: () => controller.goToPreviousStep(),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.cardBorder),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  '← ${'back'.tr}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: Obx(() {
                final isSubmitting = controller.isSubmittingReport.value;

                return ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () => controller.submitReportIncident(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isSubmitting)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      else
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          isSubmitting
                              ? 'broadcasting_report'.tr
                              : 'broadcast_emergency_report'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================
  // POST-SUBMISSION SUCCESS SCREEN
  // ==========================================

  Widget _buildSuccessView(BuildContext context) {
    final incident = controller.createdIncident.value;
    final dateStr = incident?.createdAt != null
        ? DateFormat('dd MMM yyyy · hh:mm a')
            .format(DateTime.tryParse(incident!.createdAt!) ?? DateTime.now())
        : DateFormat('dd MMM yyyy · hh:mm a').format(DateTime.now());

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF10B981).withValues(alpha: 0.4),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withValues(alpha: 0.2),
                    blurRadius: 18,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Color(0xFF10B981),
                size: 40,
              ),
            ),
            const SizedBox(height: 18),

            Text(
              'incident_reported_success'.tr,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'emergency_report_broadcasted_desc'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 12,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),

            // Incident Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'incident_record_id'.tr,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '#${incident?.id ?? 'inc_new_placeholder'.tr}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B)
                              .withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFF59E0B)
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          _getStatusLabel(incident?.status),
                          style: const TextStyle(
                            color: Color(0xFFFBBF24),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.cardBorder, height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'category_label'.tr,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _getCategoryLabel(
                                incident?.incidentType ?? 'Road Condition',
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'severity_level_label'.tr,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '● ${_getSeverityLabel(incident?.severity ?? "low")}',
                              style: const TextStyle(
                                color: Color(0xFFEF4444),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'location_colon_label'.tr,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              incident?.location ??
                                  incident?.landmark ??
                                  'gps_coordinated'.tr,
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'timestamp_label'.tr,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dateStr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons (PrimaryGradient CTA)
            SizedBox(
              width: double.infinity,
              child: _buildGradientButton(
                onPressed: () {
                  controller.resetReportForm();
                  Get.back();
                },
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'view_in_incidents_log'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  controller.resetReportForm();
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.cardBorder),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'report_another_incident'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // PHOTO & VIDEO PREVIEW DIALOGS
  // ==========================================

  void _showPhotoPreviewDialog(
    BuildContext context,
    String photoUrl,
    int index,
    int total,
  ) {
    final resolved = ApiConstants.resolveFileUrl(photoUrl);
    final isNetwork =
        resolved.startsWith('http://') || resolved.startsWith('https://');

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.photo_rounded,
                          color: AppTheme.gradientPink,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'incident_photo_preview_header'.trParams({
                            'curr': (index + 1).toString(),
                            'total': total.toString(),
                          }),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white70,
                        size: 22,
                      ),
                      onPressed: () => Get.back(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFF334155)),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.65,
                  maxWidth: MediaQuery.of(context).size.width,
                ),
                child: InteractiveViewer(
                  panEnabled: true,
                  boundaryMargin: const EdgeInsets.all(20),
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    child: isNetwork
                        ? Image.network(
                            resolved,
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const SizedBox(
                                height: 250,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppTheme.gradientPink,
                                    strokeWidth: 2,
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              height: 200,
                              color: Colors.black26,
                              child: const Center(
                                child: Icon(
                                  Icons.broken_image_rounded,
                                  color: Colors.white38,
                                  size: 48,
                                ),
                              ),
                            ),
                          )
                        : Image.file(
                            File(photoUrl),
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              height: 200,
                              color: Colors.black26,
                              child: const Center(
                                child: Icon(
                                  Icons.broken_image_rounded,
                                  color: Colors.white38,
                                  size: 48,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showVideoPreviewDialog(
    BuildContext context,
    String videoUrl,
    int index,
    int total,
  ) {
    final resolved = ApiConstants.resolveFileUrl(videoUrl);

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.videocam_rounded,
                        color: Color(0xFFA855F7),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'video_evidence_preview_header'.trParams({
                          'curr': (index + 1).toString(),
                          'total': total.toString(),
                        }),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white70,
                      size: 20,
                    ),
                    onPressed: () => Get.back(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 28),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.play_circle_fill_rounded,
                      color: Color(0xFFA855F7),
                      size: 54,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${'video'.tr} #${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        videoUrl,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    try {
                      final uri = Uri.parse(resolved);
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    } catch (e) {
                      Get.snackbar(
                        'notice'.tr,
                        'could_not_open_video_player'.trParams({
                          'err': e.toString(),
                        }),
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: const Color(0xFFEF4444),
                        colorText: Colors.white,
                      );
                    }
                  },
                  icon: const Icon(
                    Icons.open_in_new_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: Text(
                    'open_play_video'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA855F7),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // SHARED HELPERS
  // ==========================================

  Widget _buildGradientButton({
    required VoidCallback? onPressed,
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 12,
    ),
    double borderRadius = 12,
  }) {
    final enabled = onPressed != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Ink(
          padding: padding,
          decoration: BoxDecoration(
            gradient: enabled ? AppTheme.primaryGradient : null,
            color: enabled ? null : Colors.grey.shade800,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: AppTheme.gradientBlue.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Center(widthFactor: 1.0, child: child),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
        ),
      ],
    );
  }
}
