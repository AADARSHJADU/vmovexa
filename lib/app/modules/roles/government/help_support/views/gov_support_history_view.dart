import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/government/utils/gov_palette.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/widgets/custom_back_button.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import '../controllers/gov_support_history_controller.dart';

class GovSupportHistoryView extends GetView<GovSupportHistoryController> {
  const GovSupportHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.gov;
    final c = Get.isRegistered<GovSupportHistoryController>()
        ? Get.find<GovSupportHistoryController>()
        : Get.put(GovSupportHistoryController());

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            _buildTopAppBar(context, c),

            // Search Bar & Filter Tabs
            _buildFilterHeader(context, c),

            // Tickets List & Pagination Area
            Expanded(
              child: RefreshIndicator(
                onRefresh: c.loadTickets,
                color: p.blue,
                backgroundColor: p.cardBg,
                child: Obx(() {
                  if (c.isLoading.value) {
                    return Center(child: CircularProgressIndicator(color: p.blue));
                  }

                  final list = c.paginatedTickets;
                  if (c.filteredTickets.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      children: [
                        const SizedBox(height: 80),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: p.cardBg,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: p.borderStrong),
                                  boxShadow: p.cardShadows,
                                ),
                                child: Icon(Icons.inbox_rounded, color: p.iconMuted, size: 28),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'gov_help.no_tickets_found'.tr,
                                style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'gov_help.no_tickets_desc'.tr,
                                style: TextStyle(color: p.textMuted, fontSize: 11),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Column(
                      children: [
                        // Tickets Card List
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: list.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 10),
                          itemBuilder: (ctx, idx) {
                            final ticket = list[idx];
                            return _buildTicketCard(context, c, ticket);
                          },
                        ),
                        const SizedBox(height: 16),

                        // Global Pagination Controls
                        _buildPaginationControls(context, c),
                        const SizedBox(height: 24),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppBar(BuildContext context, GovSupportHistoryController c) {
    final p = context.gov;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(bottom: BorderSide(color: p.border, width: 1)),
      ),
      child: Row(
        children: [
          const CustomBackButton(),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'gov_help.history_title'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'gov_help.history_desc'.tr,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 10.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: p.iconSecondary, size: 20),
            onPressed: c.loadTickets,
            tooltip: 'refresh_content'.tr,
          ),
          const SizedBox(width: 4),
          Container(
            height: 34,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ElevatedButton.icon(
              onPressed: () => Get.toNamed(Routes.GOV_RAISE_TICKET),
              icon: const Icon(Icons.add_rounded, color: Colors.white, size: 15),
              label: Text(
                'gov_help.raise_ticket'.tr,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterHeader(BuildContext context, GovSupportHistoryController c) {
    final p = context.gov;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: [
          // Search Input
          Container(
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.cardBorder, width: 1.2),
              boxShadow: p.cardShadows,
            ),
            child: TextField(
              controller: c.searchController,
              onChanged: (val) => c.setSearch(val),
              style: TextStyle(color: p.textPrimary, fontSize: 12.5),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search_rounded, color: p.iconMuted, size: 18),
                hintText: 'gov_help.search_tickets_ph'.tr,
                hintStyle: TextStyle(color: p.textSubtle, fontSize: 11.5),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                suffixIcon: Obx(
                  () => c.searchQuery.value.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear_rounded, color: p.iconMuted, size: 16),
                          onPressed: c.clearSearch,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Status Filter Tabs
          Obx(() {
            final active = c.activeTab.value;
            final tabs = [
              {'id': 'All', 'label': 'tab_all'.tr},
              {'id': 'Open', 'label': 'tab_open'.tr},
              {'id': 'Resolved', 'label': 'tab_resolved'.tr},
              {'id': 'Closed', 'label': 'tab_closed'.tr},
            ];

            return Row(
              children: tabs.map((tab) {
                final isSelected = active == tab['id'];
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: GestureDetector(
                      onTap: () => c.setTab(tab['id']!),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          gradient: isSelected ? AppTheme.primaryGradient : null,
                          color: isSelected ? null : p.elevatedBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? Colors.transparent : p.borderStrong,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          tab['label']!,
                          style: TextStyle(
                            color: isSelected ? Colors.white : p.textMuted,
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTicketCard(BuildContext context, GovSupportHistoryController c, Map<String, dynamic> ticket) {
    final p = context.gov;
    final code = ticket['code'] ?? ticket['id'] ?? 'ticket'.tr.toUpperCase();
    final subject = ticket['subject'] ?? 'untitled_support_ticket'.tr;
    final category = ticket['category'] != null ? c.getCategoryLabel(ticket['category'].toString()) : 'category_general'.tr;
    final priority = (ticket['priority'] ?? 'medium').toString().toLowerCase();
    final status = (ticket['status'] ?? 'open').toString().toLowerCase();
    final createdAt = ticket['createdAt']?.toString() ?? ticket['created_at']?.toString() ?? '';

    // Status colors
    Color statusBg = p.elevatedBg;
    Color statusColor = p.textMuted;
    Color statusBorder = p.borderStrong;
    String statusText = 'wo_status_unknown'.tr.toUpperCase();

    if (status == 'open') {
      statusBg = p.bluePillBg;
      statusColor = p.blueText;
      statusBorder = p.blue.withValues(alpha: 0.3);
      statusText = 'tab_open'.tr.toUpperCase();
    } else if (status == 'in_progress') {
      statusBg = p.bluePillBg;
      statusColor = p.blueText;
      statusBorder = p.blue.withValues(alpha: 0.3);
      statusText = 'status_in_progress'.tr.toUpperCase();
    } else if (status == 'pending') {
      statusBg = p.amberPillBg;
      statusColor = p.amberText;
      statusBorder = p.amber.withValues(alpha: 0.3);
      statusText = 'pending'.tr.toUpperCase();
    } else if (status == 'resolved') {
      statusBg = p.greenPillBg;
      statusColor = p.greenText;
      statusBorder = p.green.withValues(alpha: 0.3);
      statusText = 'tab_resolved'.tr.toUpperCase();
    } else if (status == 'closed') {
      statusBg = p.subtleOverlay;
      statusColor = p.textMuted;
      statusBorder = p.borderStrong;
      statusText = 'tab_closed'.tr.toUpperCase();
    }

    // Priority colors
    Color priorityColor = p.amberText;
    if (priority == 'urgent') priorityColor = p.redText;
    if (priority == 'high') priorityColor = const Color(0xFFF97316);
    if (priority == 'low') priorityColor = p.greenText;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Code & Badges
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '#$code',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.blueText,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Priority Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: priorityColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: priorityColor.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        _getPriorityLabel(priority),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: priorityColor,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),

                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: statusBorder),
                      ),
                      child: Text(
                        statusText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Subject
          Text(
            subject,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          // Category & Date Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.folder_outlined, color: p.iconMuted, size: 13),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.textMuted, fontSize: 10.5),
                      ),
                    ),
                  ],
                ),
              ),
              if (createdAt.isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: Text(
                    createdAt.length > 10 ? createdAt.substring(0, 10) : createdAt,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textSubtle, fontSize: 10),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationControls(BuildContext context, GovSupportHistoryController c) {
    final p = context.gov;
    return Obx(() {
      final total = c.totalPages;
      final current = c.effectivePage;
      final totalItems = c.filteredTickets.length;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.cardBorder, width: 1.1),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                '${c.paginationStartIndex}-${c.paginationEndIndex} ${'gov_reports.of'.tr} $totalItems',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textMuted, fontSize: 11),
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.chevron_left_rounded, color: p.iconSecondary, size: 20),
                  onPressed: current > 1 ? c.prevPage : null,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 12),
                Text(
                  '$current / $total',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: Icon(Icons.chevron_right_rounded, color: p.iconSecondary, size: 20),
                  onPressed: current < total ? c.nextPage : null,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  String _getPriorityLabel(String p) {
    switch (p.toLowerCase()) {
      case 'urgent':
        return 'urgent'.tr.toUpperCase();
      case 'critical':
        return 'critical'.tr.toUpperCase();
      case 'high':
        return 'high'.tr.toUpperCase();
      case 'medium':
        return 'medium'.tr.toUpperCase();
      case 'low':
        return 'low'.tr.toUpperCase();
      default:
        return p.toUpperCase();
    }
  }
}
