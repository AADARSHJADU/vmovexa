import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../routes/app_routes.dart';
import '../../utils/advertiser_palette.dart';
import '../controllers/advertiser_raise_ticket_controller.dart';

class AdvertiserRaiseTicketView extends GetView<AdvertiserRaiseTicketController> {
  const AdvertiserRaiseTicketView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.adv;
    final c = Get.isRegistered<AdvertiserRaiseTicketController>()
        ? Get.find<AdvertiserRaiseTicketController>()
        : Get.put(AdvertiserRaiseTicketController());

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            _buildTopAppBar(context),

            // Form Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subtitle Banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: p.bluePillBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0x4D3B82F6)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded, color: p.blueText, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'submit_formal_query_desc'.tr,
                              style: TextStyle(
                                color: p.blueText,
                                fontSize: 11,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Card Form Container
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: p.cardBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: p.cardBorder, width: 1.2),
                        boxShadow: p.cardShadows,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Ticket Subject
                          Row(
                            children: [
                              Text(
                                'ticket_subject'.tr,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text('*', style: TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Container(
                            decoration: BoxDecoration(
                              color: p.fieldBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: p.cardBorder),
                            ),
                            child: TextField(
                              controller: c.subjectController,
                              style: TextStyle(color: p.textPrimary, fontSize: 12.5),
                              decoration: InputDecoration(
                                hintText: 'ticket_subject_hint'.tr,
                                hintStyle: TextStyle(color: p.textMuted, fontSize: 11.5),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // 2. Category & Priority Row
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Category
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'category'.tr,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Obx(() => Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                          decoration: BoxDecoration(
                                            color: p.fieldBg,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: p.cardBorder),
                                          ),
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton<String>(
                                              value: c.selectedCategory.value,
                                              dropdownColor: p.dialogBg,
                                              isExpanded: true,
                                              icon: Icon(Icons.arrow_drop_down_rounded, color: p.textMuted),
                                              style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w600),
                                              items: c.categories.map((cat) {
                                                return DropdownMenuItem<String>(
                                                  value: cat,
                                                  child: Text(
                                                    c.getCategoryLabel(cat),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                );
                                              }).toList(),
                                              onChanged: (val) {
                                                if (val != null) c.selectedCategory.value = val;
                                              },
                                            ),
                                          ),
                                        )),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Priority
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'priority_level'.tr,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Obx(() => Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                          decoration: BoxDecoration(
                                            color: p.fieldBg,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: p.cardBorder),
                                          ),
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton<String>(
                                              value: c.selectedPriority.value,
                                              dropdownColor: p.dialogBg,
                                              isExpanded: true,
                                              icon: Icon(Icons.arrow_drop_down_rounded, color: p.textMuted),
                                              style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w600),
                                              items: c.priorities.map((pr) {
                                                final val = pr['value']!;
                                                final key = pr['key']!;
                                                return DropdownMenuItem<String>(
                                                  value: val,
                                                  child: Text(
                                                    key.tr,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                );
                                              }).toList(),
                                              onChanged: (val) {
                                                if (val != null) c.selectedPriority.value = val;
                                              },
                                            ),
                                          ),
                                        )),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // 3. Issue Description
                          Row(
                            children: [
                              Text(
                                'issue_description'.tr,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text('*', style: TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Container(
                            decoration: BoxDecoration(
                              color: p.fieldBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: p.cardBorder),
                            ),
                            child: TextField(
                              controller: c.descriptionController,
                              maxLines: 5,
                              style: TextStyle(color: p.textPrimary, fontSize: 12.5),
                              decoration: InputDecoration(
                                hintText: 'issue_description_hint'.tr,
                                hintStyle: TextStyle(color: p.textMuted, fontSize: 11.5),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(14),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 4. Attach Evidence Files / Documents Section
                          Text(
                            'attach_evidence_files_documents'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),

                          Row(
                            children: [
                              Obx(
                                () => OutlinedButton.icon(
                                  onPressed: c.isUploadingFile.value ? null : c.pickAttachment,
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: p.blue),
                                    backgroundColor: p.elevatedBg,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  icon: c.isUploadingFile.value
                                      ? SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: p.blueText),
                                        )
                                      : Icon(Icons.add_photo_alternate_outlined, color: p.blueText, size: 16),
                                  label: Text(
                                    c.isUploadingFile.value ? 'uploading_attachment'.tr : 'choose_file_photo'.tr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.blueText,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Attached Files List
                          Obx(() {
                            if (c.attachments.isEmpty) return const SizedBox.shrink();

                            return Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: List.generate(c.attachments.length, (idx) {
                                final att = c.attachments[idx];
                                final name = att['fileName']?.toString() ?? 'attachment_num_label'.trParams({'num': '${idx + 1}'});

                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: p.bluePillBg,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: const Color(0x4D3B82F6)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.insert_drive_file_outlined, color: p.blueText, size: 14),
                                      const SizedBox(width: 6),
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(maxWidth: 160),
                                        child: Text(
                                          name,
                                          style: TextStyle(
                                            color: p.blueText,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      GestureDetector(
                                        onTap: () => c.removeAttachment(idx),
                                        child: Icon(Icons.close_rounded, color: p.iconSecondary, size: 14),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Actions Footer: Cancel & Submit Support Ticket with primaryGradient
                    Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: OutlinedButton(
                            onPressed: () => Get.back(),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: p.cardBorder),
                              backgroundColor: p.elevatedBg,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              'cancel'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textBody,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 7,
                          child: Obx(() {
                            final loading = c.isSubmitting.value;
                            return Container(
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF2563EB).withValues(alpha: 0.35),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: loading ? null : c.submitTicket,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: loading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                      )
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 17),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              'submit_support_ticket'.tr,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.2,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppBar(BuildContext context) {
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
                  'raise_support_ticket'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'help_support'.tr,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          // Back to Ticket History button
          OutlinedButton.icon(
            onPressed: () => Get.toNamed(Routes.ADVERTISER_SUPPORT_HISTORY),
            icon: Icon(Icons.confirmation_number_outlined, size: 13, color: p.blueText),
            label: Text(
              'view_ticket_history'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.blueText, fontSize: 10.5, fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: p.blue, width: 1),
              backgroundColor: p.cardBg,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}
