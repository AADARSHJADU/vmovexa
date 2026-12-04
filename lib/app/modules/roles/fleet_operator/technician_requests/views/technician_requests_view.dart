import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/widgets/custom_button.dart';
import '../../../../../data/models/work_order_model.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../controllers/technician_requests_controller.dart';

class TechnicianRequestsView extends GetView<TechnicianRequestsController> {
  const TechnicianRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            _buildTopAppBar(),

            // Body
            Expanded(
              child: controller.canView
                  ? RefreshIndicator(
                      color: const Color(0xFF6366F1),
                      backgroundColor: AppColors.cardBg,
                      onRefresh: () => controller.fetchWorkOrders(),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Banner with "New Request" button
                            _buildHeaderBanner(),
                            const SizedBox(height: 14),

                            // 3 Server Summary Metric Cards (Admin Panel parity)
                            _buildKpiMetricsGrid(),
                            const SizedBox(height: 14),

                            // Quick Filter Chips (Admin Panel exact 6 chips)
                            _buildQuickFilterChips(),
                            const SizedBox(height: 12),

                            // Search, View Toggle, Status & Urgency Dropdowns
                            _buildSearchAndFilters(),
                            const SizedBox(height: 14),

                            // Error Banner (if API error)
                            _buildErrorBanner(),

                            // Work Orders List / Table-Compact
                            _buildWorkOrdersList(),
                            const SizedBox(height: 16),

                            // Pagination Footer
                            _buildPaginationFooter(),
                            const SizedBox(height: 28),
                          ],
                        ),
                      ),
                    )
                  : _buildAccessDenied(),
            ),
          ],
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
              'technician_requests'.tr,
              style: const TextStyle(
                color: Colors.white,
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
            icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 22),
            onPressed: () => controller.fetchWorkOrders(),
            tooltip: 'refresh'.tr,
          ),
        ],
      ),
    );
  }

  Widget _buildAccessDenied() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.vpn_key_outlined, color: Color(0xFFF59E0B), size: 42),
              const SizedBox(height: 12),
              Text(
                'access_denied_title'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'no_permission_tech_requests'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: 'back_to_dashboard'.tr,
                onTap: () => Get.back(),
                height: 44,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'central_tech_orders_desk'.tr,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'tech_desk_sub'.tr,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              height: 1.35,
            ),
          ),
          if (controller.canCreate) ...[
            const SizedBox(height: 14),
            CustomButton(
              text: 'new_technician_request'.tr,
              prefixIcon: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
              onTap: controller.openCreateRequest,
              height: 46,
            ),
          ],
        ],
      ),
    );
  }

  /// 3 Server Summary Metric Strip (matches TechRequestsPage.jsx L152-177)
  Widget _buildKpiMetricsGrid() {
    return Obx(() {
      final total = controller.totalItems.value;
      final currentCount = controller.displayedOrders.length;
      final statusTxt = controller.statusFilter.value == 'all'
          ? 'all'.tr.toUpperCase()
          : controller.statusLabel(controller.statusFilter.value).toUpperCase();
      final urgencyTxt = controller.urgencyFilter.value == 'all'
          ? 'all'.tr.toUpperCase()
          : controller.urgencyLabel(controller.urgencyFilter.value).toUpperCase();

      return Row(
        children: [
          Expanded(
            child: _buildKpiCard(
              title: 'total_work_orders'.tr,
              value: '$total',
              valColor: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildKpiCard(
              title: 'current_page_results'.tr,
              value: '$currentCount',
              valColor: const Color(0xFF60A5FA),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: _buildKpiCard(
              title: 'active_filter_scope'.tr,
              value: '${'status_short'.tr}: $statusTxt • ${'urgency_short'.tr}: $urgencyTxt',
              valColor: const Color(0xFFC084FC),
              isSmallText: true,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required Color valColor,
    bool isSmallText = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              color: valColor,
              fontSize: isSmallText ? 10 : 15,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Quick Filter Chips (matches TechRequestsPage.jsx L180-221)
  Widget _buildQuickFilterChips() {
    return Obx(() {
      final st = controller.statusFilter.value;
      final urg = controller.urgencyFilter.value;

      final chips = [
        {
          'id': 'all',
          'label': 'all_work_orders'.tr,
          'active': st == 'all' && urg == 'all',
          'onTap': controller.selectAllQuickChip,
        },
        {
          'id': 'submitted',
          'label': 'wo_status_submitted'.tr,
          'active': st == 'submitted',
          'onTap': () => controller.setStatusFilter('submitted'),
        },
        {
          'id': 'dispatched',
          'label': 'dispatched_short'.tr,
          'active': st == 'dispatched',
          'onTap': () => controller.setStatusFilter('dispatched'),
        },
        {
          'id': 'on_site',
          'label': 'on_site_short'.tr,
          'active': st == 'on_site',
          'onTap': () => controller.setStatusFilter('on_site'),
        },
        {
          'id': 'resolved',
          'label': 'resolved_short'.tr,
          'active': st == 'resolved',
          'onTap': () => controller.setStatusFilter('resolved'),
        },
        {
          'id': 'critical',
          'label': 'critical_only'.tr,
          'active': urg == 'critical',
          'onTap': controller.toggleCriticalQuickChip,
        },
      ];

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: chips.map((c) {
            final isActive = c['active'] as bool;
            final onTap = c['onTap'] as VoidCallback;
            return GestureDetector(
              onTap: onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                decoration: BoxDecoration(
                  gradient: isActive ? AppTheme.primaryGradient : null,
                  color: isActive ? null : const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isActive ? Colors.transparent : const Color(0xFF334155),
                  ),
                ),
                child: Text(
                  c['label'] as String,
                  style: TextStyle(
                    color: isActive ? Colors.white : const Color(0xFFCBD5E1),
                    fontSize: 11,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  /// Search, View Toggle, Status Dropdown & Urgency Dropdown
  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          // Search Bar + View Mode Toggle
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.inputBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Obx(() {
                    final hasText = controller.searchQuery.value.isNotEmpty;
                    return TextField(
                      controller: controller.searchController,
                      onChanged: controller.onSearchChanged,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      decoration: InputDecoration(
                        hintText: 'search_work_orders_hint'.tr,
                        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 18),
                        suffixIcon: hasText
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 16),
                                tooltip: 'clear_search'.tr,
                                onPressed: controller.clearSearch,
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(width: 8),

              // View Mode Toggle (Table/Compact vs Grid/Cards)
              Obx(() {
                final isTable = controller.viewMode.value == 'table';
                return Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => controller.setViewMode('table'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: isTable ? AppTheme.primaryGradient : null,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Icon(
                            Icons.view_list_rounded,
                            size: 16,
                            color: isTable ? Colors.white : const Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => controller.setViewMode('grid'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: !isTable ? AppTheme.primaryGradient : null,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Icon(
                            Icons.grid_view_rounded,
                            size: 16,
                            color: !isTable ? Colors.white : const Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),

          const SizedBox(height: 10),

          // Status Filter Dropdown & Urgency Filter Dropdown (Admin Panel L243-276)
          Obx(() {
            return Row(
              children: [
                Expanded(
                  child: _buildFilterDropdown(
                    value: controller.statusFilter.value,
                    items: [
                      DropdownMenuItem(value: 'all', child: Text('all_statuses'.tr)),
                      DropdownMenuItem(value: 'submitted', child: Text('wo_status_submitted'.tr)),
                      DropdownMenuItem(value: 'approved', child: Text('wo_status_approved_short'.tr)),
                      DropdownMenuItem(value: 'dispatched', child: Text('dispatched_short'.tr)),
                      DropdownMenuItem(value: 'on_site', child: Text('on_site_short'.tr)),
                      DropdownMenuItem(value: 'resolved', child: Text('resolved_short'.tr)),
                      DropdownMenuItem(value: 'closed', child: Text('wo_status_closed_short'.tr)),
                      DropdownMenuItem(value: 'rejected', child: Text('wo_status_rejected'.tr)),
                    ],
                    onChanged: (v) {
                      if (v != null) controller.setStatusFilter(v);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildFilterDropdown(
                    value: controller.urgencyFilter.value,
                    items: [
                      DropdownMenuItem(value: 'all', child: Text('all_urgencies'.tr)),
                      DropdownMenuItem(value: 'critical', child: Text('wo_urgency_critical'.tr)),
                      DropdownMenuItem(value: 'high', child: Text('wo_urgency_high'.tr)),
                      DropdownMenuItem(value: 'normal', child: Text('wo_urgency_normal'.tr)),
                      DropdownMenuItem(value: 'low', child: Text('wo_urgency_low'.tr)),
                    ],
                    onChanged: (v) {
                      if (v != null) controller.setUrgencyFilter(v);
                    },
                  ),
                ),
              ],
            );
          }),

          // Reset Filters button when active
          Obx(() {
            if (!controller.hasActiveFilters) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: GestureDetector(
                onTap: controller.resetFilters,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: const Color(0xFFEF4444).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.close_rounded, color: Color(0xFFF87171), size: 14),
                      const SizedBox(width: 5),
                      Text(
                        'reset_filters'.tr,
                        style: const TextStyle(
                          color: Color(0xFFF87171),
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown({
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.inputBg,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.any((i) => i.value == value) ? value : 'all',
          isExpanded: true,
          dropdownColor: const Color(0xFF0F172A),
          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textMuted, size: 16),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Obx(() {
      final err = controller.errorMessage.value;
      if (err == null || err.isEmpty || controller.isLoading.value) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFEF4444).withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Color(0xFFF87171), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  err,
                  style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 11.5),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: controller.fetchWorkOrders,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    'retry_btn'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildWorkOrdersList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 42),
          alignment: Alignment.center,
          child: Column(
            children: [
              const CircularProgressIndicator(color: Color(0xFF6366F1)),
              const SizedBox(height: 12),
              Text(
                'loading_tech_orders'.tr,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        );
      }

      final orders = controller.displayedOrders;
      if (orders.isEmpty) {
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
              const Icon(Icons.build_circle_outlined, size: 44, color: AppColors.textMuted),
              const SizedBox(height: 10),
              Text(
                'no_work_orders_found'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'no_work_orders_matching'.tr,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                textAlign: TextAlign.center,
              ),
              if (controller.hasActiveFilters) ...[
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: controller.resetFilters,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      'reset_filters'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      }

      final isTable = controller.viewMode.value == 'table';

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final order = orders[index];
          return isTable
              ? _buildCompactTableRowCard(order)
              : _buildWorkOrderCard(order);
        },
      );
    });
  }

  /// Table-aligned compact card view
  Widget _buildCompactTableRowCard(WorkOrderModel order) {
    final techName = order.technician?.name.trim() ?? '';
    final hasTech = techName.isNotEmpty;

    return GestureDetector(
      onTap: () => controller.openRequestDetails(order),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder, width: 1.1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildCodeBadge(order.code),
                const SizedBox(width: 6),
                _buildUrgencyBadge(order.urgency),
                const Spacer(),
                _buildStatusCapsule(order.status),
                _buildActionMenu(order),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              order.issueCategory,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.directions_bus_rounded, color: Color(0xFF38BDF8), size: 13),
                const SizedBox(width: 5),
                Text(
                  order.busNumber,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
                if (order.depotName.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '(${order.depotName})',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const Spacer(),
                Icon(
                  Icons.engineering_rounded,
                  size: 13,
                  color: hasTech ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    hasTech ? techName : 'wo_status_submitted'.tr,
                    style: TextStyle(
                      color: hasTech ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Detailed Grid Card View (matches TechRequestsPage.jsx L461-555)
  Widget _buildWorkOrderCard(WorkOrderModel order) {
    final techName = order.technician?.name.trim() ?? '';
    final hasTech = techName.isNotEmpty;
    final reqBy = (order.requestedByName ?? '').trim().isNotEmpty
        ? order.requestedByName!.trim()
        : '—';
    final dateStr = order.requestedAt != null ? _formatDate(order.requestedAt!) : '—';

    return GestureDetector(
      onTap: () => controller.openRequestDetails(order),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Code Badge, Issue Title & Status Capsule
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCodeBadge(order.code),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.issueCategory,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                _buildStatusCapsule(order.status),
              ],
            ),
            const SizedBox(height: 8),

            // Description
            Text(
              order.description.isNotEmpty
                  ? order.description
                  : 'no_description_provided'.tr,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                height: 1.35,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),

            // Vehicle, Urgency & Technician Strip (matches Admin 3-column grid)
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: const Color(0xFF0B0D14),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'vehicle_col_label'.tr,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${order.busNumber}${order.depotName.isNotEmpty ? ' (${order.depotName})' : ''}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'urgency_col_label'.tr,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                      ),
                      const SizedBox(height: 2),
                      _buildUrgencyBadge(order.urgency),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'technician_col_label'.tr,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hasTech ? techName : 'wo_status_submitted'.tr,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: hasTech ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Footer Row: By User • Date + Rating & Actions
            Row(
              children: [
                Expanded(
                  child: Text(
                    'by_user_date'.trParams({'name': reqBy, 'date': dateStr}),
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (order.rating != null && order.rating! > 0) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: const Color(0xFF10B981).withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      '${order.rating}★',
                      style: const TextStyle(
                        color: Color(0xFF34D399),
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                _buildActionMenu(order),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCodeBadge(String code) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF1E3A8A).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.4)),
      ),
      child: Text(
        code,
        style: const TextStyle(
          color: Color(0xFF60A5FA),
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  Widget _buildActionMenu(WorkOrderModel order) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded, color: AppColors.textMuted, size: 19),
      color: const Color(0xFF0F172A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF334155)),
      ),
      onSelected: (val) {
        if (val == 'view') {
          controller.openRequestDetails(order);
        } else if (val == 'edit') {
          controller.openEditRequest(order);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'view',
          child: Row(
            children: [
              const Icon(Icons.visibility_outlined, color: Color(0xFF38BDF8), size: 17),
              const SizedBox(width: 8),
              Text('view_details'.tr, style: const TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
        ),
        if (order.canEdit)
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                const Icon(Icons.edit_outlined, color: Color(0xFF818CF8), size: 17),
                const SizedBox(width: 8),
                Text('edit_request_tooltip'.tr, style: const TextStyle(color: Colors.white, fontSize: 12)),
              ],
            ),
          ),
      ],
    );
  }

  /// Exact urgency badge (matching workOrderPresentation.js)
  Widget _buildUrgencyBadge(String urgency) {
    final key = urgency.toLowerCase().trim();
    Color color;
    Color bg;

    switch (key) {
      case 'critical':
        color = const Color(0xFFF43F5E);
        bg = const Color(0xFF881337).withValues(alpha: 0.35);
        break;
      case 'high':
        color = const Color(0xFFF59E0B);
        bg = const Color(0xFF78350F).withValues(alpha: 0.35);
        break;
      case 'normal':
        color = const Color(0xFF60A5FA);
        bg = const Color(0xFF1E3A8A).withValues(alpha: 0.35);
        break;
      case 'low':
        color = const Color(0xFF94A3B8);
        bg = const Color(0xFF334155).withValues(alpha: 0.35);
        break;
      default:
        color = const Color(0xFF94A3B8);
        bg = const Color(0xFF1E293B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        controller.urgencyLabel(urgency),
        style: TextStyle(
          color: color,
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// Exact status capsule (matching workOrderPresentation.js: NO substring guesses)
  Widget _buildStatusCapsule(String status) {
    final key = status.toLowerCase().trim();
    Color bg;
    Color border;
    Color text;
    bool showPulse = false;

    switch (key) {
      case 'submitted':
        bg = const Color(0xFF78350F).withValues(alpha: 0.25);
        border = const Color(0xFFD97706);
        text = const Color(0xFFFBBF24);
        showPulse = true;
        break;
      case 'approved':
        bg = const Color(0xFF581C87).withValues(alpha: 0.3);
        border = const Color(0xFF9333EA);
        text = const Color(0xFFC084FC);
        break;
      case 'dispatched':
        bg = const Color(0xFF1E3A8A).withValues(alpha: 0.3);
        border = const Color(0xFF2563EB);
        text = const Color(0xFF60A5FA);
        break;
      case 'on_site':
        bg = const Color(0xFF78350F).withValues(alpha: 0.3);
        border = const Color(0xFFD97706);
        text = const Color(0xFFFBBF24);
        showPulse = true;
        break;
      case 'resolved':
        bg = const Color(0xFF064E3B).withValues(alpha: 0.35);
        border = const Color(0xFF059669);
        text = const Color(0xFF34D399);
        break;
      case 'closed':
        bg = const Color(0xFF334155).withValues(alpha: 0.4);
        border = const Color(0xFF64748B);
        text = const Color(0xFFCBD5E1);
        break;
      case 'rejected':
        bg = const Color(0xFF881337).withValues(alpha: 0.35);
        border = const Color(0xFFE11D48);
        text = const Color(0xFFFB7185);
        break;
      default:
        bg = const Color(0xFF1E293B);
        border = const Color(0xFF475569);
        text = const Color(0xFF94A3B8);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border.withValues(alpha: 0.65)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showPulse) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(color: text, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            controller.statusLabel(status),
            style: TextStyle(
              color: text,
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationFooter() {
    return Obx(() {
      if (controller.displayedOrders.isEmpty && controller.totalItems.value == 0) {
        return const SizedBox.shrink();
      }

      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'showing_page_wo'.trParams({
              'page': '${controller.currentPage.value}',
              'total': '${controller.totalPages.value}',
              'count': '${controller.totalItems.value}',
            }),
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
          Row(
            children: [
              IconButton(
                onPressed: controller.currentPage.value > 1
                    ? () => controller.goToPage(controller.currentPage.value - 1)
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
                color: Colors.white,
                disabledColor: AppColors.textMuted,
              ),
              IconButton(
                onPressed: controller.currentPage.value < controller.totalPages.value
                    ? () => controller.goToPage(controller.currentPage.value + 1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
                color: Colors.white,
                disabledColor: AppColors.textMuted,
              ),
            ],
          ),
        ],
      );
    });
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
    } catch (_) {
      return raw;
    }
  }
}
