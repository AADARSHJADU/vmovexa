import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controller/driver_support_history_controller.dart';
import '../model/help_support_models.dart';

class DriverSupportHistoryView extends GetView<DriverSupportHistoryController> {
  const DriverSupportHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Scaffold(
      backgroundColor: p.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.openRaiseTicketModal,
        backgroundColor: Colors.transparent,
        elevation: 4,
        label: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: AppTheme.gradientBlue.withValues(alpha: 0.4),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add, color: Colors.white, size: 20),
              const SizedBox(width: 6),
              Text(
                'raise_ticket'.tr,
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
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(p),
            const SizedBox(height: 12),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildSearchBar(p),
            ),
            const SizedBox(height: 12),

            // Filter Tabs with AppTheme.primaryGradient for active tab
            _buildTabs(p),
            const SizedBox(height: 12),

            // Tickets List
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppTheme.gradientBlue),
                  );
                }

                final tickets = controller.filteredTickets;
                if (tickets.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.confirmation_number_outlined, color: p.iconMuted, size: 54),
                        const SizedBox(height: 12),
                        Text(
                          'no_tickets_found'.tr,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'no_tickets_found_sub'.tr,
                          style: TextStyle(color: p.textSubtle, fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppTheme.gradientBlue,
                  backgroundColor: p.cardBg,
                  onRefresh: controller.onRefresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 80, top: 4),
                    itemCount: tickets.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      return _buildTicketCard(tickets[index], p);
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Header ----------------
  Widget _buildHeader(DriverPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: p.cardBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.border),
                boxShadow: p.cardShadows,
              ),
              child: Icon(Icons.arrow_back, color: p.iconPrimary, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'support_ticket_history'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'support_ticket_history_sub'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Search Bar ----------------
  Widget _buildSearchBar(DriverPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: TextField(
        onChanged: controller.onSearchChanged,
        style: TextStyle(color: p.textPrimary, fontSize: 13),
        decoration: InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          hintText: 'search_tickets_hint'.tr,
          hintStyle: TextStyle(color: p.textSubtle, fontSize: 12.5),
          prefixIcon: Icon(Icons.search, color: p.textSubtle, size: 20),
          prefixIconConstraints: const BoxConstraints(minWidth: 30, minHeight: 20),
        ),
      ),
    );
  }

  // ---------------- Filter Tabs with AppTheme.primaryGradient ----------------
  Widget _buildTabs(DriverPalette p) {

      final tabs = [
        {'key': 'All', 'label': 'all'.tr, 'count': controller.countAll},
        {'key': 'Open', 'label': 'open'.tr, 'count': controller.countOpen},
        {'key': 'Resolved', 'label': 'resolved'.tr, 'count': controller.countResolved},
        {'key': 'Closed', 'label': 'closed'.tr, 'count': controller.countClosed},
      ];

      return Container(
        height: 38,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: tabs.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            return Obx((){
              final t = tabs[index];
              final key = t['key'] as String;
              final label = t['label'] as String;
              final count = t['count'] as int;
              final isSelected = controller.activeTab.value == key;
              return GestureDetector(
                onTap: () => controller.setTab(key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : p.cardBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : p.border,
                    ),
                    boxShadow: isSelected
                        ? [
                      BoxShadow(
                        color: AppTheme.gradientBlue.withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                        : null,
                  ),
                  child: Row(
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: isSelected ? Colors.white : p.textSecondary,
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.25)
                              : p.subtleOverlay,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$count',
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
              );
            });
          },
        ),
      );

  }

  // ---------------- Ticket Card ----------------
  Widget _buildTicketCard(DriverSupportTicketModel ticket, DriverPalette p) {
    return GestureDetector(
      onTap: () => controller.openTicketDetails(ticket),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.border),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Code, Category, Priority, Status Pill
            Row(
              children: [
                Text(
                  ticket.code,
                  style: TextStyle(
                    color: p.blueText,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: p.subtleOverlay,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getCategoryLabel(ticket.category),
                    style: TextStyle(color: p.textSecondary, fontSize: 10),
                  ),
                ),
                const SizedBox(width: 6),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: ticket.statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: ticket.statusColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    _getStatusLabel(ticket.status),
                    style: TextStyle(
                      color: ticket.statusColor,
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            const SizedBox(height: 8),

            // Subject
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    ticket.subject,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: ticket.priorityColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getPriorityLabel(ticket.priority),
                    style: TextStyle(
                      color: ticket.priorityColor,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Description Snippet
            if (ticket.description.isNotEmpty)
              Text(
                ticket.description,
                style: TextStyle(color: p.textSecondary, fontSize: 11.5, height: 1.3),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 10),

            // Bottom row: Date & Arrow
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.access_time_rounded, color: p.textSubtle, size: 13),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          ticket.createdAt ?? 'recently'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textSubtle, fontSize: 10.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'view_conversation'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.blueText,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios, color: p.blueText, size: 10),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getCategoryLabel(String cat) {
    switch (cat) {
      case 'General':
        return 'ticket_category_general'.tr;
      case 'Technical':
        return 'ticket_category_technical'.tr;
      case 'Fastag & Tolls':
        return 'ticket_category_fastag_tolls'.tr;
      case 'Billing & Payouts':
        return 'ticket_category_billing_payouts'.tr;
      case 'Hardware & Telematics':
        return 'ticket_category_hardware_telematics'.tr;
      case 'Driver & Fleet Roster':
        return 'ticket_category_driver_fleet_roster'.tr;
      case 'Route & Schedule':
        return 'ticket_category_route_schedule'.tr;
      default:
        return cat;
    }
  }

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return 'ticket_status_open'.tr;
      case 'in_progress':
      case 'in progress':
        return 'ticket_status_in_progress'.tr;
      case 'resolved':
        return 'ticket_status_resolved'.tr;
      case 'closed':
        return 'ticket_status_closed'.tr;
      default:
        return status.toUpperCase();
    }
  }

  String _getPriorityLabel(String priority) {
    switch (priority.toLowerCase()) {
      case 'low':
        return 'low'.tr.toUpperCase();
      case 'medium':
        return 'medium'.tr.toUpperCase();
      case 'high':
        return 'high'.tr.toUpperCase();
      case 'critical':
        return 'critical'.tr.toUpperCase();
      default:
        return priority.toUpperCase();
    }
  }
}
