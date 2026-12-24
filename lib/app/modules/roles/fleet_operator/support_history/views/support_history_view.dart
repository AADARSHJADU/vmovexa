import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../controllers/support_history_controller.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../utils/fleet_op_palette.dart';

class SupportHistoryView extends GetView<SupportHistoryController> {
  const SupportHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const CustomBackButton(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'your_support_history'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const SizedBox(width: 40), // Spacer to balance back button
                ],
              ),
            ),

            // Search Bar & Filter Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: p.inputBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.inputBorder, width: 1.2),
                      ),
                      child: TextField(
                        controller: controller.searchController,
                        style: TextStyle(color: p.textPrimary, fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'search_support_tickets_hint'.tr,
                          hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          prefixIcon: Icon(Icons.search_rounded, color: p.textMuted, size: 20),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: p.cardBorder),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: Icon(Icons.filter_list_rounded, color: p.blue, size: 16),
                    label: Text('filter'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.blue, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Tabs capsule filter row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Obx(
                () => Row(
                  children: [
                    _buildTabItem(p, 'All'),
                    _buildTabItem(p, 'Open'),
                    _buildTabItem(p, 'Resolved'),
                    _buildTabItem(p, 'Closed'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Ticket Cards List
            Expanded(
              child: Obx(
                () {
                  if (controller.filteredTickets.isEmpty) {
                    return Center(
                      child: Text('no_support_tickets_found'.tr, style: TextStyle(color: p.textMuted, fontSize: 12)),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      ...controller.filteredTickets.map((t) => _buildTicketCard(p, t)),
                      const SizedBox(height: 20),

                      // Still need help footer card
                      _buildStillNeedHelpCard(p),
                      const SizedBox(height: 16),

                      // Secure Footer text line
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.lock_outline_rounded, color: p.textMuted, size: 12),
                          const SizedBox(width: 6),
                          Text(
                            'conversations_secure_confidential'.tr,
                            style: TextStyle(color: p.textMuted, fontSize: 9),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(FleetOpPalette p, String label) {
    bool isSelected = controller.activeFilter.value == label;
    String displayLabel;
    switch (label) {
      case 'All':
        displayLabel = 'all'.tr;
        break;
      case 'Open':
        displayLabel = 'ticket_open'.tr;
        break;
      case 'Resolved':
        displayLabel = 'ticket_resolved'.tr;
        break;
      case 'Closed':
        displayLabel = 'ticket_closed'.tr;
        break;
      default:
        displayLabel = label;
    }
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.filterTicketsByStatus(label),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            gradient: isSelected ? AppTheme.primaryGradient : null,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.gradientPink.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            displayLabel,
            style: TextStyle(
              color: isSelected ? Colors.white : p.textSecondary,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTicketCard(FleetOpPalette p, SupportTicket t) {
    Color badgeColor;
    Color badgeTextColor;
    String statusDisplay;
    switch (t.status) {
      case 'Open':
        badgeColor = p.bluePillBg;
        badgeTextColor = p.blueText;
        statusDisplay = 'ticket_open'.tr;
        break;
      case 'Resolved':
        badgeColor = p.greenPillBg;
        badgeTextColor = p.greenText;
        statusDisplay = 'ticket_resolved'.tr;
        break;
      case 'Closed':
        badgeColor = p.elevatedBg;
        badgeTextColor = p.textMuted;
        statusDisplay = 'ticket_closed'.tr;
        break;
      default:
        badgeColor = p.elevatedBg;
        badgeTextColor = p.textMuted;
        statusDisplay = t.status;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(t.icon),
          const SizedBox(width: 14),

          // Message details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t.id,
                      style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        statusDisplay,
                        style: TextStyle(color: badgeTextColor, fontSize: 8, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  t.title.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  t.subtitle,
                  style: TextStyle(color: p.textSecondary, fontSize: 11),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, color: p.textMuted, size: 10),
                    const SizedBox(width: 6),
                    Text(
                      t.date,
                      style: TextStyle(color: p.textMuted, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Icon(Icons.chevron_right_rounded, color: p.textMuted, size: 16),
        ],
      ),
    );
  }

  Widget _buildStillNeedHelpCard(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          SvgPicture.asset("assets/icons/fleet_operator_icons/helpSupportA.svg"),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'still_need_help'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'cant_find_answer_desc'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
