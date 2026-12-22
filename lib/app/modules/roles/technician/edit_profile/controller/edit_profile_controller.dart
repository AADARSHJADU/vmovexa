import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/models/user_model.dart';
import 'package:vmovexa/app/data/services/auth_service.dart';
import 'package:vmovexa/app/data/services/http_client_service.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import 'package:vmovexa/app/modules/roles/technician/home/controller/home_controller.dart';
import 'package:vmovexa/app/translations/models/language_model.dart';
import 'package:vmovexa/app/translations/services/localization_service.dart';
import '../../profile/controller/profile_controller.dart';
import '../../profile/model/profile_model.dart';

class EditProfileController extends GetxController {
  late final ProfileController profileController;

  // Section 1: Personal Information (mirrors TechAccountSettingsPage.jsx)
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final badgeIdController = TextEditingController();

  // Section 2: Depot & Station Assignment (mirrors TechAccountSettingsPage.jsx)
  final companyNameController = TextEditingController();
  final branchController = TextEditingController();
  final addressController = TextEditingController();

  // Section 3: Regional Preferences (mirrors TechAccountSettingsPage.jsx)
  final RxString selectedLanguage = 'en'.obs;
  final RxString selectedTimezone = 'Asia/Kolkata'.obs;

  // Avatar and loading states
  final RxString avatarUrl = ''.obs;
  final RxBool isUploadingPhoto = false.obs;
  final RxBool isRemovingPhoto = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isLoadingLive = false.obs;

  final List<Map<String, String>> timezones = const [
    {'code': 'Asia/Kolkata', 'name': 'Asia/Kolkata (IST +05:30)', 'labelKey': 'tech_tz_ist_kolkata'},
    {'code': 'UTC', 'name': 'UTC (Coordinated Universal Time)', 'labelKey': 'tech_tz_utc'},
    {'code': 'America/New_York', 'name': 'America/New_York (EST -05:00)', 'labelKey': 'tech_tz_est_ny'},
    {'code': 'Europe/London', 'name': 'Europe/London (GMT +00:00)', 'labelKey': 'tech_tz_gmt_london'},
  ];

