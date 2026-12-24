import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vmovexa/app/data/models/driver_models.dart';
import 'package:vmovexa/app/data/models/user_model.dart';
import 'package:vmovexa/app/data/services/auth_service.dart';
import 'package:vmovexa/app/data/services/driver_service.dart';
import 'package:vmovexa/app/data/services/http_client_service.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import 'package:vmovexa/app/modules/roles/driver/home/controller/driver_home_controller.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/controller/driver_profile_controller.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/translations/models/language_model.dart';
import 'package:vmovexa/app/translations/services/localization_service.dart';

class DriverEditProfileController extends GetxController {
  // Personal Information (mirrors DriverAccountSettingsPage.jsx)
  final nameController = TextEditingController();
  final driverIdController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final emergencyPhoneController = TextEditingController();
  final licenseNumberController = TextEditingController();

  // Depot & Vehicle Assignment (Read-Only, mirrors DriverAccountSettingsPage.jsx)
  final depotController = TextEditingController();
  final assignedBusController = TextEditingController();

  // Preferences
  final RxString selectedLanguage = 'en'.obs;
  final RxString selectedTimezone = 'Asia/Kolkata'.obs;

  // Avatar & loading states
  final RxString avatarUrl = ''.obs;
  final RxBool isUploadingPhoto = false.obs;
  final RxBool isRemovingPhoto = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isLoadingLive = false.obs;

  final List<Map<String, String>> timezones = const [
    {'code': 'Asia/Kolkata', 'name': 'Asia/Kolkata (IST +05:30)'},
    {'code': 'UTC', 'name': 'UTC (Coordinated Universal Time)'},
    {'code': 'America/New_York', 'name': 'America/New_York (EST -05:00)'},
    {'code': 'Europe/London', 'name': 'Europe/London (GMT +00:00)'},
  ];

  @override
  void onInit() {
    super.onInit();
    _loadInitialData();
    fetchLiveProfile();
  }

  void _loadInitialData() {
    final user = Get.isRegistered<StorageService>() ? StorageService.to.getUser() : null;
    DriverProfileData? cachedProfile;
    if (Get.isRegistered<DriverProfileController>()) {
      final pCtrl = Get.find<DriverProfileController>();
      if (pCtrl.profileData.value != null) {
        cachedProfile = pCtrl.profileData.value;
      }
    }
    _populateFields(user: user, profile: cachedProfile);
  }

  /// Syncs live user, driver profile, and active route matching DriverAccountSettingsPage.jsx.
  Future<void> fetchLiveProfile() async {
    try {
      isLoadingLive.value = true;
      UserModel? liveUser = Get.isRegistered<StorageService>() ? StorageService.to.getUser() : null;
      DriverProfileData? liveProfile;
      DriverActiveRouteData? liveActiveRoute;

      await Future.wait([
        if (Get.isRegistered<AuthService>())
          AuthService.to.getMe().then((res) {
            if (res.success && res.data != null) liveUser = res.data;
          }).catchError((_) {}),
        if (Get.isRegistered<DriverService>())
          DriverService.to.getProfile().then((res) {
            if (res.success && res.data != null) liveProfile = res.data;
          }).catchError((_) {}),
        if (Get.isRegistered<DriverService>())
          DriverService.to.getActiveRoute().then((res) {
            if (res.success && res.data != null) liveActiveRoute = res.data;
          }).catchError((_) {}),
      ]);

      _populateFields(
        user: liveUser,
        profile: liveProfile,
        activeRoute: liveActiveRoute,
      );
    } finally {
      isLoadingLive.value = false;
    }
  }

