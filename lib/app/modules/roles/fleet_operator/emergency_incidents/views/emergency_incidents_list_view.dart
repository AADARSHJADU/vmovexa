import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../../../../../data/models/incident_model.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../utils/fleet_l10n_helper.dart';
import '../controllers/emergency_incidents_controller.dart';

class EmergencyIncidentsListView extends GetView<EmergencyIncidentsController> {
  const EmergencyIncidentsListView({super.key});

  String _getCategoryLabel(String cat) {
    switch (cat.trim().toLowerCase()) {
      case 'all':
        return 'all_short'.tr;
      case 'accident':
        return 'incident_accident'.tr;
      case 'breakdown':
        return 'incident_breakdown'.tr;
      case 'road condition':
        return 'incident_road_condition'.tr;
      case 'traffic issue':
        return 'incident_traffic_issue'.tr;
      case 'safety concern':
        return 'incident_safety_concern'.tr;
      case 'passenger issue':
        return 'incident_passenger_issue'.tr;
      case 'infrastructure':
        return 'incident_infrastructure'.tr;
      case 'other':
        return 'incident_other'.tr;
      default:
        return cat;
    }
  }

  String _getSeverityOptionLabel(String option) {
    switch (option.trim().toLowerCase()) {
      case 'all':
        return 'all_severities'.tr;
      case 'critical':
        return 'critical_disruption'.tr;
      case 'high':
        return 'high_disruption'.tr;
      case 'medium':
        return 'medium_disruption'.tr;
      case 'low':
        return 'low_disruption'.tr;
      default:
        return option;
    }
  }

  String _getSeverityBadgeLabel(String sev) {
    switch (sev.trim().toLowerCase()) {
      case 'critical':
        return 'critical'.tr.toUpperCase();
      case 'high':
        return 'high'.tr.toUpperCase();
      case 'medium':
        return 'medium'.tr.toUpperCase();
      case 'low':
      default:
        return 'low'.tr.toUpperCase();
    }
  }

  String _getStatusOptionLabel(String option) {
    switch (option.trim().toLowerCase()) {
      case 'all':
        return 'all_statuses'.tr;
      case 'open':
        return 'incident_status_open'.tr;
      case 'contacted':
        return 'incident_status_contacted'.tr;
      case 'in_progress':
        return 'in_progress'.tr.toUpperCase();
      case 'investigating':
        return 'incident_status_investigating'.tr;
      case 'recovering':
        return 'incident_status_recovering'.tr;
      case 'resolved':
        return 'incident_status_resolved'.tr;
      case 'closed':
        return 'incident_status_closed'.tr;
      case 'reported':
        return 'incident_status_reported'.tr;
      default:
        return option.toUpperCase();
    }
  }

