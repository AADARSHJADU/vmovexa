import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vmovexa/app/data/services/auth_service.dart';
import 'package:vmovexa/app/data/services/http_client_service.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import 'package:vmovexa/app/modules/roles/finance/finance_profile/profile/controller/finance_profile_controller.dart';
import 'package:vmovexa/app/theme/app_theme.dart';

class FinanceEditProfileController extends GetxController {
  // Form controllers mirroring Admin Panel FinanceOfficerAccountSettingsPage
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final badgeIdController = TextEditingController();

  final companyNameController = TextEditingController();
  final branchController = TextEditingController();
  final addressController = TextEditingController();

  // Avatar state
  final RxString avatarUrl = ''.obs;
  final RxBool isUploadingPhoto = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isLoadingLive = false.obs;

  // Language & Regional preferences
  final RxString selectedLanguage = 'en'.obs;
  final RxString selectedTimezone = 'Asia/Kolkata'.obs;

  final List<Map<String, String>> languages = [
    {'code': 'en', 'name': 'English (Default)', 'labelKey': 'fin_lang_en_default'},
    {'code': 'hi', 'name': 'हिंदी (Hindi)', 'labelKey': 'fin_lang_hi'},
    {'code': 'mr', 'name': 'मराठी (Marathi)', 'labelKey': 'fin_lang_mr'},
    {'code': 'gu', 'name': 'ગુજરાતી (Gujarati)', 'labelKey': 'fin_lang_gu'},
    {'code': 'bn', 'name': 'বাংলা (Bengali)', 'labelKey': 'fin_lang_bn'},
    {'code': 'pa', 'name': 'ਪੰਜਾਬੀ (Punjabi)', 'labelKey': 'fin_lang_pa'},
    {'code': 'kn', 'name': 'ಕನ್ನಡ (Kannada)', 'labelKey': 'fin_lang_kn'},
    {'code': 'te', 'name': 'తెలుగు (Telugu)', 'labelKey': 'fin_lang_te'},
    {'code': 'ta', 'name': 'தமிழ் (Tamil)', 'labelKey': 'fin_lang_ta'},
    {'code': 'ml', 'name': 'മലയാളം (Malayalam)', 'labelKey': 'fin_lang_ml'},
  ];

  final List<Map<String, String>> timezones = [
    {'code': 'Asia/Kolkata', 'name': 'Asia/Kolkata (IST +05:30)', 'labelKey': 'tech_tz_ist_kolkata'},
    {'code': 'UTC', 'name': 'UTC (Universal Time Coordinated)', 'labelKey': 'tech_tz_utc'},
    {'code': 'Asia/Dubai', 'name': 'Asia/Dubai (GST +04:00)', 'labelKey': 'fin_tz_dubai'},
    {'code': 'Asia/Singapore', 'name': 'Asia/Singapore (SGT +08:00)', 'labelKey': 'fin_tz_singapore'},
  ];

  @override
  void onInit() {
    super.onInit();
    loadCurrentUserData();
    fetchLiveProfile();
  }

  void loadCurrentUserData() {
    try {
      if (Get.isRegistered<StorageService>()) {
        final user = StorageService.to.getUser();
        if (user != null) {
          _populateFromUser(user);
        }
      }
    } catch (_) {}
  }

  /// Fetch live user data directly from GET /auth/me matching Admin Panel useAuth
  Future<void> fetchLiveProfile() async {
    try {
      isLoadingLive.value = true;
      if (Get.isRegistered<AuthService>()) {
        final res = await AuthService.to.getMe();
        if (res.success && res.data != null) {
          _populateFromUser(res.data!);
        }
      }
    } catch (_) {
    } finally {
      isLoadingLive.value = false;
    }
  }

  /// Exact 1:1 logic from Admin Panel FinanceOfficerAccountSettingsPage:
  /// - companyName: user.organization?.name || user.company_name || user.companyName || 'VMOVEXA Private Limited'
  /// - branch: user.branch || user.division || 'Corporate Finance & Accounts Wing'
  /// - address: user.organization?.office_address || user.office_address || user.address || '101, Business Hub, Bandra Kurla Complex, Mumbai, Maharashtra - 400051'
  void _populateFromUser(dynamic u) {
    fullNameController.text = u.name ?? '';
    emailController.text = u.email ?? '';
    phoneController.text = u.phone ?? '';
    badgeIdController.text = u.enrollmentNo ?? u.code ?? (u.id != null ? 'FIN-${u.id}' : '');

    // 1. Organization Legal Entity
    final orgName = (u.organization?.name != null && u.organization!.name!.trim().isNotEmpty)
        ? u.organization!.name!.trim()
        : (u.companyName != null && u.companyName!.trim().isNotEmpty)
            ? u.companyName!.trim()
            : (u.organizationName != null && u.organizationName!.trim().isNotEmpty)
                ? u.organizationName!.trim()
                : 'VMOVEXA';
    companyNameController.text = orgName;

    // 2. Assigned Branch / Division
    String b = u.branch ?? '';
    if (b == 'Regional Advertising Desk' || b.trim().toLowerCase() == 'jabalpur') {
      b = '';
    }
    final branchName = b.trim();
    branchController.text = branchName;

    // 3. Official Office Address
    final addr = (u.organization?.officeAddress != null && u.organization!.officeAddress!.trim().isNotEmpty)
        ? u.organization!.officeAddress!.trim()
        : (u.officeAddress != null && u.officeAddress!.trim().isNotEmpty)
            ? u.officeAddress!.trim()
            : '';
    addressController.text = addr;

    avatarUrl.value = u.avatarUrl ?? '';

    if (u.language != null && u.language!.isNotEmpty) {
      selectedLanguage.value = _normalizeLanguageCode(u.language!);
    }
    if (u.timezone != null && u.timezone!.isNotEmpty) {
      selectedTimezone.value = _normalizeTimezoneCode(u.timezone!);
    }
  }

