import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../../utils/finance_palette.dart';
import '../controller/finance_raise_ticket_controller.dart';

class FinanceRaiseTicketView extends GetView<FinanceRaiseTicketController> {
  const FinanceRaiseTicketView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    final controller = Get.isRegistered<FinanceRaiseTicketController>()
        ? Get.find<FinanceRaiseTicketController>()
        : Get.put(FinanceRaiseTicketController());

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopAppBar(context, p),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subtitle Banner
                    _buildSubtitleBanner(p),
                    const SizedBox(height: 16),

                    // Main Form Card Container
                    _buildFormCard(context, controller, p),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Top App Bar with Breadcrumbs & Back Button
  Widget _buildTopAppBar(BuildContext context, FinPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: p.cardBg,
        border: Border(bottom: BorderSide(color: p.border)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: p.bg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.border),
              ),
              child: Icon(Icons.arrow_back, color: p.iconPrimary, size: 18),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'finance_help.raise_ticket_title'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Subtitle Banner matching Admin Panel
  Widget _buildSubtitleBanner(FinPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.indigoPillBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.indigoText.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: p.indigoText, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'submit_formal_query_desc'.tr,
              style: TextStyle(
                color: p.textBody,
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Main Form Card Container
  Widget _buildFormCard(BuildContext context, FinanceRaiseTicketController controller, FinPalette p) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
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
                style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 4),
              Text('*', style: TextStyle(color: p.red, fontSize: 13, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.border),
            ),
            child: TextField(
              controller: controller.subjectController,
              style: TextStyle(color: p.textPrimary, fontSize: 12.5),
              decoration: InputDecoration(
                hintText: 'finance_help.ticket_subject_hint'.tr,
                hintStyle: TextStyle(color: p.textMuted, fontSize: 11.5),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Category & Priority Row (2-Column Grid)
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
                      style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Obx(
                      () => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: p.inputBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: controller.selectedCategory.value,
                            isExpanded: true,
                            dropdownColor: p.cardBg,
                            style: TextStyle(color: p.textPrimary, fontSize: 11.5),
                            icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.iconSecondary, size: 18),
                            items: controller.categories.map((cat) {
                              return DropdownMenuItem<String>(
                                value: cat,
                                child: Text(
                                  controller.getCategoryLabel(cat),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) controller.selectedCategory.value = val;
                            },
                          ),
                        ),
                      ),
                    ),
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
                      style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Obx(
                      () => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: p.inputBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: controller.selectedPriority.value,
                            isExpanded: true,
                            dropdownColor: p.cardBg,
                            style: TextStyle(color: p.textPrimary, fontSize: 11.5),
                            icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.iconSecondary, size: 18),
                            items: controller.priorities.map((item) {
                              final val = item['value']!;
                              final labelKey = item['labelKey']!;
                              return DropdownMenuItem<String>(
                                value: val,
                                child: Text(
                                  labelKey.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) controller.selectedPriority.value = val;
                            },
                          ),
                        ),
                      ),
                    ),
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
                style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 4),
              Text('*', style: TextStyle(color: p.red, fontSize: 13, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.border),
            ),
            child: TextField(
              controller: controller.descriptionController,
              maxLines: 5,
              style: TextStyle(color: p.textPrimary, fontSize: 12.5),
              decoration: InputDecoration(
                hintText: 'finance_help.description_hint'.tr,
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
            style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          // Pick Files Row
          Row(
            children: [
              GestureDetector(
                onTap: () => _showAttachmentPicker(context, controller, p),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: p.inputBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.indigoText.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.attach_file_rounded, color: p.indigoText, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'choose_file_photo'.tr,
                        style: TextStyle(
                          color: p.indigoText,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Obx(
                () => controller.isUploadingFile.value
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(p.indigoText),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Attached Files List Chips
          Obx(() {
            if (controller.attachments.isEmpty) {
              return const SizedBox.shrink();
            }

            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(controller.attachments.length, (idx) {
                final att = controller.attachments[idx];
                final fileName = att['fileName']?.toString() ?? 'fin_attachment_numbered'.trParams({'idx': '${idx + 1}'});
                final fileSize = att['fileSize'] != null ? '${((att['fileSize'] as num) / 1024).round()} ${'fin_kb_unit'.tr}' : '';

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: p.indigoPillBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.indigoText.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.insert_drive_file_outlined, color: p.indigoText, size: 14),
                      const SizedBox(width: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 160),
                        child: Text(
                          fileSize.isNotEmpty ? '$fileName ($fileSize)' : fileName,
                          style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => controller.removeAttachment(idx),
                        child: Icon(Icons.close_rounded, color: p.textFaint, size: 14),
                      ),
                    ],
                  ),
                );
              }),
            );
          }),
          const SizedBox(height: 24),

          // 5. Submit Actions Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    decoration: BoxDecoration(
                      color: p.inputBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.border),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'cancel'.tr,
                        maxLines: 1,
                        style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                flex: 2,
                child: Obx(
                  () => GestureDetector(
                    onTap: controller.isSubmitting.value ? null : controller.submitTicket,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: p.indigoText.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Center(
                        child: controller.isSubmitting.value
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'submit_support_ticket'.tr,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Image / Attachment Source Picker Dialog
  void _showAttachmentPicker(BuildContext context, FinanceRaiseTicketController controller, FinPalette p) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: p.sheetBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border(top: BorderSide(color: p.border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(color: p.dragHandle, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 16),
              Text(
                'attach_evidence_files_documents'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: p.indigoPillBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.camera_alt_outlined, color: p.indigoText, size: 18),
                ),
                title: Text('camera'.tr, style: TextStyle(color: p.textPrimary, fontSize: 12.5)),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.pickAttachment(source: ImageSource.camera);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: p.indigoPillBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.photo_library_outlined, color: p.indigoText, size: 18),
                ),
                title: Text('gallery_photo_library'.tr, style: TextStyle(color: p.textPrimary, fontSize: 12.5)),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.pickAttachment(source: ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
