import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:vmovexa/app/theme/app_theme.dart';

import '../../../utils/finance_l10n.dart';
import '../../../utils/finance_palette.dart';
import '../controller/onboard_tenant_controller.dart';

class OnboardTenantView extends GetView<OnboardTenantController> {
  const OnboardTenantView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<OnboardTenantController>()) {
      Get.put(OnboardTenantController());
    }
    final p = context.fin;

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: _buildHeader(p),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildStepperBar(p),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: Obx(() {
                    switch (controller.currentStep.value) {
                      case 1:
                        return _buildStep1CompanyInfo(context, p);
                      case 2:
                        return _buildStep2AdminAccount(p);
                      case 3:
                        return _buildStep3PlanAndBilling(context, p);
                      case 4:
                        return _buildStep4ReviewAndConfirm(p);
                      default:
                        return _buildStep1CompanyInfo(context, p);
                    }
                  }),
                ),
              ],
            ),

            // Success Modal Dialog Overlay
            Obx(() {
              if (controller.successModalData.value != null) {
                return _buildSuccessModal(p);
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }

  // ---------------- Header (Mirroring OnboardTenantPage.jsx) ----------------
  Widget _buildHeader(FinPalette p) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.cardBorder),
            ),
            child: Icon(Icons.arrow_back, color: p.iconPrimary, size: 18),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(
                () => Text(
                  controller.isEditMode.value ? 'edit_tenant_title'.tr : 'onboard_add_new_tenant'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Obx(
                () => Text(
                  controller.isEditMode.value ? 'edit_tenant_subtitle'.tr : 'onboard_page_subtitle'.tr,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        Obx(
          () => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: p.bluePillBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: p.blue.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              '${'step'.tr} ${controller.currentStep.value} ${'of'.tr} 4',
              style: TextStyle(
                color: p.blueText,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- 4-Step Stepper Bar ----------------
  Widget _buildStepperBar(FinPalette p) {
    final steps = [
      {
        'step': 1,
        'title': 'onboard_step1_title'.tr,
        'desc': 'onboard_step1_desc'.tr,
      },
      {
        'step': 2,
        'title': 'onboard_step2_title'.tr,
        'desc': 'onboard_step2_desc'.tr,
      },
      {
        'step': 3,
        'title': 'onboard_step3_title'.tr,
        'desc': 'onboard_step3_desc'.tr,
      },
      {
        'step': 4,
        'title': 'onboard_step4_title'.tr,
        'desc': 'onboard_step4_desc'.tr,
      },
    ];

    return Obx(
      () => Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: steps.map((s) {
            final stepNum = s['step'] as int;
            final isCurrent = controller.currentStep.value == stepNum;
            final isPassed = controller.currentStep.value > stepNum;

            return Expanded(
              child: GestureDetector(
                onTap: () => controller.goToStep(stepNum),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 2,
                  ),
                  decoration: BoxDecoration(
                    gradient: isCurrent ? AppTheme.primaryGradient : null,
                    color: isPassed
                        ? p.greenPillBg
                        : (isCurrent ? null : Colors.transparent),
                    borderRadius: BorderRadius.circular(10),
                    border: isPassed
                        ? Border.all(color: p.green.withValues(alpha: 0.4))
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: isPassed
                              ? p.green
                              : (isCurrent
                                    ? Colors.white
                                    : p.badgeNeutralBg),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: isPassed
                            ? const Icon(
                                Icons.check,
                                size: 12,
                                color: Colors.white,
                              )
                            : Text(
                                '$stepNum',
                                style: TextStyle(
                                  color: isCurrent
                                      ? AppTheme.gradientBlue
                                      : p.textSecondary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s['title'] as String,
                        style: TextStyle(
                          color: isCurrent
                              ? Colors.white
                              : (isPassed
                                    ? p.greenText
                                    : p.textMuted),
                          fontSize: 10,
                          fontWeight: isCurrent
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // =========================================================================
  // STEP 1: COMPANY INFO (With Logo Upload & Google Places Autocomplete)
  // =========================================================================
  Widget _buildStep1CompanyInfo(BuildContext context, FinPalette p) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        _buildSectionHeader(
          p,
          'onboard_sec1_title'.tr,
          'onboard_sec1_subtitle'.tr,
        ),
        const SizedBox(height: 14),

        // Company Logo Upload Box (Matching OnboardTenantPage.jsx)
        _buildLogoUploadBox(context, p),
        const SizedBox(height: 16),

        // Company Name *
        _buildInputField(
          p: p,
          label: 'onboard_company_name_label'.tr,
          controller: controller.nameCtrl,
          placeholder: 'ph_company_name'.tr,
          icon: Icons.business_outlined,
        ),
        const SizedBox(height: 14),

        // Office Address (Google Places Autocomplete)
        _buildGooglePlacesAddressField(context, p),
        const SizedBox(height: 14),

        // City * & State / UT Dropdown
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _buildInputField(
                p: p,
                label: 'city_label'.tr,
                controller: controller.cityCtrl,
                placeholder: 'ph_city'.tr,
                icon: Icons.location_city_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel(p, 'state_label'.tr),
                  const SizedBox(height: 6),
                  Obx(
                    () => Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: p.fieldBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.inputBorder),
                      ),
                      alignment: Alignment.center,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: controller.selectedState.value,
                          dropdownColor: p.cardBg,
                          icon: Icon(
                            Icons.arrow_drop_down,
                            color: p.textMuted,
                          ),
                          isExpanded: true,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                          items: OnboardTenantController.indianStatesAndUts.map(
                            (st) {
                              return DropdownMenuItem<String>(
                                value: st,
                                child: Text(
                                  FinanceL10n.displayStateName(st),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            },
                          ).toList(),
                          onChanged: (val) {
                            if (val != null)
                              controller.selectedState.value = val;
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
        const SizedBox(height: 14),

        // Pincode & CIN Row
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _buildInputField(
                p: p,
                label: 'pincode_label'.tr,
                controller: controller.pincodeCtrl,
                placeholder: 'ph_pincode'.tr,
                keyboardType: TextInputType.number,
                maxLength: 6,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: _buildInputField(
                p: p,
                label: 'cin_label'.tr,
                controller: controller.cinCtrl,
                placeholder: 'ph_cin'.tr,
                maxLength: 21,
                capitalization: TextCapitalization.characters,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // GSTIN (15 Digits - Optional)
        _buildInputField(
          p: p,
          label: 'gstin_label'.tr,
          controller: controller.gstinCtrl,
          placeholder: 'ph_gstin'.tr,
          maxLength: 15,
          capitalization: TextCapitalization.characters,
        ),
        const SizedBox(height: 20),

        // Next Button
        _buildBottomBar(
          p: p,
          nextText: '${'btn_next_admin'.tr} →',
          onNext: controller.nextStep,
        ),
      ],
    );
  }

  // ---------------- Logo Upload Box ----------------
  Widget _buildLogoUploadBox(BuildContext context, FinPalette p) {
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
          Text(
            'company_logo_label'.tr.toUpperCase(),
            style: TextStyle(
              color: p.textSubtle,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Avatar / Image Preview
              Obx(() {
                final file = controller.logoFile.value;
                return Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: p.border,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: file != null
                      ? Image.file(file, fit: BoxFit.cover)
                      : Center(
                          child: Container(
                            width: double.infinity,
                            height: double.infinity,
                            decoration: const BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                            ),
                            child: Center(
                              child: Text(
                                controller.nameCtrl.text.isNotEmpty
                                    ? controller.nameCtrl.text[0].toUpperCase()
                                    : '🏢',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                );
              }),
              const SizedBox(width: 14),

              // Action buttons & info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Upload / Change button with AppTheme.primaryGradient
                        GestureDetector(
                          onTap: () => _showImageSourcePicker(context, p),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.gradientBlue.withValues(alpha: 0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.add_photo_alternate_outlined,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                const SizedBox(width: 5),
                                Obx(
                                  () => Text(
                                    controller.logoFile.value != null
                                        ? 'change_image'.tr
                                        : 'select_image'.tr,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Remove Logo Button
                        Obx(() {
                          if (controller.logoFile.value == null)
                            return const SizedBox.shrink();
                          return GestureDetector(
                            onTap: controller.removeLogo,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: p.redPillBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: p.red.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Text(
                                'remove_logo'.tr,
                                style: TextStyle(
                                  color: p.redText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Obx(() {
                      final f = controller.logoFile.value;
                      if (f != null) {
                        return Text(
                          'ready_to_upload'.tr,
                          style: TextStyle(
                            color: p.green,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }
                      return Text(
                        'logo_allowed_types'.tr,
                        style: TextStyle(
                          color: p.textSubtle,
                          fontSize: 10,
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showImageSourcePicker(BuildContext context, FinPalette p) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'select_image_source'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            ListTile(
              leading: Icon(
                Icons.photo_library,
                color: p.blueSoftText,
              ),
              title: Text(
                'gallery'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () {
                Get.back();
                controller.pickLogo(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: Icon(Icons.camera_alt, color: p.blueSoftText),
              title: Text(
                'camera'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () {
                Get.back();
                controller.pickLogo(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Google Places Autocomplete Address Field ----------------
  Widget _buildGooglePlacesAddressField(BuildContext context, FinPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLabel(p, 'office_address_label'.tr),
            Obx(() {
              if (controller.latitude.value != null &&
                  controller.longitude.value != null) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: p.bluePillBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: p.blue.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    '${'fin_gps_prefix'.tr}: ${controller.latitude.value!.toStringAsFixed(4)}, ${controller.longitude.value!.toStringAsFixed(4)}',
                    style: TextStyle(
                      color: p.blueText,
                      fontSize: 9.5,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
        const SizedBox(height: 6),

        // Search Input Field
        Container(
          decoration: BoxDecoration(
            color: p.fieldBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.inputBorder),
          ),
          child: Column(
            children: [
              TextField(
                controller: controller.officeAddressCtrl,
                onChanged: controller.onAddressSearchChanged,
                maxLines: 2,
                minLines: 1,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: 'ph_office_address'.tr,
                  hintStyle: TextStyle(
                    color: p.textSubtle,
                    fontSize: 12,
                  ),
                  prefixIcon: Icon(
                    Icons.location_on_outlined,
                    color: p.textMuted,
                    size: 18,
                  ),
                  suffixIcon: Obx(() {
                    if (controller.isSearchingPlaces.value) {
                      return Padding(
                        padding: const EdgeInsets.all(12),
                        child: SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: p.blue,
                          ),
                        ),
                      );
                    }
                    if (controller.officeAddressCtrl.text.isNotEmpty) {
                      return IconButton(
                        icon: Icon(
                          Icons.close,
                          color: p.iconMuted,
                          size: 16,
                        ),
                        onPressed: controller.clearAddress,
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
              ),

              // Predictions Dropdown List
              Obx(() {
                if (!controller.showPlacesDropdown.value ||
                    controller.placesPredictions.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: p.divider)),
                    color: p.cardBg,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: controller.placesPredictions.length,
                    separatorBuilder: (_, __) => Divider(
                      color: p.divider,
                      height: 1,
                    ),
                    itemBuilder: (context, idx) {
                      final place = controller.placesPredictions[idx];
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.place,
                          color: p.blue,
                          size: 16,
                        ),
                        title: Text(
                          place.name,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          place.formattedAddress,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => controller.selectPlace(place),
                      );
                    },
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'address_hint'.tr,
          style: TextStyle(color: p.textSubtle, fontSize: 10),
        ),
      ],
    );
  }

  // =========================================================================
  // STEP 2: ADMIN USER ACCOUNT
  // =========================================================================
  Widget _buildStep2AdminAccount(FinPalette p) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        _buildSectionHeader(
          p,
          'onboard_sec2_title'.tr,
          'onboard_sec2_subtitle'.tr,
        ),
        const SizedBox(height: 14),

        // Admin Full Name *
        _buildInputField(
          p: p,
          label: 'admin_name_label'.tr,
          controller: controller.adminNameCtrl,
          placeholder: 'ph_admin_name'.tr,
          icon: Icons.person_outline,
        ),
        const SizedBox(height: 14),

        // Admin Email (Login ID) *
        _buildInputField(
          p: p,
          label: 'admin_email_label'.tr,
          controller: controller.adminEmailCtrl,
          placeholder: 'ph_admin_email'.tr,
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),

        // Mobile Phone (10 Digits) *
        _buildLabel(p, 'admin_phone_label'.tr),
        const SizedBox(height: 6),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: p.fieldBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.inputBorder),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                height: double.infinity,
                decoration: BoxDecoration(
                  border: Border(right: BorderSide(color: p.divider)),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+91',
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: controller.adminPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '9820012345',
                    hintStyle: TextStyle(
                      color: p.textSubtle,
                      fontSize: 12,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Password * with Generator & Show/Hide
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLabel(p, 'password_label'.tr),
            GestureDetector(
              onTap: controller.generateRandomPassword,
              child: Text(
                'auto_generate_password'.tr,
                style: TextStyle(
                  color: p.blueText,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Obx(
          () => Container(
            height: 48,
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.inputBorder),
            ),
            child: TextField(
              controller: controller.adminPasswordCtrl,
              obscureText: !controller.showPassword.value,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 13,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                hintText: 'ph_password'.tr,
                hintStyle: TextStyle(
                  color: p.textSubtle,
                  fontSize: 12,
                ),
                prefixIcon: Icon(
                  Icons.lock_outline,
                  color: p.textMuted,
                  size: 18,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.showPassword.value
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: p.iconMuted,
                    size: 18,
                  ),
                  onPressed: () => controller.showPassword.toggle(),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'password_hint'.tr,
          style: TextStyle(color: p.textSubtle, fontSize: 10.5),
        ),
        const SizedBox(height: 24),

        // Navigation Buttons
        _buildBottomBar(
          p: p,
          nextText: '${'btn_next_plan'.tr} →',
          onNext: controller.nextStep,
          onBack: controller.prevStep,
        ),
      ],
    );
  }

  // =========================================================================
  // STEP 3: PLAN & BILLING (Locked Quotas, No Dummy Fields)
  // =========================================================================
  Widget _buildStep3PlanAndBilling(BuildContext context, FinPalette p) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        _buildSectionHeader(
          p,
          'onboard_sec3_title'.tr,
          'onboard_sec3_subtitle'.tr,
        ),
        const SizedBox(height: 14),

        // Plan Selection Cards
        _buildLabel(p, 'select_plan_tier_label'.tr),
        const SizedBox(height: 8),
        Obx(() {
          if (controller.loadingPlans.value) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: CircularProgressIndicator(color: p.blue),
              ),
            );
          }

          if (controller.plans.isEmpty) {
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              alignment: Alignment.center,
              child: Text(
                'no_plans_available'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 12),
              ),
            );
          }

          return Column(
            children: controller.plans.map((plan) {
              final isSelected = controller.selectedPlan.value?.id == plan.id;
              return GestureDetector(
                onTap: () => controller.selectPlan(plan),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? LinearGradient(
                            colors: [
                              AppTheme.gradientBlue.withValues(alpha: p.isDark ? 0.18 : 0.1),
                              const Color(0xFFDA29F4).withValues(alpha: p.isDark ? 0.18 : 0.08),
                            ],
                          )
                        : null,
                    color: isSelected ? null : p.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? p.blue : p.cardBorder,
                      width: isSelected ? 1.8 : 1,
                    ),
                    boxShadow: isSelected ? null : p.cardShadows,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? p.blue
                                : p.textSubtle,
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: isSelected
                            ? Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: AppTheme.primaryGradient,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan.name,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${plan.busesLimit} ${'buses'.tr} • ${plan.depotsLimit} ${'depots'.tr}',
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '₹${plan.monthlyPrice.toStringAsFixed(0)}',
                            style: TextStyle(
                              color: p.blueSoftText,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'gst_included_label'.tr,
                            style: TextStyle(
                              color: p.textSubtle,
                              fontSize: 9.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        }),
        const SizedBox(height: 14),

        // Locked Quota Specifications (Only 2 Cards: Buses Quota & Depots Limit, NO Dummy Fields)
        Obx(() {
          final selPlan = controller.selectedPlan.value;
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'plan_tier_quota_specs'.tr.toUpperCase(),
                      style: TextStyle(
                        color: p.textSubtle,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: p.bluePillBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'locked_by_tier'.tr,
                        style: TextStyle(
                          color: p.blueText,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildQuotaBox(
                        p,
                        'buses_quota_label'.tr,
                        '${selPlan?.busesLimit ?? 0} ${'buses'.tr}',
                        'included_fleet_cap'.tr,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildQuotaBox(
                        p,
                        'depots_limit_label'.tr,
                        '${selPlan?.depotsLimit ?? 0} ${'depots'.tr}',
                        'included_terminal_cap'.tr,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'quota_auto_bound_note'.tr,
                  style: TextStyle(
                    color: p.textSubtle,
                    fontSize: 9.5,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 16),

        // Payment Mode Selector (Offline vs Online)
        _buildLabel(p, 'payment_mode_label'.tr),
        const SizedBox(height: 8),
        Obx(
          () => Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.paymentMode.value = 'offline',
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: controller.paymentMode.value == 'offline'
                          ? p.greenPillBg
                          : p.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: controller.paymentMode.value == 'offline'
                            ? p.green
                            : p.cardBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.account_balance_outlined,
                              color: controller.paymentMode.value == 'offline'
                                  ? p.green
                                  : p.textMuted,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'payment_mode_offline'.tr,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'payment_mode_offline_desc'.tr,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 9.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.paymentMode.value = 'online',
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: controller.paymentMode.value == 'online'
                          ? p.bluePillBg
                          : p.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: controller.paymentMode.value == 'online'
                            ? p.blue
                            : p.cardBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.credit_card_outlined,
                              color: controller.paymentMode.value == 'online'
                                  ? p.blueSoftText
                                  : p.textMuted,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'payment_mode_online'.tr,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'payment_mode_online_desc'.tr,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 9.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Offline Bank Transfer Fields (Only when Offline)
        Obx(() {
          if (controller.paymentMode.value != 'offline') {
            return const SizedBox.shrink();
          }

          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.green.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.green.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      color: p.green,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'payment_record_details'.tr,
                      style: TextStyle(
                        color: p.greenText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Bank Name
                _buildInputField(
                  p: p,
                  label: 'bank_name_label'.tr,
                  controller: controller.bankNameCtrl,
                  placeholder: 'ph_bank_name'.tr,
                  icon: Icons.account_balance,
                ),
                const SizedBox(height: 12),

                // Bank Reference / UTR
                _buildInputField(
                  p: p,
                  label: 'bank_ref_label'.tr,
                  controller: controller.bankRefCtrl,
                  placeholder: 'ph_bank_ref'.tr,
                  icon: Icons.numbers,
                  capitalization: TextCapitalization.characters,
                ),
                const SizedBox(height: 12),

                // Amount Paid (Read-Only Auto-Locked to Plan)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildLabel(p, 'amount_paid_label'.tr),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: p.badgeNeutralBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'fixed_from_plan'.tr,
                            style: TextStyle(
                              color: p.textMuted,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: p.inputBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.inputBorder),
                      ),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '₹ ${controller.selectedPlan.value?.monthlyPrice.toStringAsFixed(0) ?? '0'}',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Payment Date
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel(p, 'payment_date_label'.tr),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: controller.paymentDate.value,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                          builder: (ctx, child) => Theme(
                            data: p.pickerTheme(ctx),
                            child: child!,
                          ),
                        );
                        if (picked != null)
                          controller.paymentDate.value = picked;
                      },
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: p.fieldBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: p.inputBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat(
                                'yyyy-MM-dd',
                              ).format(controller.paymentDate.value),
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Icon(
                              Icons.calendar_today,
                              color: p.textMuted,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 24),

        // Navigation Buttons
        _buildBottomBar(
          p: p,
          nextText: '${'btn_next_review'.tr} →',
          onNext: controller.nextStep,
          onBack: controller.prevStep,
        ),
      ],
    );
  }

  Widget _buildQuotaBox(FinPalette p, String label, String value, String sub) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: p.textSubtle,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: TextStyle(color: p.textMuted, fontSize: 9.5),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // STEP 4: REVIEW & CONFIRM
  // =========================================================================
  Widget _buildStep4ReviewAndConfirm(FinPalette p) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        _buildSectionHeader(
          p,
          'onboard_sec4_title'.tr,
          'onboard_sec4_subtitle'.tr,
        ),
        const SizedBox(height: 14),

        // Review 1: Organization Details
        _buildReviewCard(
          p: p,
          title: 'review_sec1_title'.tr,
          onEdit: () => controller.goToStep(1),
          children: [
            _buildReviewRow(
              p,
              'lbl_company_name'.tr,
              controller.nameCtrl.text.trim(),
            ),
            _buildReviewRow(
              p,
              'lbl_location'.tr,
              '${controller.cityCtrl.text.trim()}, ${FinanceL10n.displayStateName(controller.selectedState.value)}',
            ),
            if (controller.pincodeCtrl.text.isNotEmpty)
              _buildReviewRow(
                p,
                'lbl_pincode'.tr,
                controller.pincodeCtrl.text.trim(),
              ),
            if (controller.cinCtrl.text.isNotEmpty)
              _buildReviewRow(p, 'lbl_cin'.tr, controller.cinCtrl.text.trim()),
            if (controller.gstinCtrl.text.isNotEmpty)
              _buildReviewRow(p, 'lbl_gstin'.tr, controller.gstinCtrl.text.trim()),
            if (controller.latitude.value != null &&
                controller.longitude.value != null)
              _buildReviewRow(
                p,
                'lbl_gps'.tr,
                '${controller.latitude.value!.toStringAsFixed(4)}, ${controller.longitude.value!.toStringAsFixed(4)}',
              ),
            if (controller.officeAddressCtrl.text.isNotEmpty)
              _buildReviewRow(
                p,
                'lbl_office_address'.tr,
                controller.officeAddressCtrl.text.trim(),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Review 2: Admin Account
        _buildReviewCard(
          p: p,
          title: 'review_sec2_title'.tr,
          onEdit: () => controller.goToStep(2),
          children: [
            _buildReviewRow(
              p,
              'lbl_admin_name'.tr,
              controller.adminNameCtrl.text.trim(),
            ),
            _buildReviewRow(
              p,
              'lbl_login_email'.tr,
              controller.adminEmailCtrl.text.trim(),
            ),
            _buildReviewRow(
              p,
              'lbl_mobile_phone'.tr,
              '+91 ${controller.adminPhoneCtrl.text.trim()}',
            ),
            Obx(
              () => _buildReviewRow(
                p,
                'lbl_temp_password'.tr,
                controller.showReviewPassword.value
                    ? controller.adminPasswordCtrl.text.trim()
                    : '••••••••••••',
                trailing: GestureDetector(
                  onTap: () => controller.showReviewPassword.toggle(),
                  child: Text(
                    controller.showReviewPassword.value ? 'hide'.tr : 'show'.tr,
                    style: TextStyle(
                      color: p.blueText,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Review 3: Plan & Payment
        _buildReviewCard(
          p: p,
          title: 'review_sec3_title'.tr,
          onEdit: () => controller.goToStep(3),
          children: [
            _buildReviewRow(
              p,
              'lbl_selected_tier'.tr,
              controller.selectedPlan.value?.name ?? '—',
            ),
            _buildReviewRow(
              p,
              'lbl_plan_rate'.tr,
              '₹${controller.selectedPlan.value?.monthlyPrice.toStringAsFixed(0) ?? '0'} ${'per_month'.tr}',
            ),
            _buildReviewRow(
              p,
              'lbl_buses_quota'.tr,
              '${controller.selectedPlan.value?.busesLimit ?? 0} ${'buses'.tr}',
            ),
            _buildReviewRow(
              p,
              'lbl_depots_limit'.tr,
              '${controller.selectedPlan.value?.depotsLimit ?? 0} ${'depots'.tr}',
            ),
            _buildReviewRow(
              p,
              'lbl_payment_mode'.tr,
              controller.paymentMode.value == 'offline'
                  ? 'offline_bank_settlement'.tr
                  : 'online_client_checkout'.tr,
            ),
            if (controller.paymentMode.value == 'offline') ...[
              _buildReviewRow(
                p,
                'lbl_settlement_bank'.tr,
                controller.bankNameCtrl.text.trim(),
              ),
              _buildReviewRow(
                p,
                'lbl_utr_ref'.tr,
                controller.bankRefCtrl.text.trim(),
              ),
              _buildReviewRow(
                p,
                'lbl_amount_paid'.tr,
                '₹ ${controller.selectedPlan.value?.monthlyPrice.toStringAsFixed(0) ?? '0'}',
              ),
              _buildReviewRow(
                p,
                'lbl_payment_date'.tr,
                DateFormat('yyyy-MM-dd').format(controller.paymentDate.value),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),

        // Contract Declaration Checkbox
        Obx(
          () => Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: controller.acceptContract.value
                    ? p.blue
                    : p.cardBorder,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: controller.acceptContract.value,
                  activeColor: p.blue,
                  onChanged: (val) =>
                      controller.acceptContract.value = val ?? false,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'contract_confirm_label'.tr,
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 11.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Final Submit Button with AppTheme.primaryGradient
        Obx(
          () => Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: controller.prevStep,
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: p.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.border),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '← ${'back'.tr}',
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap:
                      (controller.isSubmitting.value ||
                          !controller.acceptContract.value)
                      ? null
                      : controller.submitTenant,
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: controller.acceptContract.value
                          ? AppTheme.primaryGradient
                          : null,
                      color: controller.acceptContract.value
                          ? null
                          : p.btnMutedBg,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: controller.acceptContract.value
                          ? [
                              BoxShadow(
                                color: AppTheme.gradientBlue.withValues(alpha: 0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: controller.isSubmitting.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.2,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // const Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
                              // const SizedBox(width: 8),
                              Obx(
                                () => Text(
                                  controller.isEditMode.value
                                      ? 'btn_save_changes_tenant'.tr
                                      : 'btn_complete_onboarding'.tr,
                                  style: TextStyle(
                                    color: controller.acceptContract.value
                                        ? Colors.white
                                        : p.textMuted,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewCard({
    required FinPalette p,
    required String title,
    required VoidCallback onEdit,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  color: p.textSubtle,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              GestureDetector(
                onTap: onEdit,
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      color: p.blueText,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'edit'.tr,
                      style: TextStyle(
                        color: p.blueText,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _buildReviewRow(FinPalette p, String label, String value, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(color: p.textMuted, fontSize: 11.5),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 12,
                      fontWeight: trailing != null
                          ? FontWeight.w600
                          : FontWeight.w700,
                    ),
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing],
              ],
            ),
          ),
        ],
      ),
    );
  }
  // Widget _buildReviewRow(String label, String value, {Widget? trailing}) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: 4),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //       children: [
  //         Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5)),
  //         if (trailing != null)
  //           Row(
  //             children: [
  //               Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
  //               const SizedBox(width: 8),
  //               trailing,
  //             ],
  //           )
  //         else
  //           Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
  //       ],
  //     ),
  //   );
  // }

  // =========================================================================
  // SUCCESS MODAL
  // =========================================================================
  Widget _buildSuccessModal(FinPalette p) {
    final d = controller.successModalData.value!;
    return Container(
      color: Colors.black.withValues(alpha: 0.75),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.green.withValues(alpha: 0.4)),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: p.greenPillBg,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_circle, color: p.green, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              'tenant_onboarded_success_title'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${d['orgName']} (${d['planName']})',
              style: TextStyle(color: p.textMuted, fontSize: 11.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Credentials Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'primary_admin_credentials_heading'.tr.toUpperCase(),
                    style: TextStyle(
                      color: p.textSubtle,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'lbl_login_email'.tr,
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '${d['adminEmail']}',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'password_label'.tr,
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '${d['adminPassword']}',
                        style: TextStyle(
                          color: p.blueSoftText,
                          fontSize: 11.5,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: controller.copyCredentials,
                    icon: const Icon(Icons.copy, size: 14),
                    label: Text(
                      'copy_info'.tr,
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: p.textPrimary,
                      side: BorderSide(color: p.border),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      controller.successModalData.value = null;
                      Get.back();
                    },
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Center(
                        child: Text(
                          'done_view'.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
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
      ),
    );
  }

  // =========================================================================
  // HELPER WIDGETS
  // =========================================================================
  Widget _buildSectionHeader(FinPalette p, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: TextStyle(color: p.textMuted, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildLabel(FinPalette p, String text) {
    return Text(
      text,
      style: TextStyle(
        color: p.textBody,
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildInputField({
    required FinPalette p,
    required String label,
    required TextEditingController controller,
    required String placeholder,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    TextCapitalization capitalization = TextCapitalization.none,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(p, label),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: p.fieldBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.inputBorder),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLength: maxLength,
            textCapitalization: capitalization,
            maxLines: maxLines,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: placeholder,
              hintStyle: TextStyle(
                color: p.textSubtle,
                fontSize: 12,
              ),
              prefixIcon: icon != null
                  ? Icon(icon, color: p.textMuted, size: 18)
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar({
    required FinPalette p,
    required String nextText,
    required VoidCallback onNext,
    VoidCallback? onBack,
  }) {
    return Row(
      children: [
        if (onBack != null) ...[
          Expanded(
            child: GestureDetector(
              onTap: onBack,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.border),
                ),
                alignment: Alignment.center,
                child: Text(
                  '← ${'back'.tr}',
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          flex: onBack != null ? 2 : 1,
          child: GestureDetector(
            onTap: onNext,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.gradientBlue.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                nextText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
