import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../utils/advertiser_palette.dart';
import '../controllers/advertiser_support_history_controller.dart';

class AdvertiserSupportHistoryView extends GetView<AdvertiserSupportHistoryController> {
  const AdvertiserSupportHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.adv;
    final c = Get.isRegistered<AdvertiserSupportHistoryController>()
        ? Get.find<AdvertiserSupportHistoryController>()
        : Get.put(AdvertiserSupportHistoryController());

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
                color: const Color(0xFF3B82F6),
                backgroundColor: p.cardBg,
                child: Obx(() {
                  if (c.isLoading.value) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFF3B82F6)));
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
                                  color: p.elevatedBg,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: p.cardBorder),
                                ),
                                child: Icon(Icons.inbox_rounded, color: p.textMuted, size: 28),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'no_tickets_match_filter'.tr,
                                style: TextStyle(color: p.textSecondary, fontSize: 12),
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

  Widget _buildTopAppBar(BuildContext context, AdvertiserSupportHistoryController c) {
    final p = context.adv;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(bottom: BorderSide(color: p.divider, width: 1)),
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
                  'support_tickets_history_title'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'support_history_desc'.tr,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 10.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: p.iconPrimary, size: 20),
            onPressed: c.loadTickets,
            tooltip: 'refresh_content'.tr,
          ),
          const SizedBox(width: 6),
          Container(
            height: 36,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ElevatedButton.icon(
              onPressed: () => Get.toNamed(Routes.ADVERTISER_RAISE_TICKET)?.then((_) => c.loadTickets()),
              icon: const Icon(Icons.add_rounded, color: Colors.white, size: 15),
              label: Text(
                'raise_ticket'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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

  Widget _buildFilterHeader(BuildContext context, AdvertiserSupportHistoryController c) {
    final p = context.adv;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: [
          // Search Input
          Container(
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.cardBorder, width: 1.2),
            ),
            child: TextField(
              controller: c.searchController,
              onChanged: (val) => c.setSearch(val),
              style: TextStyle(color: p.textPrimary, fontSize: 12.5),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search_rounded, color: p.textMuted, size: 18),
                hintText: 'search_support_tickets_hint'.tr,
                hintStyle: TextStyle(color: p.textMuted, fontSize: 11.5),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                suffixIcon: Obx(
                  () => c.searchQuery.value.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear_rounded, color: p.textMuted, size: 16),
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
                          color: isSelected ? null : p.cardBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? Colors.transparent : p.cardBorder,
                          ),
                          boxShadow: isSelected ? null : p.cardShadows,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          tab['label']!,
                          style: TextStyle(
                            color: isSelected ? Colors.white : p.textSecondary,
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

  Widget _buildTicketCard(BuildContext context, AdvertiserSupportHistoryController c, Map<String, dynamic> ticket) {
    final p = context.adv;
    final rawStatus = (ticket['status'] ?? 'open').toString();
    final statusColor = c.getStatusColor(rawStatus);
    final statusLabel = c.getStatusLabel(rawStatus);

    final code = ticket['code'] ?? ticket['id'] ?? 'ticket_fallback_label'.tr;
    final subject = ticket['subject'] ?? 'no_subject_fallback'.tr;
    final category = c.getCategoryLabel(ticket['category']?.toString());
    final desc = ticket['description'] ?? '';
    final createdAt = ticket['createdAt'] ?? ticket['created_at'] ?? '';

    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showTicketDetailsDialog(context, c, ticket),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Code, Category, Status Badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: p.elevatedBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: p.cardBorder),
                      ),
                      child: Icon(Icons.support_agent_rounded, color: p.blueText, size: 16),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        code.toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.blueText,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              statusLabel,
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
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Subject Title
                Text(
                  subject.toString(),
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                // Description
                if (desc.toString().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    desc.toString(),
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 11,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 10),

                // Date & View Details Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      createdAt.toString().isNotEmpty ? createdAt.toString().split('T').first : '',
                      style: TextStyle(color: p.textMuted, fontSize: 10),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: p.elevatedBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: p.cardBorder),
                        ),
                        child: Text(
                          category.toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textSecondary, fontSize: 9.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Global Pagination Controls matching Admin panel AdvertiserSupportHistoryPage
  Widget _buildPaginationControls(BuildContext context, AdvertiserSupportHistoryController c) {
    final p = context.adv;
    return Obx(() {
      final total = c.filteredTickets.length;
      if (total == 0) return const SizedBox.shrink();

      final current = c.currentPage.value;
      final totalPages = c.totalPages;
      final start = c.paginationStartIndex;
      final end = c.paginationEndIndex;

      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          children: [
            // Row 1: Showing X - Y of Z tickets and Per-Page Dropdown
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'showing_tickets_pagination'.trParams({
                      'start': start.toString(),
                      'end': end.toString(),
                      'total': total.toString(),
                    }),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textSecondary, fontSize: 11),
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: p.fieldBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: p.cardBorder),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: c.pageSize.value,
                          dropdownColor: p.dialogBg,
                          style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                          items: c.pageSizeOptions.map((size) {
                            return DropdownMenuItem<int>(
                              value: size,
                              child: Text('$size ${'per_page'.tr}'),
                            );
                          }).toList(),
                          onChanged: (newSize) {
                            if (newSize != null) c.setPageSize(newSize);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Divider(color: p.divider, height: 1),
            const SizedBox(height: 10),

            // Row 2: Page Navigation Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Previous Button
                IconButton(
                  onPressed: current > 1 ? c.prevPage : null,
                  icon: const Icon(Icons.chevron_left_rounded, size: 20),
                  color: p.blueText,
                  disabledColor: p.textMuted,
                  tooltip: 'previous'.tr,
                ),

                // Page Number Chips
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(totalPages, (i) {
                    final pageNum = i + 1;
                    // Show up to 5 page chips around current
                    if (totalPages > 5 && (pageNum < current - 2 || pageNum > current + 2)) {
                      if (pageNum == 1 || pageNum == totalPages) {
                        // show edge
                      } else {
                        return const SizedBox.shrink();
                      }
                    }

                    final isCurrent = pageNum == current;
                    return GestureDetector(
                      onTap: () => c.setPage(pageNum),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          gradient: isCurrent ? AppTheme.primaryGradient : null,
                          color: isCurrent ? null : p.fieldBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isCurrent ? Colors.transparent : p.cardBorder,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$pageNum',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isCurrent ? Colors.white : p.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                // Next Button
                IconButton(
                  onPressed: current < totalPages ? c.nextPage : null,
                  icon: const Icon(Icons.chevron_right_rounded, size: 20),
                  color: p.blueText,
                  disabledColor: p.textMuted,
                  tooltip: 'next'.tr,
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  void _showTicketDetailsDialog(
    BuildContext context,
    AdvertiserSupportHistoryController c,
    Map<String, dynamic> ticket,
  ) {
    final p = context.adv;
    final rawStatus = (ticket['status'] ?? 'open').toString();
    final statusColor = c.getStatusColor(rawStatus);
    final statusLabel = c.getStatusLabel(rawStatus);

    final code = ticket['code'] ?? ticket['id'] ?? 'ticket_fallback_label'.tr;
    final subject = ticket['subject'] ?? 'no_subject_fallback'.tr;
    final category = c.getCategoryLabel(ticket['category']?.toString());
    final priority = c.getPriorityLabel(ticket['priority']?.toString());
    final desc = ticket['description'] ?? 'no_description_provided'.tr;
    final attachments = ticket['attachments'];
    final ticketId = (ticket['id'] ?? ticket['code'] ?? '').toString();
    final isClosed = rawStatus.toLowerCase() == 'closed';

    c.replyController.clear();
    c.loadTicketMessages(ticketId);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.sheetBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.85),
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with Code and Close
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        code.toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.blueText,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: p.iconSecondary),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Subject
                Text(
                  subject.toString(),
                  style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                // Badges Row
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                      ),
                      child: Text(statusLabel, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.elevatedBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.cardBorder),
                      ),
                      child: Text('${'category'.tr}: $category', style: TextStyle(color: p.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.amberPillBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.35)),
                      ),
                      child: Text('${'priority'.tr}: $priority', style: TextStyle(color: p.amberText, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(color: p.divider),
                const SizedBox(height: 10),

                // Description
                Text(
                  'issue_description'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  desc.toString(),
                  style: TextStyle(color: p.textBody, fontSize: 12.5, height: 1.4),
                ),
                const SizedBox(height: 16),

                // Attachments if any
                if (attachments is List && attachments.isNotEmpty) ...[
                  Text(
                    'attach_evidence_files_documents'.tr,
                    style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: attachments.map((att) {
                      final fn = att is Map ? (att['fileName'] ?? 'document_fallback'.tr) : att.toString();
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: p.bluePillBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: p.blue),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.attach_file_rounded, color: p.blueText, size: 14),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                fn.toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.blueText, fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],

                // Two-Way Conversation Thread (matches TicketConversation.jsx)
                Text(
                  'view_conversation'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Obx(() {
                  if (c.isLoadingMessages.value) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF3B82F6)))),
                    );
                  }
                  if (c.activeMessages.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: p.fieldBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.cardBorder),
                      ),
                      child: Text(
                        'no_messages_yet'.tr,
                        style: TextStyle(color: p.textMuted, fontSize: 11.5),
                      ),
                    );
                  }
                  return Column(
                    children: c.activeMessages.map((msg) {
                      final bodyText = (msg['body'] ?? msg['message'] ?? '').toString();
                      final senderObj = msg['sender'] is Map ? msg['sender'] as Map : null;
                      final senderName = (senderObj?['name'] ?? msg['senderName'] ?? msg['sender_role'] ?? '').toString();
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: p.fieldBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: p.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (senderName.isNotEmpty) ...[
                              Text(
                                senderName,
                                style: TextStyle(color: p.blueText, fontSize: 10.5, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 3),
                            ],
                            Text(
                              bodyText,
                              style: TextStyle(color: p.textPrimary, fontSize: 12, height: 1.35),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                }),
                if (!isClosed) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: c.replyController,
                          style: TextStyle(color: p.textPrimary, fontSize: 12),
                          decoration: InputDecoration(
                            hintText: 'type_message_hint'.tr,
                            hintStyle: TextStyle(color: p.textMuted, fontSize: 11.5),
                            filled: true,
                            fillColor: p.fieldBg,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: p.cardBorder),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: p.cardBorder),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Obx(
                        () => IconButton(
                          onPressed: c.isSendingReply.value ? null : () => c.sendTicketReply(ticketId),
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0xFF3B82F6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: c.isSendingReply.value
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),

                // Close Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: p.cardBorder),
                      backgroundColor: p.elevatedBg,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      'close'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }
}
