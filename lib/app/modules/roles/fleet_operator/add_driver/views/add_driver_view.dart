import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../controllers/add_driver_controller.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../widgets/custom_text_field.dart';
import '../../../../../widgets/custom_button.dart';
import '../../../../../widgets/location_autocomplete_field.dart';
import '../../../../../data/constants/api_constants.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../utils/fleet_l10n_helper.dart';

class AddDriverView extends GetView<AddDriverController> {
  const AddDriverView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(p),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Context Card
                      _buildHeaderContextCard(p),
                      const SizedBox(height: 18),

                      // Section 1: Personal Information & Profile Photo
                      _buildSectionCard(
                        p,
                        icon: Icons.person_outline_rounded,
                        iconColor: p.greenText,
                        title: 'driver_account_profile_photo'.tr,
                        subtitle: 'driver_account_profile_photo_desc'.tr,
                        children: [
                          _buildAvatarUploadCard(context, p),
                          const SizedBox(height: 16),

                          _buildLabel(p, 'full_name_req'.tr),
                          CustomTextField(
                            keyboardType: TextInputType.name,
                            hintText: 'full_name_hint'.tr,
                            prefixSvg: 'assets/icons/profile.svg',
                            prefixHeight: 18,
                            prefixWidth: 18,
                            controller: controller.nameController,
                          ),
                          const SizedBox(height: 14),

                          // Emp ID & Badge ID
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'employee_id'.tr),
                                    CustomTextField(
                                      hintText: 'EMP-0192',
                                      prefixAsset: 'assets/icons/fleet_operator_icons/id.png',
                                      prefixWidth: 20,
                                      prefixHeight: 20,
                                      useGradientIcon: true,
                                      controller: controller.empIdController,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'badge_id'.tr),
                                    CustomTextField(
                                      hintText: 'MP09-DRV-04',
                                      prefixAsset: 'assets/icons/fleet_operator_icons/id.png',
                                      prefixWidth: 20,
                                      prefixHeight: 20,
                                      useGradientIcon: true,
                                      controller: controller.badgeIdController,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Mobile Phone
                          _buildLabel(p, 'mobile_phone_req'.tr),
                          CustomTextField(
                            hintText: '9826012345',
                            prefixAsset: 'assets/icons/phone.png',
                            prefixWidth: 22,
                            prefixHeight: 22,
                            useGradientIcon: true,
                            keyboardType: TextInputType.phone,
                            controller: controller.phoneController,
                          ),
                          const SizedBox(height: 14),

                          // Email
                          _buildLabel(p, 'email_address_req'.tr),
                          CustomTextField(
                            hintText: 'driver@transit.in',
                            prefixSvg: 'assets/icons/gmail.svg',
                            prefixWidth: 16,
                            prefixHeight: 16,
                            useGradientIcon: true,
                            keyboardType: TextInputType.emailAddress,
                            controller: controller.emailController,
                          ),
                          const SizedBox(height: 14),

                          // Password (for driver app login)
                          Obx(() {
                            if (controller.isEditMode.value) return const SizedBox.shrink();
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel(p, 'driver_login_password'.tr),
                                CustomTextField(
                                  hintText: 'create_login_password'.tr,
                                  prefixSvg: 'assets/icons/shield.svg',
                                  isPassword: true,
                                  isObscured: controller.obscurePassword.value,
                                  onToggleObscure: () => controller.obscurePassword.toggle(),
                                  controller: controller.passwordController,
                                ),
                                const SizedBox(height: 14),
                              ],
                            );
                          }),

