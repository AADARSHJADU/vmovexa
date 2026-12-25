import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../../utils/finance_palette.dart';
import '../controller/finance_settings_controller.dart';

class FinanceSettingsView extends GetView<FinanceSettingsController> {
  const FinanceSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    return Scaffold(
      backgroundColor: p.bgAlt,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.gradientBlue),
            );
          }

          return Column(
            children: [
              _buildHeader(context, p),
              _buildTabBar(p),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final horizontalPadding = constraints.maxWidth < 360 ? 12.0 : 16.0;
                    return SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: 14,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 820),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Obx(() {
                                switch (controller.activeTabIndex.value) {
                                  case 0:
                                    return _buildCorporateInfoTab(p);
                                  case 1:
                                    return _buildBankAccountTab(p);
                                  case 2:
                                    return _buildTermsLogoTab(p);
                                  case 3:
                                    return _buildSignatoryProfileTab(p);
                                  default:
                                    return _buildCorporateInfoTab(p);
                                }
                              }),
                              const SizedBox(height: 16),
                              _buildBottomActionBar(p),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // ==========================================
  // Header
  // ==========================================
  Widget _buildHeader(BuildContext context, FinPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: p.cardNavyBg,
        border: Border(bottom: BorderSide(color: p.borderGlass)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: p.iconPrimary, size: 22),
            onPressed: controller.onBackPressed,
            splashRadius: 22,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'finance_settings'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'finance_settings_sub'.tr,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: p.iconSecondary, size: 22),
            onPressed: controller.loadSettings,
            splashRadius: 22,
            tooltip: 'refresh'.tr,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 4 Tabs Bar
  // ==========================================
  Widget _buildTabBar(FinPalette p) {
    final tabs = [
      {'title': 'tab_corporate_info'.tr, 'icon': Icons.business_outlined},
      {'title': 'tab_bank_account'.tr, 'icon': Icons.account_balance_outlined},
      {'title': 'tab_terms_logo'.tr, 'icon': Icons.description_outlined},
      {'title': 'tab_signatory_profile'.tr, 'icon': Icons.badge_outlined},
    ];

    return Container(
      width: double.infinity,
      color: p.cardNavyBg.withValues(alpha: 0.6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Obx(
          () => Row(
            children: List.generate(tabs.length, (index) {
              final isSelected = controller.activeTabIndex.value == index;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => controller.activeTabIndex.value = index,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppTheme.primaryGradient : null,
                      color: isSelected ? null : p.inputBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? Colors.transparent : p.borderGlass,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          tabs[index]['icon'] as IconData,
                          size: 16,
                          color: isSelected ? Colors.white : p.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          tabs[index]['title'] as String,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: isSelected ? Colors.white : p.textSecondary,
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // TAB 1: Corporate Info
  // ==========================================
  Widget _buildCorporateInfoTab(FinPalette p) {
    return _buildCardWrapper(
      p,
      headerIcon: Icons.apartment_rounded,
      headerIconColor: p.indigo,
      headerTitle: 'corporate_tax_registration'.tr,
      headerSub: 'corporate_tax_registration_sub'.tr,
      badgeText: 'gst_compliant'.tr,
      badgeColor: p.indigo,
      children: [
        _buildTextField(
          p,
          label: 'official_legal_company_name'.tr,
          controller: controller.companyNameController,
          isRequired: true,
          helperText: 'legal_name_help'.tr,
          minLines: 1,
          maxLines: 2,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          p,
          label: 'trade_brand_name'.tr,
          controller: controller.tradeNameController,
          isRequired: true,
          minLines: 1,
          maxLines: 2,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 14),
        _buildResponsiveFieldPair(
          _buildTextField(
            p,
            label: 'corporate_gstin'.tr,
            controller: controller.gstinController,
            isRequired: true,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
          ),
          _buildTextField(
            p,
            label: 'income_tax_pan'.tr,
            controller: controller.panController,
            isRequired: true,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
          ),
        ),
        const SizedBox(height: 14),
        _buildResponsiveFieldPair(
          _buildTextField(
            p,
            label: 'official_billing_email'.tr,
            controller: controller.emailController,
            isRequired: true,
            keyboardType: TextInputType.emailAddress,
            minLines: 1,
            maxLines: 2,
            textInputAction: TextInputAction.next,
          ),
          _buildTextField(
            p,
            label: 'billing_desk_phone'.tr,
            controller: controller.phoneController,
            isRequired: true,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
          ),
        ),
        const SizedBox(height: 14),
        _buildTextField(
          p,
          label: 'corporate_website'.tr,
          controller: controller.websiteController,
          keyboardType: TextInputType.url,
          minLines: 1,
          maxLines: 2,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          p,
          label: 'registered_office_address'.tr,
          controller: controller.addressController,
          minLines: 2,
          maxLines: 5,
        ),
      ],
    );
  }

  // ==========================================
  // TAB 2: Bank Account
  // ==========================================
  Widget _buildBankAccountTab(FinPalette p) {
    return _buildCardWrapper(
      p,
      headerIcon: Icons.account_balance_rounded,
      headerIconColor: p.green,
      headerTitle: 'bank_settlement_details'.tr,
      headerSub: 'bank_settlement_details_sub'.tr,
      badgeText: 'verified_payout'.tr,
      badgeColor: p.green,
      children: [
        _buildTextField(
          p,
          label: 'bank_name'.tr,
          controller: controller.bankNameController,
          isRequired: true,
          minLines: 1,
          maxLines: 2,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          p,
          label: 'account_beneficiary_name'.tr,
          controller: controller.accountNameController,
          isRequired: true,
          minLines: 1,
          maxLines: 2,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          p,
          label: 'account_number_label'.tr,
          controller: controller.accountNumberController,
          isRequired: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 14),
        _buildResponsiveFieldPair(
          _buildTextField(
            p,
            label: 'ifsc_code'.tr,
            controller: controller.ifscCodeController,
            isRequired: true,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
          ),
          _buildTextField(
            p,
            label: 'branch_location'.tr,
            controller: controller.branchController,
            isRequired: true,
            minLines: 1,
            maxLines: 2,
            textInputAction: TextInputAction.next,
          ),
        ),
        const SizedBox(height: 14),
        _buildTextField(
          p,
          label: 'corporate_upi_id'.tr,
          controller: controller.upiIdController,
          helperText: 'upi_scan_hint'.tr,
          minLines: 1,
          maxLines: 2,
        ),
      ],
    );
  }

  // ==========================================
  // TAB 3: Terms & Logo
  // ==========================================
  Widget _buildTermsLogoTab(FinPalette p) {
    return _buildCardWrapper(
      p,
      headerIcon: Icons.receipt_long_rounded,
      headerIconColor: p.purple,
      headerTitle: 'invoice_terms_logo'.tr,
      headerSub: 'invoice_terms_logo_sub'.tr,
      badgeText: 'invoice_branding'.tr,
      badgeColor: p.purple,
      children: [
        _buildMediaUploadCard(
          p,
          title: 'corporate_brand_logo'.tr,
          previewWidth: 68,
          previewHeight: 68,
          previewBorderRadius: 12,
          imageUrlObs: controller.logoUrl,
          isUploadingObs: controller.isUploadingLogo,
          placeholderIcon: Icons.image_outlined,
          placeholderLabel: 'no_logo'.tr,
          uploadLabel: (_) => 'choose_logo'.tr,
          onUpload: controller.pickAndUploadLogo,
          onRemove: controller.removeLogo,
          bottomWidget: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _buildTextField(
              p,
              label: 'url'.tr,
              controller: controller.logoUrlController,
              keyboardType: TextInputType.url,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.next,
              onChanged: (val) => controller.logoUrl.value = val.trim(),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _buildTextField(
          p,
          label: 'standard_terms_conditions'.tr,
          controller: controller.termsAndConditionsController,
          isRequired: true,
          minLines: 4,
          maxLines: 8,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          p,
          label: 'invoice_bottom_disclaimer'.tr,
          controller: controller.footerNoteController,
          helperText: 'invoice_bottom_disclaimer_sub'.tr,
          minLines: 2,
          maxLines: 4,
        ),
      ],
    );
  }

  // ==========================================
  // TAB 4: Signatory Profile
  // ==========================================
  Widget _buildSignatoryProfileTab(FinPalette p) {
    return _buildCardWrapper(
      p,
      headerIcon: Icons.verified_user_rounded,
      headerIconColor: p.cyan,
      headerTitle: 'authorized_signatory_profile'.tr,
      headerSub: 'authorized_signatory_profile_sub'.tr,
      badgeText: 'authorized_signer'.tr,
      badgeColor: p.cyan,
      children: [
        _buildTextField(
          p,
          label: 'authorized_officer_name'.tr,
          controller: controller.signatoryNameController,
          isRequired: true,
          minLines: 1,
          maxLines: 2,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          p,
          label: 'official_designation'.tr,
          controller: controller.signatoryDesignationController,
          minLines: 1,
          maxLines: 2,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          p,
          label: 'employee_id_code'.tr,
          controller: controller.signatoryEmpIdController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 14),
        _buildResponsiveFieldPair(
          _buildTextField(
            p,
            label: 'corporate_finance_email'.tr,
            controller: controller.signatoryEmailController,
            keyboardType: TextInputType.emailAddress,
            minLines: 1,
            maxLines: 2,
            textInputAction: TextInputAction.next,
          ),
          _buildTextField(
            p,
            label: 'desk_contact_phone'.tr,
            controller: controller.signatoryPhoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
          ),
        ),
        const SizedBox(height: 16),
        _buildMediaUploadCard(
          p,
          title: 'signatory_signature_image'.tr,
          subtitle: 'override_sig_sub'.tr,
          previewWidth: 68,
          previewHeight: 54,
          previewBorderRadius: 10,
          imageUrlObs: controller.signatorySignatureUrl,
          isUploadingObs: controller.isUploadingSignature,
          placeholderIcon: Icons.draw_outlined,
          uploadLabel: (hasImg) => hasImg ? 'change_signature'.tr : 'upload_signature'.tr,
          onUpload: controller.pickAndUploadSignature,
          onRemove: controller.removeSignature,
        ),
        const SizedBox(height: 14),
        _buildMediaUploadCard(
          p,
          title: 'corporate_stamp_seal'.tr,
          subtitle: 'override_stamp_sub'.tr,
          previewWidth: 68,
          previewHeight: 54,
          previewBorderRadius: 10,
          imageUrlObs: controller.signatorySealUrl,
          isUploadingObs: controller.isUploadingSeal,
          placeholderIcon: Icons.verified_outlined,
          uploadLabel: (hasImg) => hasImg ? 'change_seal'.tr : 'upload_stamp'.tr,
          onUpload: controller.pickAndUploadSeal,
          onRemove: controller.removeSeal,
        ),
      ],
    );
  }

  // ==========================================
  // Bottom Action Bar
  // ==========================================
  Widget _buildBottomActionBar(FinPalette p) {
    Widget buildSaveButton() {
      return Obx(() {
        final saving = controller.isSaving.value;
        return GestureDetector(
          onTap: saving ? null : controller.saveSettings,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.gradientBlue.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (saving)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                else
                  const Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    saving ? 'saving_changes'.tr : 'save_settings_btn'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      });
    }

    Widget buildCancelButton() {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: controller.onBackPressed,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            side: BorderSide(color: p.borderGlass),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            backgroundColor: p.cardNavyBg,
          ),
          child: Text(
            'cancel'.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textLight70,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 360) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              buildSaveButton(),
              const SizedBox(height: 10),
              buildCancelButton(),
            ],
          );
        }
        return Row(
          children: [
            Expanded(flex: 1, child: buildCancelButton()),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: buildSaveButton()),
          ],
        );
      },
    );
  }

  // ==========================================
  // Helper: Responsive 2-Column Field Pair
  // ==========================================
  Widget _buildResponsiveFieldPair(Widget first, Widget second) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 480) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              const SizedBox(height: 14),
              second,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 12),
            Expanded(child: second),
          ],
        );
      },
    );
  }

  // ==========================================
  // Helper: Media Upload Card (Logo / Sign / Seal)
  // ==========================================
  Widget _buildMediaUploadCard(
    FinPalette p, {
    required String title,
    String? subtitle,
    required double previewWidth,
    required double previewHeight,
    required double previewBorderRadius,
    required RxString imageUrlObs,
    required RxBool isUploadingObs,
    required IconData placeholderIcon,
    String? placeholderLabel,
    required String Function(bool hasImage) uploadLabel,
    required VoidCallback onUpload,
    required VoidCallback onRemove,
    Widget? bottomWidget,
  }) {
    Widget buildPreview() {
      return Obx(() {
        final raw = imageUrlObs.value;
        final resolved = ApiConstants.resolveFileUrl(raw);
        final hasImage = resolved.isNotEmpty;

        return Container(
          width: previewWidth,
          height: previewHeight,
          decoration: BoxDecoration(
            color: p.fieldBg,
            borderRadius: BorderRadius.circular(previewBorderRadius),
            border: Border.all(color: p.borderGlass),
          ),
          alignment: Alignment.center,
          child: hasImage
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(previewBorderRadius),
                  child: Image.network(
                    resolved,
                    width: previewWidth,
                    height: previewHeight,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.broken_image_outlined,
                      color: p.textFaint,
                      size: 24,
                    ),
                  ),
                )
              : (placeholderLabel != null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(placeholderIcon, color: p.textSubtle, size: 22),
                        const SizedBox(height: 2),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            placeholderLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: p.textSubtle, fontSize: 9),
                          ),
                        ),
                      ],
                    )
                  : Icon(placeholderIcon, color: p.textSubtle, size: 24)),
        );
      });
    }

    Widget buildActions() {
      return Obx(() {
        final uploading = isUploadingObs.value;
        final hasImage = imageUrlObs.value.isNotEmpty;

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            GestureDetector(
              onTap: uploading ? null : onUpload,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (uploading)
                      const SizedBox(
                        width: 13,
                        height: 13,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    else
                      const Icon(
                        Icons.file_upload_outlined,
                        color: Colors.white,
                        size: 15,
                      ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        uploading ? 'uploading'.tr : uploadLabel(hasImage),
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
            if (hasImage)
              GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: p.redPillBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.red.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.delete_outline,
                        color: p.red,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'remove'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.red,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      });
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.borderGlass),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (subtitle != null && subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 10,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 250) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildPreview(),
                    const SizedBox(height: 10),
                    buildActions(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  buildPreview(),
                  const SizedBox(width: 12),
                  Expanded(child: buildActions()),
                ],
              );
            },
          ),
          ?bottomWidget,
        ],
      ),
    );
  }

  // ==========================================
  // Helper: Card Wrapper
  // ==========================================
  Widget _buildCardWrapper(
    FinPalette p, {
    required IconData headerIcon,
    required Color headerIconColor,
    required String headerTitle,
    required String headerSub,
    required String badgeText,
    required Color badgeColor,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardNavyBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.borderGlass),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: headerIconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: headerIconColor.withValues(alpha: 0.3)),
                ),
                child: Icon(headerIcon, color: headerIconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          headerTitle,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            badgeText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: badgeColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      headerSub,
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: p.borderGlass, height: 1),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  // ==========================================
  // Helper: Text Field
  // ==========================================

  Widget _buildTextField(
    FinPalette p, {
    required String label,
    required TextEditingController controller,
    bool isRequired = false,
    String? helperText,
    int minLines = 1,
    int maxLines = 1,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    TextCapitalization textCapitalization = TextCapitalization.none,
    void Function(String)? onChanged,
  }) {
    final effectiveMaxLines = maxLines < minLines ? minLines : maxLines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            style: TextStyle(
              color: p.textBody,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            children: isRequired
                ? [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(
                        color: p.red,
                        fontSize: 12,
                      ),
                    ),
                  ]
                : null,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          minLines: minLines,
          maxLines: effectiveMaxLines,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          onChanged: onChanged,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: p.inputBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: p.borderGlass),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppTheme.gradientBlue,
                width: 1.5,
              ),
            ),
          ),
        ),
        if (helperText != null && helperText.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            helperText,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 10,
              height: 1.3,
            ),
          ),
        ],
      ],
    );
  }
}