  String _formatTimestamp(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'recorded'.tr;
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) {
      return raw.length >= 10 ? raw.substring(0, 10) : raw;
    }
    return FleetL10n.formatDateTime(dt);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopAppBar(p),
            Expanded(
              child: RefreshIndicator(
                color: AppTheme.gradientPink,
                backgroundColor: p.cardBg,
                onRefresh: () => controller.fetchIncidents(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderBanner(p),
                      const SizedBox(height: 16),
                      _buildKpiMetricsGrid(p),
                      const SizedBox(height: 16),
                      _buildSearchAndFilterSection(p),
                      const SizedBox(height: 16),
                      _buildIncidentsList(p),
                      const SizedBox(height: 88),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildGradientFab(),
    );
  }

  Widget _buildGradientFab() {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      elevation: 6,
      shadowColor: AppTheme.gradientBlue.withValues(alpha: 0.35),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          controller.loadReportResources();
          Get.toNamed(Routes.FLEET_REPORT_INCIDENT);
        },
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_alert_rounded, color: Colors.white, size: 19),
              const SizedBox(width: 8),
              Text(
                'report_incident'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopAppBar(FleetOpPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const CustomBackButton(),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'emergency_sos'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.2,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => controller.fetchIncidents(),
            icon: Icon(Icons.refresh_rounded, color: p.iconSecondary),
            tooltip: 'refresh'.tr,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBanner(FleetOpPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.gradientBlue.withValues(alpha: 0.16),
            AppTheme.gradientPink.withValues(alpha: 0.14),
            p.cardBg,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.gradientPink.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.gradientBlue.withValues(alpha: 0.3),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'safety_incident_desk'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'incident_cmd_center_desc'.tr,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 11.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiMetricsGrid(FleetOpPalette p) {
    return Obx(() {
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  p,
                  label: 'total_incident_reports'.tr,
                  value: controller.totalCount.toString(),
                  icon: Icons.shield_outlined,
                  iconColor: p.textPrimary,
                  valueColor: p.textPrimary,
                  useGradientIcon: true,
                  borderColor: p.cardBorder,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricCard(
                  p,
                  label: 'critical_disruptions'.tr,
                  value: controller.criticalCount.toString(),
                  icon: Icons.error_outline_rounded,
                  iconColor: p.red,
                  valueColor: p.redText,
                  borderColor: p.red.withValues(alpha: 0.35),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  p,
                  label: 'driver_contacted'.tr,
                  value: controller.contactedCount.toString(),
                  icon: Icons.phone_in_talk_rounded,
                  iconColor: p.green,
                  valueColor: p.greenText,
                  borderColor: p.green.withValues(alpha: 0.3),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricCard(
                  p,
                  label: 'active_open_requests'.tr,
                  value: controller.openCount.toString(),
                  icon: Icons.pending_actions_rounded,
                  iconColor: p.amber,
                  valueColor: p.amberText,
                  borderColor: p.amber.withValues(alpha: 0.3),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildMetricCard(
    FleetOpPalette p, {
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color valueColor,
    bool useGradientIcon = false,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              useGradientIcon
                  ? Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: Colors.white, size: 15),
                    )
                  : Icon(icon, color: iconColor, size: 20),
              Text(
                value,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterSection(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Input (Admin 9-field search)
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.inputBorder),
            ),
            child: TextField(
              controller: controller.searchController,
              style: TextStyle(color: p.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'search_incidents_admin_hint'.tr,
                hintStyle: TextStyle(color: p.textMuted, fontSize: 11.5),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppTheme.gradientPink,
                  size: 20,
                ),
                suffixIcon: Obx(() {
                  if (controller.searchQuery.value.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: p.textMuted,
                      size: 18,
                    ),
                    onPressed: () => controller.searchController.clear(),
                  );
                }),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // All Severities & All Statuses Dropdowns (Admin Parity)
          Obx(() {
            return Row(
              children: [
                Expanded(
                  child: _buildDropdownFilter(
                    p,
                    value: controller.selectedSeverity.value,
                    options: controller.severityFilterOptions,
                    labelBuilder: _getSeverityOptionLabel,
                    onChanged: (val) {
                      if (val != null) controller.selectedSeverity.value = val;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildDropdownFilter(
                    p,
                    value: controller.selectedStatus.value,
                    options: controller.statusFilterOptions,
                    labelBuilder: _getStatusOptionLabel,
                    onChanged: (val) {
                      if (val != null) controller.selectedStatus.value = val;
                    },
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 12),
          Divider(color: p.cardBorder, height: 1),
          const SizedBox(height: 10),

          // Quick Category Header + Reset All Filters
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 13,
                    color: p.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'quick_category_label'.tr,
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Obx(() {
                if (!controller.hasActiveFilters) {
                  return const SizedBox.shrink();
                }
                return GestureDetector(
                  onTap: () => controller.resetFilters(),
                  child: Text(
                    'reset_all_filters'.tr,
                    style: TextStyle(
                      color: p.redText,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                      decorationColor: p.redText,
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 8),

          // 6 Quick Category Pills (exact Admin set + PrimaryGradient active)
          Obx(() {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: controller.quickCategories.map((cat) {
                  final isSelected = controller.selectedCategory.value == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => controller.selectedCategory.value = cat,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          gradient: isSelected ? AppTheme.primaryGradient : null,
                          color: isSelected ? null : p.inputBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.gradientPink.withValues(alpha: 0.7)
                                : p.inputBorder,
                            width: isSelected ? 1.3 : 1.0,
                          ),
                        ),
                        child: Text(
                          _getCategoryLabel(cat),
                          style: TextStyle(
                            color: isSelected ? Colors.white : p.textSecondary,
                            fontSize: 11.5,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDropdownFilter(
    FleetOpPalette p, {
    required String value,
    required List<String> options,
    required String Function(String) labelBuilder,
    required ValueChanged<String?> onChanged,
  }) {
    final isFiltered = value != 'ALL';
    final effectiveValue = options.contains(value) ? value : options.first;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: isFiltered
              ? AppTheme.gradientPink.withValues(alpha: 0.75)
              : p.inputBorder,
          width: isFiltered ? 1.3 : 1.0,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: effectiveValue,
          dropdownColor: p.dialogBg,
          isExpanded: true,
          iconEnabledColor:
              isFiltered ? AppTheme.gradientPink : p.textSecondary,
          style: TextStyle(color: p.textPrimary, fontSize: 12),
          items: options.map((opt) {
            return DropdownMenuItem<String>(
              value: opt,
              child: Text(
                labelBuilder(opt),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: opt == effectiveValue && isFiltered
                      ? p.textPrimary
                      : p.textBody,
                  fontWeight:
                      opt == effectiveValue ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildIncidentsList(FleetOpPalette p) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(
            child: CircularProgressIndicator(color: AppTheme.gradientPink),
          ),
        );
      }

      final list = controller.filteredIncidents;
      if (list.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.cardBorder),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 48,
                color: Colors.redAccent.withValues(alpha: 0.8),
              ),
              const SizedBox(height: 12),
              Text(
                'no_incidents_found_title'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                controller.hasActiveFilters
                    ? 'no_incidents_match_filter'.tr
                    : 'all_fleet_safe'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textSecondary, fontSize: 12),
              ),
            ],
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return _buildIncidentCard(p, list[index]);
        },
      );
    });
  }

  Widget _buildIncidentCard(FleetOpPalette p, IncidentItemModel inc) {
    final driverText = inc.displayDriverName;
    final vehicleText = inc.displayVehicleNumber;
    final locationText = (inc.location != null && inc.location!.trim().isNotEmpty)
        ? inc.location!.trim()
        : 'location_not_specified'.tr;
    final landmarkText =
        (inc.landmark != null && inc.landmark!.trim().isNotEmpty)
            ? ' (${inc.landmark!.trim()})'
            : '';

    return GestureDetector(
      onTap: () {
        controller.selectIncidentForDetail(inc);
        Get.toNamed(Routes.FLEET_INCIDENT_DETAILS);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: inc.isCritical
                ? p.red.withValues(alpha: 0.45)
                : p.cardBorder,
            width: inc.isCritical ? 1.4 : 1.0,
          ),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: #INC-id, Category, Driver | Vehicle
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: p.inputBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.inputBorder),
                  ),
                  child: Text(
                    '#${'fleet_inc_code_prefix'.tr}-${inc.id}',
                    style: TextStyle(
                      color: p.textBody,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getCategoryLabel(inc.incidentType),
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${'driver_colon'.tr} $driverText | ${'vehicle_colon'.tr} $vehicleText',
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 3 Badges: Severity, Driver Contact Status, Incident Status
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                // Severity Pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: inc.severityColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: inc.severityColor.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    '● ${_getSeverityBadgeLabel(inc.severity)}',
                    style: TextStyle(
                      color: inc.severityColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Driver Contact Pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: inc.contactedDriver
                        ? LinearGradient(
                            colors: [
                              AppTheme.gradientBlue.withValues(alpha: 0.22),
                              AppTheme.gradientPink.withValues(alpha: 0.22),
                            ],
                          )
                        : null,
                    color: inc.contactedDriver ? null : p.subtleOverlay,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: inc.contactedDriver
                          ? AppTheme.gradientPink.withValues(alpha: 0.55)
                          : p.cardBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        inc.contactedDriver
                            ? Icons.phone_in_talk_rounded
                            : Icons.schedule_rounded,
                        size: 11,
                        color: inc.contactedDriver
                            ? (p.isDark ? Colors.white : p.indigoText)
                            : p.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        inc.contactedDriver
                            ? 'contacted'.tr
                            : 'pending_call'.tr,
                        style: TextStyle(
                          color: inc.contactedDriver
                              ? (p.isDark ? Colors.white : p.indigoText)
                              : p.textBody,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status Pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: inc.statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: inc.statusColor.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    _getStatusOptionLabel(inc.status).toUpperCase(),
                    style: TextStyle(
                      color: inc.statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Description & Location Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: p.inputBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    inc.description.trim().isNotEmpty
                        ? inc.description.trim()
                        : 'no_detailed_desc_provided'.tr,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textBody,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppTheme.gradientPink,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '$locationText$landmarkText',
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (inc.latitude != null && inc.longitude != null) ...[
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.my_location_rounded,
                          size: 13,
                          color: p.green,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '${'gps_pin_colon'.tr}${inc.latitude}, ${inc.longitude}',
                            style: TextStyle(
                              color: p.greenText,
                              fontSize: 10.5,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Medical Emergency Status Block (Admin Parity)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                color: p.redPillBg,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: p.red.withValues(alpha: 0.28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.local_hospital_rounded,
                            size: 14,
                            color: p.redText,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'medical_status'.tr,
                            style: TextStyle(
                              color: p.redText,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (inc.ambulanceAssigned)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: p.red.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'ambulance'.tr,
                            style: TextStyle(
                              color: p.redText,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'casualties_injured_count'.trParams({
                      'dead': inc.deadCasualty.toString(),
                      'injured': inc.injuredCount.toString(),
                    }),
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (inc.hospitalName != null &&
                      inc.hospitalName!.trim().isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      '${'hospital_label'.tr} ${inc.hospitalName!.trim()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Final Control Room Resolution Report Banner (if saved)
            if (inc.resolutionNotes != null &&
                inc.resolutionNotes!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: p.greenPillBg,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: p.green.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 13,
                          color: p.greenText,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'final_resolution_report'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.greenText,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      inc.resolutionNotes!.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textBody,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),
            Divider(color: p.cardBorder, height: 1),
            const SizedBox(height: 10),

            // Footer Metadata Row (Media counts + Reported Timestamp)
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (inc.photos.isNotEmpty)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.photo_camera_outlined,
                        size: 13,
                        color: AppTheme.gradientPink,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${inc.photos.length} ${'photos'.tr}',
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                if (inc.videos.isNotEmpty)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.videocam_outlined,
                        size: 13,
                        color: p.purpleText,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${inc.videos.length} ${'videos'.tr}',
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                Text(
                  _formatTimestamp(inc.reportedAt ?? inc.createdAt),
                  style: TextStyle(color: p.textMuted, fontSize: 10.5),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Footer Action Buttons Row
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      controller.selectIncidentForDetail(inc);
                      Get.toNamed(Routes.FLEET_INCIDENT_DETAILS);
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: p.cardBorder),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      '${'view_details'.tr} →',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        controller.selectIncidentForDetail(inc);
                        Get.toNamed(Routes.FLEET_INCIDENT_DETAILS);
                      },
                      child: Ink(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.phone_in_talk_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                'voice_contact_notes_action'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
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
          ],
        ),
      ),
    );
  }
}