                          // DOB & Gender Row
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // _buildLabel('date_of_birth'.tr),
                                    _buildLabel(p, '${'date_of_birth'.tr} *'),
                                    GestureDetector(
                                      onTap: () => controller.selectDate(context, controller.dobController),
                                      child: AbsorbPointer(
                                        child: CustomTextField(
                                          hintText: 'YYYY-MM-DD',
                                          prefixSvg: 'assets/icons/calendar.svg',
                                          useGradientIcon: true,
                                          controller: controller.dobController,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'gender'.tr),
                                    Obx(
                                      () => CustomTextField(
                                        hintText: 'select_gender'.tr,
                                        prefixSvg: 'assets/icons/profile.svg',
                                        prefixHeight: 18,
                                        prefixWidth: 18,
                                        useGradientIcon: true,
                                        isDropdown: true,
                                        dropdownValue: controller.selectedGender.value,
                                        dropdownItems: controller.genders,
                                        dropdownLabelBuilder: _genderLabel,
                                        onDropdownChanged: (val) {
                                          if (val != null) controller.selectedGender.value = val;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Blood Group
                          _buildLabel(p, 'blood_group'.tr),
                          Obx(
                            () => CustomTextField(
                              hintText: 'select_blood_group'.tr,
                              prefixSvg: 'assets/icons/droplet.svg',
                              useGradientIcon: true,
                              isDropdown: true,
                              dropdownValue: controller.selectedBloodGroup.value,
                              dropdownItems: controller.bloodGroups,
                              onDropdownChanged: (val) {
                                if (val != null) controller.selectedBloodGroup.value = val;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Section 2: Residential Address & Geolocation
                      _buildSectionCard(
                        p,
                        icon: Icons.home_work_outlined,
                        iconColor: p.purpleText,
                        title: 'residential_address'.tr,
                        subtitle: 'residential_address_desc'.tr,
                        children: [
                          LocationAutocompleteField(
                            label: 'full_street_address_req'.tr,
                            hint: 'driver_address_hint'.tr,
                            controller: controller.addressController,
                            addressController: controller.addressController,
                            cityController: controller.cityController,
                            stateController: controller.stateController,
                            pincodeController: controller.pincodeController,
                            accentColor: p.purple,
                            required: false,
                            onPlaceSelected: controller.onResidentialPlaceSelected,
                          ),
                          const SizedBox(height: 14),

                          // City & State
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'city_district'.tr),
                                    CustomTextField(
                                      hintText: 'fleet_hint_city'.tr,
                                      prefixSvg: 'assets/icons/building.svg',
                                      controller: controller.cityController,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'state_label'.tr),
                                    CustomTextField(
                                      hintText: 'fleet_hint_state'.tr,
                                      prefixSvg: 'assets/icons/building.svg',
                                      controller: controller.stateController,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // PIN Code
                          _buildLabel(p, 'postal_pin_code_req'.tr),
                          CustomTextField(
                            hintText: '452001',
                            prefixSvg: 'assets/icons/location.svg',
                            keyboardType: TextInputType.number,
                            controller: controller.pincodeController,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Section 3: Commercial DL & Compliance
                      _buildSectionCard(
                        p,
                        icon: Icons.badge_outlined,
                        iconColor: p.lightBlue,
                        title: 'commercial_dl_compliance'.tr,
                        subtitle: 'commercial_dl_desc'.tr,
                        children: [
                          // License Number & License Type
                          _buildLabel(p, 'commercial_dl_number_req'.tr),
                          CustomTextField(
                            hintText: 'fleet_hint_dl_number'.tr,
                            prefixSvg: 'assets/icons/license.svg',
                            useGradientIcon: true,
                            controller: controller.licenseNoController,
                          ),
                          const SizedBox(height: 14),

                          _buildLabel(p, 'license_classification_req'.tr),
                          Obx(
                            () => CustomTextField(
                              hintText: 'select_license_type'.tr,
                              prefixSvg: 'assets/icons/shield.svg',
                              useGradientIcon: true,
                              isDropdown: true,
                              dropdownValue: controller.selectedLicenseType.value,
                              dropdownItems: controller.licenseTypes,
                              dropdownLabelBuilder: _licenseTypeLabel,
                              onDropdownChanged: (val) {
                                if (val != null) controller.selectedLicenseType.value = val;
                              },
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Issue Date & Expiry Date
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'dl_issue_date'.tr),
                                    GestureDetector(
                                      onTap: () => controller.selectDate(context, controller.issueDateController),
                                      child: AbsorbPointer(
                                        child: CustomTextField(
                                          hintText: 'YYYY-MM-DD',
                                          prefixSvg: 'assets/icons/calendar.svg',
                                          useGradientIcon: true,
                                          controller: controller.issueDateController,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'dl_expiry_date_req'.tr),
                                    GestureDetector(
                                      onTap: () => controller.selectDate(context, controller.expiryDateController),
                                      child: AbsorbPointer(
                                        child: CustomTextField(
                                          hintText: 'YYYY-MM-DD',
                                          prefixSvg: 'assets/icons/calendar.svg',
                                          useGradientIcon: true,
                                          controller: controller.expiryDateController,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Issuing RTO Authority
                          _buildLabel(p, 'rto_issuing_authority_req'.tr),
                          CustomTextField(
                            hintText: 'rto_authority_hint'.tr,
                            prefixSvg: 'assets/icons/building.svg',
                            controller: controller.authorityController,
                          ),
                          const SizedBox(height: 14),

                          // Medical Fitness Certificate Validity
                          _buildLabel(p, 'medical_cert_valid_until'.tr),
                          GestureDetector(
                            onTap: () => controller.selectDate(context, controller.medicalFitnessController),
                            child: AbsorbPointer(
                              child: CustomTextField(
                                hintText: 'YYYY-MM-DD',
                                prefixSvg: 'assets/icons/calendar.svg',
                                useGradientIcon: true,
                                controller: controller.medicalFitnessController,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Aadhaar KYC Verified Switch
                          Obx(
                            () => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: p.inputBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: p.inputBorder),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.verified_user_outlined, color: p.greenText, size: 20),
                                      const SizedBox(width: 10),
                                      Text(
                                        'aadhaar_kyc_verified'.tr,
                                        style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                  Switch(
                                    value: controller.aadhaarVerified.value,
                                    activeThumbColor: p.green,
                                    onChanged: (val) => controller.aadhaarVerified.value = val,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Section 4: Operations & Shift Assignment
                      _buildSectionCard(
                        p,
                        icon: Icons.schedule_rounded,
                        iconColor: p.amberText,
                        title: 'operations_shift_assignment'.tr,
                        subtitle: 'operations_shift_desc'.tr,
                        children: [
                          // Home Depot Dropdown
                          _buildLabel(p, 'home_depot_req'.tr),
                          _buildDepotDropdown(p),
                          const SizedBox(height: 14),

                          // Assigned Bus Dropdown
                          _buildLabel(p, 'designated_bus_opt'.tr),
                          _buildVehicleDropdown(p),
                          const SizedBox(height: 16),

                          // Active Shift Presets
                          _buildLabel(p, 'active_shift_roster_preset'.tr),
                          _buildShiftPresetsSelector(context, p),
                          const SizedBox(height: 16),

                          // Driving Experience & Joining Date
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'driving_experience'.tr),
                                    CustomTextField(
                                      // hintText: '5 Years',
                                      prefixSvg: 'assets/icons/shield.svg',
                                      controller: controller.experienceYearsController,
                                      hintText: '5',
                                      keyboardType: TextInputType.number,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'joining_date'.tr),
                                    GestureDetector(
                                      onTap: () => controller.selectDate(context, controller.joiningDateController),
                                      child: AbsorbPointer(
                                        child: CustomTextField(
                                          hintText: 'YYYY-MM-DD',
                                          prefixSvg: 'assets/icons/calendar.svg',
                                          controller: controller.joiningDateController,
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
                      const SizedBox(height: 18),

                      // Section 5: Emergency Contact Details
                      _buildSectionCard(
                        p,
                        icon: Icons.emergency_outlined,
                        iconColor: p.redText,
                        title: 'emergency_contact_person'.tr,
                        subtitle: 'emergency_contact_desc'.tr,
                        children: [
                          _buildLabel(p, 'contact_person_name_req'.tr),
                          CustomTextField(
                            hintText: 'emergency_person_hint'.tr,
                            prefixSvg: 'assets/icons/profile.svg',
                            prefixHeight: 18,
                            prefixWidth: 18,
                            controller: controller.emergencyContactNameController,
                          ),
                          const SizedBox(height: 14),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'relationship'.tr),
                                    Obx(
                                      () => CustomTextField(
                                        hintText: 'select_relation'.tr,
                                        prefixSvg: 'assets/icons/profile.svg',
                                        prefixHeight: 18,
                                        prefixWidth: 18,
                                        isDropdown: true,
                                        dropdownValue: controller.selectedEmergencyRelation.value,
                                        dropdownItems: controller.emergencyRelations,
                                        dropdownLabelBuilder: _relationLabel,
                                        onDropdownChanged: (val) {
                                          if (val != null) controller.selectedEmergencyRelation.value = val;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'emergency_phone_req'.tr),
                                    CustomTextField(
                                      hintText: '9826099887',
                                      prefixAsset: 'assets/icons/phone.png',
                                      prefixWidth: 20,
                                      prefixHeight: 20,
                                      useGradientIcon: true,
                                      keyboardType: TextInputType.phone,
                                      controller: controller.emergencyContactPhoneController,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Section 6: Compliance KYC Documents
                      _buildSectionCard(
                        p,
                        icon: Icons.folder_shared_outlined,
                        iconColor: p.greenText,
                        title: 'compliance_kyc_documents'.tr,
                        subtitle: 'compliance_kyc_desc'.tr,
                        children: [
                          _buildDocumentsSection(context, p),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Section 7: Notes & Status
                      _buildSectionCard(
                        p,
                        icon: Icons.notes_rounded,
                        iconColor: p.textMuted,
                        title: 'status_operational_notes'.tr,
                        subtitle: 'status_notes_desc'.tr,
                        children: [
                          _buildLabel(p, 'duty_status'.tr),
                          Obx(() {
                            final current = controller.status.value;
                            final safeValue = controller.statuses.contains(current) ? current : null;

                            return CustomTextField(
                              hintText: 'select_duty_status'.tr,
                              prefixSvg: 'assets/icons/shield.svg',
                              isDropdown: true,
                              dropdownValue: safeValue,
                              dropdownItems: controller.statuses,
                              dropdownLabelBuilder: _statusLabel,
                              onDropdownChanged: (val) {
                                if (val != null) controller.status.value = val;
                              },
                            );
                          }),
                          const SizedBox(height: 14),

                          _buildLabel(p, 'internal_notes_opt'.tr),
                          CustomTextField(
                            hintText: 'driver_notes_hint'.tr,
                            prefixSvg: 'assets/icons/note1.svg',
                            controller: controller.notesController,
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // Action Buttons
                      Obx(
                        () => CustomButton(
                          text: controller.isSubmitting.value
                              ? 'saving_driver_record'.tr
                              : (controller.isEditMode.value ? 'update_driver_profile'.tr : 'complete_driver_reg'.tr),
                          isLoading: controller.isSubmitting.value,
                          prefixIcon: const Icon(Icons.check_rounded, color: Colors.white, size: 20),
                          onTap: () {
                            if (!controller.isSubmitting.value) {
                              controller.saveDriver();
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      CustomButton(
                        text: 'cancel'.tr,
                        isOutlined: true,
                        onTap: () => Get.back(),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(bottom: BorderSide(color: p.divider, width: 1.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const CustomBackButton(),
          const SizedBox(width: 8),
          Expanded(
            child: Obx(
              () => Text(
                controller.isEditMode.value ? 'edit_driver_profile'.tr : 'onboard_new_driver'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(Icons.help_outline_rounded, color: p.iconSecondary, size: 22),
            onPressed: () {
              Get.snackbar(
                'driver_compliance_title'.tr,
                'driver_compliance_tip_msg'.tr,
                backgroundColor: p.dialogBg,
                colorText: p.textPrimary,
                snackPosition: SnackPosition.BOTTOM,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderContextCard(FleetOpPalette p) {
    return Obx(() {
      final isEdit = controller.isEditMode.value;
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.greenPillBg,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.badge_outlined, color: p.greenText, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEdit ? 'modify_driver_profile'.tr : 'commercial_driver_onboarding'.tr,
                    style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEdit
                        ? 'modify_driver_desc'.tr
                        : 'onboard_driver_desc'.tr,
                    style: TextStyle(color: p.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSectionCard(
    FleetOpPalette p, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold))),
            ],
          ),
          const SizedBox(height: 3),
          Text(subtitle, style: TextStyle(color: p.textSecondary, fontSize: 11)),
          Divider(color: p.divider, height: 22),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLabel(FleetOpPalette p, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildDepotDropdown(FleetOpPalette p) {
    return Obx(() {
      final items = <DropdownMenuItem<String>>[];
      final seenIds = <String>{};

      for (final depot in controller.depotsList) {
        final idStr = depot.id.toString();
        if (!seenIds.contains(idStr)) {
          seenIds.add(idStr);
          items.add(
            DropdownMenuItem(
              value: idStr,
              child: Text(
                '${depot.name} (${depot.code.isNotEmpty ? depot.code : 'depot_num_hash'.trParams({'id': idStr})})',
                style: TextStyle(color: p.textPrimary, fontSize: 13),
              ),
            ),
          );
        }
      }

      // Safe fallback if selected ID isn't in items
      final currentVal = controller.selectedDepotId.value;
      if (currentVal != null && !seenIds.contains(currentVal)) {
        final label = controller.initialDepotName.value.isNotEmpty
            ? controller.initialDepotName.value
            : 'fleet_depot_numbered'.trParams({'id': currentVal});
        items.insert(
          0,
          DropdownMenuItem(
            value: currentVal,
            child: Text(label, style: TextStyle(color: p.textPrimary, fontSize: 13)),
          ),
        );
      }

      return Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: p.inputBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.inputBorder, width: 1.2),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: currentVal,
            hint: Text('select_home_depot_base'.tr, style: TextStyle(color: p.textMuted, fontSize: 13)),
            isExpanded: true,
            dropdownColor: p.dialogBg,
            icon: Icon(Icons.arrow_drop_down, color: p.textMuted),
            items: items,
            onChanged: (val) {
              if (val != null) controller.selectedDepotId.value = val;
            },
          ),
        ),
      );
    });
  }

  Widget _buildVehicleDropdown(FleetOpPalette p) {
    return Obx(() {
      final items = <DropdownMenuItem<String>>[
        DropdownMenuItem(
          value: '',
          child: Text('unassigned_floating_roster'.tr, style: TextStyle(color: p.textSecondary, fontSize: 13)),
        ),
      ];
      final seenIds = <String>{''};

      for (final veh in controller.vehiclesList) {
        final idStr = veh.id.toString();
        if (!seenIds.contains(idStr)) {
          seenIds.add(idStr);
          items.add(
            DropdownMenuItem(
              value: idStr,
              child: Text(
                '${veh.registrationNumber} • ${FleetL10n.vehicleTypeLabel(veh.vehicleType)}',
                style: TextStyle(color: p.textPrimary, fontSize: 13),
              ),
            ),
          );
        }
      }

      final currentVal = controller.selectedVehicleId.value ?? '';
      if (currentVal.isNotEmpty && !seenIds.contains(currentVal)) {
        final label = controller.initialVehicleReg.value.isNotEmpty
            ? controller.initialVehicleReg.value
            : 'fleet_bus_numbered'.trParams({'id': currentVal});
        items.insert(
          1,
          DropdownMenuItem(
            value: currentVal,
            child: Text(label, style: TextStyle(color: p.textPrimary, fontSize: 13)),
          ),
        );
      }

      return Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: p.inputBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.inputBorder, width: 1.2),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: currentVal,
            hint: Text('select_designated_bus'.tr, style: TextStyle(color: p.textMuted, fontSize: 13)),
            isExpanded: true,
            dropdownColor: p.dialogBg,
            icon: Icon(Icons.arrow_drop_down, color: p.textMuted),
            items: items,
            onChanged: (val) {
              controller.selectedVehicleId.value = (val == null || val.isEmpty) ? null : val;
            },
          ),
        ),
      );
    });
  }

  Widget _buildShiftPresetsSelector(BuildContext context, FleetOpPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: controller.shiftPresets.map((preset) {
            return Obx(() {
              final isSelected = controller.selectedShiftPreset.value == preset.label;
              return InkWell(
                onTap: () => controller.selectShiftPreset(preset),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: isSelected ? p.greenPillBg : p.inputBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? p.green : p.inputBorder,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(preset.icon, style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 6),
                      Text(
                        _shiftPresetLabel(preset.label),
                        style: TextStyle(
                          color: isSelected ? p.textPrimary : p.textSecondary,
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            });
          }).toList(),
        ),
        const SizedBox(height: 12),

        // Display current timing summary or custom pickers
        Obx(() {
          if (controller.selectedShiftPreset.value == 'Custom Shift') {
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.inputBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => controller.selectTime(context, controller.shiftStartTime),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('start_time_caps'.tr, style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(controller.shiftStartTime.value, style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded, color: p.textMuted, size: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () => controller.selectTime(context, controller.shiftEndTime),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('end_time_caps'.tr, style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(controller.shiftEndTime.value, style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: p.greenPillBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.green.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.access_time_filled_rounded, color: p.greenText, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'active_shift_prefix'.trParams({'shift': controller.activeShiftString}),
                    style: TextStyle(color: p.greenText, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }
        }),
      ],
    );
  }

  Widget _buildAvatarUploadCard(BuildContext context, FleetOpPalette p) {
    return Obx(() {
      final avatar = controller.avatarUrl.value;
      final isUploading = controller.isUploadingAvatar.value;
      final name = controller.nameController.text.trim();

      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.inputBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.inputBorder, width: 1.2),
        ),
        child: Row(
          children: [
            // Circle Avatar Preview
            Stack(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.greenPillBg,
                    border: Border.all(
                      color: p.green.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: isUploading
                      ? Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: p.green,
                            ),
                          ),
                        )
                      : _buildAvatarPreview(p, avatar, name),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: isUploading
                        ? null
                        : () => _showMediaSourceSheet(
                              context: context,
                              p: p,
                              title: 'driver_photo_badge'.tr,
                              subtitle: 'select_identity_photo_desc'.tr,
                              onSourceSelected: controller.pickAndUploadAvatar,
                            ),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: p.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.cardBg, width: 1.5),
                      ),
                      child: const Icon(Icons.camera_alt_rounded, size: 13, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),

            // Text details & Action Buttons
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'driver_photo_badge'.tr,
                    style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'driver_badge_photo_desc'.tr,
                    style: TextStyle(color: p.textMuted, fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: isUploading
                            ? null
                            : () => _showMediaSourceSheet(
                                  context: context,
                                  p: p,
                                  title: 'driver_photo_badge'.tr,
                                  subtitle: 'select_identity_photo_desc'.tr,
                                  onSourceSelected: controller.pickAndUploadAvatar,
                                ),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: p.greenPillBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: p.green.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                avatar.isNotEmpty ? Icons.cached_rounded : Icons.add_a_photo_outlined,
                                size: 13,
                                color: p.greenText,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                avatar.isNotEmpty ? 'change_photo_btn'.tr : 'choose_photo_btn'.tr,
                                style: TextStyle(
                                  color: p.greenText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (avatar.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: isUploading ? null : controller.removeAvatar,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: p.redPillBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: p.red.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.delete_outline_rounded, size: 13, color: p.redText),
                                const SizedBox(width: 4),
                                Text(
                                  'remove_btn'.tr,
                                  style: TextStyle(
                                    color: p.redText,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAvatarPlaceholder(FleetOpPalette p, String name) {
    final initials = name.trim().isNotEmpty
        ? name.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase()
        : 'DR';
    return Center(
      child: Text(
        initials,
        style: TextStyle(
          color: p.greenText,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildAvatarPreview(FleetOpPalette p, String url, String name) {
    if (url.isEmpty) {
      return _buildAvatarPlaceholder(p, name);
    }
    if (!url.startsWith('http') && !url.startsWith('/uploads')) {
      final file = File(url);
      if (file.existsSync()) {
        return Image.file(file, fit: BoxFit.cover);
      }
    }
    final fullUrl = ApiConstants.resolveFileUrl(url);
    if (fullUrl.startsWith('http')) {
      return Image.network(
        fullUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildAvatarPlaceholder(p, name),
      );
    }
    return _buildAvatarPlaceholder(p, name);
  }

  Widget _buildDocumentsSection(BuildContext context, FleetOpPalette p) {
    return Obx(() {
      final docs = controller.documents;
      final isUploading = controller.isUploadingDoc.value;
      final selectedCategory = controller.selectedDocCategory.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category selector label
          _buildLabel(p, 'select_doc_category_req'.tr),

          // Dropdown Container
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.inputBorder, width: 1.2),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: controller.kycDocCategories.contains(selectedCategory)
                    ? selectedCategory
                    : controller.kycDocCategories.first,
                isExpanded: true,
                dropdownColor: p.dialogBg,
                icon: Icon(Icons.arrow_drop_down, color: p.textMuted),
                items: controller.kycDocCategories.map((cat) {
                  final isAlreadyUploaded = docs.any((d) => d.category == cat || d.purpose == cat);
                  return DropdownMenuItem<String>(
                    value: cat,
                    child: Row(
                      children: [
                        Icon(
                          isAlreadyUploaded ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                          size: 16,
                          color: isAlreadyUploaded ? p.greenText : p.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _kycDocCategoryLabel(cat) + (isAlreadyUploaded ? ' (${'uploaded_label'.tr})' : ''),
                            style: TextStyle(
                              color: isAlreadyUploaded ? p.greenText : p.textPrimary,
                              fontSize: 13,
                              fontWeight: isAlreadyUploaded ? FontWeight.bold : FontWeight.normal,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    controller.selectedDocCategory.value = val;
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Upload Action Button (Camera or Gallery)
          InkWell(
            onTap: isUploading
                ? null
                : () => _showMediaSourceSheet(
                      context: context,
                      p: p,
                      title: 'upload_category_title'.trParams({'category': _kycDocCategoryLabel(selectedCategory)}),
                      subtitle: 'choose_kyc_camera_gallery'.tr,
                      onSourceSelected: controller.pickAndUploadKycDocument,
                    ),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
              decoration: BoxDecoration(
                color: p.greenPillBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.green, width: 1.2),
              ),
              child: isUploading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: p.green),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'uploading_kyc_doc'.tr,
                          style: TextStyle(color: p.greenText, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, color: p.greenText, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'take_photo_upload_btn'.tr,
                          style: TextStyle(
                            color: p.greenText,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),

          // Attached documents count / header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'attached_kyc_docs_cap'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: docs.isNotEmpty ? p.greenPillBg : p.inputBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: docs.isNotEmpty ? p.green.withValues(alpha: 0.4) : p.inputBorder,
                  ),
                ),
                child: Text(
                  'docs_uploaded_count'.trParams({'count': '${docs.length}'}),
                  style: TextStyle(
                    color: docs.isNotEmpty ? p.greenText : p.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Documents List
          if (docs.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.inputBorder, style: BorderStyle.solid),
              ),
              child: Column(
                children: [
                  Icon(Icons.folder_open_rounded, size: 32, color: p.textMuted),
                  const SizedBox(height: 8),
                  Text(
                    'no_compliance_docs_yet'.tr,
                    style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'select_doc_cat_upload_hint'.tr,
                    style: TextStyle(color: p.textMuted, fontSize: 11),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: docs.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final d = docs[index];
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: p.inputBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.inputBorder),
                  ),
                  child: Row(
                    children: [
                      // Document preview thumbnail
                      _buildDocThumbnail(p, d),
                      const SizedBox(width: 12),

                      // Document info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.category.isNotEmpty ? d.category : d.name,
                              style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: p.greenPillBg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'kyc_document_badge'.tr,
                                    style: TextStyle(color: p.greenText, fontSize: 9, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    d.name,
                                    style: TextStyle(color: p.textMuted, fontSize: 10),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Remove button
                      IconButton(
                        icon: Icon(Icons.delete_outline_rounded, color: p.redText, size: 20),
                        tooltip: 'remove_document_tooltip'.tr,
                        onPressed: () => controller.removeDocument(index),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      );
    });
  }

  Widget _buildDocThumbnail(FleetOpPalette p, FleetDocumentModel doc) {
    final localPath = doc.localPath;
    final path = (localPath != null && localPath.isNotEmpty) ? localPath : doc.url;
    final isImg = path.toLowerCase().endsWith('.png') ||
        path.toLowerCase().endsWith('.jpg') ||
        path.toLowerCase().endsWith('.jpeg') ||
        path.toLowerCase().endsWith('.webp');

    if (isImg) {
      if (localPath != null && localPath.isNotEmpty && File(localPath).existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(localPath),
            width: 44,
            height: 44,
            fit: BoxFit.cover,
          ),
        );
      }
      final resolved = ApiConstants.resolveFileUrl(doc.url);
      if (resolved.startsWith('http')) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            resolved,
            width: 44,
            height: 44,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildDocIconFallback(p, doc.category),
          ),
        );
      }
    }
    return _buildDocIconFallback(p, doc.category);
  }

  Widget _buildDocIconFallback(FleetOpPalette p, String category) {
    IconData icon = Icons.description_outlined;
    Color color = p.greenText;
    final catLower = category.toLowerCase();
    if (catLower.contains('license')) {
      icon = Icons.badge_outlined;
      color = p.lightBlue;
    } else if (catLower.contains('aadhaar') || catLower.contains('identity')) {
      icon = Icons.verified_user_outlined;
      color = p.purpleText;
    } else if (catLower.contains('medical')) {
      icon = Icons.medical_services_outlined;
      color = p.redText;
    }
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }

  void _showMediaSourceSheet({
    required BuildContext context,
    required FleetOpPalette p,
    required String title,
    required String subtitle,
    required ValueChanged<ImageSource> onSourceSelected,
  }) {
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: p.iconMuted, size: 20),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(color: p.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 18),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.camera_alt_rounded, color: p.blueText, size: 20),
              ),
              title: Text('capture_with_camera'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text('take_photo_camera_desc'.tr, style: TextStyle(color: p.textMuted, fontSize: 11)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: p.cardBg,
              onTap: () {
                Get.back();
                onSourceSelected(ImageSource.camera);
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: p.greenPillBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.photo_library_rounded, color: p.greenText, size: 20),
              ),
              title: Text('choose_from_gallery'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text('pick_saved_doc_gallery'.tr, style: TextStyle(color: p.textMuted, fontSize: 11)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: p.cardBg,
              onTap: () {
                Get.back();
                onSourceSelected(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  String _genderLabel(String val) {
    switch (val) {
      case 'Male':
        return 'gender_male'.tr;
      case 'Female':
        return 'gender_female'.tr;
      case 'Other':
        return 'gender_other'.tr;
      default:
        return val;
    }
  }

  String _licenseTypeLabel(String val) {
    switch (val) {
      case 'Commercial Heavy (HMV)':
        return 'license_hmv'.tr;
      case 'Light Motor Vehicle (LMV)':
        return 'license_lmv'.tr;
      case 'Commercial Driver License (CDL)':
        return 'license_cdl'.tr;
      default:
        return val;
    }
  }

  String _relationLabel(String val) {
    switch (val) {
      case 'Spouse':
        return 'relation_spouse'.tr;
      case 'Parent':
        return 'relation_parent'.tr;
      case 'Sibling':
        return 'relation_sibling'.tr;
      case 'Son/Daughter':
        return 'relation_child'.tr;
      case 'Friend':
        return 'relation_friend'.tr;
      case 'Relative':
        return 'relation_relative'.tr;
      case 'Other':
        return 'relation_other'.tr;
      default:
        return val;
    }
  }

  String _statusLabel(String val) {
    switch (val) {
      case 'available':
        return 'available'.tr;
      case 'on_duty':
        return 'on_duty'.tr;
      case 'off_duty':
        return 'off_duty'.tr;
      case 'pending_approval':
        return 'pending_approval'.tr;
      default:
        return val;
    }
  }

  String _shiftPresetLabel(String val) {
    switch (val) {
      case 'Morning Shift':
        return 'shift_morning'.tr;
      case 'Evening Shift':
        return 'shift_evening'.tr;
      case 'Night Feeder':
        return 'shift_night_feeder'.tr;
      case 'Split Roster':
        return 'shift_split_roster'.tr;
      case 'Custom Shift':
        return 'shift_custom'.tr;
      default:
        return val;
    }
  }

  String _kycDocCategoryLabel(String val) {
    switch (val) {
      case 'Driving License (Front)':
        return 'kyc_dl_front'.tr;
      case 'Driving License (Back)':
        return 'kyc_dl_back'.tr;
      case 'Aadhaar Card (Front)':
        return 'kyc_aadhaar_front'.tr;
      case 'Aadhaar Card (Back)':
        return 'kyc_aadhaar_back'.tr;
      case 'Medical Fitness Certificate':
        return 'kyc_medical_fitness'.tr;
      case 'Police Verification Certificate':
        return 'kyc_police_verification'.tr;
      case 'Address Proof':
        return 'kyc_address_proof'.tr;
      case 'Other Compliance Certificate':
        return 'kyc_other_compliance'.tr;
      default:
        return val;
    }
  }
}
