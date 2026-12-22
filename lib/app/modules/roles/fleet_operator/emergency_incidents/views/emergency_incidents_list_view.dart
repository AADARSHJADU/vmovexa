import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../data/models/incident_model.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../../theme/app_colors.dart';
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopAppBar(),
            Expanded(
              child: RefreshIndicator(
                color: AppTheme.gradientPink,
                backgroundColor: AppColors.cardBg,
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
                      _buildHeaderBanner(),
                      const SizedBox(height: 16),
                      _buildKpiMetricsGrid(),
                      const SizedBox(height: 16),
                      _buildSearchAndFilterSection(),
                      const SizedBox(height: 16),
                      _buildIncidentsList(),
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

  Widget _buildTopAppBar() {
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
              style: const TextStyle(
                color: Colors.white,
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
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
            tooltip: 'refresh'.tr,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.gradientBlue.withValues(alpha: 0.16),
            AppTheme.gradientPink.withValues(alpha: 0.14),
            AppColors.cardBg,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.gradientPink.withValues(alpha: 0.35),
          width: 1.2,
        ),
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
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'incident_cmd_center_desc'.tr,
                  style: TextStyle(
                    color: Colors.grey.shade300,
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

  Widget _buildKpiMetricsGrid() {
    return Obx(() {
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  label: 'total_incident_reports'.tr,
                  value: controller.totalCount.toString(),
                  icon: Icons.shield_outlined,
                  useGradientIcon: true,
                  borderColor: AppColors.cardBorder,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricCard(
                  label: 'critical_disruptions'.tr,
                  value: controller.criticalCount.toString(),
                  icon: Icons.error_outline_rounded,
                  iconColor: const Color(0xFFEF4444),
                  valueColor: const Color(0xFFF87171),
                  borderColor: const Color(0xFFEF4444).withValues(alpha: 0.35),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  label: 'driver_contacted'.tr,
                  value: controller.contactedCount.toString(),
                  icon: Icons.phone_in_talk_rounded,
                  iconColor: const Color(0xFF10B981),
                  valueColor: const Color(0xFF34D399),
                  borderColor: const Color(0xFF10B981).withValues(alpha: 0.3),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricCard(
                  label: 'active_open_requests'.tr,
                  value: controller.openCount.toString(),
                  icon: Icons.pending_actions_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  valueColor: const Color(0xFFFBBF24),
                  borderColor: const Color(0xFFF59E0B).withValues(alpha: 0.3),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildMetricCard({
    required String label,
    required String value,
    required IconData icon,
    Color iconColor = Colors.white,
    Color valueColor = Colors.white,
    bool useGradientIcon = false,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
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
              color: Colors.grey.shade400,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Input (Admin 9-field search)
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.inputBorder),
            ),
            child: TextField(
              controller: controller.searchController,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'search_incidents_admin_hint'.tr,
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 11.5),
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
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.grey,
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
          const Divider(color: AppColors.cardBorder, height: 1),
          const SizedBox(height: 10),

          // Quick Category Header + Reset All Filters
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.category_outlined,
                    size: 13,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'quick_category_label'.tr,
                    style: TextStyle(
                      color: Colors.grey.shade400,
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
                    style: const TextStyle(
                      color: Color(0xFFF87171),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                      decorationColor: Color(0xFFF87171),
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
                          color: isSelected ? null : AppColors.inputBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.gradientPink.withValues(alpha: 0.7)
                                : AppColors.inputBorder,
                            width: isSelected ? 1.3 : 1.0,
                          ),
                        ),
                        child: Text(
                          _getCategoryLabel(cat),
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.grey.shade400,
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

  Widget _buildDropdownFilter({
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
        color: AppColors.inputBg,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: isFiltered
              ? AppTheme.gradientPink.withValues(alpha: 0.75)
              : AppColors.inputBorder,
          width: isFiltered ? 1.3 : 1.0,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: effectiveValue,
          dropdownColor: const Color(0xFF1E293B),
          isExpanded: true,
          iconEnabledColor:
              isFiltered ? AppTheme.gradientPink : Colors.grey.shade400,
          style: const TextStyle(color: Colors.white, fontSize: 12),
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
                      ? Colors.white
                      : Colors.grey.shade200,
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

  Widget _buildIncidentsList() {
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
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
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
                style: const TextStyle(
                  color: Colors.white,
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
                style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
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
          return _buildIncidentCard(list[index]);
        },
      );
    });
  }

  Widget _buildIncidentCard(IncidentItemModel inc) {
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
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: inc.isCritical
                ? const Color(0xFFEF4444).withValues(alpha: 0.45)
                : AppColors.cardBorder,
            width: inc.isCritical ? 1.4 : 1.0,
          ),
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
                    color: AppColors.inputBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Text(
                    '#${'fleet_inc_code_prefix'.tr}-${inc.id}',
                    style: TextStyle(
                      color: Colors.grey.shade200,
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
                        style: const TextStyle(
                          color: Colors.white,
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
                          color: Colors.grey.shade400,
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
                    color: inc.contactedDriver
                        ? null
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: inc.contactedDriver
                          ? AppTheme.gradientPink.withValues(alpha: 0.55)
                          : AppColors.cardBorder,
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
                            ? Colors.white
                            : Colors.grey.shade400,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        inc.contactedDriver
                            ? 'contacted'.tr
                            : 'pending_call'.tr,
                        style: TextStyle(
                          color: inc.contactedDriver
                              ? Colors.white
                              : Colors.grey.shade300,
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
                color: AppColors.background.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: AppColors.inputBorder),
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
                      color: Colors.grey.shade200,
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
                            color: Colors.grey.shade300,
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
                        const Icon(
                          Icons.my_location_rounded,
                          size: 13,
                          color: Color(0xFF10B981),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '${'gps_pin_colon'.tr}${inc.latitude}, ${inc.longitude}',
                            style: const TextStyle(
                              color: Color(0xFF34D399),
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
                color: const Color(0xFFEF4444).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.28),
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
                          const Icon(
                            Icons.local_hospital_rounded,
                            size: 14,
                            color: Color(0xFFF87171),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'medical_status'.tr,
                            style: const TextStyle(
                              color: Color(0xFFFCA5A5),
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
                            color: const Color(0xFFEF4444).withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'ambulance'.tr,
                            style: const TextStyle(
                              color: Color(0xFFFCA5A5),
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
                      color: Colors.grey.shade200,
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
                        color: Colors.grey.shade400,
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
                  color: const Color(0xFF10B981).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: const Color(0xFF10B981).withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.description_outlined,
                          size: 13,
                          color: Color(0xFF34D399),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'final_resolution_report'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF34D399),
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
                        color: Colors.grey.shade200,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),
            const Divider(color: AppColors.cardBorder, height: 1),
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
                          color: Colors.grey.shade300,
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
                      const Icon(
                        Icons.videocam_outlined,
                        size: 13,
                        color: Color(0xFFA855F7),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${inc.videos.length} ${'videos'.tr}',
                        style: TextStyle(
                          color: Colors.grey.shade300,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                Text(
                  _formatTimestamp(inc.reportedAt ?? inc.createdAt),
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 10.5),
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
                      side: const BorderSide(color: AppColors.cardBorder),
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
                      style: const TextStyle(
                        color: Colors.white,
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
