import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import 'package:vmovexa/app/modules/roles/advertiser/create_campaign/models/advertiser_ad_config.dart';
import 'package:vmovexa/app/modules/roles/advertiser/create_campaign/widgets/campaign_geofence_widget.dart';
import 'package:vmovexa/app/modules/roles/advertiser/create_campaign/widgets/client_address_map_picker.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_l10n_helper.dart';
import 'package:vmovexa/app/modules/roles/government/dashboard/controllers/government_dashboard_controller.dart';
import 'package:vmovexa/app/modules/roles/government/utils/gov_palette.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controllers/gov_create_campaign_controller.dart';

class GovCreateCampaignView extends GetView<GovCreateCampaignController> {
  const GovCreateCampaignView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.gov;
    return Obx(() {
      if (controller.isSubmitted.value) {
        return _buildSuccessScreen(p);
      }

      return Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: Column(
            children: [
              // Top Bar
              _buildTopBar(p),

              // Saved Draft Notice Banner (matching Admin Panel)
              _buildSavedDraftBanner(p),

              // Stepper Progress Bar (6 Steps)
              _buildStepperProgress(p),
              const SizedBox(height: 8),

              // Step Content Area
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCurrentStepBody(p),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Bottom Navigation & Submit Actions Bar
              _buildBottomActionBar(p),
            ],
          ),
        ),
      );
    });
  }

  // ==========================================================
  // TOP APP BAR
  // ==========================================================
  Widget _buildTopBar(GovPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.iconPrimary, size: 20),
            onPressed: controller.previousStep,
          ),
          Expanded(
            child: Column(
              children: [
                Obx(() => Text(
                  controller.isEditMode.value
                      ? 'edit_campaign_title'.tr
                      : 'create_public_welfare_broadcast'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                )),
                Obx(() {
                  final current = controller.currentStep.value;
                  final label = controller.stepLabels[current - 1];
                  return Text(
                    '${'step_x_of_y'.tr} $current / ${controller.totalSteps}: $label',
                    style: TextStyle(color: p.textMuted, fontSize: 10.5),
                    overflow: TextOverflow.ellipsis,
                  );
                }),
              ],
            ),
          ),
          Flexible(
            child: Obx(() {
              final hasDraft = controller.hasSavedDraft.value && !controller.isEditMode.value;
              final isSaved = controller.draftSavedAt.value.isNotEmpty;

              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasDraft) ...[
                    Flexible(
                      child: InkWell(
                        onTap: controller.restoreDraft,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: p.bluePillBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.blue.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.refresh_rounded, color: p.blueText, size: 13),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  'restore_draft_btn'.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.blueText,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: InkWell(
                      onTap: controller.saveDraft,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: isSaved ? p.greenPillBg : p.violetPillBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSaved
                                ? p.green.withValues(alpha: 0.6)
                                : p.violet.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isSaved ? Icons.check_circle_rounded : Icons.save_as_outlined,
                              color: isSaved ? p.greenText : p.violetText,
                              size: 13,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                isSaved
                                    ? '${'saved_badge'.tr} (${controller.draftSavedAt.value})'
                                    : 'save_draft_btn'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: isSaved ? p.greenText : p.violetText,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // SAVED DRAFT BANNER
  // ==========================================================
  Widget _buildSavedDraftBanner(GovPalette p) {
    return Obx(() {
      if (!controller.hasSavedDraft.value || controller.isEditMode.value || controller.draftInfo.value == null) {
        return const SizedBox.shrink();
      }
      final info = controller.draftInfo.value!;
      final campaignName = info['name']?.toString() ?? 'public_welfare_broadcast_preview'.tr;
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
                        color: p.indigo.withValues(alpha: 0.3),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: OutlinedButton.icon(
                    onPressed: controller.discardDraft,
                    icon: Icon(Icons.delete_outline_rounded, size: 13, color: p.textMuted),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'discard_btn'.tr,
                        maxLines: 1,
                        style: TextStyle(color: p.textMuted, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: p.borderStrong),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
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
  // STEPPER PROGRESS (6 Steps)
  // ==========================================================
  Widget _buildStepperProgress(GovPalette p) {
    return Obx(() {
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
                      GestureDetector(
                        onTap: () => controller.goToStep(stepNum),
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: (isCompleted || isCurrent) ? AppTheme.primaryGradient : null,
                            color: (isCompleted || isCurrent) ? null : p.fieldBg,
                            border: Border.all(
                              color: isCurrent ? Colors.white : (isCompleted ? Colors.transparent : p.cardBorder),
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
                      if (index < controller.totalSteps - 1)
                        Expanded(
                          child: Container(
                            height: 2.5,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              gradient: isCompleted ? AppTheme.primaryGradient : null,
                              color: isCompleted ? null : p.fieldBg,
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
                Flexible(
                  child: Text(
                    '${((current - 1) / (controller.totalSteps - 1) * 100).round()}% ${'completed_pct_suffix'.tr}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.violetText, fontSize: 9.5, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 2,
                  child: Text(
                    controller.stepLabels[current - 1],
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textPrimary, fontSize: 9.5, fontWeight: FontWeight.bold),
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
  // CURRENT STEP BODY
  // ==========================================================
  Widget _buildCurrentStepBody(GovPalette p) {
    switch (controller.currentStep.value) {
      case 1:
        return _buildStep1Info(p);
      case 2:
        return Builder(builder: (ctx) => _buildStep2AdsAndTargeting(ctx, p));
      case 3:
        return _buildStep5BudgetAndQr(p);
      case 4:
        return _buildStep6ReviewSubmit(p);
      default:
        return _buildStep1Info(p);
    }
  }

  // ==========================================================
  // STEP 1: INFORMATION & NODAL OFFICER DETAILS
  // ==========================================================
  Widget _buildStep1Info(GovPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          p,
          title: 'step_campaign_info'.tr,
          subtitle: 'create_gov_campaign_sub'.tr,
        ),
        const SizedBox(height: 16),

        _buildCard(
          p,
          children: [
            _buildFieldLabel(p, 'campaign_name_label'.tr, isRequired: true),
            _buildTextField(
              p,
              controller: controller.nameController,
              hint: 'gov_campaign_name_hint'.tr,
              icon: Icons.campaign_rounded,
            ),
            const SizedBox(height: 14),

            _buildFieldLabel(p, 'gov_dept_sponsoring_authority'.tr, isRequired: true),
            _buildTextField(
              p,
              controller: controller.brandNameController,
              hint: 'gov_dept_sponsoring_ph'.tr,
              icon: Icons.account_balance_rounded,
            ),
            const SizedBox(height: 14),

            // Campaign Type 4-box selectable grid matching Admin Panel
            _buildFieldLabel(p, 'campaign_type_label'.tr, isRequired: true),
            const SizedBox(height: 6),
            Obx(() {
              final current = controller.selectedCampaignType.value;
              final types = [
                {'key': 'Public Awareness', 'label': 'type_public_awareness'.tr, 'icon': Icons.campaign_rounded},
                {'key': 'Policy Promotion', 'label': 'type_policy_promotion'.tr, 'icon': Icons.description_rounded},
                {'key': 'Tourism', 'label': 'type_tourism'.tr, 'icon': Icons.travel_explore_rounded},
                {'key': 'Election Campaign', 'label': 'type_election_campaign'.tr, 'icon': Icons.how_to_vote_rounded},
              ];
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.9,
                ),
                itemCount: types.length,
                itemBuilder: (context, index) {
                  final item = types[index];
                  final isSelected = current == item['key'];
                  return InkWell(
                    onTap: () => controller.selectedCampaignType.value = item['key'] as String,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: isSelected ? AppTheme.primaryGradient : null,
                        color: isSelected ? null : p.fieldBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? Colors.transparent : p.cardBorder,
                          width: 1.2,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: p.indigo.withValues(alpha: 0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                )
                              ]
                            : null,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      child: Row(
                        children: [
                          Icon(
                            item['icon'] as IconData,
                            size: 22,
                            color: isSelected ? Colors.white : p.textMuted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item['label'] as String,
                              style: TextStyle(
                                color: isSelected ? Colors.white : p.textBody,
                                fontSize: 11.5,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
            const SizedBox(height: 14),

            _buildFieldLabel(p, 'description_label'.tr),
            _buildTextField(
              p,
              controller: controller.descriptionController,
              hint: 'campaign_desc_hint'.tr,
              maxLines: 3,
            ),
            const SizedBox(height: 14),

            // Objective and Category Dropdowns side-by-side
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel(p, 'objective_label'.tr, isRequired: true),
                      Obx(() => _buildDropdown(
                        p,
                        value: controller.selectedObjective.value,
                        items: controller.objectives,
                        onChanged: (v) {
                          if (v != null) controller.selectedObjective.value = v;
                        },
                      )),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel(p, 'category_label'.tr, isRequired: true),
                      Obx(() => _buildDropdown(
                        p,
                        value: controller.selectedCategory.value,
                        items: controller.categories,
                        onChanged: (v) {
                          if (v != null) controller.selectedCategory.value = v;
                        },
                      )),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Sponsoring Authority & Nodal Officer Details
        _buildSectionHeader(
          p,
          title: 'gov_authority_contact_details'.tr,
          subtitle: 'gov_step1_subtitle'.tr,
        ),
        const SizedBox(height: 14),

        _buildCard(
          p,
          children: [
            // Authority Recipient Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.bluePillBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.blue.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.person_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'gov_authority_contact_details'.tr,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                            // const SizedBox(width: 6),
                            // Container(
                            //   padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            //   decoration: BoxDecoration(
                            //     color: const Color(0xFF3B82F6).withValues(alpha: 0.2),
                            //     borderRadius: BorderRadius.circular(6),
                            //   ),
                            //   child: Text(
                            //     'gov_official_recipient_badge'.tr,
                            //     style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 9, fontWeight: FontWeight.bold),
                            //   ),
                            // ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'gov_create.contact_point_desc'.tr,
                          style: TextStyle(color: p.textMuted, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            _buildFieldLabel(p, 'gov_nodal_officer_name'.tr, isRequired: true),
            _buildTextField(
              p,
              controller: controller.clientNameController,
              hint: 'gov_nodal_officer_ph'.tr,
              icon: Icons.person_pin_rounded,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
              ],
            ),
            const SizedBox(height: 14),

            _buildFieldLabel(p, 'gov_agency_dept_name'.tr),
            _buildTextField(
              p,
              controller: controller.clientCompanyController,
              hint: 'gov_agency_dept_ph'.tr,
              icon: Icons.domain_rounded,
            ),
            const SizedBox(height: 14),

            // Phone with Broadcast Alerts badge and hint
            Row(
              children: [
                Expanded(child: _buildFieldLabel(p, 'gov_official_contact_phone'.tr, isRequired: true)),
                const SizedBox(width: 6),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: p.bluePillBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: p.blue.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.phone_in_talk_rounded, size: 10, color: p.blueText),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'broadcast_alerts_badge'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.blueText, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            _buildTextField(
              p,
              controller: controller.clientPhoneController,
              hint: '+91 98765 43210',
              icon: Icons.phone_rounded,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 12),
              child: Text(
                'broadcast_alerts_hint'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 10),
              ),
            ),

            // Email with Official Notification badge and hint
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  flex: 3,
                  child: _buildFieldLabel(p, 'gov_official_department_email'.tr, isRequired: true),
                ),
                const SizedBox(width: 6),
                Flexible(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: p.greenPillBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: p.green.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.mail_outline_rounded, size: 10, color: p.greenText),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'official_notification_badge'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.greenText,
                              fontSize: 9,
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
            /* Row(
              children: [
                Expanded(child: _buildFieldLabel('gov_official_department_email'.tr, isRequired: true)),
                const SizedBox(width: 6),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.mail_outline_rounded, size: 10, color: Color(0xFF34D399)),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'official_notification_badge'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Color(0xFF34D399), fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),*/
            _buildTextField(
              p,
              controller: controller.clientEmailController,
              hint: 'transport.director@gov.in',
              icon: Icons.mail_rounded,
              keyboardType: TextInputType.emailAddress,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 14),
              child: Text(
                'official_notification_hint'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 10),
              ),
            ),

            // Department Office / Headquarters Location section
            Divider(color: p.divider, height: 24),
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: p.bluePillBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(Icons.location_on_rounded, color: p.blue, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'dept_office_hq_location'.tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'dept_office_hq_sub'.tr,
                        style: TextStyle(color: p.textMuted, fontSize: 9.5),
                      ),
                    ],
                  ),
                ),
                if (controller.clientCityController.text.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 110),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: p.bluePillBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: p.blue.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          controller.clientCityController.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.blueText, fontSize: 9.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),

            ClientAddressMapPicker(
              searchController: controller.clientSearchController,
              addressController: controller.clientAddressController,
              cityController: controller.clientCityController,
              stateController: controller.clientStateController,
              pincodeController: controller.clientPincodeController,
              initialLat: controller.clientLatitude.value,
              initialLng: controller.clientLongitude.value,
              title: 'dept_office_hq_location'.tr,
              subtitle: 'dept_office_hq_sub'.tr,
              searchHint: 'search_dept_ph'.tr,
              onLocationChanged: controller.updateClientLocation,
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================================
  // STEP 2: CREATIVE ASSETS & STREAMING
  // ==========================================================
  Widget _buildStep2Creative(GovPalette p, {int adIndex = 0}) {
    final ad = controller.adConfigs[adIndex];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          p,
          title: 'step_creative_assets'.tr,
          subtitle: 'gov_step2_subtitle'.tr,
        ),
        const SizedBox(height: 16),

        // 5 Tabs: All, Image, Video, PDF Document, URL (YouTube / Web)
        Obx(() {
          final tabs = [
            {'type': 'All', 'label': 'all_creatives_tab'.tr, 'icon': Icons.folder_open_rounded},
            {'type': 'Image', 'label': 'image_tab'.tr, 'icon': Icons.image_rounded},
            {'type': 'Video', 'label': 'video_tab'.tr, 'icon': Icons.videocam_rounded},
            {'type': 'PDF', 'label': 'pdf_document_tab'.tr, 'icon': Icons.picture_as_pdf_rounded},
            {'type': 'URL', 'label': 'url_youtube_tab'.tr, 'icon': Icons.link_rounded},
          ];
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: tabs.map((tab) {
                final isSelected = ad.selectedCreativeType.value == tab['type'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => ad.selectedCreativeType.value = tab['type'] as String,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: isSelected ? AppTheme.primaryGradient : null,
                        color: isSelected ? null : p.fieldBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? Colors.transparent : p.cardBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            tab['icon'] as IconData,
                            size: 16,
                            color: isSelected ? Colors.white : p.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            tab['label'] as String,
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              color: isSelected ? Colors.white : p.textMuted,
                              fontSize: 11.5,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }),
        const SizedBox(height: 16),

        // Upload Area or URL Input based on selectedCreativeType
        Obx(() {
          if (ad.selectedCreativeType.value == 'URL') {
            return _buildCard(
              p,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.smart_display_rounded, color: Colors.red, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'youtube_video_url_title'.tr,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (ad.detectedYtId.value.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: p.greenPillBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: p.green.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            'youtube_stream_id_title'.trParams({'id': ad.detectedYtId.value}),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.greenText, fontSize: 9.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        p,
                        controller: ad.youtubeUrlController,
                        hint: 'youtube_url_or_hint'.tr,
                        icon: Icons.link_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: () => controller.addVideoUrlToCreatives(adIndex: adIndex),
                        icon: const Icon(Icons.add_rounded, color: Colors.white),
                        tooltip: 'add_to_creatives_btn'.tr,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'gov_create.supports_stream_links'.tr,
                    style: TextStyle(color: p.textMuted, fontSize: 10),
                  ),
                ),
              ],
            );
          }

          // Upload Card for Images, Videos, PDFs
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: p.cardAltBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.cardBorder, style: BorderStyle.solid),
            ),
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: p.indigoPillBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.cloud_upload_rounded, color: p.indigoText, size: 28),
                ),
                const SizedBox(height: 10),
                Text(
                  'gov_create.upload_creative_assets'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'gov_create.attach_assets_desc'.tr,
                  style: TextStyle(color: p.textMuted, fontSize: 11),
                ),
                const SizedBox(height: 14),

                // Action buttons based on active tab
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (ad.selectedCreativeType.value == 'All' || ad.selectedCreativeType.value == 'Image')
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _buildSmallGradientBtn(
                          icon: Icons.image_rounded,
                          label: 'image_tab'.tr,
                          onTap: () => controller.pickMedia('Image', adIndex: adIndex),
                        ),
                      ),
                    if (ad.selectedCreativeType.value == 'All' || ad.selectedCreativeType.value == 'Video')
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _buildSmallGradientBtn(
                          icon: Icons.videocam_rounded,
                          label: 'video_tab'.tr,
                          onTap: () => controller.pickMedia('Video', adIndex: adIndex),
                        ),
                      ),
                    if (ad.selectedCreativeType.value == 'All' || ad.selectedCreativeType.value == 'PDF')
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _buildSmallGradientBtn(
                          icon: Icons.picture_as_pdf_rounded,
                          label: 'pdf'.tr,
                          onTap: () => controller.pickMedia('PDF', adIndex: adIndex),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'gov_create.supported_formats_hint'.tr,
                  style: TextStyle(color: p.textMuted, fontSize: 9.5),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 16),

        // Creative Specifications Table
        Obx(() {
          final active = ad.creativeItems.isNotEmpty && ad.selectedPreviewIndex.value < ad.creativeItems.length
              ? ad.creativeItems[ad.selectedPreviewIndex.value]
              : (ad.creativeItems.isNotEmpty ? ad.creativeItems.first : null);

          final resolution = active?.resolution ?? '1920x1080';
          final duration = active != null
              ? '${active.durationSec}${'seconds_suffix_s'.tr}'
              : '15${'seconds_suffix_s'.tr}';
          final format = active != null
              ? (active.type == 'Video'
                  ? 'mp4_video_format'.tr
                  : active.type == 'PDF'
                      ? 'pdf_document_tab'.tr
                      : active.type == 'URL'
                          ? 'gov_create.online_stream'.tr
                          : 'gov_create.png_jpg_image'.tr)
              : 'gov_create.png_jpg_image'.tr;

          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.cardAltBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'creative_specifications'.tr + (active != null ? ' (${active.name})' : ''),
                        style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (active != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: p.indigoPillBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: p.indigo.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          'selected_for_preview'.tr,
                          style: TextStyle(color: p.indigoText,
                              fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildSpecTile(p, 'spec_resolution'.tr, resolution),
                    const SizedBox(width: 8),
                    _buildSpecTile(p, 'spec_aspect_ratio'.tr, '16:9'),
                    const SizedBox(width: 8),
                    _buildSpecTile(p, 'duration'.tr, duration),
                    const SizedBox(width: 8),
                    _buildSpecTile(p, 'format_prefix'.tr, format),
                  ],
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 16),

        // Display Mockup Preview (16:9 Transit Screen)
        _buildDisplayMockupPreview(p, adIndex),
        const SizedBox(height: 16),

        // Uploaded Creatives List with Duration picker & Delete
        _buildCreativeAssetsGallery(p, adIndex),
      ],
    );
  }

  Widget _buildDisplayMockupPreview(GovPalette p, int adIndex) {
    final ad = controller.adConfigs[adIndex];
    return Obx(() {
      final active = ad.creativeItems.isNotEmpty && ad.selectedPreviewIndex.value < ad.creativeItems.length
          ? ad.creativeItems[ad.selectedPreviewIndex.value]
          : (ad.creativeItems.isNotEmpty ? ad.creativeItems.first : null);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'display_mockup_preview'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              // if (active != null)
              //   Container(
              //     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              //     decoration: BoxDecoration(
              //       color: const Color(0xFF10B981).withValues(alpha: 0.15),
              //       borderRadius: BorderRadius.circular(6),
              //       border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
              //     ),
              //     child: Text(
              //       '● Previewing ${active.name} (${active.type})',
              //       style: const TextStyle(color: Color(0xFF34D399), fontSize: 9.5, fontWeight: FontWeight.bold),
              //     ),
              //   )
               if (controller.selectedCreativeType.value == 'URL' && controller.detectedYtId.value.isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: p.greenPillBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: p.green.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      'gov_create.live_yt_player'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.greenText, fontSize: 9.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ]
              else ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: p.subtleOverlay,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'gov_create.standby_mockup'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textMuted, fontSize: 9.5),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),

          // 16:9 Black Screen Frame
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF030712),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1F2937), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Stack(
                  children: [
                    // Mockup Content
                    Positioned.fill(
                      child: _buildMockupInnerContent(active),
                    ),

                    // Top Bezel Header Badge
                    Positioned(
                      top: 8,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF10B981),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 160),
                              child: Text(
                                'vmovexa_screen_preview'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildMockupInnerContent(CreativeItemModel? active) {
    if (active != null) {
      if (active.type == 'Video') {
        return Container(
          color: const Color(0xFF0B0F19),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.4),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 10),
              Text(
                active.name,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                '${active.durationSec}${'seconds_suffix_s'.tr} ${'video_playback_label'.tr} · ${GovernmentDashboardController.localizedMediaSize(active.size)}',
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
              ),
            ],
          ),
        );
      }

      if (active.type == 'PDF') {
        return Container(
          color: const Color(0xFF0F172A),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.4)),
                ),
                child: const Icon(Icons.picture_as_pdf_rounded, color: Colors.redAccent, size: 28),
              ),
              const SizedBox(height: 8),
              Text(
                active.name,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                '${'vector_pdf_creative'.tr} · ${GovernmentDashboardController.localizedMediaSize(active.size)}',
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10.5),
              ),
              const SizedBox(height: 6),
              Text(
                'pdf_broadcast_screen_hint'.tr,
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 9.5),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }

      if (active.type == 'URL') {
        return Container(
          color: const Color(0xFF0F172A),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_circle_fill_rounded, color: Colors.red, size: 38),
              ),
              const SizedBox(height: 8),
              Text(
                active.name,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                active.videoUrl ?? 'online_video_stream'.tr,
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      }

      // Default: Image
      if (active.localPath != null && active.localPath!.isNotEmpty) {
        final f = File(active.localPath!);
        if (f.existsSync()) {
          return Image.file(
            f,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => _buildPlaceholderGraphic(active.name),
          );
        }
      }
      if (active.previewUrl != null && active.previewUrl!.isNotEmpty) {
        return Image.network(
          active.previewUrl!,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholderGraphic(active.name),
        );
      }
      return _buildPlaceholderGraphic(active.name);
    }

    // Standby State
    return Container(
      color: const Color(0xFF0B0F19),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.tv_rounded, color: Color(0xFF94A3B8), size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            'screen_standby_title'.tr,
            style: const TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 3),
          Text(
            'screen_standby_sub'.tr,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderGraphic(String title) {
    return Container(
      color: const Color(0xFF1E293B),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.image_rounded, color: Color(0xFF94A3B8), size: 36),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecTile(GovPalette p, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: p.fieldBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.subtleBorder),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: p.textMuted, fontSize: 9),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallGradientBtn({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreativeAssetsGallery(GovPalette p, int adIndex) {
    final ad = controller.adConfigs[adIndex];
    return Obx(() {
      if (ad.creativeItems.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'added_creatives_count'.trParams({'count': '${ad.creativeItems.length}'}),
            style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...ad.creativeItems.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isSelectedForPreview = ad.selectedPreviewIndex.value == index;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.cardAltBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelectedForPreview ? p.indigo : p.cardBorder,
                  width: isSelectedForPreview ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  // Radio/Selector for preview
                  InkWell(
                    onTap: () => controller.selectPreviewItem(index, adIndex: adIndex),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelectedForPreview ? p.indigo : Colors.transparent,
                        border: Border.all(
                          color: isSelectedForPreview ? p.indigo : p.textMuted,
                          width: 1.5,
                        ),
                      ),
                      child: isSelectedForPreview
                          ? const Icon(Icons.check, size: 14, color: Colors.white)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Media Icon
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: p.fieldBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      item.type == 'Video'
                          ? Icons.videocam_rounded
                          : item.type == 'PDF'
                              ? Icons.picture_as_pdf_rounded
                              : item.type == 'URL'
                                  ? Icons.smart_display_rounded
                                  : Icons.image_rounded,
                      color: item.type == 'Video'
                          ? p.blueText
                          : item.type == 'PDF'
                              ? Colors.redAccent
                              : item.type == 'URL'
                                  ? Colors.red
                                  : p.greenText,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            // Container(
                            //   padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            //   decoration: BoxDecoration(
                            //     color: Colors.white.withValues(alpha: 0.08),
                            //     borderRadius: BorderRadius.circular(4),
                            //   ),
                            //   child: Text(
                            //     item.type,
                            //     style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 9, fontWeight: FontWeight.bold),
                            //   ),
                            // ),
                            // const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${GovernmentDashboardController.localizedMediaSize(item.size)} · ${item.resolution}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.textMuted, fontSize: 9.5),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Duration selector chips
                  PopupMenuButton<int>(
                    initialValue: item.durationSec,
                    onSelected: (d) => controller.updateCreativeDuration(item.id, d, adIndex: adIndex),
                    color: p.elevatedBg,
                    itemBuilder: (context) => [10, 15, 30, 60].map((d) {
                      return PopupMenuItem<int>(
                        value: d,
                        child: Text('$d${'seconds_suffix_s'.tr} ${'common_duration'.tr}', style: TextStyle(color: p.textPrimary, fontSize: 11)),
                      );
                    }).toList(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                      decoration: BoxDecoration(
                        color: p.subtleOverlay,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Text('${item.durationSec}${'seconds_suffix_s'.tr}', style: TextStyle(color: p.textBody, fontSize: 10.5, fontWeight: FontWeight.bold)),
                          Icon(Icons.arrow_drop_down, color: p.textMuted, size: 16),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Delete button
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded, color: p.red, size: 18),
                    onPressed: () => controller.removeCreativeItem(item.id, adIndex: adIndex),
                  ),
                ],
              ),
            );
          }),
        ],
      );
    });
  }

  // ==========================================================
  // STEP 5: BUDGET BREAKDOWN & CITIZEN QR IDENTITY
  // ==========================================================
  Widget _buildStep5BudgetAndQr(GovPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          p,
          title: 'step_budget_breakdown'.tr,
          subtitle: 'gov_pricing_step_subtitle'.tr,
        ),
        const SizedBox(height: 16),

        // Base Airtime Broadcast Fee (₹)
        _buildCard(
          p,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildFieldLabel(p, 'base_airtime_broadcast_fee'.tr, isRequired: true),
                // Container(
                //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                //   decoration: BoxDecoration(
                //     color: const Color(0xFF1E293B),
                //     borderRadius: BorderRadius.circular(6),
                //     border: Border.all(color: AppColors.cardBorder),
                //   ),
                //   child: Text('base_flight_investment'.tr,
                //       style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold)),
                // ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.inputBorder),
              ),
              child: TextField(
                controller: controller.baseAmountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                style: TextStyle(color: p.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                onChanged: (_) => controller.breakdownItems.refresh(),
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.currency_rupee_rounded, color: p.textBody, size: 20),
                  hintText: '25000',
                  hintStyle: TextStyle(color: p.textMuted),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'gov_create.base_rate_desc'.tr,
              style: TextStyle(color: p.textMuted, fontSize: 10),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Itemized Payment Breakdown Builder
        _buildCard(
          p,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'gov_create.itemized_breakdown'.tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'gov_create.itemized_breakdown_desc'.tr,
                        style: TextStyle(color: p.textMuted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: controller.addBreakdownItem,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: p.indigo.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  'add_line_item_btn'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Dynamic Breakdown Items
            Obx(() {
              if (controller.breakdownItems.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.cardBorder, style: BorderStyle.solid),
                  ),
                  child: Column(
                    children: [
                      Text('no_custom_line_items'.tr, style: TextStyle(color: p.textBody, fontSize: 11.5, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('click_add_line_item_hint'.tr, style: TextStyle(color: p.textMuted, fontSize: 10), textAlign: TextAlign.center),
                    ],
                  ),
                );
              }

              return Column(
                children: controller.breakdownItems.map((item) {
                  final isTax = item.type == 'tax' || item.key.contains('GST');

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.cardAltBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.cardBorder),
                    ),
                    child: Column(
                      children: [
                        // Row 1: Item Preset Dropdown + Type + Delete
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('item_col_label'.tr, style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    decoration: BoxDecoration(
                                      color: p.inputBg,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: p.inputBorder),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: [
                                          'GST_CGST', 'GST_SGST', 'GST_IGST', 'GST_CESS',
                                          'FEE_AIRTIME_BROADCAST', 'FEE_HARDWARE_RENTAL', 'FEE_CREATIVE_DESIGN', 'FEE_ONBOARDING_SETUP',
                                          'DISCOUNT_VOLUME', 'DISCOUNT_PROMO', 'CUSTOM',
                                        ].contains(item.key) ? item.key : 'CUSTOM',
                                        dropdownColor: p.elevatedBg,
                                        isExpanded: true,
                                        icon: Icon(Icons.arrow_drop_down, color: p.textBody, size: 18),
                                        style: TextStyle(color: p.textPrimary, fontSize: 11),
                                        items: [
                                          DropdownMenuItem<String>(enabled: false, value: 'HEADER_TAX', child: Text('statutory_taxes_group'.tr, style: TextStyle(color: p.amberText, fontSize: 9.5, fontWeight: FontWeight.bold))),
                                          DropdownMenuItem<String>(value: 'GST_CGST', child: Text('item_cgst_9'.tr, style: const TextStyle(fontSize: 11))),
                                          DropdownMenuItem<String>(value: 'GST_SGST', child: Text('item_sgst_9'.tr, style: const TextStyle(fontSize: 11))),
                                          DropdownMenuItem<String>(value: 'GST_IGST', child: Text('item_igst_18'.tr, style: const TextStyle(fontSize: 11))),
                                          DropdownMenuItem<String>(value: 'GST_CESS', child: Text('item_gst_cess'.tr, style: const TextStyle(fontSize: 11))),
                                          DropdownMenuItem<String>(enabled: false, value: 'HEADER_COMM', child: Text('commercial_charges_group'.tr, style: TextStyle(color: p.blueText, fontSize: 9.5, fontWeight: FontWeight.bold))),
                                          DropdownMenuItem<String>(value: 'FEE_AIRTIME_BROADCAST', child: Text('item_airtime_fee'.tr, style: const TextStyle(fontSize: 11))),
                                          DropdownMenuItem<String>(value: 'FEE_HARDWARE_RENTAL', child: Text('item_hardware_rental'.tr, style: const TextStyle(fontSize: 11))),
                                          DropdownMenuItem<String>(value: 'FEE_CREATIVE_DESIGN', child: Text('item_creative_design'.tr, style: const TextStyle(fontSize: 11))),
                                          DropdownMenuItem<String>(value: 'FEE_ONBOARDING_SETUP', child: Text('item_onboarding_setup'.tr, style: const TextStyle(fontSize: 11))),
                                          DropdownMenuItem<String>(enabled: false, value: 'HEADER_DISC', child: Text('discounts_group'.tr, style: TextStyle(color: p.greenText, fontSize: 9.5, fontWeight: FontWeight.bold))),
                                          DropdownMenuItem<String>(value: 'DISCOUNT_VOLUME', child: Text('item_discount_volume'.tr, style: const TextStyle(fontSize: 11))),
                                          DropdownMenuItem<String>(value: 'DISCOUNT_PROMO', child: Text('item_discount_promo'.tr, style: const TextStyle(fontSize: 11))),
                                          DropdownMenuItem<String>(enabled: false, value: 'HEADER_CUST', child: Text('custom_item_group'.tr, style: TextStyle(color: p.textBody, fontSize: 9.5, fontWeight: FontWeight.bold))),
                                          DropdownMenuItem<String>(value: 'CUSTOM', child: Text('item_custom_fee'.tr, style: const TextStyle(fontSize: 11))),
                                        ],
                                        onChanged: (val) {
                                          if (val != null && !val.startsWith('HEADER_')) {
                                            controller.selectBreakdownPreset(item.id, val);
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('type_label'.tr, style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    decoration: BoxDecoration(
                                      color: p.inputBg,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: p.inputBorder),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: item.type,
                                        dropdownColor: p.elevatedBg,
                                        isExpanded: true,
                                        icon: Icon(Icons.arrow_drop_down, color: p.textBody, size: 18),
                                        style: TextStyle(color: p.textPrimary, fontSize: 11),
                                        items: [
                                          DropdownMenuItem<String>(value: 'charge', child: Text('charge_plus'.tr, style: TextStyle(fontSize: 11, color: p.blueText))),
                                          DropdownMenuItem<String>(value: 'discount', child: Text('discount_minus'.tr, style: TextStyle(fontSize: 11, color: p.greenText))),
                                          DropdownMenuItem<String>(value: 'tax', child: Text('tax_plus'.tr, style: TextStyle(fontSize: 11, color: p.amberText))),
                                        ],
                                        onChanged: (val) {
                                          if (val != null) controller.updateBreakdownItemType(item.id, val);
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              icon: Icon(Icons.close_rounded, color: p.red, size: 18),
                              onPressed: () => controller.removeBreakdownItem(item.id),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Row 2: Description + Amount with shortcuts
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('description_label'.tr, style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: p.inputBg,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: p.inputBorder),
                                    ),
                                    child: TextField(
                                      controller: TextEditingController(text: item.label)..selection = TextSelection.collapsed(offset: item.label.length),
                                      style: TextStyle(color: p.textPrimary, fontSize: 11),
                                      decoration: InputDecoration(
                                        hintText: 'item_description_hint'.tr,
                                        hintStyle: TextStyle(color: p.textMuted, fontSize: 10.5),
                                        border: InputBorder.none,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      ),
                                      onChanged: (val) => controller.updateBreakdownItemLabel(item.id, val),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'amount_inr'.tr,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      if (isTax)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            InkWell(
                                              onTap: () {
                                                final taxVal = (controller.baseAmountNum * 0.09).roundToDouble();
                                                controller.updateBreakdownItemAmount(item.id, taxVal);
                                              },
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                                decoration: BoxDecoration(
                                                  color: p.indigoPillBg,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text('9%', style: TextStyle(color: p.indigoText, fontSize: 8.5, fontWeight: FontWeight.bold)),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            InkWell(
                                              onTap: () {
                                                final taxVal = (controller.baseAmountNum * 0.18).roundToDouble();
                                                controller.updateBreakdownItemAmount(item.id, taxVal);
                                              },
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                                decoration: BoxDecoration(
                                                  color: p.indigoPillBg,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text('18%', style: TextStyle(color: p.indigoText, fontSize: 8.5, fontWeight: FontWeight.bold)),
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: p.inputBg,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: p.inputBorder),
                                    ),
                                    child: TextField(
                                      controller: controller.getAmountController(item),
                                      keyboardType: TextInputType.number,
                                      style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                                      decoration: InputDecoration(
                                        prefixText: '₹ ',
                                        prefixStyle: TextStyle(color: p.textMuted, fontSize: 11),
                                        border: InputBorder.none,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                      ),
                                      onChanged: (val) {
                                        final numVal = double.tryParse(val) ?? 0.0;
                                        controller.updateBreakdownItemAmount(item.id, numVal);
                                      },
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
                }).toList(),
              );
            }),
          ],
        ),
        const SizedBox(height: 16),

        // Payment Invoice Summary (Live Calculation)
        Obx(() => Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.blue.withValues(alpha: 0.3)),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'payment_invoice_summary_title'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.greenPillBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: p.green.withValues(alpha: 0.4)),
                      ),
                      child: Text('live_calculation'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.greenText, fontSize: 9.5, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              Divider(color: p.divider, height: 20),

              // Base Airtime Fee
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text('base_airtime_playback_fee'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textBody, fontSize: 11)),
                  ),
                  const SizedBox(width: 8),
                  Text('₹${controller.baseAmountNum.toStringAsFixed(0)}', style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 6),

              // Items
              ...controller.breakdownItems.map((it) {
                final isDiscount = it.type == 'discount';
                final isTax = it.type == 'tax';
                final sign = isDiscount ? '- ' : '+ ';
                final color = isDiscount ? p.greenText : (isTax ? p.amberText : p.blueText);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          it.label,
                          style: TextStyle(color: color, fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '$sign₹${it.amount.toStringAsFixed(0)}',
                        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
              }),

              Divider(color: p.divider, height: 16),

              // Subtotal Net
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text('subtotal_net'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textMuted, fontSize: 11)),
                  ),
                  const SizedBox(width: 8),
                  Text('₹${controller.subtotalNet.toStringAsFixed(0)}', style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
              Divider(color: p.borderStrong, height: 20),

              // Total Payable Amount
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('total_payable_amount'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.greenText, fontSize: 11.5, fontWeight: FontWeight.bold)),
                        Text('official_billing_estimate'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textMuted, fontSize: 9)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: Text(
                      '₹${controller.finalTotalAmount.toStringAsFixed(0)}',
                      style: TextStyle(color: p.greenText, fontSize: 20, fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.bolt_rounded, size: 14, color: p.amberText),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'exact_calc_saved_note'.tr,
                        style: TextStyle(color: p.textMuted, fontSize: 9.5, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )),
        const SizedBox(height: 20),

        // Dynamic QR Code Identity Card
        _buildCard(
          p,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: p.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text('active_dynamic_qr'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.greenText, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: Obx(() => Text(
                    controller.qrCodeId.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                  )),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'dynamic_qr_identity_title'.tr,
              style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              'qr_commuters_scanning_desc'.tr,
              style: TextStyle(color: p.textMuted, fontSize: 10.5, height: 1.4),
            ),
            const SizedBox(height: 14),

            // Rendered QR Code Box
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: p.cardBorder),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Obx(() => CustomPaint(
                        size: const Size(130, 130),
                        painter: DummyQrCodePainter(qrData: controller.qrCodeId.value),
                      )),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'scan_camera_track_lead'.tr.toUpperCase(),
                      style: TextStyle(color: p.textMuted, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Tracking Gateway URL Box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.cardBorder),
              ),
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      '${'tracking_gateway_label'.tr} ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textMuted, fontSize: 10.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Obx(() => Text(
                      controller.trackingGatewayUrl,
                      style: TextStyle(color: p.blueText, fontSize: 10.5, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )),
                  ),
                  InkWell(
                    onTap: controller.copyTrackingGatewayUrl,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(Icons.copy_rounded, size: 14, color: p.blueText),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Citizen Portal URL Input
            _buildFieldLabel(p, 'citizen_portal_destination_url'.tr),
            _buildTextField(
              p,
              controller: controller.qrRedirectUrlController,
              hint: 'https://citizen.mp.gov.in/portal/advisory',
              icon: Icons.link_rounded,
            ),
            const SizedBox(height: 14),

            // Action Buttons: Share QR & Download QR
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: controller.shareQrCode,
                    icon: Icon(Icons.share_rounded, size: 14, color: p.textPrimary),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('share_qr_action'.tr, maxLines: 1, style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: p.borderStrong),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: controller.downloadQrCode,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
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
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.download_rounded, size: 14, color: Colors.white),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'download_save_qr_action'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================================
  // STEP 6: REVIEW & CLEARANCE SUBMIT
  // ==========================================================
  Widget _buildStep6ReviewSubmit(GovPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description_rounded, size: 20, color: p.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'step_review_publish'.tr,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.greenPillBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: p.green.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_rounded, size: 12, color: p.greenText),
                        const SizedBox(width: 4),
                        Text('ready_final_submission'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: p.greenText, fontSize: 9.5,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'review_clearance_desc'.tr,
              style: TextStyle(color: p.textMuted, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Section 1: Campaign Overview & Metadata
        _buildReviewSectionCard(
          p,
          stepNumber: 1,
          title: 'review_campaign_overview'.tr,
          onEdit: () => controller.goToStep(1),
          children: [
            _buildReviewGrid(p, [
              {'label': 'campaign_name_text'.tr, 'value': controller.nameController.text.trim().isNotEmpty ? controller.nameController.text.trim() : '–'},
              {'label': 'brand_product'.tr, 'value': controller.brandNameController.text.trim().isNotEmpty ? controller.brandNameController.text.trim() : '–'},
              {'label': 'campaign_type_label'.tr, 'value': controller.getDropdownItemLabel(controller.selectedCampaignType.value)},
              {'label': 'objective_text'.tr, 'value': controller.getDropdownItemLabel(controller.selectedObjective.value)},
              {'label': 'category'.tr, 'value': controller.getDropdownItemLabel(controller.selectedCategory.value)},
            ]),
            if (controller.descriptionController.text.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text('review_campaign_brief'.tr, style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  controller.descriptionController.text.trim(),
                  style: TextStyle(color: p.textBody, fontSize: 11, height: 1.3),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),

        // Section 2: Department / Agency Details & Location
        _buildReviewSectionCard(
          p,
          stepNumber: 1,
          title: 'review_department_details'.tr,
          onEdit: () => controller.goToStep(1),
          children: [
            _buildReviewGrid(p, [
              {'label': 'gov_nodal_officer_name'.tr, 'value': controller.clientNameController.text.trim().isNotEmpty ? controller.clientNameController.text.trim() : '–'},
              {'label': 'department'.tr, 'value': controller.clientCompanyController.text.trim().isNotEmpty ? controller.clientCompanyController.text.trim() : 'department'.tr},
              {'label': 'contact_phone'.tr, 'value': controller.clientPhoneController.text.trim().isNotEmpty ? controller.clientPhoneController.text.trim() : '–'},
              {'label': 'official_email_label'.tr, 'value': controller.clientEmailController.text.trim().isNotEmpty ? controller.clientEmailController.text.trim() : '–'},
              {'label': 'city_region'.tr, 'value': [controller.clientCityController.text.trim(), controller.clientStateController.text.trim()].where((s) => s.isNotEmpty).join(', ')},
              {'label': 'department_address'.tr, 'value': controller.clientAddressController.text.trim().isNotEmpty ? controller.clientAddressController.text.trim() : '–'},
            ]),
            if (controller.clientLatitude.value != null && controller.clientLongitude.value != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on_rounded, size: 14, color: p.blueText),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${'gps_coordinates_label'.tr}: ${controller.clientLatitude.value!.toStringAsFixed(5)}, ${controller.clientLongitude.value!.toStringAsFixed(5)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.blueText, fontSize: 10, fontFamily: 'monospace'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: p.greenPillBg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text('verified_gps'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.greenText, fontSize: 8.5, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),

        // Section 3 & 4 & 5: Screen Booking Mode & Independent Advertisements (Step 2)
        _buildReviewSectionCard(
          p,
          stepNumber: 2,
          title: 'step_ads_targeting'.tr,
          onEdit: () => controller.goToStep(2),
          badge: controller.slotType.value == 'exclusive'
              ? 'exclusive_screen_position'.tr
              : 'shared_rotation'.tr,
          children: [
            _buildReviewGrid(p, [
              {'label': 'advertisements_label'.tr, 'value': '${controller.adConfigs.length}'},
              {'label': 'total_screens_metric'.tr, 'value': '${controller.totalConfiguredScreensCount}'},
              {'label': 'total_geo_zones_label'.tr, 'value': '${controller.totalGeoZonesCount}'},
              {'label': 'media_playlist_label'.tr, 'value': '${controller.totalConfiguredMediaCount} ${'files_suffix'.tr}'},
            ]),
            const SizedBox(height: 10),
            ...controller.adConfigs.asMap().entries.map((entry) {
              final i = entry.key;
              final ad = entry.value;
              final startStr = AdvertiserL10n.formatDate(ad.startDate.value);
              final endStr = AdvertiserL10n.formatDate(ad.endDate.value);
              final scheduleVal = ad.scheduleType.value == 'shift'
                  ? ad.selectedShiftDef.localizedDisplayLabel
                  : '${_formatTime12Hour(ad.slotStart.value)} – ${_formatTime12Hour(ad.slotEnd.value)}';
              return Container(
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
                    Text(
                      '${'ad_num_prefix'.trParams({'num': '${i + 1}'})}: ${ad.nameController.text.trim().isEmpty ? 'untitled_label'.tr : ad.nameController.text.trim()}',
                      style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${'screens_unit'.tr}: ${ad.selectedScreens.map(controller.localizedScreenPosition).join(', ')} · ${'geo_zones_label'.tr}: ${ad.geofences.length} · ${'media_label'.tr}: ${ad.creativeItems.length} ${'files_suffix'.tr}',
                      style: TextStyle(color: p.blueText, fontSize: 10),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$scheduleVal · ${ad.localizedEffectiveAirtimeDisplay}',
                      style: TextStyle(color: p.textBody, fontSize: 10),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$startStr – $endStr · ${ad.selectedDays.map(AdvertiserAdConfig.localizedDay).join(', ')}',
                      style: TextStyle(color: p.textMuted, fontSize: 9.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${controller.localizedAdPriority(ad.priority.value).toUpperCase()} · ${'weight_num_label'.trParams({'weight': '${ad.rotationWeight.value}'})} · ${ad.fallbackBehavior.value == 'default' ? 'default_content_short'.tr : 'pause_ad_short'.tr}',
                      style: TextStyle(color: p.textMuted, fontSize: 9.5),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
        const SizedBox(height: 14),

        // Section 6: Financial Investment & Budget Breakdown + Itemized Billing Ledger Table
        _buildReviewSectionCard(
          p,
          stepNumber: 3,
          title: 'review_budget_breakdown'.tr,
          onEdit: () => controller.goToStep(3),
          badge: '${'total_payable_badge'.tr}: ₹${controller.finalTotalAmount.toStringAsFixed(0)}',
          children: [
            // Summary row tiles
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.fieldBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('campaign_base_fee'.tr, style: TextStyle(color: p.textMuted, fontSize: 9.5)),
                        const SizedBox(height: 2),
                        Text('₹${controller.baseAmountNum.toStringAsFixed(0)}', style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.greenPillBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.green.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('total_allocation'.tr, style: TextStyle(color: p.greenText, fontSize: 9.5, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text('₹${controller.finalTotalAmount.toStringAsFixed(0)}', style: TextStyle(color: p.greenText, fontSize: 14, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Itemized Billing Ledger Table
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('itemized_billing_ledger'.tr, style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('base_airtime_broadcast_fee'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textBody, fontSize: 10.5)),
                      ),
                      const SizedBox(width: 8),
                      Text('₹${controller.baseAmountNum.toStringAsFixed(0)}', style: TextStyle(color: p.textPrimary, fontSize: 10.5, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ...controller.breakdownItems.map((it) {
                    final isDisc = it.type == 'discount';
                    final sign = isDisc ? '- ' : '+ ';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(it.label, style: TextStyle(color: isDisc ? p.greenText : p.textBody, fontSize: 10.5), maxLines: 1, overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 8),
                          Text('$sign₹${it.amount.toStringAsFixed(0)}', style: TextStyle(color: isDisc ? p.greenText : p.textPrimary, fontSize: 10.5, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    );
                  }),
                  Divider(color: p.divider, height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('total_budget_allocation_inr'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 8),
                      Text('₹${controller.finalTotalAmount.toStringAsFixed(0)}', style: TextStyle(color: p.greenText, fontSize: 13, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Section 7: Dynamic QR Code Identity & Attribution
        _buildReviewSectionCard(
          p,
          stepNumber: 3,
          title: 'review_dynamic_qr'.tr,
          onEdit: () => controller.goToStep(3),
          badge: '● ${'active_qr_engine'.tr}',
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomPaint(
                    size: const Size(60, 60),
                    painter: DummyQrCodePainter(qrData: controller.qrCodeId.value),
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
                              controller.qrCodeId.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.blueText, fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            flex: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: p.greenPillBg,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text('gps_transit_synced'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.greenText, fontSize: 8.5, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'qr_commuters_scanning_desc'.tr,
                        style: TextStyle(color: p.textMuted, fontSize: 9.5),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${'gateway_fallback'.tr}: ${controller.trackingGatewayUrl}',
                        style: TextStyle(color: p.blueText, fontSize: 9.5, fontFamily: 'monospace'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Government PSA Broadcast Clearance Notice Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.blue.withValues(alpha: 0.5)),
            boxShadow: p.cardShadows,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.verified_user_rounded, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'gov_psa_broadcast_clearance_title'.tr,
                      style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'gov_psa_broadcast_clearance_desc'.tr,
                      style: TextStyle(color: p.textMuted, fontSize: 10.5, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewSectionCard(
    GovPalette p, {
    required int stepNumber,
    required String title,
    required VoidCallback onEdit,
    String? badge,
    required List<Widget> children,
  }) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text('$stepNumber', style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                 /* if (badge != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(badge, style: const TextStyle(color: Color(0xFF34D399), fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                  ],*/
                  InkWell(
                    onTap: onEdit,
                    child: Text(
                      'edit_step_btn'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Divider(color: p.divider, height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildReviewGrid(GovPalette p, List<Map<String, String>> items) {
    return LayoutBuilder(builder: (context, c) {
      final isSmall = c.maxWidth < 550;
      final w = isSmall ? (c.maxWidth - 8) / 2 : (c.maxWidth - 16) / 3;

      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: items.map((it) {
          return SizedBox(
            width: w,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(it['label'] ?? '', style: TextStyle(color: p.textMuted, fontSize: 8.5, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 3),
                  Text(
                    it['value'] ?? '–',
                    style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }


  // ==========================================================
  // BOTTOM ACTION BAR
  // ==========================================================
  Widget _buildBottomActionBar(GovPalette p) {
    return Obx(() {
      final current = controller.currentStep.value;
      final isLastStep = current == controller.totalSteps;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: p.cardBg,
          border: Border(top: BorderSide(color: p.cardBorder)),
        ),
        child: Row(
          children: [
            if (current > 1) ...[
              Flexible(
                child: OutlinedButton.icon(
                  onPressed: controller.previousStep,
                  icon: Icon(Icons.chevron_left_rounded, color: p.textPrimary, size: 18),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('back'.tr, maxLines: 1, style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: p.borderStrong),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],

            Expanded(
              flex: 2,
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: controller.isSubmitting.value ? null : controller.nextStep,
                    child: Center(
                      child: controller.isSubmitting.value
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                          : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                isLastStep ? 'submit_for_clearance'.tr : 'next'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              isLastStep ? Icons.check_circle_outline_rounded : Icons.chevron_right_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  // ==========================================================
  // SUCCESS SCREEN
  // ==========================================================
  Widget _buildSuccessScreen(GovPalette p) {
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: p.indigo.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 44),
              ),
              const SizedBox(height: 24),
              Text(
                'broadcast_submitted_title'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'broadcast_submitted_sub'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 12, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Container(
                width: double.infinity,
                height: 46,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Get.offAllNamed(Routes.GOVERNMENT_DASHBOARD),
                    child: Center(
                      child: Text(
                        'return_to_gov_dashboard'.tr,
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // SHARED UI HELPERS
  // ==========================================================
  Widget _buildSectionHeader(GovPalette p, {required String title, required String subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(color: p.textMuted, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildCard(GovPalette p, {required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildFieldLabel(GovPalette p, String label, {bool isRequired = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textBody, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
          if (isRequired)
            Text(
              ' *',
              style: TextStyle(color: p.red, fontSize: 12, fontWeight: FontWeight.bold),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    GovPalette p, {
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    Function(String)? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.inputBorder),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        maxLength: maxLength,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        style: TextStyle(color: p.textPrimary, fontSize: 12),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: p.textMuted, fontSize: 11.5),
          counterText: maxLength != null ? '' : null,
          prefixIcon: icon != null ? Icon(icon, color: p.textMuted, size: 18) : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildDropdown(
    GovPalette p, {
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.inputBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : items.first,
          dropdownColor: p.elevatedBg,
          isExpanded: true,
          icon: Icon(Icons.arrow_drop_down_rounded, color: p.iconPrimary),
          style: TextStyle(color: p.textPrimary, fontSize: 12),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(controller.getDropdownItemLabel(item), maxLines: 1, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  String _formatTime12Hour(String hhmm) {
    return AdvertiserL10n.formatHhmm12(hhmm);
  }

  Widget _buildStep2AdsAndTargeting(BuildContext context, GovPalette p) {
    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              p,
              title: 'step_ads_targeting'.tr,
              subtitle: 'ads_targeting_step_sub'.tr,
            ),
            const SizedBox(height: 14),
            Text(
              'screen_booking_mode'.tr,
              style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildBookingModeCard(
                    p,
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
                    p,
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

            // Blue Summary Box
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
                          'independent_ads_targeting_title'.tr,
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
                            'advertisement_hash_num'.trParams({'num': '${index + 1}'}),
                            style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (controller.adConfigs.length > 1)
                          IconButton(
                            onPressed: () => controller.removeAdvertisement(index),
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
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
                        prefixIcon: Icon(Icons.campaign_outlined, color: p.textMuted, size: 18),
                        filled: true,
                        fillColor: p.inputBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: p.inputBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: p.inputBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: p.blue),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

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
                            controller.localizedScreenPosition(pos),
                            style: TextStyle(
                              fontSize: 11,
                              color: isChecked ? p.blueText : p.textSecondary,
                              fontWeight: isChecked ? FontWeight.w600 : FontWeight.normal,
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

                    Text(
                      'media_playlist_photo_video_pdf'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    _buildStep2Creative(p, adIndex: index),
                    const SizedBox(height: 14),

                    Text(
                      'geofenced_locations_eligible_devices'.tr,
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

                    Text(
                      'schedule_operational_conditions'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: ad.scheduleType.value,
                      isExpanded: true,
                      dropdownColor: p.elevatedBg,
                      style: TextStyle(color: p.textPrimary, fontSize: 12),
                      decoration: InputDecoration(
                        labelText: 'schedule_type_label'.tr,
                        labelStyle: TextStyle(color: p.textSecondary, fontSize: 11),
                        filled: true,
                        fillColor: p.inputBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: p.inputBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: p.inputBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: p.blue),
                        ),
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
                        style: TextStyle(color: p.textPrimary, fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'vehicle_shift_label'.tr,
                          labelStyle: TextStyle(color: p.textSecondary, fontSize: 11),
                          filled: true,
                          fillColor: p.inputBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: p.inputBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: p.inputBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: p.blue),
                          ),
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
                              child: _buildTimeInfoBox(p, 'slot_start_label'.tr, _formatTime12Hour(ad.slotStart.value), showClockIcon: true),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: InkWell(
                              onTap: () => controller.pickAdEndTime(index, context),
                              borderRadius: BorderRadius.circular(8),
                              child: _buildTimeInfoBox(p, 'slot_end_label'.tr, _formatTime12Hour(ad.slotEnd.value), showClockIcon: true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: p.bluePillBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.blue.withValues(alpha: 0.45)),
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
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => controller.pickAdStartDate(index, context),
                            borderRadius: BorderRadius.circular(8),
                            child: _buildTimeInfoBox(
                              p,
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
                              p,
                              'end_date_label'.tr,
                              AdvertiserL10n.formatDate(ad.endDate.value),
                              showCalendarIcon: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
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
                                  gradient: isActive ? AppTheme.primaryGradient : null,
                                  // color: isActive ? const Color(0xFF2563EB) : const Color(0xFF0F172A),
                                  color: isActive ? null : p.fieldBg,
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
                            style: TextStyle(color: p.textPrimary, fontSize: 12),
                            decoration: InputDecoration(
                              labelText: 'campaign_priority_label'.tr,
                              labelStyle: TextStyle(color: p.textSecondary, fontSize: 11),
                              filled: true,
                              fillColor: p.inputBg,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: p.inputBorder),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: p.inputBorder),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: p.blue),
                              ),
                            ),
                            items: [
                              DropdownMenuItem(value: 'low', child: Text('low'.tr)),
                              DropdownMenuItem(value: 'normal', child: Text('normal'.tr)),
                              DropdownMenuItem(value: 'high', child: Text('high'.tr)),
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
                              _GovMaxIntInputFormatter(10),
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
                              fillColor: p.inputBg,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: p.inputBorder),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: p.inputBorder),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: p.blue),
                              ),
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
                      style: TextStyle(color: p.textPrimary, fontSize: 12),
                      decoration: InputDecoration(
                        labelText: 'outside_zone_gps_unavailable'.tr,
                        labelStyle: TextStyle(color: p.textSecondary, fontSize: 11),
                        filled: true,
                        fillColor: p.inputBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: p.inputBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: p.inputBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: p.blue),
                        ),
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
                    _buildAdAvailabilityBox(p, ad, index),
                  ],
                ),
              );
            }),
          ],
        ));
  }

  Widget _buildBookingModeCard(
    GovPalette p, {
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? p.bluePillBg : p.cardAltBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? p.blue : p.cardBorder,
            width: isSelected ? 1.5 : 1,
          ),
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
    GovPalette p,
    String label,
    String value, {
    bool showClockIcon = false,
    bool showCalendarIcon = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.inputBorder),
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

  Widget _buildAdAvailabilityBox(GovPalette p, AdvertiserAdConfig ad, int index) {
    final st = ad.availabilityStatus.value;
    Color borderColor = p.cardBorder;
    Color bgColor = p.fieldBg;
    Color badgeColor = p.textSubtle;
    String badgeLabel = 'availability_details_required'.tr;
    if (st == 'checking') {
      borderColor = p.blue.withValues(alpha: 0.6);
      bgColor = p.blue.withValues(alpha: p.isDark ? 0.16 : 0.08);
      badgeColor = p.blueText;
      badgeLabel = 'availability_checking_live'.tr;
    } else if (st == 'available') {
      borderColor = p.green.withValues(alpha: 0.6);
      bgColor = p.green.withValues(alpha: p.isDark ? 0.16 : 0.08);
      badgeColor = p.greenText;
      badgeLabel = 'available'.tr;
    } else if (st == 'conflict') {
      borderColor = p.red.withValues(alpha: 0.7);
      bgColor = p.red.withValues(alpha: p.isDark ? 0.16 : 0.08);
      badgeColor = p.redText;
      badgeLabel = 'availability_conflict_found'.tr;
    } else if (st == 'error') {
      borderColor = p.amber.withValues(alpha: 0.6);
      bgColor = p.amber.withValues(alpha: p.isDark ? 0.16 : 0.08);
      badgeColor = p.amberText;
      badgeLabel = 'availability_check_unavailable'.tr;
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
                  'realtime_availability_title'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.5)),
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
                disabledForegroundColor: p.textMuted,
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
}

class _GovMaxIntInputFormatter extends TextInputFormatter {
  final int maxValue;
  _GovMaxIntInputFormatter(this.maxValue);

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

class DummyQrCodePainter extends CustomPainter {
  final String qrData;
  DummyQrCodePainter({this.qrData = 'VMX-GOV'});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final blackPaint = Paint()..color = const Color(0xFF0F172A);
    const int gridSize = 21;
    final double cellSize = size.width / gridSize;

    void drawFinderPattern(int startRow, int startCol) {
      for (int r = 0; r < 7; r++) {
        for (int c = 0; c < 7; c++) {
          final isBorder = r == 0 || r == 6 || c == 0 || c == 6;
          final isCenter = r >= 2 && r <= 4 && c >= 2 && c <= 4;
          if (isBorder || isCenter) {
            canvas.drawRect(
              Rect.fromLTWH(
                (startCol + c) * cellSize,
                (startRow + r) * cellSize,
                cellSize,
                cellSize,
              ),
              blackPaint,
            );
          }
        }
      }
    }

    drawFinderPattern(0, 0);
    drawFinderPattern(0, gridSize - 7);
    drawFinderPattern(gridSize - 7, 0);

    final seed = qrData.hashCode;
    final rng = Random(seed);

    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        final inTL = r < 7 && c < 7;
        final inTR = r < 7 && c >= gridSize - 7;
        final inBL = r >= gridSize - 7 && c < 7;
        if (inTL || inTR || inBL) continue;

        if (r == 6 || c == 6) {
          if ((r + c) % 2 == 0) {
            canvas.drawRect(
              Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize),
              blackPaint,
            );
          }
        } else {
          if (rng.nextBool()) {
            canvas.drawRect(
              Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize),
              blackPaint,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant DummyQrCodePainter oldDelegate) => oldDelegate.qrData != qrData;
}
