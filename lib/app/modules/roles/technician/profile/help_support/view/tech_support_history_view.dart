import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/technician/utils/tech_palette.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../../utils/technician_l10n.dart';
import '../controller/tech_support_history_controller.dart';
import '../model/tech_help_support_models.dart';

class TechSupportHistoryView extends GetView<TechSupportHistoryController> {
  const TechSupportHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Scaffold(
      backgroundColor: p.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.openRaiseTicketModal,
        elevation: 4,
        backgroundColor: Colors.transparent,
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
              const Icon(Icons.add_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'raise_ticket'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: _buildHeader(p),
            ),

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
                  return Center(
                    child: CircularProgressIndicator(color: p.blue),
                  );
                }

                final tickets = controller.filteredTickets;

                if (tickets.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.confirmation_number_outlined,
                          size: 54,
                          color: p.textSubtle,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'no_tickets_found'.tr,
                          style: TextStyle(
                            color: p.textBody,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'no_tickets_match_filter'.tr,
                          style: TextStyle(color: p.textSubtle, fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: p.blue,
                  backgroundColor: p.cardBg,
                  onRefresh: controller.onRefresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 80, top: 4),
                    itemCount: tickets.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final ticket = tickets[index];
                      return _buildTicketCard(p, ticket);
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
  Widget _buildHeader(TechPalette p) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.border),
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
                'ticket_history'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'track_support_requests'.tr,
                style: TextStyle(color: p.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- Search Bar ----------------
  Widget _buildSearchBar(TechPalette p) {
    return Container(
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
          hintStyle: TextStyle(color: p.textMuted, fontSize: 12.5),
          prefixIcon: Icon(Icons.search, color: p.textMuted, size: 20),
          prefixIconConstraints: const BoxConstraints(minWidth: 30, minHeight: 20),
        ),
      ),
    );
  }

  // ---------------- Filter Tabs with AppTheme.primaryGradient ----------------
  Widget _buildTabs(TechPalette p) {
    return Obx(() {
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
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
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
                        borderRadius: BorderRadius.circular(10),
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
          },
        ),
      );
    });
  }

  // ---------------- Ticket Card ----------------
  Widget _buildTicketCard(TechPalette p, TechSupportTicketModel ticket) {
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
            // Top Row: Code + Priority + Status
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
                    color: ticket.priorityColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: ticket.priorityColor.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    TechnicianL10n.displayPriority(ticket.priority).toUpperCase(),
                    style: TextStyle(
                      color: ticket.priorityColor,
                      fontSize: 8.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: ticket.statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: ticket.statusColor.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    TechnicianL10n.displayTicketStatus(ticket.status).toUpperCase(),
                    style: TextStyle(
                      color: ticket.statusColor,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Subject
            Text(
              ticket.subject,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            // Description preview
            Text(
              ticket.description,
              style: TextStyle(color: p.textSecondary, fontSize: 11),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),

            Divider(color: p.divider, height: 1),
            const SizedBox(height: 8),

            // Bottom metadata: category, replies count & date
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    TechnicianL10n.displayTicketCategory(ticket.category),
                    style: TextStyle(color: p.textBody, fontSize: 10),
                  ),
                ),
                const Spacer(),
                if (ticket.messages.isNotEmpty) ...[
                  Icon(Icons.chat_bubble_outline_rounded, color: p.textSubtle, size: 12),
                  const SizedBox(width: 4),
                  Text(
                    '${ticket.messages.length}',
                    style: TextStyle(color: p.textSubtle, fontSize: 10),
                  ),
                  const SizedBox(width: 10),
                ],
                Row(
                  children: [
                    Text(
                      'view_thread'.tr,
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
}