  @override
  void onInit() {
    super.onInit();
    profileController = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController());
    loadCurrentProfile();
    fetchLiveProfile();
  }

  void loadCurrentProfile() {
    if (Get.isRegistered<StorageService>()) {
      final cached = StorageService.to.getUser();
      if (cached != null) {
        _populateFromUser(cached);
        return;
      }
    }

    final currentProfile = profileController.profile.value;
    if (currentProfile != null) {
      nameController.text = currentProfile.name;
      emailController.text = currentProfile.email;
      phoneController.text = currentProfile.phoneNumber;
      badgeIdController.text = currentProfile.techId;
      companyNameController.text = currentProfile.companyName;
      branchController.text = currentProfile.branch;
      addressController.text = currentProfile.address;
      avatarUrl.value = currentProfile.profilePicture ?? '';
      selectedLanguage.value = _normalizeLanguageCode(currentProfile.language);
      selectedTimezone.value = _normalizeTimezoneCode(currentProfile.timeZone);
    }
  }

  /// Syncs live user fields from GET /auth/me (matching Web useAuth user object).
  Future<void> fetchLiveProfile() async {
    try {
      isLoadingLive.value = true;
      if (Get.isRegistered<AuthService>()) {
        final res = await AuthService.to.getMe();
        if (res.success && res.data != null) {
          _populateFromUser(res.data!);
          profileController.profile.value = TechnicianProfile.fromUserModel(res.data!);
        }
      }
    } catch (_) {
    } finally {
      isLoadingLive.value = false;
    }
  }

  void _populateFromUser(UserModel user) {
    final mapped = TechnicianProfile.fromUserModel(user);
    nameController.text = user.name?.trim() ?? '';
    emailController.text = user.email?.trim() ?? '';
    phoneController.text = user.phone?.trim() ?? '';
    badgeIdController.text = mapped.techId;
    companyNameController.text = mapped.companyName;
    branchController.text = mapped.branch;
    addressController.text = mapped.address;
    avatarUrl.value = user.avatarUrl ?? '';

    final rawLang = user.language;
    if (rawLang != null && rawLang.trim().isNotEmpty) {
      selectedLanguage.value = _normalizeLanguageCode(rawLang);
    } else if (Get.isRegistered<LocalizationService>()) {
      selectedLanguage.value = _normalizeLanguageCode(
        LocalizationService.to.currentLanguage.value.languageCode,
      );
    }

    selectedTimezone.value = _normalizeTimezoneCode(mapped.timeZone);
  }

  String _normalizeLanguageCode(String raw) {
    final lower = raw.trim().toLowerCase();
    for (final lang in LanguageModel.supportedLanguages) {
      if (lang.languageCode.toLowerCase() == lower ||
          lang.localeKey.toLowerCase() == lower ||
          lang.name.toLowerCase() == lower ||
          lang.nativeName.toLowerCase() == lower) {
        return lang.languageCode;
      }
    }
    if (lower.contains('hin')) return 'hi';
    if (lower.contains('mar')) return 'mr';
    if (lower.contains('kan')) return 'kn';
    if (lower.contains('tel')) return 'te';
    if (lower.contains('tam')) return 'ta';
    if (lower.contains('mal')) return 'ml';
    if (lower.contains('guj')) return 'gu';
    if (lower.contains('ben') || lower.contains('bang')) return 'bn';
    if (lower.contains('pun')) return 'pa';
    return 'en';
  }

  String _normalizeTimezoneCode(String raw) {
    final trimmed = raw.trim();
    for (final tz in timezones) {
      if (tz['code'] == trimmed) return tz['code']!;
    }
    final lower = trimmed.toLowerCase();
    for (final tz in timezones) {
      if (tz['code']!.toLowerCase() == lower) return tz['code']!;
    }
    if (lower.contains('kolkata') || lower.contains('calcutta') || lower.contains('ist')) {
      return 'Asia/Kolkata';
    }
    if (lower.contains('utc') || lower.contains('gmt')) {
      return 'UTC';
    }
    if (lower.contains('new_york') || lower.contains('est') || lower.contains('edt')) {
      return 'America/New_York';
    }
    if (lower.contains('london')) {
      return 'Europe/London';
    }
    return 'Asia/Kolkata';
  }

  /// Strips resolved host prefix so PATCH /auth/me receives the relative upload path when applicable.
  String _sanitizeAvatarPath(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return '';
    final idx = trimmed.indexOf('/uploads/');
    return idx != -1 ? trimmed.substring(idx) : trimmed;
  }

  /// Change profile avatar with Camera / Gallery selection sheet.
  void changePhoto() {
    if (isUploadingPhoto.value || isRemovingPhoto.value) return;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        decoration: const BoxDecoration(
          color: Color(0xFF15151F),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          border: Border(top: BorderSide(color: Color(0x24B042FF), width: 1.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'upload_profile_photo'.tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 20),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'select_photo_source'.tr,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
            ),
            const SizedBox(height: 18),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0x26B042FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.camera_alt_rounded, color: Color(0xFFB042FF), size: 22),
              ),
              title: Text(
                'take_photo_camera'.tr,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'capture_photo_instantly'.tr,
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
              ),
              trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF64748B), size: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Get.back();
                pickAndUploadImage(ImageSource.camera);
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0x2610B981),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.photo_library_rounded, color: Color(0xFF10B981), size: 22),
              ),
              title: Text(
                'choose_from_gallery'.tr,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'pick_image_device_photos'.tr,
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
              ),
              trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF64748B), size: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Get.back();
                pickAndUploadImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  /// Pick from camera or gallery and upload via multipart POST /uploads (mirrors handleAvatarChange).
  Future<void> pickAndUploadImage(ImageSource source) async {
    final previousAvatar = avatarUrl.value;
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      isUploadingPhoto.value = true;
      Get.snackbar(
        'uploading_photo'.tr,
        'uploading_doc_msg'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFB042FF),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      final res = await HttpClientService.to.uploadFile(
        filePath: pickedFile.path,
        purpose: 'avatar',
      );

      if (res.success && res.data != null) {
        final rawUrl = res.data!['url']?.toString() ??
            res.data!['file_url']?.toString() ??
            res.data!['avatar_url']?.toString() ??
            res.data!['path']?.toString();

        if (rawUrl != null && rawUrl.isNotEmpty) {
          avatarUrl.value = rawUrl;

          if (Get.isRegistered<AuthService>()) {
            await AuthService.to.updateMe({'avatar_url': rawUrl, 'avatarUrl': rawUrl});
          }

          await _syncLocalAvatar(rawUrl);

          Get.snackbar(
            'success'.tr,
            'photo_uploaded_successfully'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF2ECC71).withValues(alpha: 0.9),
            colorText: Colors.white,
          );
        }
      } else {
        avatarUrl.value = previousAvatar;
        Get.snackbar(
          'upload_failed'.tr,
          res.message ?? 'failed_to_upload_photo'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFF4D4D).withValues(alpha: 0.9),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      avatarUrl.value = previousAvatar;
      Get.snackbar(
        'upload_error'.tr,
        '${'upload_error_prefix'.tr} $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFF4D4D).withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    } finally {
      isUploadingPhoto.value = false;
    }
  }

  /// Removes current avatar on backend (mirrors handleRemoveAvatar in TechAccountSettingsPage.jsx).
  Future<void> removePhoto() async {
    if (isUploadingPhoto.value || isRemovingPhoto.value) return;
    final previousAvatar = avatarUrl.value;
    try {
      isRemovingPhoto.value = true;
      avatarUrl.value = '';

      if (Get.isRegistered<AuthService>()) {
        final res = await AuthService.to.updateMe({'avatar_url': null, 'avatarUrl': null});
        if (!res.success) {
          avatarUrl.value = previousAvatar;
          Get.snackbar(
            'error'.tr,
            res.message ?? 'tech_photo_remove_failed'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFFF4D4D).withValues(alpha: 0.9),
            colorText: Colors.white,
          );
          return;
        }
      }

      await _syncLocalAvatar('');

      Get.snackbar(
        'success'.tr,
        'tech_photo_removed'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF2ECC71).withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    } catch (e) {
      avatarUrl.value = previousAvatar;
      Get.snackbar(
        'error'.tr,
        '${'tech_photo_remove_failed'.tr}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFF4D4D).withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    } finally {
      isRemovingPhoto.value = false;
    }
  }

  Future<void> _syncLocalAvatar(String rawAvatar) async {
    if (Get.isRegistered<StorageService>()) {
      final cached = StorageService.to.getUser();
      if (cached != null) {
        final updated = UserModel(
          id: cached.id,
          code: cached.code,
          enrollmentNo: cached.enrollmentNo,
          name: cached.name,
          email: cached.email,
          phone: cached.phone,
          avatarUrl: rawAvatar.isEmpty ? null : rawAvatar,
          role: cached.role,
          roleId: cached.roleId,
          organizationId: cached.organizationId,
          organizationName: cached.organizationName,
          status: cached.status,
          organization: cached.organization,
          permissions: cached.permissions,
          branch: cached.branch,
          officeAddress: cached.officeAddress,
          language: cached.language,
          timezone: cached.timezone,
          companyName: cached.companyName,
          advertiser: cached.advertiser,
          fleetId: cached.fleetId,
          fleetName: cached.fleetName,
          depotId: cached.depotId,
          depotName: cached.depotName,
        );
        await StorageService.to.saveUser(updated);
      }
    }

    if (profileController.profile.value != null) {
      profileController.profile.value = rawAvatar.isEmpty
          ? profileController.profile.value!.copyWith(clearProfilePicture: true)
          : profileController.profile.value!.copyWith(profilePicture: rawAvatar);
    }

    if (Get.isRegistered<HomeController>()) {
      final homeCtrl = Get.find<HomeController>();
      homeCtrl.avatarUrl.value = rawAvatar.isEmpty ? '' : ApiConstants.resolveFileUrl(rawAvatar);
    }
  }

  /// Saves all technician account settings via PATCH /auth/me (1:1 parity with TechAccountSettingsPage.jsx).
  Future<void> saveProfile() async {
    final fullName = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final companyName = companyNameController.text.trim();
    final branch = branchController.text.trim();
    final address = addressController.text.trim();
    final langCode = _normalizeLanguageCode(selectedLanguage.value);
    final tzCode = _normalizeTimezoneCode(selectedTimezone.value);

    if (fullName.isEmpty) {
      Get.snackbar(
        'validation_error'.tr,
        'full_name_required'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFF4D4D).withValues(alpha: 0.9),
        colorText: Colors.white,
      );
      return;
    }

    if (email.isEmpty || !GetUtils.isEmail(email)) {
      Get.snackbar(
        'validation_error'.tr,
        'valid_email_required'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFF4D4D).withValues(alpha: 0.9),
        colorText: Colors.white,
      );
      return;
    }

    isSaving.value = true;
    try {
      final sanitizedAvatar = _sanitizeAvatarPath(avatarUrl.value);
      final Map<String, dynamic> updatePayload = {
        'name': fullName,
        'email': email,
        'phone': phone,
        'avatar_url': sanitizedAvatar.isNotEmpty ? sanitizedAvatar : null,
        'avatarUrl': sanitizedAvatar.isNotEmpty ? sanitizedAvatar : null,
        'companyName': companyName,
        'company_name': companyName,
        'branch': branch,
        'division': branch,
        'address': address,
        'office_address': address,
        'language': langCode,
        'timeZone': tzCode,
        'timezone': tzCode,
      };

      if (Get.isRegistered<AuthService>()) {
        final res = await AuthService.to.updateMe(updatePayload);
        if (!res.success) {
          Get.snackbar(
            'error'.tr,
            res.message ?? 'tech_profile_update_failed'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFFF4D4D).withValues(alpha: 0.9),
            colorText: Colors.white,
          );
          return;
        }

        final baseUser = res.data ?? (Get.isRegistered<StorageService>() ? StorageService.to.getUser() : null);
        final mergedUser = UserModel(
          id: baseUser?.id,
          code: baseUser?.code,
          enrollmentNo: baseUser?.enrollmentNo,
          name: fullName,
          email: email,
          phone: phone,
          avatarUrl: sanitizedAvatar.isNotEmpty ? sanitizedAvatar : null,
          role: baseUser?.role,
          roleId: baseUser?.roleId,
          organizationId: baseUser?.organizationId,
          organizationName: companyName.isNotEmpty ? companyName : baseUser?.organizationName,
          status: baseUser?.status,
          organization: baseUser?.organization != null
              ? OrganizationModel(
                  id: baseUser!.organization!.id,
                  name: baseUser.organization!.name,
                  status: baseUser.organization!.status,
                  plan: baseUser.organization!.plan,
                  officeAddress: address.isNotEmpty ? address : baseUser.organization!.officeAddress,
                )
              : null,
          permissions: baseUser?.permissions ?? const [],
          branch: branch,
          officeAddress: address,
          language: langCode,
          timezone: tzCode,
          companyName: companyName,
          advertiser: baseUser?.advertiser,
          fleetId: baseUser?.fleetId,
          fleetName: baseUser?.fleetName,
          depotId: baseUser?.depotId,
          depotName: companyName.isNotEmpty ? companyName : baseUser?.depotName,
        );

        if (Get.isRegistered<StorageService>()) {
          await StorageService.to.saveUser(mergedUser);
        }

        profileController.profile.value = TechnicianProfile.fromUserModel(mergedUser);
      }

      if (Get.isRegistered<HomeController>()) {
        final homeCtrl = Get.find<HomeController>();
        homeCtrl.technicianName.value = fullName;
        homeCtrl.technicianEmail.value = email;
        if (companyName.isNotEmpty) {
          homeCtrl.depotName.value = companyName;
        }
        homeCtrl.avatarUrl.value =
            avatarUrl.value.isNotEmpty ? ApiConstants.resolveFileUrl(avatarUrl.value) : '';
      }

      await _applyLanguageLocale(langCode);

      Get.back(result: true);
      Get.snackbar(
        'profile_updated'.tr,
        'profile_updated_success_msg'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF2ECC71).withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        '${'tech_profile_update_failed'.tr}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFF4D4D).withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> _applyLanguageLocale(String langCode) async {
    final normalized = _normalizeLanguageCode(langCode);
    final langModel = LanguageModel.supportedLanguages.firstWhere(
      (l) => l.languageCode == normalized,
      orElse: () => LanguageModel.supportedLanguages.first,
    );
    if (Get.isRegistered<LocalizationService>()) {
      await LocalizationService.to.changeLanguage(langModel, syncBackend: false);
    } else {
      await Get.updateLocale(langModel.locale);
      if (Get.isRegistered<StorageService>()) {
        await StorageService.to.saveLanguage(langModel.languageCode, langModel.countryCode);
      }
    }
  }

  void onBackPressed() {
    Get.back();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    badgeIdController.dispose();
    companyNameController.dispose();
    branchController.dispose();
    addressController.dispose();
    super.onClose();
  }
}
