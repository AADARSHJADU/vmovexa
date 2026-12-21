import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import '../controllers/advertiser_lead_details_controller.dart';

class AdvertiserLeadDetailsView extends GetView<AdvertiserLeadDetailsController> {
  const AdvertiserLeadDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Get.back(result: controller.didMutate.value);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Top App Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Get.back(result: controller.didMutate.value),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.cardBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: AppColors.cardBorder),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'leads.contact_details'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (!controller.isDemoMode)
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 22),
                        onPressed: controller.loadData,
                      ),
                  ],
                ),
              ),

              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B5CF6)),
                      ),
                    );
                  }

                  final currentLead = controller.lead.value;

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeaderCard(),
                        const SizedBox(height: 12),
                        if (controller.isDemoMode) _buildDemoBanner(),
                        if (controller.errorMessage.value.isNotEmpty)
                          _buildAlertBanner(controller.errorMessage.value, isError: true),
                        if (controller.successMessage.value.isNotEmpty)
                          _buildAlertBanner(controller.successMessage.value, isError: false),
                        if (currentLead != null) ...[
                          _buildSubmittedEnquiryCard(currentLead),
                          const SizedBox(height: 14),
                          _buildRecordFollowupCard(context),
                          const SizedBox(height: 14),
                          _buildContactHistoryCard(),
                        ],
                        const SizedBox(height: 28),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${'advertiser'.tr} / ${'leads.title'.tr} / ${'leads.contact_details'.tr}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            'leads.contact_details'.tr,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'leads.contact_page_subtitle'.tr,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => Get.back(result: controller.didMutate.value),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 15),
                  const SizedBox(width: 6),
                  Text(
                    'leads.back_to_leads'.tr,
                    style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoBanner() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
        ),
        child: Text(
          'leads.sample_notice'.tr,
          style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 11.5, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildAlertBanner(String text, {required bool isError}) {
    final bg = isError ? const Color(0xFFEF4444) : const Color(0xFF10B981);
    final fg = isError ? const Color(0xFFFCA5A5) : const Color(0xFF6EE7B7);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bg.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: bg.withValues(alpha: 0.4)),
        ),
        child: Text(text, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildSubmittedEnquiryCard(CampaignLeadModel lead) {
    final campaignName = lead.campaignTitle ?? controller.selectedSummary?.campaignTitle ?? '—';
    final adName = lead.advertisementName ?? controller.selectedSummary?.advertisementName ?? '—';
    final canOpenCampaign = !controller.isDemoMode &&
        ((lead.campaignId != null && lead.campaignId!.isNotEmpty) ||
            (controller.selectedSummary?.campaignId.isNotEmpty == true));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'leads.submitted_enquiry'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.bold),
                ),
              ),
              Obx(() {
                final contacted = controller.lead.value?.contacted ?? false;
                final busy = controller.isTogglingContacted.value;
                final color = contacted ? const Color(0xFF34D399) : const Color(0xFFFBBF24);
                return InkWell(
                  onTap: controller.isDemoMode || busy ? null : controller.toggleContacted,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: color.withValues(alpha: 0.4)),
                    ),
                    child: busy
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(
                            contacted ? 'leads.contacted'.tr : 'leads.mark_contacted'.tr,
                            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 14),
          _buildInfoRow('leads.contact_name'.tr, lead.name.isNotEmpty ? lead.name : '—'),
          _buildCopyableRow('leads.phone'.tr, lead.phone.isNotEmpty ? lead.phone : '—',
              canCopy: lead.phone.isNotEmpty),
          _buildCopyableRow('leads.email'.tr, lead.email ?? '—',
              canCopy: lead.email != null && lead.email!.isNotEmpty),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('leads.campaign'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                const SizedBox(height: 3),
                InkWell(
                  onTap: canOpenCampaign ? controller.openCampaignDetails : null,
                  child: Text(
                    campaignName,
                    style: TextStyle(
                      color: canOpenCampaign ? const Color(0xFF60A5FA) : Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      decoration: canOpenCampaign ? TextDecoration.underline : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildInfoRow('leads.advertisement'.tr, adName),
          _buildInfoRow('leads.received'.tr, controller.formatDate(lead.createdAt, lead.createdAtRaw)),
          Text('leads.message'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Text(
              lead.message ?? '—',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildCopyableRow(String label, String value, {required bool canCopy}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
              ),
              if (canCopy)
                IconButton(
                  onPressed: () => controller.copyText(value, label),
                  icon: const Icon(Icons.copy_rounded, color: Color(0xFF60A5FA), size: 16),
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(4),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecordFollowupCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'leads.record_followup'.tr,
            style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('leads.method'.tr, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Obx(() => _buildDropdownBox(
                          value: controller.method.value,
                          onChanged: (v) {
                            if (v != null) controller.method.value = v;
                          },
                          items: [
                            DropdownMenuItem(value: 'phone', child: Text('leads.phone'.tr)),
                            DropdownMenuItem(value: 'email', child: Text('leads.email'.tr)),
                            DropdownMenuItem(value: 'whatsapp', child: Text('whatsapp_label'.tr)),
                            DropdownMenuItem(value: 'other', child: Text('leads.other'.tr)),
                          ],
                        )),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('leads.outcome'.tr, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Obx(() => _buildDropdownBox(
                          value: controller.outcome.value,
                          onChanged: (v) {
                            if (v != null) controller.outcome.value = v;
                          },
                          items: [
                            DropdownMenuItem(value: 'connected', child: Text('leads.connected'.tr, overflow: TextOverflow.ellipsis)),
                            DropdownMenuItem(value: 'no_answer', child: Text('leads.no_answer'.tr, overflow: TextOverflow.ellipsis)),
                            DropdownMenuItem(value: 'follow_up', child: Text('leads.follow_up'.tr, overflow: TextOverflow.ellipsis)),
                            DropdownMenuItem(value: 'closed', child: Text('leads.closed'.tr, overflow: TextOverflow.ellipsis)),
                          ],
                        )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('leads.contact_date'.tr, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Obx(() => _buildDateTimeButton(
                text: controller.formatDate(controller.contactedAt.value),
                onTap: () => controller.pickDateTime(context, isNextFollowUp: false),
              )),
          const SizedBox(height: 12),
          Text('leads.next_followup'.tr, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Obx(() => _buildDateTimeButton(
                text: controller.nextFollowUpAt.value != null
                    ? controller.formatDate(controller.nextFollowUpAt.value)
                    : '—',
                onTap: () => controller.pickDateTime(context, isNextFollowUp: true),
                onClear: controller.nextFollowUpAt.value != null ? controller.clearNextFollowUp : null,
              )),
          const SizedBox(height: 12),
          Text('leads.notes'.tr, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          TextField(
            controller: controller.notesController,
            maxLines: 4,
            maxLength: 2000,
            style: const TextStyle(color: Colors.white, fontSize: 12.5),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.black26,
              counterStyle: const TextStyle(color: AppColors.textMuted, fontSize: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFF8B5CF6)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Obx(() {
            final disabled = controller.isSavingFollowup.value || controller.isDemoMode;
            return SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: disabled ? null : controller.saveFollowup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  disabledBackgroundColor: const Color(0xFF7C3AED).withValues(alpha: 0.4),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: controller.isSavingFollowup.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(
                        'leads.save_followup'.tr,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDropdownBox({
    required String value,
    required ValueChanged<String?> onChanged,
    required List<DropdownMenuItem<String>> items,
  }) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.cardBg,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textMuted, size: 18),
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildDateTimeButton({
    required String text,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.event_rounded, color: Color(0xFFA78BFA), size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 16),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactHistoryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'leads.contact_history'.tr,
            style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Obx(() {
            final entries = controller.followups;
            if (entries.isEmpty) {
              return Text(
                'leads.no_followups'.tr,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
              );
            }
            return Column(
              children: entries.map((entry) => _buildFollowupEntryCard(entry)).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFollowupEntryCard(CampaignLeadFollowupModel entry) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${entry.userName ?? '—'} · ${controller.localizedMethod(entry.method)} · ${controller.localizedOutcome(entry.outcome)}',
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            entry.nextFollowUpAt != null
                ? '${controller.formatDate(entry.contactedAt, entry.contactedAtRaw)} · ${'leads.next_followup'.tr}: ${controller.formatDate(entry.nextFollowUpAt, entry.nextFollowUpAtRaw)}'
                : controller.formatDate(entry.contactedAt, entry.contactedAtRaw),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
          ),
          const SizedBox(height: 8),
          Text(
            entry.notes,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.35),
          ),
        ],
      ),
    );
  }
}
