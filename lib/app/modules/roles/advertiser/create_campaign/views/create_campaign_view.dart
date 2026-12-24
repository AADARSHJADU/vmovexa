import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_l10n_helper.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_palette.dart';
import '../../../../../widgets/custom_button.dart';
import '../controllers/create_campaign_controller.dart';
import '../models/advertiser_ad_config.dart';
import '../widgets/campaign_geofence_widget.dart';
import '../widgets/client_address_map_picker.dart';

class CreateCampaignView extends GetView<CreateCampaignController> {
  const CreateCampaignView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.adv;
    return Obx(() {
      if (controller.isSubmitted.value) {
        return _buildSuccessScreen();
      }

      return Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: Column(
            children: [
              // Top Bar
              _buildTopBar(),

              // Saved Draft Notice Banner (matching Admin Panel)
              _buildSavedDraftBanner(),

              // Stepper Progress Bar (6 Steps)
              _buildStepperProgress(),
              const SizedBox(height: 8),

              // Step Content Area
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCurrentStepBody(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Bottom Navigation & Submit Actions Bar
              _buildBottomActionBar(),
            ],
          ),
        ),
      );
    });
  }

  // ==========================================================
  // TOP APP BAR
  // ==========================================================
  Widget _buildTopBar() {
    final p = Get.context?.adv ?? AdvertiserPalette.current;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child:
      Row(
        children: [
          // Back Button
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(
              minWidth: 36,
              minHeight: 40,
            ),
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: p.iconPrimary,
              size: 20,
            ),
            onPressed: controller.previousStep,
          ),

          const SizedBox(width: 4),

          // Center Title and Step
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Obx(
                      () => Text(
                    controller.isEditMode.value
                        ? 'edit_campaign_title'.tr
                        : 'create_campaign'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Obx(() {
                  final current = controller.currentStep.value;
                  final label = controller.stepLabels[current - 1];

                  return Text(
                    '${'step_x_of_y'.tr} $current / ${controller.totalSteps}: $label',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 10.5,
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(width: 4),

          // Draft Actions
          Obx(() {
            final hasDraft = controller.hasSavedDraft.value &&
                !controller.isEditMode.value;
            final isSaved = controller.draftSavedAt.value.isNotEmpty;

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasDraft)
                  InkWell(
                    onTap: controller.restoreDraft,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: p.bluePillBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: p.blue.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Icon(
                        Icons.refresh_rounded,
                        color: p.blueText,
                        size: 16,
                      ),
                    ),
                  ),

                if (hasDraft) const SizedBox(width: 5),

                InkWell(
                  onTap: controller.saveDraft,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: isSaved
                          ? p.greenPillBg
                          : p.violetPillBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSaved
                            ? p.green.withValues(alpha: 0.6)
                            : p.violet.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Icon(
                      isSaved
                          ? Icons.check_circle_rounded
                          : Icons.save_as_outlined,
                      color: isSaved
                          ? p.green
                          : p.violet,
                      size: 16,
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
      /*Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: controller.previousStep,
          ),
          Expanded(
            child: Column(
              children: [
                Obx(() => Text(
                  controller.isEditMode.value ? 'edit_campaign_title'.tr : 'create_campaign'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                )),
                Obx(() {
                  final current = controller.currentStep.value;
                  final label = controller.stepLabels[current - 1];
                  return Text(
                    '${'step_x_of_y'.tr} $current / ${controller.totalSteps}: $label',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
                    overflow: TextOverflow.ellipsis,
                  );
                }),
              ],
            ),
          ),
          Obx(() {
            final hasDraft = controller.hasSavedDraft.value && !controller.isEditMode.value;
            final isSaved = controller.draftSavedAt.value.isNotEmpty;

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasDraft) ...[
                  InkWell(
                    onTap: controller.restoreDraft,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.refresh_rounded, color: Color(0xFF60A5FA), size: 13),
                          const SizedBox(width: 3),
                          Text(
                            'restore_draft_btn'.tr,
                            style: const TextStyle(
                              color: Color(0xFF60A5FA),
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                InkWell(
                  onTap: controller.saveDraft,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: isSaved
                          ? const Color(0xFF10B981).withValues(alpha: 0.15)
                          : const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSaved
                            ? const Color(0xFF10B981).withValues(alpha: 0.6)
                            : const Color(0xFF8B5CF6).withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSaved ? Icons.check_circle_rounded : Icons.save_as_outlined,
                          color: isSaved ? const Color(0xFF10B981) : const Color(0xFF8B5CF6),
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isSaved
                              ? '${'saved_badge'.tr} (${controller.draftSavedAt.value})'
                              : 'save_draft_btn'.tr,
                          style: TextStyle(
                            color: isSaved ? const Color(0xFF10B981) : const Color(0xFF8B5CF6),
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),*/
    );
  }

  // ==========================================================
  // SAVED DRAFT BANNER (Persistent Banner matching Admin Panel)
  // ==========================================================
  Widget _buildSavedDraftBanner() {
    return Obx(() {
      final p = Get.context?.adv ?? AdvertiserPalette.current;
      if (!controller.hasSavedDraft.value || controller.isEditMode.value || controller.draftInfo.value == null) {
        return const SizedBox.shrink();
      }
      final info = controller.draftInfo.value!;
      final campaignName = info['name']?.toString() ?? 'step_campaign_info'.tr;
      final savedTime = info['savedTime']?.toString() ?? '';
      final step = info['step'] ?? 1;

      return Container(
        margin: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.blue.withValues(alpha: 0.35)),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.bookmark_added_rounded, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          text: '${'saved_draft_avail'.tr}: ',
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          children: [
                            TextSpan(
                              text: campaignName,
                              style: TextStyle(
                                color: p.blueText,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${'last_saved_at'.tr} $savedTime · ${'ready_resume_step'.tr} $step',
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
           /* Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Discard Button
                OutlinedButton.icon(
                  onPressed: controller.discardDraft,
                  icon: const Icon(Icons.delete_outline_rounded, size: 13, color: AppColors.textMuted),
                  label: Text(
                    'discard_btn'.tr,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(width: 8),
                // Restore Button with primaryGradient
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: controller.restoreDraft,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.refresh_rounded, size: 14, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              'restore_draft_btn'.tr,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),*/
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Discard Button
                Flexible(
                  child: OutlinedButton.icon(
                    onPressed: controller.discardDraft,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 13,
                      color: p.textMuted,
                    ),
                    label: Text(
                      'discard_btn'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: p.cardBorder,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 6),

                // Restore Button with primaryGradient
                Flexible(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6366F1)
                              .withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: controller.restoreDraft,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.refresh_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'restore_draft_btn'.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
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
    });
  }

  // ==========================================================
  // STEPPER PROGRESS (6 Steps matching Admin Panel)
  // ==========================================================
  Widget _buildStepperProgress() {
    return Obx(() {
      final p = Get.context?.adv ?? AdvertiserPalette.current;
      final current = controller.currentStep.value;
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          children: [
            Row(
              children: List.generate(controller.totalSteps, (index) {
                final stepNum = index + 1;
                final isCompleted = stepNum < current;
                final isCurrent = stepNum == current;

                return Expanded(
                  child: Row(
                    children: [
                      // Step Circle
                      GestureDetector(
                        onTap: () => controller.goToStep(stepNum),
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: (isCompleted || isCurrent) ? AppTheme.primaryGradient : null,
                            color: (isCompleted || isCurrent) ? null : p.elevatedBg,
                            border: Border.all(
                              color: isCurrent ? p.textPrimary : (isCompleted ? Colors.transparent : p.cardBorder),
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: isCompleted
                                ? const Icon(Icons.check, color: Colors.white, size: 13)
                                : Text(
                              '$stepNum',
                              style: TextStyle(
                                color: isCurrent ? Colors.white : p.textMuted,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Connecting Line (except after last step)
                      if (index < controller.totalSteps - 1)
                        Expanded(
                          child: Container(
                            height: 2.5,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              gradient: isCompleted ? AppTheme.primaryGradient : null,
                              color: isCompleted ? null : p.elevatedBg,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${((current - 1) / (controller.totalSteps - 1) * 100).round()}% ${'completed_pct_suffix'.tr}',
                  style: TextStyle(color: p.violetText, fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
                Text(
                  controller.stepLabels[current - 1],
                  style: TextStyle(color: p.textPrimary, fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  // ==========================================================
  // CURRENT STEP BODY SELECTOR
  // ==========================================================
  Widget _buildCurrentStepBody() {
    switch (controller.currentStep.value) {
      case 1:
        return _buildStep1Info();
      case 2:
        return Builder(builder: (ctx) => _buildStep2AdsAndTargeting(ctx));
      case 3:
        return _buildStep5BudgetAndQr();
      case 4:
        return _buildStep6ReviewSubmit();
      default:
        return _buildStep1Info();
    }
  }

  // ==========================================================
  // STEP 1: CAMPAIGN INFO & CUSTOMER DETAILS
  // ==========================================================
  Widget _buildStep1Info() {
    final p = Get.context?.adv ?? AdvertiserPalette.current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'campaign_info_title'.tr,
          'campaign_info_sub'.tr,
        ),
        const SizedBox(height: 14),

        // Campaign Name
        _buildInputField(
          label: 'campaign_name_label'.tr,
          controller: controller.nameController,
          hint: 'campaign_name_hint'.tr,
        ),
        const SizedBox(height: 12),

        // Brand Name
        _buildInputField(
          label: 'brand_name_label'.tr,
          controller: controller.brandNameController,
          hint: 'brand_name_hint'.tr,
        ),
        const SizedBox(height: 14),

        // Campaign Type Tiles
        Text(
          'campaign_type_label'.tr,
          style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Obx(() {
          return GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.8,
            children: controller.campaignTypes.map((type) {
              final isSelected = controller.selectedCampaignType.value == type;
              return GestureDetector(
                onTap: () => controller.selectedCampaignType.value = type,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : p.cardBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : p.cardBorder,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    controller.getCampaignTypeLabel(type),
                    style: TextStyle(
                      color: isSelected ? Colors.white : p.textSecondary,
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }).toList(),
          );
        }),
        const SizedBox(height: 14),

        // Description
        _buildInputField(
          label: 'campaign_desc_label'.tr,
          controller: controller.descriptionController,
          hint: 'campaign_desc_hint'.tr,
          maxLines: 3,
        ),
        const SizedBox(height: 12),

        // Objective & Category Row
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('objective_label'.tr, style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Obx(() => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: p.fieldBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.cardBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: controller.selectedObjective.value,
                        isExpanded: true,
                        dropdownColor: p.elevatedBg,
                        iconEnabledColor: p.iconSecondary,
                        style: TextStyle(color: p.textPrimary, fontSize: 11),
                        items: controller.objectives.map((o) => DropdownMenuItem(value: o, child: Text(controller.getObjectiveLabel(o), maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) => controller.selectedObjective.value = v ?? controller.objectives.first,
                      ),
                    ),
                  )),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('campaign_category_label'.tr, style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Obx(() => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: p.fieldBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.cardBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: controller.selectedCategory.value,
                        isExpanded: true,
                        dropdownColor: p.elevatedBg,
                        iconEnabledColor: p.iconSecondary,
                        style: TextStyle(color: p.textPrimary, fontSize: 11),
                        items: controller.categories.map((c) => DropdownMenuItem(value: c, child: Text(controller.getCategoryLabel(c), maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) => controller.selectedCategory.value = v ?? 'Retail',
                      ),
                    ),
                  )),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // ==========================================================
        // CUSTOMER / CLIENT DETAILS SECTION
        // ==========================================================
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.cardAltBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.blue.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.person_rounded, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'customer_client_details_title'.tr,
                          style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'customer_client_details_sub'.tr,
                          style: TextStyle(color: p.blueSoftText, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              _buildInputField(
                label: 'customer_contact_name_label'.tr,
                controller: controller.clientNameController,
                hint: 'customer_contact_name_hint'.tr,
              ),
              const SizedBox(height: 10),

              _buildInputField(
                label: 'customer_company_label'.tr,
                controller: controller.clientCompanyController,
                hint: 'customer_company_hint'.tr,
              ),
              const SizedBox(height: 10),

              _buildInputField(
                label: 'customer_mobile_label'.tr,
                controller: controller.clientPhoneController,
                hint: 'customer_mobile_hint'.tr,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),

              _buildInputField(
                label: 'customer_email_label'.tr,
                controller: controller.clientEmailController,
                hint: 'customer_email_hint'.tr,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),

              // Interactive Google Maps Geocoding & Address Picker
              ClientAddressMapPicker(
                searchController: controller.clientSearchController,
                addressController: controller.clientAddressController,
                cityController: controller.clientCityController,
                stateController: controller.clientStateController,
                pincodeController: controller.clientPincodeController,
                initialLat: controller.clientLatitude.value,
                initialLng: controller.clientLongitude.value,
                onLocationChanged: (lat, lng, address, city, state, pincode) {
                  controller.updateClientLocation(lat, lng, address, city, state, pincode);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // STEP 2: CREATIVE ASSETS & VIDEO URL
  // ==========================================================
  Widget _buildStep2Creative({int adIndex = 0}) {
    final p = Get.context?.adv ?? AdvertiserPalette.current;
    final ad = controller.adConfigs[adIndex];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'creative_assets_title'.tr,
          'creative_assets_sub'.tr,
        ),
        const SizedBox(height: 14),

        // Creative Type Selector Pills
        Obx(() {
          final isGeo = controller.deliveryMode.value == 'geofence';
          final types = [
            {'type': 'All', 'label': 'all_creatives_tab'.tr, 'icon': Icons.folder_open_rounded},
            {'type': 'Image', 'label': 'image_tab'.tr, 'icon': Icons.image_rounded},
            {'type': 'Video', 'label': 'video_tab'.tr, 'icon': Icons.videocam_rounded},
            {'type': 'PDF', 'label': 'pdf_doc_tab'.tr, 'icon': Icons.picture_as_pdf_rounded},
            if (!isGeo) {'type': 'URL', 'label': 'url_youtube_tab'.tr, 'icon': Icons.link_rounded},
          ];

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: types.map((item) {
                final type = item['type'] as String;
                final label = item['label'] as String;
                final icon = item['icon'] as IconData;
                final isSelected = ad.selectedCreativeType.value == type;

                return GestureDetector(
                  onTap: () => ad.selectedCreativeType.value = type,
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppTheme.primaryGradient : null,
                      color: isSelected ? null : p.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: isSelected ? Colors.transparent : p.cardBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, color: isSelected ? Colors.white : p.textMuted, size: 14),
                        const SizedBox(width: 6),
                        Text(label, style: TextStyle(color: isSelected ? Colors.white : p.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }),
        const SizedBox(height: 16),

        // Video URL Input (If URL is selected or available)
        Obx(() {
          if (ad.selectedCreativeType.value == 'URL') {
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.cardBorder),
                boxShadow: p.cardShadows,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(color: const Color(0xFFDC2626), borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
                      ),
                      const SizedBox(width: 8),
                      Text('youtube_video_url_title'.tr, style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      if (ad.detectedYtId.value.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: p.greenPillBg, borderRadius: BorderRadius.circular(6)),
                          child: Text('${'detected_label'.tr} (${ad.detectedYtId.value})', style: TextStyle(color: p.greenText, fontSize: 9.5, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ad.youtubeUrlController,
                    style: TextStyle(color: p.textPrimary, fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'youtube_url_or_hint'.tr,
                      hintStyle: TextStyle(color: p.textMuted, fontSize: 11),
                      filled: true,
                      fillColor: p.fieldBg,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.violet)),
                    ),
                  ),
                  if (ad.ytThumbnailUrl.value.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        ad.ytThumbnailUrl.value,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  CustomButton(
                    text: 'add_to_creatives_btn'.tr,
                    height: 42,
                    isGradient: true,
                    onTap: () => controller.addVideoUrlToCreatives(adIndex: adIndex),
                  ),
                ],
              ),
            );
          }

          // File Upload Box for Image or Video
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.cardBorder, style: BorderStyle.solid),
              boxShadow: p.cardShadows,
            ),
            child: Column(
              children: [
                Icon(Icons.cloud_upload_outlined, color: p.violet, size: 40),
                const SizedBox(height: 10),
                Text(
                  'browse_creative_from_device'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'media_supported_specs'.tr,
                  style: TextStyle(color: p.textMuted, fontSize: 10.5),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => controller.pickMedia('Video', adIndex: adIndex),
                      icon: const Icon(
                        Icons.videocam_rounded,
                        size: 16,
                      ),
                      label: Text(
                        'pick_video_btn'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B5CF6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),

                    OutlinedButton.icon(
                      onPressed: () => controller.pickMedia('Image', adIndex: adIndex),
                      icon: const Icon(
                        Icons.image_rounded,
                        size: 16,
                      ),
                      label: Text(
                        'pick_image_btn'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.textPrimary,
                        side: BorderSide(
                          color: p.cardBorder,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),

                    OutlinedButton.icon(
                      onPressed: () => controller.pickMedia('PDF', adIndex: adIndex),
                      icon: const Icon(
                        Icons.picture_as_pdf_rounded,
                        size: 16,
                      ),
                      label: Text(
                        'pick_pdf_btn'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.textPrimary,
                        side: BorderSide(
                          color: p.cardBorder,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 20),

        // Attached Creatives List
        Text(
          'attached_creatives_title'.tr,
          style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Obx(() {
          if (ad.creativeItems.isEmpty) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.cardBorder),
              ),
              alignment: Alignment.center,
              child: Text('no_creatives_attached_msg'.tr,
                  style: TextStyle(color: p.textMuted, fontSize: 11), textAlign: TextAlign.center),
            );
          }

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: ad.creativeItems.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = ad.creativeItems[index];
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.cardBorder),
                  boxShadow: p.cardShadows,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: p.violetPillBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        item.type == 'Video'
                            ? Icons.videocam_rounded
                            : (item.type == 'PDF'
                                ? Icons.picture_as_pdf_rounded
                                : (item.type == 'URL' ? Icons.play_circle_outline_rounded : Icons.image_rounded)),
                        color: p.violet,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name, style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 2),
                          Text('${AdvertiserL10n.mediaType(item.type)} • ${AdvertiserL10n.mediaSize(item.size)} • ${item.durationSec}${'seconds_suffix_s'.tr}', style: TextStyle(color: p.textMuted, fontSize: 10)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded, color: p.red, size: 18),
                      onPressed: () => controller.removeCreativeItem(item.id, adIndex: adIndex),
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ],
    );
  }

  // ==========================================================
  // STEP 5: BUDGET & DYNAMIC PAYMENT BREAKDOWN + QR
  // ==========================================================
  Widget _buildStep5BudgetAndQr() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'budget_payment_breakdown_title'.tr,
          'budget_payment_breakdown_sub'.tr,
        ),
        const SizedBox(height: 14),

        // Base Airtime Fee Input
        Builder(
          builder: (ctx) {
            final p = ctx.adv;
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.cardBorder),
                boxShadow: p.cardShadows,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('base_airtime_fee_label'.tr, style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller.baseAmountController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: p.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      prefixText: '₹ ',
                      prefixStyle: TextStyle(color: p.violet, fontSize: 18, fontWeight: FontWeight.bold),
                      filled: true,
                      fillColor: p.fieldBg,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                    ),
                    onChanged: (_) => controller.breakdownItems.refresh(),
                  ),
                  const SizedBox(height: 10),
                  // Quick Tax Calculation Buttons
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: controller.applyAutoCgst,
                        icon: Icon(Icons.percent_rounded, size: 14, color: p.violet),
                        label: Text('auto_cgst_9_btn'.tr, style: TextStyle(color: p.violet, fontSize: 11, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: p.violet),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: controller.applyAutoIgst,
                        icon: Icon(Icons.percent_rounded, size: 14, color: p.blueText),
                        label: Text('auto_igst_18_btn'.tr, style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: p.blue),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),

        // Dynamic Line Item Builder

        Builder(
          builder: (ctx) {
            final p = ctx.adv;
            return Row(
              children: [
                Expanded(
                  child: Text(
                    'itemized_line_items_title'.tr,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                TextButton.icon(
                  onPressed: controller.addBreakdownItem,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: Icon(
                    Icons.add_rounded,
                    size: 16,
                    color: p.violet,
                  ),
                  label: Text(
                    'add_line_item_btn'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.violet,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        /*Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('itemized_line_items_title'.tr, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            TextButton.icon(
              onPressed: controller.addBreakdownItem,
              icon: const Icon(Icons.add_rounded, size: 16, color: Color(0xFF8B5CF6)),
              label: Text('add_line_item_btn'.tr, style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ],
        ),*/
        const SizedBox(height: 6),

        Obx(() {
          final p = Get.context?.adv ?? AdvertiserPalette.current;
          if (controller.breakdownItems.isEmpty) {
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.cardBorder),
              ),
              alignment: Alignment.center,
              child: Text('no_line_items_msg'.tr,
                  style: TextStyle(color: p.textMuted, fontSize: 10.5), textAlign: TextAlign.center),
            );
          }

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.breakdownItems.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final p = Get.context?.adv ?? AdvertiserPalette.current;
              final item = controller.breakdownItems[index];
              final isTax = item.type == 'tax' || item.key.startsWith('GST_');

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.cardBorder),
                  boxShadow: p.cardShadows,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Tier: Item (Dropdown with grouped options) + Type (Dropdown with Charge/Discount/Tax) + Delete
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Item Selection Dropdown
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'item_label'.tr,
                                style: TextStyle(color: p.textSecondary, fontSize: 10.5, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  color: p.fieldBg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: p.cardBorder),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: item.key,
                                    isExpanded: true,
                                    dropdownColor: p.elevatedBg,
                                    iconEnabledColor: p.iconSecondary,
                                    style: TextStyle(color: p.textPrimary, fontSize: 11),
                                    items: [
                                      if (!const [
                                        'GST_CGST',
                                        'GST_SGST',
                                        'GST_IGST',
                                        'GST_CESS',
                                        'FEE_BASE_PLAN',
                                        'CUSTOM',
                                      ].contains(item.key))
                                        DropdownMenuItem(
                                          value: item.key,
                                          child: Text('${item.label} (${'existing_badge'.tr})'),
                                        ),
                                      DropdownMenuItem(value: 'GST_CGST', child: Text('cgst_rate'.tr)),
                                      DropdownMenuItem(value: 'GST_SGST', child: Text('sgst_rate'.tr)),
                                      DropdownMenuItem(value: 'GST_IGST', child: Text('igst_rate'.tr)),
                                      DropdownMenuItem(value: 'GST_CESS', child: Text('gst_cess_rate'.tr)),
                                      DropdownMenuItem(value: 'FEE_BASE_PLAN', child: Text('fee_base_license_label'.tr)),
                                      DropdownMenuItem(value: 'CUSTOM', child: Text('fee_custom_line_item'.tr)),
                                    ],
                                    onChanged: (v) {
                                      if (v != null) controller.selectBreakdownPreset(item.id, v);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Type Selection Dropdown (Charge (+), Discount (-), Tax (+))
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'type_label'.tr,
                                style: TextStyle(color: p.textSecondary, fontSize: 10.5, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  color: p.fieldBg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: p.cardBorder),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: item.type,
                                    isExpanded: true,
                                    dropdownColor: p.elevatedBg,
                                    iconEnabledColor: p.iconSecondary,
                                    style: TextStyle(
                                      color: item.type == 'discount'
                                          ? p.greenText
                                          : (item.type == 'tax' ? p.amberText : p.blueText),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    items: [
                                      DropdownMenuItem(value: 'charge', child: Text('charge_type_opt'.tr)),
                                      DropdownMenuItem(value: 'discount', child: Text('discount_type_opt'.tr)),
                                      DropdownMenuItem(value: 'tax', child: Text('tax_type_opt'.tr)),
                                    ],
                                    onChanged: (v) {
                                      if (v != null) controller.updateBreakdownItemType(item.id, v);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),

                        // Delete Action Button
                        IconButton(
                          icon: Icon(Icons.delete_outline_rounded, color: p.red, size: 20),
                          onPressed: () => controller.removeBreakdownItem(item.id),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 36),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Bottom Tier: Description Input + Amount Input & Inline Tax Rate Shortcuts (9%, 18%)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Description Input
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('description'.tr, style: TextStyle(color: p.textMuted, fontSize: 10)),
                              const SizedBox(height: 4),
                              TextFormField(
                                key: ValueKey('lbl_${item.id}_${item.key}'),
                                initialValue: item.label,
                                onChanged: (v) => controller.updateBreakdownItemLabel(item.id, v),
                                style: TextStyle(color: p.textPrimary, fontSize: 11),
                                decoration: InputDecoration(
                                  hintText: 'description'.tr,
                                  hintStyle: TextStyle(color: p.textMuted, fontSize: 10),
                                  filled: true,
                                  fillColor: p.fieldBg,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: p.cardBorder)),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: p.cardBorder)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Amount (₹) Input with inline 9% and 18% tax shortcut buttons
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('amount_inr'.tr, style: TextStyle(color: p.textMuted, fontSize: 10)),
                                  if (isTax)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        GestureDetector(
                                          onTap: () => controller.applyTaxPercentToItem(item.id, 9),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                            decoration: BoxDecoration(
                                              color: p.violetPillBg,
                                              borderRadius: BorderRadius.circular(4),
                                              border: Border.all(color: p.violet.withValues(alpha: 0.4)),
                                            ),
                                            child: Text('9%', style: TextStyle(color: p.violetText, fontSize: 9, fontWeight: FontWeight.bold)),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        GestureDetector(
                                          onTap: () => controller.applyTaxPercentToItem(item.id, 18),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                            decoration: BoxDecoration(
                                              color: p.violetPillBg,
                                              borderRadius: BorderRadius.circular(4),
                                              border: Border.all(color: p.violet.withValues(alpha: 0.4)),
                                            ),
                                            child: Text('18%', style: TextStyle(color: p.violetText, fontSize: 9, fontWeight: FontWeight.bold)),
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              TextField(
                                controller: controller.getAmountController(item),
                                keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                onChanged: (v) {
                                  final val = double.tryParse(v) ?? 0.0;
                                  controller.updateBreakdownItemAmount(item.id, val);
                                },
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                                decoration: InputDecoration(
                                  prefixText: '₹ ',
                                  prefixStyle: TextStyle(
                                    color: p.violet,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  hintText: '0',
                                  filled: true,
                                  fillColor: p.fieldBg,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 10,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: p.cardBorder),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: p.cardBorder),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        }),
        const SizedBox(height: 16),

        // ==========================================================
        // FINAL INVOICE SUMMARY CARD (Matching Admin Panel)
        // ==========================================================
        Obx(() {
          final p = Get.context?.adv ?? AdvertiserPalette.current;
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.violet.withValues(alpha: 0.4)),
              boxShadow: p.cardShadows,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with Live Calculation Badge
                /*Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'final_invoice_summary_title'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold, letterSpacing: 0.3),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.fiber_manual_record, color: Color(0xFF10B981), size: 8),
                          const SizedBox(width: 4),
                          Text(
                            'live_calculation_badge'.tr,
                            style: const TextStyle(color: Color(0xFF34D399), fontSize: 9.5, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),*/
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'final_invoice_summary_title'.tr,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: p.greenPillBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: p.green.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.fiber_manual_record,
                            color: p.green,
                            size: 8,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'live_calculation_badge'.tr,
                            style: TextStyle(
                              color: p.greenText,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Base Airtime Broadcast Fee Line
                _buildSummaryLine(
                  'base_airtime_fee_label'.tr.replaceAll('*', '').trim(),
                  '₹ ${NumberFormat('#,##,###').format(controller.baseAmountNum)}',
                ),

                // Dynamic Line Items Listing (Each individual item from breakdownItems)
                ...controller.breakdownItems.map((item) {
                  final isDiscount = item.type == 'discount';
                  final isTax = item.type == 'tax';
                  final color = isDiscount
                      ? p.greenText
                      : (isTax ? p.amberText : p.blueText);
                  final prefix = isDiscount ? '- ' : '+ ';

                  return _buildSummaryLine(
                    item.label.isNotEmpty ? item.label : 'line_item_label'.tr,
                    '$prefix₹ ${NumberFormat('#,##,###').format(item.amount)}',
                    color: color,
                  );
                }),

                Divider(color: p.divider, height: 16),

                // Subtotal Net
                _buildSummaryLine(
                  'subtotal_net_label'.tr,
                  '₹ ${NumberFormat('#,##,###').format(controller.subtotalNet)}',
                  color: p.textPrimary,
                ),

                Divider(color: p.borderStrong, height: 18, thickness: 1.5),

                // Highlighted Final Total Amount
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'total_payable_amount_label'.tr,
                          style: TextStyle(color: p.greenText, fontSize: 12.5, fontWeight: FontWeight.bold, letterSpacing: 0.4),
                        ),
                        const SizedBox(height: 2),
                        // Text(
                        //   'total_payable_amount_desc'.tr,
                        //   style: const TextStyle(
                        //       color: AppColors.textMuted, fontSize: 9.5),
                        // ),
                      ],
                    ),
                    Text(
                      '₹ ${NumberFormat('#,##,###').format(controller.finalTotalAmount)}',
                      style: TextStyle(color: p.greenText, fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Notice Box
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.bolt_rounded, color: p.amber, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${'invoice_notice_text'.tr} (₹ ${NumberFormat('#,##,###').format(controller.finalTotalAmount)})',
                          style: TextStyle(color: p.textMuted, fontSize: 9.5, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 20),

        // ==========================================================
        // DYNAMIC QR CODE IDENTITY SECTION (Matching Admin Panel)
        // ==========================================================
        _buildSectionHeader(
          'dynamic_qr_identity_title'.tr,
          'qr_auto_generated_desc'.tr,
        ),
        const SizedBox(height: 10),

        Builder(
          builder: (ctx) {
            final p = ctx.adv;
            return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.cardBorder),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // QR Code ID Row + Active Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.greenPillBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: p.green.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.fiber_manual_record, color: p.green, size: 10),
                        const SizedBox(width: 4),
                        Text('active_dynamic_qr_badge'.tr, style: TextStyle(color: p.greenText, fontSize: 9.5, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Obx(() => Text(controller.qrCodeId.value, style: TextStyle(color: p.violet, fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'monospace'))),
                ],
              ),
              const SizedBox(height: 14),

              // QR Code Visual Box
              Center(
                child: Container(
                  width: 140,
                  height: 160,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: p.isDark ? 0.2 : 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Obx(() {
                        final qrUrl =
                            'https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=${Uri.encodeComponent(controller.trackingGatewayUrl)}';
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(
                            qrUrl,
                            width: 96,
                            height: 96,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.qr_code_2_rounded,
                              size: 88,
                              color: Color(0xFF0F172A),
                            ),
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const SizedBox(
                                width: 96,
                                height: 96,
                                child: Center(
                                  child: SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF8B5CF6),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      }),
                      const SizedBox(height: 6),
                      Text(
                        'scan_camera_track_lead'.tr,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 8, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Tracking Gateway Box (Showing live link matching Admin Panel)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'tracking_gateway_url_label'.tr,
                          style: TextStyle(color: p.textSecondary, fontSize: 10.5, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: Icon(Icons.copy_rounded, color: p.violet, size: 15),
                          onPressed: controller.copyTrackingGatewayUrl,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                          tooltip: 'copy_link_tooltip'.tr,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Obx(() => Text(
                      controller.trackingGatewayUrl,
                      style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                    )),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: controller.qrRedirectUrlController,
                      builder: (context, value, child) {
                        final landing = value.text.trim();

                        if (landing.isNotEmpty) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Divider(
                                  color: p.divider,
                                  height: 10,
                                ),
                                Text(
                                  'landing_target_preview_label'.tr,
                                  style: TextStyle(
                                    color: p.textMuted,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  landing,
                                  style: TextStyle(
                                    color: p.greenText,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),
                  /*  Obx(() {
                      final landing = controller.qrRedirectUrlController.text.trim();
                      if (landing.isNotEmpty) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Divider(color: Color(0xFF1E293B), height: 10),
                              Text(
                                'landing_target_preview_label'.tr,
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                landing,
                                style: const TextStyle(color: Color(0xFF34D399), fontSize: 10.5, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),*/
                  ],
                ),
              ),
              // const SizedBox(height: 12),

              // // Destination Landing Target URL Input
              // _buildInputField(
              //   label: 'landing_target_url_label'.tr,
              //   controller: controller.qrRedirectUrlController,
              //   hint: 'landing_target_hint'.tr,
              //   keyboardType: TextInputType.url,
              // ),
              const SizedBox(height: 14),

              // QR Action Buttons (Share & Download)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: controller.shareQrCode,
                      icon: Icon(Icons.share_rounded, size: 14, color: p.iconPrimary),
                      label: Text('share_qr_btn'.tr, style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: p.cardBorder),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: controller.downloadQrCode,
                      icon: Icon(Icons.file_download_outlined, size: 14, color: p.violet),
                      label: Text('download_qr_btn'.tr, style: TextStyle(color: p.violet, fontSize: 11, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: p.violet),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
            );
          },
        ),
      ],
    );
  }

  // ==========================================================
  // STEP 6: REVIEW & FINAL SUBMISSION
  // ==========================================================
  Widget _buildStep6ReviewSubmit() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'review_submit_title'.tr,
          'review_submit_sub'.tr,
        ),
        const SizedBox(height: 14),

        // Section 1: Campaign Metadata
        _buildReviewSection(
          stepIndex: 1,
          title: 'campaign_overview_section'.tr,
          items: [
            {'label': 'campaign_name_label'.tr, 'value': controller.nameController.text},
            {'label': 'brand_name_label'.tr, 'value': controller.brandNameController.text},
            {'label': 'campaign_type_label'.tr, 'value': controller.getCampaignTypeLabel(controller.selectedCampaignType.value)},
            {'label': 'objective_label'.tr, 'value': controller.getObjectiveLabel(controller.selectedObjective.value)},
            {'label': 'campaign_category_label'.tr, 'value': controller.getCategoryLabel(controller.selectedCategory.value)},
          ],
        ),
        const SizedBox(height: 10),

        // Section 2: Customer / Client Details
        _buildReviewSection(
          stepIndex: 1,
          title: 'customer_billing_section'.tr,
          items: [
            {'label': 'customer_contact_name_label'.tr, 'value': controller.clientNameController.text},
            {'label': 'customer_company_label'.tr, 'value': controller.clientCompanyController.text},
            {'label': 'customer_mobile_label'.tr, 'value': controller.clientPhoneController.text},
            {'label': 'customer_email_label'.tr, 'value': controller.clientEmailController.text},
            {'label': 'location_city_label'.tr, 'value': '${controller.clientCityController.text}, ${controller.clientStateController.text}'},
          ],
        ),
        const SizedBox(height: 10),

        // Section 3: Screen Booking Mode & Independent Advertisements (Step 2)
        _buildReviewSection(
          stepIndex: 2,
          title: 'ads_and_targeting_step'.tr,
          items: [
            {
              'label': 'screen_booking_mode'.tr,
              'value': controller.slotType.value == 'exclusive'
                  ? 'exclusive_screen_position'.tr
                  : 'shared_rotation'.tr,
            },
            {'label': 'advertisements_label'.tr, 'value': '${controller.adConfigs.length}'},
            {'label': 'total_screens_label'.tr, 'value': '${controller.totalConfiguredScreensCount}'},
            {'label': 'total_geo_zones_label'.tr, 'value': '${controller.totalGeoZonesCount}'},
            {'label': 'media_playlist_label'.tr, 'value': '${controller.totalConfiguredMediaCount} ${'files_suffix'.tr}'},
          ],
        ),
        const SizedBox(height: 10),

        ...controller.adConfigs.asMap().entries.map((entry) {
          final i = entry.key;
          final ad = entry.value;
          final startStr = AdvertiserL10n.formatDate(ad.startDate.value);
          final endStr = AdvertiserL10n.formatDate(ad.endDate.value);
          final scheduleVal = ad.scheduleType.value == 'shift'
              ? ad.selectedShiftDef.localizedDisplayLabel
              : '${_formatTime12Hour(ad.slotStart.value)} – ${_formatTime12Hour(ad.slotEnd.value)}';
          final adNameText = ad.nameController.text.trim().isEmpty
              ? 'untitled_label'.tr
              : ad.nameController.text.trim();
          final screensDisplay = ad.selectedScreens
              .map((s) => AdvertiserAdConfig.localizedScreenPosition(s))
              .join(', ');
          final daysDisplay = ad.selectedDays
              .map((d) => AdvertiserAdConfig.localizedDay(d))
              .join(', ');
          final prioDisplay = AdvertiserAdConfig.localizedPriority(ad.priority.value);
          final fallbackDisplay = ad.fallbackBehavior.value == 'default'
              ? 'default_content_short'.tr
              : 'pause_ad_short'.tr;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildReviewSection(
              stepIndex: 2,
              title: 'ad_numbered_title'.trParams({'num': '${i + 1}', 'name': adNameText}),
              items: [
                {'label': 'screens_label'.tr, 'value': screensDisplay},
                {'label': 'media_label'.tr, 'value': '${ad.creativeItems.length} ${'files_suffix'.tr}'},
                {'label': 'geo_zones_label'.tr, 'value': '${ad.geofences.length}'},
                {'label': 'schedule_label'.tr, 'value': scheduleVal},
                {'label': 'effective_airtime_label'.tr, 'value': ad.localizedEffectiveAirtimeDisplay},
                {'label': 'flight_dates'.tr, 'value': '$startStr – $endStr'},
                {'label': 'active_days_label'.tr, 'value': daysDisplay},
                {
                  'label': 'rotation_fallback_label'.tr,
                  'value': '$prioDisplay · ${'weight_value_label'.trParams({'val': '${ad.rotationWeight.value}'})} · $fallbackDisplay',
                },
              ],
            ),
          );
        }),

        // Section 6: Budget & Payment Breakdown
        _buildReviewSection(
          stepIndex: 3,
          title: 'financial_ledger_section'.tr,
          items: [
            {'label': 'base_airtime_fee_label'.tr, 'value': '₹ ${NumberFormat('#,##,###').format(controller.baseAmountNum)}'},
            {'label': 'total_line_items_label'.tr, 'value': '${controller.breakdownItems.length} ${'items_suffix'.tr}'},
            {'label': 'total_payable_amount_label'.tr, 'value': '₹ ${NumberFormat('#,##,###').format(controller.finalTotalAmount)}'},
          ],
        ),
        const SizedBox(height: 10),

        // Section 7: QR Identity Setup
        _buildReviewSection(
          stepIndex: 3,
          title: 'qr_identity_section'.tr,
          items: [
            {'label': 'qr_code_id_label'.tr, 'value': controller.qrCodeId.value},
            {'label': 'tracking_gateway_url_label'.tr, 'value': controller.trackingGatewayUrl},
            if (controller.qrRedirectUrlController.text.trim().isNotEmpty)
              {'label': 'landing_target_preview_label'.tr, 'value': controller.qrRedirectUrlController.text.trim()},
          ],
        ),
        if (controller.deliveryMode.value == 'geofence') ...[
          const SizedBox(height: 12),
          Builder(
            builder: (ctx) {
              final p = ctx.adv;
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.blue.withValues(alpha: 0.35)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, color: p.blueText, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'geofence_workflow'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 11, height: 1.4),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  // ==========================================================
  // BOTTOM NAVIGATION & SUBMIT BAR
  // ==========================================================
  Widget _buildBottomActionBar() {
    final p = Get.context?.adv ?? AdvertiserPalette.current;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: p.cardBg,
        border: Border(top: BorderSide(color: p.cardBorder, width: 1.2)),
      ),
      child: Obx(() {
        final current = controller.currentStep.value;
        final isLast = current == controller.totalSteps;
        final isSubmitting = controller.isSubmitting.value;

        return Row(
          children: [
            if (current > 1)
              Expanded(
                flex: 1,
                child: OutlinedButton(
                  onPressed: isSubmitting ? null : controller.previousStep,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: p.cardBorder),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text('back_step_btn'.tr, style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            if (current > 1) const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: CustomButton(
                text: isLast ? (controller.isEditMode.value ? 'update_campaign_btn'.tr : 'publish_campaign_btn'.tr) : 'continue_step_btn'.tr,
                isGradient: true,
                isLoading: isSubmitting,
                onTap: controller.nextStep,
              ),
            ),
          ],
        );
      }),
    );
  }

  // ==========================================================
  // SUCCESS SCREEN (Matching CampaignSuccessPage)
  // ==========================================================
  Widget _buildSuccessScreen() {
    final p = Get.context?.adv ?? AdvertiserPalette.current;
    final created = controller.createdCampaign.value;
    final campaignCode = (created?.code != null && created!.code!.trim().isNotEmpty)
        ? created.code!.trim()
        : (created?.id.isNotEmpty == true ? 'CMP-${created!.id}' : '—');
    final submittedStr = AdvertiserL10n.formatDate(DateTime.now());

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: Color(0xFF10B981),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 44),
              ),
              const SizedBox(height: 20),
              Text(
                'campaign_submitted_title'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'campaign_submitted_desc'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Campaign Code + Status Review Badge (matches CampaignSuccessPage.jsx)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.cardBorder),
                  boxShadow: p.cardShadows,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          campaignCode,
                          style: TextStyle(
                            color: p.violet,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: campaignCode));
                            Get.snackbar(
                              'copied_title'.tr,
                              campaignCode,
                              snackPosition: SnackPosition.BOTTOM,
                              duration: const Duration(seconds: 2),
                            );
                          },
                          child: Icon(Icons.copy_rounded, size: 15, color: p.violet),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.amberPillBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: p.amber.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        'status_under_review'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.amberText, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Summary Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: p.cardBorder),
                  boxShadow: p.cardShadows,
                ),
                child: Column(
                  children: [
                    _buildSummaryLine('campaign_name_label'.tr, controller.nameController.text),
                    _buildSummaryLine('customer_contact_name_label'.tr, controller.clientNameController.text),
                    _buildSummaryLine('total_payable_amount_label'.tr, '₹ ${NumberFormat('#,##,###').format(controller.finalTotalAmount)}'),
                    _buildSummaryLine('duration'.tr, '${controller.durationDaysNumber} ${'days_suffix'.tr}'),
                    _buildSummaryLine('screens_label'.tr, '${controller.totalSelectedScreens} ${'screens_unit'.tr}'),
                    _buildSummaryLine('submitted_on'.tr, submittedStr),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (created != null && created.id.isNotEmpty) ...[
                CustomButton(
                  text: 'view_details'.tr,
                  isGradient: true,
                  onTap: () {
                    Get.offNamed(Routes.CAMPAIGN_DETAILS, arguments: created);
                  },
                ),
                const SizedBox(height: 10),
              ],
              CustomButton(
                text: 'view_in_campaigns_hub_btn'.tr,
                isGradient: created == null || created.id.isEmpty,
                onTap: () {
                  Get.back();
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: controller.resetForm,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  side: BorderSide(color: p.cardBorder),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  'create_another_campaign_btn'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // HELPER REUSABLE WIDGETS
  // ==========================================================
  Widget _buildSectionHeader(String title, String subtitle) {
    final p = Get.context?.adv ?? AdvertiserPalette.current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(subtitle, style: TextStyle(color: p.textMuted, fontSize: 11)),
      ],
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final p = Get.context?.adv ?? AdvertiserPalette.current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: TextStyle(color: p.textPrimary, fontSize: 12),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: p.textMuted, fontSize: 11),
            filled: true,
            fillColor: p.fieldBg,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.violet)),
          ),
        ),
      ],
    );
  }


  Widget _buildReviewSection({
    required int stepIndex,
    required String title,
    required List<Map<String, String>> items,
  }) {
    final p = Get.context?.adv ?? AdvertiserPalette.current;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => controller.goToStep(stepIndex),
                child: Text(
                  'edit'.tr,
                  maxLines: 1,
                  style: TextStyle(
                    color: p.violet,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          /*Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: () => controller.goToStep(stepIndex),
                child: Text('edit'.tr, style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),*/
          Divider(color: p.divider, height: 14),
          Column(
            children: items.map((it) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.5),
                child:
                Row(
                  children: [
                    Flexible(
                      flex: 2,
                      child: Text(
                        it['label'] ?? '',
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 10.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 3,
                      child: Text(
                        it['value']?.isNotEmpty == true
                            ? it['value']!
                            : '–',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                /*Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(it['label'] ?? '', style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5)),
                    Flexible(
                      child: Text(
                        it['value']?.isNotEmpty == true ? it['value']! : '–',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),*/
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryLine(String label, String value, {Color? color}) {
    final p = Get.context?.adv ?? AdvertiserPalette.current;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: p.textSecondary, fontSize: 11)),
          Text(value, style: TextStyle(color: color ?? p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  String _formatTime12Hour(String hhmm) {
    return AdvertiserL10n.formatHhmm12(hhmm);
  }

  Widget _buildStep2AdsAndTargeting(BuildContext context) {
    final p = context.adv;
    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              'ads_and_targeting_step'.tr,
              'ads_and_targeting_desc'.tr,
            ),
            const SizedBox(height: 14),

            // Screen Booking Mode
            Text(
              'screen_booking_mode'.tr,
              style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildBookingModeCard(
                    title: 'shared_rotation'.tr,
                    subtitle: 'rotate_with_other_ads'.tr,
                    isSelected: controller.slotType.value != 'exclusive',
                    onTap: () {
                      controller.slotType.value = 'shared';
                      controller.recheckAllAdsAvailability();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildBookingModeCard(
                    title: 'exclusive_screen_position'.tr,
                    subtitle: 'dedicated_screen_slot'.tr,
                    isSelected: controller.slotType.value == 'exclusive',
                    onTap: () {
                      controller.slotType.value = 'exclusive';
                      controller.recheckAllAdsAvailability();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Blue Summary Box: Independent Advertisements & Targeting
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'independent_ads_targeting'.tr,
                          style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: controller.addAdvertisement,
                        icon: const Icon(Icons.add, size: 16),
                        label: Text('add_ad_btn'.tr, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF1D4ED8),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      _buildBlueStatChip('advertisers_count_chip'.trParams({'count': '${controller.adConfigs.length}'})),
                      _buildBlueStatChip('screens_count_chip'.trParams({'count': '${controller.totalConfiguredScreensCount}'})),
                      _buildBlueStatChip('geo_zones_count_chip'.trParams({'count': '${controller.totalGeoZonesCount}'})),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Per-Advertisement Cards
            ...List.generate(controller.adConfigs.length, (index) {
              final ad = controller.adConfigs[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.cardBorder),
                  boxShadow: p.cardShadows,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'advertisement_numbered'.trParams({'num': '${index + 1}'}),
                            style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (controller.adConfigs.length > 1)
                          IconButton(
                            onPressed: () => controller.removeAdvertisement(index),
                            icon: Icon(Icons.delete_outline, color: p.red, size: 20),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: ad.nameController,
                      style: TextStyle(color: p.textPrimary, fontSize: 12.5),
                      decoration: InputDecoration(
                        hintText: 'advertisement_name_hint'.tr,
                        hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                        prefixIcon: Icon(Icons.campaign_outlined, color: p.iconMuted, size: 18),
                        filled: true,
                        fillColor: p.fieldBg,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Screen Checkboxes
                    Text(
                      'target_screens'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: ['left', 'right', 'front', 'rear'].map((pos) {
                        final isChecked = ad.selectedScreens.contains(pos);
                        return FilterChip(
                          label: Text(
                            AdvertiserAdConfig.localizedScreenPosition(pos),
                            style: TextStyle(
                              fontSize: 11,
                              color: isChecked ? p.blueText : p.textSecondary,
                              fontWeight: isChecked ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          selected: isChecked,
                          onSelected: (_) => controller.toggleAdScreen(index, pos),
                          backgroundColor: p.fieldBg,
                          selectedColor: p.bluePillBg,
                          checkmarkColor: p.blueText,
                          side: BorderSide(color: isChecked ? p.blue : p.cardBorder),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // Media Playlist
                    Text(
                      'media_playlist_subtitle'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    _buildStep2Creative(adIndex: index),
                    const SizedBox(height: 14),

                    // Geo-fenced Locations
                    Text(
                      'geofenced_eligible_title'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    CampaignGeofenceWidget(
                      values: ad.geofences
                          .map((g) => CampaignGeofenceModel(
                                label: g.label,
                                address: g.address,
                                latitude: g.latitude,
                                longitude: g.longitude,
                                radiusM: g.radiusM,
                              ))
                          .toList(),
                      campaignId: controller.isEditMode.value ? controller.editingCampaignId.value : null,
                      onChanged: (list) {
                        ad.geofences.assignAll(
                          list.map((g) => GovGeofenceModel(
                                label: g.label,
                                address: g.address,
                                latitude: g.latitude,
                                longitude: g.longitude,
                                radiusM: g.radiusM,
                              )),
                        );
                        controller.checkAdAvailability(index);
                      },
                    ),
                    const SizedBox(height: 14),

                    // Schedule & Operational Conditions
                    Text(
                      'schedule_operational_cond'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: ad.scheduleType.value,
                      isExpanded: true,
                      dropdownColor: p.elevatedBg,
                      iconEnabledColor: p.iconSecondary,
                      style: TextStyle(color: p.textPrimary, fontSize: 12),
                      decoration: InputDecoration(
                        labelText: 'schedule_type_label'.tr,
                        labelStyle: TextStyle(color: p.textSecondary, fontSize: 11),
                        filled: true,
                        fillColor: p.fieldBg,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                      ),
                      items: [
                        DropdownMenuItem(value: 'slot', child: Text('exact_time_slot'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'shift', child: Text('operational_shift'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (v) {
                        if (v != null) controller.updateAdScheduleType(index, v);
                      },
                    ),
                    const SizedBox(height: 10),
                    if (ad.scheduleType.value == 'shift') ...[
                      DropdownButtonFormField<String>(
                        initialValue: ad.shift.value,
                        isExpanded: true,
                        dropdownColor: p.elevatedBg,
                        iconEnabledColor: p.iconSecondary,
                        style: TextStyle(color: p.textPrimary, fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'vehicle_shift_label'.tr,
                          labelStyle: TextStyle(color: p.textSecondary, fontSize: 11),
                          filled: true,
                          fillColor: p.fieldBg,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                        ),
                        items: AdvertiserAdConfig.operationalShifts
                            .map((s) => DropdownMenuItem(
                                  value: s.value,
                                  child: Text(s.localizedDisplayLabel, maxLines: 1, overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) controller.updateAdShift(index, v);
                        },
                      ),
                      const SizedBox(height: 10),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => controller.pickAdStartTime(index, context),
                              borderRadius: BorderRadius.circular(8),
                              child: _buildTimeInfoBox('slot_start_label'.tr, _formatTime12Hour(ad.slotStart.value), showClockIcon: true),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: InkWell(
                              onTap: () => controller.pickAdEndTime(index, context),
                              borderRadius: BorderRadius.circular(8),
                              child: _buildTimeInfoBox('slot_end_label'.tr, _formatTime12Hour(ad.slotEnd.value), showClockIcon: true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                    // Effective airtime banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: p.bluePillBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.blue.withValues(alpha: 0.35)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'effective_airtime_caps'.tr,
                            style: TextStyle(color: p.blueText, fontSize: 9.5, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            ad.localizedEffectiveAirtimeDisplay,
                            style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          if (ad.scheduleType.value == 'shift')
                            Text(
                              ad.selectedShiftDef.localizedLabel,
                              style: TextStyle(color: p.blueSoftText, fontSize: 10),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Start & End Date pickers
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => controller.pickAdStartDate(index, context),
                            borderRadius: BorderRadius.circular(8),
                            child: _buildTimeInfoBox(
                              'start_date_label'.tr,
                              AdvertiserL10n.formatDate(ad.startDate.value),
                              showCalendarIcon: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () => controller.pickAdEndDate(index, context),
                            borderRadius: BorderRadius.circular(8),
                            child: _buildTimeInfoBox(
                              'end_date_label'.tr,
                              AdvertiserL10n.formatDate(ad.endDate.value),
                              showCalendarIcon: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Active Days (Sun..Sat)
                    Text(
                      'active_days'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: AdvertiserAdConfig.allDays.map((day) {
                        final isActive = ad.selectedDays.contains(day);
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: InkWell(
                              onTap: () => controller.toggleAdDay(index, day),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isActive ? null : p.fieldBg,
                                  gradient: isActive ? AppTheme.primaryGradient : null,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isActive ? Colors.transparent : p.cardBorder,
                                  ),
                                ),
                                child: Text(
                                  AdvertiserAdConfig.localizedDay(day),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isActive ? Colors.white : p.textMuted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // Rotation & Fallback Rules
                    Text(
                      'rotation_fallback_rules'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: ad.priority.value,
                            isExpanded: true,
                            dropdownColor: p.elevatedBg,
                            iconEnabledColor: p.iconSecondary,
                            style: TextStyle(color: p.textPrimary, fontSize: 12),
                            decoration: InputDecoration(
                              labelText: 'campaign_priority_label'.tr,
                              labelStyle: TextStyle(color: p.textSecondary, fontSize: 11),
                              filled: true,
                              fillColor: p.fieldBg,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                            ),
                            items: [
                              DropdownMenuItem(value: 'low', child: Text('priority_low_short'.tr)),
                              DropdownMenuItem(value: 'normal', child: Text('priority_normal_short'.tr)),
                              DropdownMenuItem(value: 'high', child: Text('priority_high_short'.tr)),
                            ],
                            onChanged: (v) {
                              if (v != null) ad.priority.value = v;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: ad.rotationWeightController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              _MaxIntInputFormatter(10),
                            ],
                            style: TextStyle(color: p.textPrimary, fontSize: 12.5),
                            onChanged: (v) {
                              final parsed = int.tryParse(v) ?? 1;
                              ad.rotationWeight.value = parsed.clamp(1, 10);
                            },
                            decoration: InputDecoration(
                              labelText: 'rotation_weight_range_label'.tr,
                              labelStyle: TextStyle(color: p.textSecondary, fontSize: 11),
                              filled: true,
                              fillColor: p.fieldBg,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: ad.fallbackBehavior.value,
                      isExpanded: true,
                      dropdownColor: p.elevatedBg,
                      iconEnabledColor: p.iconSecondary,
                      style: TextStyle(color: p.textPrimary, fontSize: 12),
                      decoration: InputDecoration(
                        labelText: 'outside_zone_gps_label'.tr,
                        labelStyle: TextStyle(color: p.textSecondary, fontSize: 11),
                        filled: true,
                        fillColor: p.fieldBg,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.cardBorder)),
                      ),
                      items: [
                        DropdownMenuItem(value: 'pause', child: Text('fallback_pause_ad'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'default', child: Text('fallback_default_content'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (v) {
                        if (v != null) ad.fallbackBehavior.value = v;
                      },
                    ),
                    const SizedBox(height: 14),
                    _buildAdAvailabilityBox(ad, index),
                  ],
                ),
              );
            }),
          ],
        ));
  }

  Widget _buildAdAvailabilityBox(AdvertiserAdConfig ad, int index) {
    final p = Get.context?.adv ?? AdvertiserPalette.current;
    final st = ad.availabilityStatus.value;
    Color borderColor = p.cardBorder;
    Color bgColor = p.fieldBg;
    Color badgeColor = p.textMuted;
    String badgeLabel = 'details_required_badge'.tr;
    if (st == 'checking') {
      borderColor = p.blue.withValues(alpha: 0.5);
      bgColor = p.bluePillBg;
      badgeColor = p.blueText;
      badgeLabel = 'checking_live_badge'.tr;
    } else if (st == 'available') {
      borderColor = p.green.withValues(alpha: 0.5);
      bgColor = p.greenPillBg;
      badgeColor = p.greenText;
      badgeLabel = 'available'.tr;
    } else if (st == 'conflict') {
      borderColor = p.red.withValues(alpha: 0.55);
      bgColor = p.redPillBg;
      badgeColor = p.redText;
      badgeLabel = 'conflict_found_badge'.tr;
    } else if (st == 'error') {
      borderColor = p.amber.withValues(alpha: 0.5);
      bgColor = p.amberPillBg;
      badgeColor = p.amberText;
      badgeLabel = 'check_unavailable_badge'.tr;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'real_time_availability_title'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.45)),
                ),
                child: Text(
                  badgeLabel,
                  style: TextStyle(color: badgeColor, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            ad.availabilityMessage.value,
            style: TextStyle(color: p.textSecondary, fontSize: 11),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton(
              onPressed: (st == 'checking' || ad.selectedScreens.isEmpty || ad.geofences.isEmpty)
                  ? null
                  : () => controller.checkAdAvailability(index),
              style: OutlinedButton.styleFrom(
                foregroundColor: p.blueText,
                side: BorderSide(color: p.blue),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text('recheck_now_btn'.tr, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingModeCard({
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final p = Get.context?.adv ?? AdvertiserPalette.current;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? p.bluePillBg : p.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? p.blue : p.cardBorder,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 3),
            Text(subtitle, style: TextStyle(color: p.textMuted, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildBlueStatChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildTimeInfoBox(
    String label,
    String value, {
    bool showClockIcon = false,
    bool showCalendarIcon = false,
  }) {
    final p = Get.context?.adv ?? AdvertiserPalette.current;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textMuted, fontSize: 9.5)),
                const SizedBox(height: 3),
                Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          if (showClockIcon)
            Icon(Icons.access_time_rounded, color: p.blueText, size: 15)
          else if (showCalendarIcon)
            Icon(Icons.calendar_today_rounded, color: p.blueText, size: 14),
        ],
      ),
    );
  }
}

class _MaxIntInputFormatter extends TextInputFormatter {
  final int maxValue;
  _MaxIntInputFormatter(this.maxValue);

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue;
    final parsed = int.tryParse(newValue.text);
    if (parsed == null || parsed > maxValue || parsed < 1) {
      return oldValue;
    }
    return newValue;
  }
}