  void _populateFields({
    UserModel? user,
    DriverProfileData? profile,
    DriverActiveRouteData? activeRoute,
  }) {
    final driverMap = user?.driver;

    final depotName = _firstNonEmpty([
      profile?.depotName,
      driverMap?['depot'] is Map ? driverMap!['depot']['name']?.toString() : null,
      activeRoute?.depot?.name,
      driverMap?['depot'] is String ? driverMap!['depot']?.toString() : null,
      driverMap?['home_depot']?.toString(),
      driverMap?['homeDepot']?.toString(),
      user?.depotName,
    ]) ?? '—';

    final busNo = _firstNonEmpty([
      profile?.assignedVehicle?.busNumber,
      driverMap?['assignedBus'] is Map ? driverMap!['assignedBus']['bus_number']?.toString() : null,
      activeRoute?.assignedBus?.busNumber,
      activeRoute?.busNumber,
      profile?.assignedVehicle?.registrationNumber,
      driverMap?['assignedBus'] is Map ? driverMap!['assignedBus']['registration_number']?.toString() : null,
      profile?.assignedBusNumber,
      driverMap?['assigned_bus_number']?.toString(),
      driverMap?['assignedBusNumber']?.toString(),
      driverMap?['assigned_bus_no']?.toString(),
      driverMap?['assigned_bus_id'] != null
          ? 'drv_bus_numbered'.trParams({'id': '${driverMap!['assigned_bus_id']}'})
          : null,
    ]) ?? 'unassigned'.tr;

    final driverBadge = _firstNonEmpty([
      profile?.badgeId,
      driverMap?['badge_id']?.toString(),
      driverMap?['code']?.toString(),
      driverMap?['emp_id']?.toString(),
      user?.enrollmentNo,
      user?.code,
      profile?.id != null ? 'DRV-${profile!.id}' : null,
      driverMap?['id'] != null ? 'DRV-${driverMap!['id']}' : null,
    ]) ?? '—';

    nameController.text = _firstNonEmpty([user?.name, profile?.name]) ?? '';
    driverIdController.text = driverBadge;
    emailController.text = _firstNonEmpty([user?.email, profile?.email]) ?? '';
    phoneController.text = _firstNonEmpty([user?.phone, profile?.phone]) ?? '';
    emergencyPhoneController.text = _firstNonEmpty([
      driverMap?['emergency_contact']?.toString(),
      driverMap?['emergencyPhone']?.toString(),
      profile?.emergencyContactPhone,
    ]) ?? '';
    licenseNumberController.text = _firstNonEmpty([
      driverMap?['dl_number']?.toString(),
      driverMap?['licenseNumber']?.toString(),
      profile?.licenseNumber,
    ]) ?? '—';
    depotController.text = depotName;
    assignedBusController.text = busNo;

    final rawAvatar = _firstNonEmpty([
      user?.avatarUrl,
      driverMap?['avatar']?.toString(),
      profile?.avatarUrl,
    ]) ?? '';
    avatarUrl.value = rawAvatar;

    final rawLang = user?.language;
    if (rawLang != null && rawLang.trim().isNotEmpty) {
      selectedLanguage.value = _normalizeLanguageCode(rawLang);
    } else if (Get.isRegistered<LocalizationService>()) {
      selectedLanguage.value = _normalizeLanguageCode(
        LocalizationService.to.currentLanguage.value.languageCode,
      );
    }

    if (user?.timezone != null && user!.timezone!.trim().isNotEmpty) {
      selectedTimezone.value = _normalizeTimezoneCode(user.timezone!);
    }
  }

