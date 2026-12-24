import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/modules/roles/technician/utils/tech_palette.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../../utils/technician_l10n.dart';
import '../controller/tech_ticket_conversation_controller.dart';
import '../model/tech_help_support_models.dart';

class TechTicketConversationView extends GetView<TechTicketConversationController> {
  const TechTicketConversationView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Obx(() {
          final ticket = controller.ticket.value;
          final isClosed = ticket != null && (ticket.isClosed || ticket.isResolved);

          return Column(
            children: [
              // Header
              _buildHeader(p, ticket),
              Divider(color: p.divider, height: 1),

              // Conversation Messages Thread
              Expanded(
                child: controller.isLoading.value && ticket == null
                    ? Center(
                        child: CircularProgressIndicator(color: p.blue),
                      )
                    : RefreshIndicator(
                        color: p.blue,
                        backgroundColor: p.cardBg,
                        onRefresh: controller.fetchTicketDetails,
                        child: ListView(
                          controller: controller.scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          children: [
                            if (ticket != null) ...[
                              _buildTicketSummaryCard(p, ticket),
                              const SizedBox(height: 16),
                            ],

                            // Messages list
                            if (ticket != null && ticket.messages.isNotEmpty) ...[
                              ...ticket.messages.map((msg) => _buildMessageBubble(p, msg)),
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
                      Icon(Icons.lock_outline, color: p.textSecondary, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'ticket_closed_notice'.tr,
                        style: TextStyle(color: p.textBody, fontSize: 12),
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
  Widget _buildHeader(TechPalette p, TechSupportTicketModel? ticket) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: p.cardBg,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: p.subtleOverlay,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.arrow_back, color: p.iconPrimary, size: 18),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        ticket?.code ?? 'ticket'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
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
                          color: ticket.statusColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: ticket.statusColor.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          TechnicianL10n.displayTicketStatus(ticket.status).toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ticket.statusColor,
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  ticket != null
                      ? TechnicianL10n.displayTicketCategory(ticket.category)
                      : 'hardware_support'.tr,
                  style: TextStyle(color: p.textSubtle, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: p.iconSecondary, size: 20),
            onPressed: controller.fetchTicketDetails,
          ),
        ],
      ),
    );
  }

  // ---------------- Summary Card ----------------
  Widget _buildTicketSummaryCard(TechPalette p, TechSupportTicketModel ticket) {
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
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: ticket.priorityColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${'priority'.tr}: ${TechnicianL10n.displayPriority(ticket.priority).toUpperCase()}',
                  style: TextStyle(
                    color: ticket.priorityColor,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              if (ticket.createdAt != null)
                Text(
                  ticket.createdAt!.length > 10
                      ? ticket.createdAt!.substring(0, 10)
                      : ticket.createdAt!,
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
          const SizedBox(height: 6),
          Text(
            ticket.description,
            style: TextStyle(color: p.textBody, fontSize: 12, height: 1.4),
          ),
          if (ticket.attachments.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildAttachmentStrip(p, ticket.attachments, isOnGradient: false),
          ],
        ],
      ),
    );
  }

  // ---------------- Message Bubble ----------------
  Widget _buildMessageBubble(TechPalette p, TechTicketMessageModel msg) {
    final isMe = msg.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe)
            Container(
              width: 28,
              height: 28,
              margin: const EdgeInsets.only(right: 8, bottom: 2),
              decoration: BoxDecoration(
                color: p.bluePillBg,
                shape: BoxShape.circle,
                border: Border.all(color: p.blue.withValues(alpha: 0.4)),
              ),
              child: Center(
                child: Icon(Icons.support_agent_rounded, color: p.blueText, size: 16),
              ),
            ),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: isMe ? AppTheme.primaryGradient : null,
                color: isMe ? null : p.cardBg,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
                border: isMe ? null : Border.all(color: p.border),
                boxShadow: isMe
                    ? [
                        BoxShadow(
                          color: AppTheme.gradientBlue.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : p.cardShadows,
              ),
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (!isMe) ...[
                    Text(
                      'vmovexa_support'.tr,
                      style: TextStyle(
                        color: p.blueText,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                  ],
                  Text(
                    msg.message,
                    style: TextStyle(
                      color: isMe ? Colors.white : p.textPrimary,
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                  if (msg.attachments.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _buildAttachmentStrip(p, msg.attachments, isOnGradient: isMe),
                  ],
                  if (msg.createdAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      msg.createdAt!.length > 16
                          ? msg.createdAt!.substring(11, 16)
                          : msg.createdAt!,
                      style: TextStyle(
                        color: isMe ? Colors.white70 : p.textSubtle,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isMe)
            Container(
              width: 28,
              height: 28,
              margin: const EdgeInsets.only(left: 8, bottom: 2),
              decoration: BoxDecoration(
                color: p.pinkPillBg,
                shape: BoxShape.circle,
                border: Border.all(color: p.pink.withValues(alpha: 0.4)),
              ),
              child: Center(
                child: Icon(Icons.build_rounded, color: p.pink, size: 14),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- Attachment Strip ----------------
  Widget _buildAttachmentStrip(
    TechPalette p,
    List<SupportAttachmentModel> atts, {
    required bool isOnGradient,
  }) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: atts.map((a) {
        final rawUrl = a.url;
        final resolved = rawUrl != null ? ApiConstants.resolveFileUrl(rawUrl) : null;
        if (resolved != null && (resolved.endsWith('.jpg') || resolved.endsWith('.png') || resolved.endsWith('.jpeg'))) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              resolved,
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 70,
                height: 70,
                color: p.subtleOverlay,
                child: Icon(Icons.image_not_supported, color: isOnGradient ? Colors.white70 : p.textMuted),
              ),
            ),
          );
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isOnGradient ? Colors.white.withValues(alpha: 0.16) : p.fieldBg,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.attach_file, color: isOnGradient ? Colors.white : p.textBody, size: 12),
              const SizedBox(width: 4),
              Text(
                a.name ?? 'attachment'.tr,
                style: TextStyle(color: isOnGradient ? Colors.white : p.textBody, fontSize: 10),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ---------------- Pending Attachments Bar ----------------
  Widget _buildPendingAttachmentsBar(TechPalette p) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: p.cardBg,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: controller.pendingFiles.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, idx) {
          return Stack(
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
  Widget _buildComposer(TechPalette p) {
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
            icon: Icon(Icons.attach_file, color: p.iconSecondary, size: 22),
            color: p.cardBg,
            onSelected: controller.pickAttachment,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: ImageSource.camera,
                child: Row(
                  children: [
                    Icon(Icons.camera_alt_outlined, color: p.blue, size: 18),
                    const SizedBox(width: 8),
                    Text('camera'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: ImageSource.gallery,
                child: Row(
                  children: [
                    Icon(Icons.image_outlined, color: p.pink, size: 18),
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
                  hintStyle: TextStyle(color: p.textMuted, fontSize: 12.5),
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
}
