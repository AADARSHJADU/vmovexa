import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controller/driver_ticket_conversation_controller.dart';
import '../model/help_support_models.dart';

class DriverTicketConversationView extends GetView<DriverTicketConversationController> {
  const DriverTicketConversationView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Obx(() {
          final ticket = controller.ticket.value;
          final isClosed = ticket != null && (ticket.isClosed || ticket.isResolved);

          return Column(
            children: [
              // Header
              _buildHeader(ticket, p),
              Divider(color: p.divider, height: 1),

              // Conversation Messages Thread
              Expanded(
                child: controller.isLoading.value && ticket == null
                    ? const Center(
                        child: CircularProgressIndicator(color: AppTheme.gradientBlue),
                      )
                    : RefreshIndicator(
                        color: AppTheme.gradientBlue,
                        backgroundColor: p.cardBg,
                        onRefresh: controller.fetchTicketDetails,
                        child: ListView(
                          controller: controller.scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          children: [
                            if (ticket != null) ...[
                              // Original ticket description card
                              _buildTicketSummaryCard(ticket, p),
                              const SizedBox(height: 16),
                            ],

                            // Messages list
                            if (ticket != null && ticket.messages.isNotEmpty) ...[
                              ...ticket.messages.map((msg) => _buildMessageBubble(msg, p)),
                            ] else if (!controller.isLoading.value) ...[
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 24),
                                  child: Text(
                                    'no_messages_yet'.tr,
                                    style: TextStyle(color: p.textSubtle, fontSize: 12),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
              ),

              // Pending Attachments Bar
              if (controller.pendingFiles.isNotEmpty) _buildPendingAttachmentsBar(p),

              // Closed notice or Reply Composer
              if (isClosed)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  color: p.elevatedBg,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_outline, color: p.textMuted, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'ticket_closed_notice'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                )
              else
                _buildComposer(p),
            ],
          );
        }),
      ),
    );
  }

  // ---------------- Header ----------------
  Widget _buildHeader(DriverSupportTicketModel? ticket, DriverPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: p.cardBg,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: p.fieldBg,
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
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        ticket?.code ?? '#TKT',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.blueText,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (ticket != null) ...[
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
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  ticket?.subject ?? 'support_ticket'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (ticket != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
              decoration: BoxDecoration(
                color: ticket.statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: ticket.statusColor.withValues(alpha: 0.3)),
              ),
              child: Text(
                _getStatusLabel(ticket.status),
                style: TextStyle(
                  color: ticket.statusColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- Ticket Summary Card ----------------
  Widget _buildTicketSummaryCard(DriverSupportTicketModel ticket, DriverPalette p) {
    return Container(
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: ticket.priorityColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${'priority'.tr.toUpperCase()}: ${_getPriorityLabel(ticket.priority).toUpperCase()}',
                  style: TextStyle(
                    color: ticket.priorityColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (ticket.createdAt != null)
                Text(
                  ticket.createdAt!,
                  style: TextStyle(color: p.textSubtle, fontSize: 10),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ticket.subject,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (ticket.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              ticket.description,
              style: TextStyle(color: p.textSecondary, fontSize: 12, height: 1.4),
            ),
          ],
          if (ticket.attachments.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildAttachmentsPreview(ticket.attachments, p),
          ],
        ],
      ),
    );
  }

  // ---------------- Message Bubble ----------------
  Widget _buildMessageBubble(TicketMessageModel msg, DriverPalette p) {
    final isDriver = !msg.isStaff;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isDriver ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isDriver) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: p.bluePillBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Icon(Icons.headset_mic_outlined, color: p.blueText, size: 16),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: isDriver ? AppTheme.primaryGradient : null,
                color: isDriver ? null : p.cardBg,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(14),
                  topRight: const Radius.circular(14),
                  bottomLeft: Radius.circular(isDriver ? 14 : 2),
                  bottomRight: Radius.circular(isDriver ? 2 : 14),
                ),
                border: isDriver ? null : Border.all(color: p.border),
                boxShadow: p.cardShadows ??
                    [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
              ),
              child: Column(
                crossAxisAlignment: isDriver ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  // Sender name row
                  if (!isDriver)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            msg.senderName ?? '',
                            style: TextStyle(
                              color: p.blueText,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: p.bluePillBg,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              'noc_tech_support'.tr,
                              style: TextStyle(color: p.blueText, fontSize: 8, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Message body
                  Text(
                    msg.body,
                    style: TextStyle(
                      color: isDriver ? Colors.white : p.textPrimary,
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),

                  // Message attachments
                  if (msg.attachments.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _buildAttachmentsPreview(msg.attachments, p),
                  ],

                  // Time
                  if (msg.createdAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      msg.formattedTime,
                      style: TextStyle(
                        color: isDriver ? Colors.white70 : p.textSubtle,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isDriver) const SizedBox(width: 8),
        ],
      ),
    );
  }

  // ---------------- Attachments Preview ----------------
  Widget _buildAttachmentsPreview(List<SupportAttachmentModel> attachments, DriverPalette p) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: attachments.map((att) {
        final fullUrl = ApiConstants.resolveFileUrl(att.url);
        final isImg = att.isImage;

        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 80,
            height: 80,
            color: p.fieldBg,
            child: isImg && fullUrl.isNotEmpty
                ? Image.network(
                    fullUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: Icon(Icons.broken_image, color: p.textSubtle, size: 24),
                    ),
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.insert_drive_file_outlined, color: p.textSecondary, size: 24),
                        const SizedBox(height: 4),
                        Text(
                          att.fileName ?? 'file_label'.tr,
                          style: TextStyle(color: p.textSecondary, fontSize: 8),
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

  // ---------------- Pending Attachments Bar ----------------
  Widget _buildPendingAttachmentsBar(DriverPalette p) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: p.cardBg,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: controller.pendingFiles.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, idx) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  controller.pendingFiles[idx],
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: -4,
                right: -4,
                child: GestureDetector(
                  onTap: () => controller.removePendingAttachment(idx),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, color: Colors.white, size: 12),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ---------------- Reply Composer ----------------
  Widget _buildComposer(DriverPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: p.cardBg,
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: Row(
        children: [
          // Attachment action
          PopupMenuButton<ImageSource>(
            icon: Icon(Icons.attach_file, color: p.textSecondary, size: 22),
            color: p.cardBg,
            onSelected: controller.pickAttachment,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: ImageSource.camera,
                child: Row(
                  children: [
                    const Icon(Icons.camera_alt_outlined, color: AppTheme.gradientBlue, size: 18),
                    const SizedBox(width: 8),
                    Text('camera'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: ImageSource.gallery,
                child: Row(
                  children: [
                    const Icon(Icons.image_outlined, color: AppTheme.gradientPink, size: 18),
                    const SizedBox(width: 8),
                    Text('gallery'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),

          // Message input field
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: p.border),
              ),
              child: TextField(
                controller: controller.messageController,
                style: TextStyle(color: p.textPrimary, fontSize: 13),
                maxLines: 3,
                minLines: 1,
                decoration: InputDecoration(
                  hintText: 'type_message_hint'.tr,
                  hintStyle: TextStyle(color: p.textSubtle, fontSize: 12.5),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Send button with AppTheme.primaryGradient
          GestureDetector(
            onTap: controller.sendReply,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.gradientBlue.withValues(alpha: 0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: controller.isSending.value
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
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
        return 'low'.tr;
      case 'medium':
        return 'medium'.tr;
      case 'high':
        return 'high'.tr;
      case 'critical':
        return 'critical'.tr;
      default:
        return priority;
    }
  }
}