  String? _firstNonEmpty(List<String?> candidates) {
    for (final c in candidates) {
      if (c != null && c.trim().isNotEmpty && c.trim() != 'null') {
        return c.trim();
      }
    }
    return null;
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

  String _sanitizeAvatarPath(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return '';
    final idx = trimmed.indexOf('/uploads/');
    return idx != -1 ? trimmed.substring(idx) : trimmed;
  }

  void changePhoto() {
    if (isUploadingPhoto.value || isRemovingPhoto.value) return;
    final p = DriverPalette.current;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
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
                  style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: p.textSecondary, size: 20),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'select_photo_source'.tr,
              style: TextStyle(color: p.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 18),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: p.purple.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.camera_alt_rounded, color: p.purpleText, size: 22),
              ),
              title: Text('take_photo_camera'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text('capture_photo_instantly'.tr, style: TextStyle(color: p.textMuted, fontSize: 11)),
              trailing: Icon(Icons.chevron_right_rounded, color: p.iconMuted, size: 20),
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
                  color: p.green.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.photo_library_rounded, color: p.greenText, size: 22),
              ),
              title: Text('choose_from_gallery'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text('pick_image_device_photos'.tr, style: TextStyle(color: p.textMuted, fontSize: 11)),
              trailing: Icon(Icons.chevron_right_rounded, color: p.iconMuted, size: 20),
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
        'uploading_profile_photo'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF6366F1),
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
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
          );
        }
      } else {
        avatarUrl.value = previousAvatar;
        Get.snackbar(
          'upload_failed'.tr,
          res.message ?? 'could_not_upload_photo'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      avatarUrl.value = previousAvatar;
      Get.snackbar(
        'upload_error'.tr,
        '${'could_not_upload_photo'.tr}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isUploadingPhoto.value = false;
    }
  }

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
            backgroundColor: const Color(0xFFEF4444),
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
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
      );
    } catch (e) {
      avatarUrl.value = previousAvatar;
      Get.snackbar(
        'error'.tr,
        '${'tech_photo_remove_failed'.tr}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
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
        await StorageService.to.saveUser(
          UserModel(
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
            driver: cached.driver,
            fleetId: cached.fleetId,
            fleetName: cached.fleetName,
            depotId: cached.depotId,
            depotName: cached.depotName,
          ),
        );
      }
    }

    if (Get.isRegistered<DriverProfileController>()) {
      Get.find<DriverProfileController>().avatarUrl.value = rawAvatar;
    }
    if (Get.isRegistered<DriverHomeController>()) {
      Get.find<DriverHomeController>().avatarUrl.value = rawAvatar;
    }
  }

  /// Saves Driver Account Settings via PATCH /auth/me (1:1 parity with DriverAccountSettingsPage.jsx).
  Future<void> saveProfile() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final emergencyPhone = emergencyPhoneController.text.trim();
    final langCode = _normalizeLanguageCode(selectedLanguage.value);
    final tzCode = _normalizeTimezoneCode(selectedTimezone.value);

    if (name.isEmpty) {
      Get.snackbar(
        'validation_error'.tr,
        'full_name_required'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
      return;
    }

    if (email.isEmpty || !GetUtils.isEmail(email)) {
      Get.snackbar(
        'validation_error'.tr,
        'valid_email_required'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
      return;
    }

    if (phone.isEmpty) {
      Get.snackbar(
        'validation_error'.tr,
        'driver_mobile_required'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
      return;
    }

    isSaving.value = true;
    try {
      final sanitizedAvatar = _sanitizeAvatarPath(avatarUrl.value);
      final Map<String, dynamic> payload = {
        'name': name,
        'email': email,
        'phone': phone,
        'emergencyPhone': emergencyPhone,
        'avatar_url': sanitizedAvatar.isNotEmpty ? sanitizedAvatar : null,
        'avatarUrl': sanitizedAvatar.isNotEmpty ? sanitizedAvatar : null,
        'language': langCode,
        'timezone': tzCode,
      };

      if (Get.isRegistered<AuthService>()) {
        final res = await AuthService.to.updateMe(payload);
        if (!res.success) {
          Get.snackbar(
            'error'.tr,
            res.message ?? 'tech_profile_update_failed'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
          );
          return;
        }

        // Refresh /auth/me like Web fetchMe()
        UserModel? latestUser = res.data;
        try {
          final meRes = await AuthService.to.getMe();
          if (meRes.success && meRes.data != null) {
            latestUser = meRes.data;
          }
        } catch (_) {}

        if (Get.isRegistered<StorageService>()) {
          final baseUser = latestUser ?? StorageService.to.getUser();
          if (baseUser != null) {
            final updatedDriver = baseUser.driver != null
                ? {
                    ...baseUser.driver!,
                    'emergency_contact': emergencyPhone,
                    'emergencyPhone': emergencyPhone,
                  }
                : null;
            await StorageService.to.saveUser(
              baseUser.copyWith(
                name: name,
                email: email,
                phone: phone,
                avatarUrl: sanitizedAvatar.isNotEmpty ? sanitizedAvatar : null,
                language: langCode,
                timezone: tzCode,
                driver: updatedDriver,
              ),
            );
          }
        }
      }

      if (Get.isRegistered<DriverProfileController>()) {
        final pCtrl = Get.find<DriverProfileController>();
        pCtrl.fullName.value = name;
        pCtrl.email.value = email;
        pCtrl.phone.value = phone;
        pCtrl.emergencyPhone.value = emergencyPhone.isNotEmpty ? emergencyPhone : '—';
        pCtrl.avatarUrl.value = sanitizedAvatar;
        await pCtrl.fetchProfile();
      }

      if (Get.isRegistered<DriverHomeController>()) {
        final hCtrl = Get.find<DriverHomeController>();
        hCtrl.driverName.value = name;
        hCtrl.avatarUrl.value = sanitizedAvatar;
      }

      await _applyLanguageLocale(langCode);

      Get.back(result: true);
      Get.snackbar(
        'profile_updated'.tr,
        'driver_settings_updated_msg'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        '${'tech_profile_update_failed'.tr}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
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

  void onBackPressed() => Get.back();

  @override
  void onClose() {
    nameController.dispose();
    driverIdController.dispose();
    emailController.dispose();
    phoneController.dispose();
    emergencyPhoneController.dispose();
    licenseNumberController.dispose();
    depotController.dispose();
    assignedBusController.dispose();
    super.onClose();
  }
}