  String _normalizeLanguageCode(String raw) {
    final lower = raw.trim().toLowerCase();
    for (final lang in languages) {
      if (lang['code']?.toLowerCase() == lower) {
        return lang['code']!;
      }
    }
    if (lower.contains('eng')) return 'en';
    if (lower.contains('hin')) return 'hi';
    if (lower.contains('kan')) return 'kn';
    if (lower.contains('mar')) return 'mr';
    if (lower.contains('tam')) return 'ta';
    if (lower.contains('tel')) return 'te';
    if (lower.contains('ben') || lower.contains('bang')) return 'bn';
    if (lower.contains('guj')) return 'gu';

    for (final lang in languages) {
      if ((lang['name'] ?? '').toLowerCase().contains(lower)) {
        return lang['code']!;
      }
    }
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
    if (lower.contains('dubai') || lower.contains('gst')) {
      return 'Asia/Dubai';
    }
    if (lower.contains('singapore') || lower.contains('sgt')) {
      return 'Asia/Singapore';
    }
    return 'Asia/Kolkata';
  }

  /// Select photo source via BottomSheet (Camera / Gallery)
  void openPhotoSourcePicker() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        decoration: const BoxDecoration(
          color: Color(0xFF15151F),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          border: Border(top: BorderSide(color: Color(0x33B042FF), width: 1.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'finance_officer_change_photo'.tr,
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
              'finance_officer_select_source'.tr,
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
                'finance_officer_take_photo'.tr,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'finance_officer_capture_fresh'.tr,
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
                  color: const Color(0x266366F1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.photo_library_rounded, color: Color(0xFF6366F1), size: 22),
              ),
              title: Text(
                'finance_officer_choose_gallery'.tr,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'finance_officer_pick_existing'.tr,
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

  /// Upload chosen image to POST /uploads with purpose 'avatar'
  Future<void> pickAndUploadImage(ImageSource source) async {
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
        'finance_officer_avatar_title'.tr,
        'finance_officer_uploading_photo'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.gradientBlue,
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

          // Sync directly via PATCH /auth/me for instant save
          if (Get.isRegistered<AuthService>()) {
            await AuthService.to.updateMe({
              'avatar_url': rawUrl,
              'avatarUrl': rawUrl,
            });
          }

          // Trigger profile controller refresh
          if (Get.isRegistered<FinanceProfileController>()) {
            Get.find<FinanceProfileController>().fetchProfileData();
          }

          Get.snackbar(
            'finance_officer_avatar_title'.tr,
            'finance_officer_photo_updated'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
          );
        }
      } else {
        Get.snackbar(
          'finance_officer_avatar_title'.tr,
          (res.message != null && res.message!.isNotEmpty) ? res.message! : 'upload_failed_err'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'finance_officer_avatar_title'.tr,
        'upload_failed_err'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isUploadingPhoto.value = false;
    }
  }

  void removePhoto() {
    avatarUrl.value = '';
    Get.snackbar(
      'finance_officer_avatar_title'.tr,
      'finance_officer_photo_removed'.tr,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF6366F1),
      colorText: Colors.white,
    );
  }

  /// Save profile changes via PATCH /auth/me
  Future<void> saveProfile() async {
    final name = fullNameController.text.trim();
    if (name.isEmpty) {
      Get.snackbar(
        'validation_error'.tr,
        'finance_officer_name_required'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
      return;
    }

    final email = emailController.text.trim();
    if (email.isEmpty) {
      Get.snackbar(
        'validation_error'.tr,
        'finance_officer_email_required'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
      return;
    }

    isSaving.value = true;
    try {
      final Map<String, dynamic> payload = {
        'name': name,
        'email': email,
        'phone': phoneController.text.trim(),
        'company_name': companyNameController.text.trim(),
        'companyName': companyNameController.text.trim(),
        'branch': branchController.text.trim(),
        'division': branchController.text.trim(),
        'office_address': addressController.text.trim(),
        'address': addressController.text.trim(),
        'language': selectedLanguage.value,
        'timezone': selectedTimezone.value,
        'timeZone': selectedTimezone.value,
      };

      if (avatarUrl.value.isNotEmpty) {
        payload['avatar_url'] = avatarUrl.value;
        payload['avatarUrl'] = avatarUrl.value;
      } else {
        payload['avatar_url'] = null;
        payload['avatarUrl'] = null;
      }

      if (Get.isRegistered<AuthService>()) {
        final res = await AuthService.to.updateMe(payload);
        if (res.success) {
          // Refresh profile controller
          if (Get.isRegistered<FinanceProfileController>()) {
            Get.find<FinanceProfileController>().fetchProfileData();
          }

          Get.back(result: true);
          Get.snackbar(
            'finance_officer_title'.tr,
            'finance_officer_saved_success'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
          );
        } else {
          Get.snackbar(
            'finance_officer_title'.tr,
            (res.message != null && res.message!.isNotEmpty) ? res.message! : 'finance_officer_save_failed'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
          );
        }
      } else {
        Get.back(result: true);
      }
    } catch (_) {
      Get.snackbar(
        'finance_officer_title'.tr,
        'finance_officer_save_failed'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }

  void onBackPressed() => Get.back();

  @override
  void onClose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    badgeIdController.dispose();
    companyNameController.dispose();
    branchController.dispose();
    addressController.dispose();
    super.onClose();
  }
}
