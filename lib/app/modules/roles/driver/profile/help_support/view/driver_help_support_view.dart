import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../../utils/driver_l10n.dart';
import '../controller/driver_help_support_controller.dart';
import '../model/help_support_models.dart';

class DriverHelpSupportView extends GetView<DriverHelpSupportController> {
  const DriverHelpSupportView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    final ScrollController scrollController = ScrollController();
    final GlobalKey guidesKey = GlobalKey();
    final GlobalKey faqsKey = GlobalKey();

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _buildHeader(context, p),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppTheme.gradientBlue),
                  );
                }

                final content = controller.helpContent.value;

                return RefreshIndicator(
                  color: AppTheme.gradientBlue,
                  backgroundColor: p.cardBg,
                  onRefresh: controller.onRefresh,
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: [
                      // 2. Red Transit Emergency SOS Hero Banner
                      _buildEmergencySosBanner(content.contact, p),
                      const SizedBox(height: 16),

                // 3. Quick Help 3-Tiles Grid
                _buildQuickActionTiles(
                  p: p,
                  onFaqsTap: () {
                    Scrollable.ensureVisible(
                      faqsKey.currentContext!,
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                    );
                  },
                  onGuidesTap: () {
                    Scrollable.ensureVisible(
                      guidesKey.currentContext!,
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                    );
                  },
                  onVideosTap: controller.openVideoAcademy,
                  videoCount: content.videoAcademy?.videos.length ?? 4,
                ),
                const SizedBox(height: 20),

                // 4. Standard Operating Procedures & Guides (4 Cards)
                Container(key: guidesKey),
                _buildSopGuidesSection(content.guides, p),
                const SizedBox(height: 20),

                // 5. Frequently Asked Questions (FAQs) Accordion with Live Search
                Container(key: faqsKey),
                _buildFaqsSection(p),
                const SizedBox(height: 20),

                // 6. Recent Support Tickets Preview
                _buildRecentTicketsSection(p),
                const SizedBox(height: 32),
              ],
            ),
          );
        }),
      ),
    ],
  ),
),
);
}

  // ---------------- 1. Header ----------------
  Widget _buildHeader(BuildContext context, DriverPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: controller.onBackPressed,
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
                    'driver_help_title'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    'driver_help_subtitle'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Action CTA Buttons Row
        Row(
          children: [
            // Raise Support Ticket Button (AppTheme.primaryGradient)
            Expanded(
              flex: 3,
              child: GestureDetector(
                onTap: controller.openRaiseTicketModal,
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.gradientBlue.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_circle_outline, color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'raise_support_ticket'.tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // View Ticket History Button
            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: controller.openSupportHistory,
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.border),
                    boxShadow: p.cardShadows,
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history_outlined, color: p.textSecondary, size: 16),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'ticket_history'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
    );
  }

  // ---------------- 2. Emergency SOS Hero Banner ----------------
  Widget _buildEmergencySosBanner(DriverContactInfo contact, DriverPalette p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF2A1015) : p.redPillBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE53935).withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE53935).withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFE53935).withValues(alpha: 0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.phone_in_talk_rounded, color: Colors.white, size: 24),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE53935).withValues(alpha: p.isDark ? 0.25 : 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        DriverL10n.localizeHelpFallback(contact.badge).toUpperCase(),
                        style: TextStyle(
                          color: p.isDark ? const Color(0xFFFF8A80) : p.redText,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      contact.title,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DriverL10n.localizeHelpFallback(contact.description),
                      style: TextStyle(
                        color: p.isDark ? const Color(0xFFFFCDD2) : p.redText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Call Control Room Button
          GestureDetector(
            onTap: controller.callEmergencySOS,
            child: Container(
              width: double.infinity,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFE53935),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.call, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      DriverL10n.localizeHelpFallback(contact.ctaText),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- 3. Quick Action 3-Tiles ----------------
  Widget _buildQuickActionTiles({
    required DriverPalette p,
    required VoidCallback onFaqsTap,
    required VoidCallback onGuidesTap,
    required VoidCallback onVideosTap,
    required int videoCount,
  }) {
    final tiles = [
      {
        'label': 'faqs'.tr,
        'sub': 'faqs_sub'.tr,
        'icon': Icons.help_outline_rounded,
        'color': p.blueText,
        'onTap': onFaqsTap,
      },
      {
        'label': 'user_guides'.tr,
        'sub': 'user_guides_sub'.tr,
        'icon': Icons.menu_book_outlined,
        'color': AppTheme.gradientPink,
        'onTap': onGuidesTap,
      },
      {
        'label': 'video_tutorials'.tr,
        'sub': '$videoCount ${'videos'.tr}',
        'icon': Icons.play_circle_outline_rounded,
        'color': p.greenText,
        'onTap': onVideosTap,
      },
    ];

    return Row(
      children: tiles.map((t) {
        final label = t['label'] as String;
        final sub = t['sub'] as String;
        final icon = t['icon'] as IconData;
        final color = t['color'] as Color;
        final onTap = t['onTap'] as VoidCallback;

        return Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              decoration: BoxDecoration(
                color: p.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.border),
                boxShadow: p.cardShadows,
              ),
              child: Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Icon(icon, color: color, size: 20),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: TextStyle(color: p.textSubtle, fontSize: 10),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ---------------- 4. SOP Guides Section ----------------

  Widget _buildSopGuidesSection(List<DriverGuideItem> guides, DriverPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Heading
        Row(
          children: [
            Expanded(
              child: Text(
                'sop_and_guides'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 3),

        Text(
          'sop_and_guides_sub'.tr,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: p.textSubtle,
            fontSize: 11,
          ),
        ),

        const SizedBox(height: 10),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.15,
          ),
          itemCount: guides.length,
          itemBuilder: (context, index) {
            final guide = guides[index];
            final hasPdf = guide.hasPdf;

            return GestureDetector(
              onTap: () => controller.openSopGuide(guide),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.border),
                  boxShadow: p.cardShadows,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon and PDF/SOP Badge
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: guide.iconColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            guide.iconData,
                            color: guide.iconColor,
                            size: 18,
                          ),
                        ),

                        const Spacer(),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: hasPdf
                                ? p.greenPillBg
                                : p.subtleOverlay,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: hasPdf
                                  ? p.green.withValues(alpha: 0.3)
                                  : p.border,
                            ),
                          ),
                          child: Text(
                            hasPdf ? 'PDF' : 'drv_sop_badge'.tr,
                            maxLines: 1,
                            style: TextStyle(
                              color: hasPdf
                                  ? p.greenText
                                  : p.textMuted,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Guide Title
                    Text(
                      DriverL10n.localizeHelpFallback(guide.title),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 2),

                    // Guide Description
                    Text(
                      DriverL10n.localizeHelpFallback(guide.desc),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textSubtle,
                        fontSize: 10,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Bottom Action Row
                    Row(
                      children: [
                        if (hasPdf) ...[
                          Icon(
                            Icons.download_rounded,
                            color: p.blueSoftText,
                            size: 12,
                          ),

                          const SizedBox(width: 4),

                          Expanded(
                            child: Text(
                              'download_read_sop'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              softWrap: false,
                              style: TextStyle(
                                color: p.blueSoftText,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(width: 2),

                          Icon(
                            Icons.open_in_new_rounded,
                            color: p.blueSoftText,
                            size: 11,
                          ),
                        ] else ...[
                          Expanded(
                            child: Text(
                              'no_pdf_attached'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textSubtle,
                                fontSize: 9.5,
                              ),
                            ),
                          ),

                          Icon(
                            Icons.chevron_right,
                            color: p.iconMuted,
                            size: 14,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ---------------- 5. FAQs Accordion Section ----------------
  Widget _buildFaqsSection(DriverPalette p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.question_answer_outlined, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'driver_faqs_title'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'driver_faqs_sub'.tr,
                      style: TextStyle(color: p.textSubtle, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Search Box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.border),
            ),
            child: TextField(
              onChanged: controller.onSearchChanged,
              style: TextStyle(color: p.textPrimary, fontSize: 12.5),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                hintText: 'search_help_topics'.tr,
                hintStyle: TextStyle(color: p.textSubtle, fontSize: 12),
                prefixIcon: Icon(Icons.search, color: p.textSubtle, size: 18),
                prefixIconConstraints: const BoxConstraints(minWidth: 26, minHeight: 18),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // FAQs Accordion
          Obx(() {
            final faqs = controller.filteredFaqs;
            final openIdx = controller.openFaqIndex.value;

            if (faqs.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'no_faqs_match'.tr,
                    style: TextStyle(color: p.textSubtle, fontSize: 12),
                  ),
                ),
              );
            }

            return Column(
              children: faqs.asMap().entries.map((entry) {
                final idx = entry.key;
                final faq = entry.value;
                final isOpen = openIdx == idx;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isOpen ? p.fieldBg : (p.isDark ? const Color(0xFF13131C) : p.fieldBg.withValues(alpha: 0.6)),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isOpen ? AppTheme.gradientBlue.withValues(alpha: 0.5) : p.border,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => controller.toggleFaq(idx),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  DriverL10n.localizeHelpFallback(faq.question),
                                  style: TextStyle(
                                    color: isOpen ? p.textPrimary : p.textSecondary,
                                    fontSize: 12.5,
                                    fontWeight: isOpen ? FontWeight.bold : FontWeight.w500,
                                  ),
                                ),
                              ),
                              Icon(
                                isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                color: isOpen ? AppTheme.gradientBlue : p.textSubtle,
                                size: 18,
                              ),
                            ],
                          ),
                          if (isOpen) ...[
                            const SizedBox(height: 8),
                            Divider(color: p.divider, height: 1),
                            const SizedBox(height: 8),
                            Text(
                              DriverL10n.localizeHelpFallback(faq.answer),
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 11.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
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

  // ---------------- 6. Recent Support Tickets Preview ----------------

  Widget _buildRecentTicketsSection(DriverPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Heading
        Row(
          children: [
            Expanded(
              child: Text(
                'my_support_tickets'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: controller.openSupportHistory,
              child: Text(
                'view_all'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.blueText,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Obx(() {
          if (controller.isLoadingTickets.value) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: CircularProgressIndicator(
                  color: AppTheme.gradientBlue,
                ),
              ),
            );
          }

          final tickets = controller.recentTickets;

          if (tickets.isEmpty) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: p.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.border),
                boxShadow: p.cardShadows,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.confirmation_number_outlined,
                      color: p.iconMuted,
                      size: 36,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'no_support_tickets_yet'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tickets.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final ticket = tickets[index];

              return GestureDetector(
                onTap: () => controller.openTicketDetails(ticket),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.border),
                    boxShadow: p.cardShadows,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Ticket Icon
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: ticket.statusColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.confirmation_number_outlined,
                          color: ticket.statusColor,
                          size: 18,
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Ticket Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Ticket Code and Status
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    ticket.code,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.blueText,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 6),

                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ticket.statusColor.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      _getStatusLabel(ticket.status),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: ticket.statusColor,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 4),

                            // Category
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: p.subtleOverlay,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _getCategoryLabel(ticket.category),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.textSecondary,
                                  fontSize: 9.5,
                                ),
                              ),
                            ),

                            const SizedBox(height: 4),

                            // Subject
                            Text(
                              ticket.subject,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            if (ticket.createdAt != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                ticket.createdAt!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.textSubtle,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Arrow
                      Icon(
                        Icons.chevron_right,
                        color: p.textSubtle,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ],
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
}
