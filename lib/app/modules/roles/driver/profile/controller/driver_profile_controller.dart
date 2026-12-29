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
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/widgets/app_logout_dialog.dart';

import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';

class DriverProfileController extends GetxController {
  DriverService get _driverService => DriverService.to;

  // ==========================================================
  // Identity & Details (mirrors DriverProfilePage.jsx)
  // ==========================================================
  final Rxn<DriverProfileData> profileData = Rxn<DriverProfileData>();
  final RxString fullName = 'Driver'.obs;
  final RxString roleLabel = 'Commercial Driver'.obs;
  final RxString companyName = 'VMOVEXA Transit'.obs;
  final RxString driverId = '—'.obs;
  final RxString accountStatus = 'ACTIVE DRIVER'.obs;
  final RxString phone = '—'.obs;
  final RxString email = '—'.obs;
  final RxString emergencyPhone = '—'.obs;
  final RxString bloodGroup = '—'.obs;
  final RxString depotName = '—'.obs;
  final RxString activeShift = '—'.obs;
  final RxString licenseNumber = '—'.obs;
  final RxString licenseType = '—'.obs;
  final RxString licenseExpiry = '—'.obs;
  final RxString assignedVehicleText = 'Unassigned'.obs;
  final RxString dutyStatus = 'off_duty'.obs;
  final RxString avatarUrl = ''.obs;
  final RxBool isUploadingAvatar = false.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    isLoading.value = true;
    try {
      await _loadProfileData();
    } catch (e) {
      debugPrint('DriverProfileController fetch error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadProfileData() async {
    UserModel? liveUser =
        Get.isRegistered<StorageService>() ? StorageService.to.getUser() : null;
    if (liveUser != null) {
      _applyProfileData(user: liveUser);
    }

    DriverProfileData? liveProfile;
    DriverActiveRouteData? liveActiveRoute;

    await Future.wait([
      _driverService.getProfile().then((res) {
        if (res.success && res.data != null) {
          liveProfile = res.data;
        }
      }).catchError((_) {}),
      if (Get.isRegistered<AuthService>())
        AuthService.to.getMe().then((res) {
          if (res.success && res.data != null) {
            liveUser = res.data;
          }
        }).catchError((_) {}),
      _driverService.getActiveRoute().then((res) {
        if (res.success && res.data != null) {
          liveActiveRoute = res.data;
        }
      }).catchError((_) {}),
    ]);

    _applyProfileData(
      user: liveUser,
      profile: liveProfile,
      activeRoute: liveActiveRoute,
    );
  }

  void _applyProfileData({
    UserModel? user,
    DriverProfileData? profile,
    DriverActiveRouteData? activeRoute,
  }) {
    if (profile != null) {
      profileData.value = profile;
    }
    final driverMap = user?.driver;

    final resolvedAvatar = _firstNonEmpty([
      user?.avatarUrl,
      driverMap?['avatar']?.toString(),
      driverMap?['avatar_url']?.toString(),
      profile?.avatarUrl,
    ]);
    if (resolvedAvatar != null) {
      avatarUrl.value = resolvedAvatar;
      if (Get.isRegistered<DriverHomeController>()) {
        Get.find<DriverHomeController>().avatarUrl.value = resolvedAvatar;
      }
    }

    fullName.value = _firstNonEmpty([
          user?.name,
          profile?.name,
        ]) ??
        fullName.value;

    companyName.value = _firstNonEmpty([
          profile?.organization?.name,
          user?.organization?.name,
          user?.organizationName,
          user?.companyName,
        ]) ??
        companyName.value;

    driverId.value = _firstNonEmpty([
          profile?.badgeId,
          driverMap?['badge_id']?.toString(),
          driverMap?['code']?.toString(),
          driverMap?['emp_id']?.toString(),
          user?.enrollmentNo,
          user?.code,
          profile?.id != null ? 'DRV-${profile!.id}' : null,
          driverMap?['id'] != null ? 'DRV-${driverMap!['id']}' : null,
        ]) ??
        '—';

    email.value = _firstNonEmpty([
          user?.email,
          profile?.email,
        ]) ??
        '—';

    phone.value = _firstNonEmpty([
          user?.phone,
          profile?.phone,
        ]) ??
        '—';

    emergencyPhone.value = _firstNonEmpty([
          driverMap?['emergency_contact']?.toString(),
          driverMap?['emergency_phone']?.toString(),
          driverMap?['emergencyPhone']?.toString(),
          profile?.emergencyContactPhone,
        ]) ??
        '—';

    bloodGroup.value = _firstNonEmpty([
          driverMap?['blood_group']?.toString(),
          driverMap?['bloodGroup']?.toString(),
          profile?.bloodGroup,
        ]) ??
        '—';

    depotName.value = _firstNonEmpty([
          profile?.depotName,
          driverMap?['depot'] is Map
              ? driverMap!['depot']['name']?.toString()
              : null,
          activeRoute?.depot?.name,
          driverMap?['depot'] is String ? driverMap!['depot']?.toString() : null,
          driverMap?['home_depot']?.toString(),
          driverMap?['homeDepot']?.toString(),
          user?.depotName,
        ]) ??
        '—';

    assignedVehicleText.value = _firstNonEmpty([
          profile?.assignedVehicle?.busNumber,
          driverMap?['assignedBus'] is Map
              ? driverMap!['assignedBus']['bus_number']?.toString()
              : null,
          activeRoute?.assignedBus?.busNumber,
          activeRoute?.busNumber,
          profile?.assignedVehicle?.registrationNumber,
          driverMap?['assignedBus'] is Map
              ? driverMap!['assignedBus']['registration_number']?.toString()
              : null,
          profile?.assignedBusNumber,
          driverMap?['assigned_bus_number']?.toString(),
          driverMap?['assignedBusNumber']?.toString(),
          driverMap?['assigned_bus_no']?.toString(),
          driverMap?['assigned_bus_id'] != null
              ? 'drv_bus_numbered'.trParams({'id': '${driverMap!['assigned_bus_id']}'})
              : null,
        ]) ??
        'Unassigned';

    dutyStatus.value = _firstNonEmpty([
          profile?.dutyStatus,
          driverMap?['duty_status']?.toString(),
          driverMap?['dutyStatus']?.toString(),
        ]) ??
        dutyStatus.value;

    final rawShift = _firstNonEmpty([
      driverMap?['shift']?.toString(),
      driverMap?['active_shift']?.toString(),
      driverMap?['activeShift']?.toString(),
      driverMap?['shift_type']?.toString(),
      driverMap?['shiftType']?.toString(),
    ]);
    activeShift.value = rawShift ?? _getDutyStatusLabel(dutyStatus.value);

    licenseNumber.value = _firstNonEmpty([
          driverMap?['dl_number']?.toString(),
          driverMap?['license_number']?.toString(),
          driverMap?['licenseNumber']?.toString(),
          profile?.licenseNumber,
        ]) ??
        '—';

    licenseType.value = _firstNonEmpty([
          driverMap?['license_type']?.toString(),
          driverMap?['licenseType']?.toString(),
          profile?.licenseType,
        ]) ??
        '—';

    if (licenseType.value != '—') {
      roleLabel.value = licenseType.value;
    }

    final rawExpiry = _firstNonEmpty([
      driverMap?['license_expiry']?.toString(),
      driverMap?['licenseExpiry']?.toString(),
      profile?.licenseExpiry,
    ]);
    licenseExpiry.value = rawExpiry != null ? _formatDate(rawExpiry) : '—';

    final rawStatus = _firstNonEmpty([
      profile?.status,
      driverMap?['status']?.toString(),
      user?.status,
    ]);
    accountStatus.value = rawStatus != null
        ? rawStatus.replaceAll('_', ' ').toUpperCase()
        : 'ACTIVE DRIVER';
  }

  String? _firstNonEmpty(List<String?> candidates) {
    for (final c in candidates) {
      if (c != null && c.trim().isNotEmpty && c.trim() != 'null') {
        return c.trim();
      }
    }
    return null;
  }

  String _formatDate(String raw) {
    final trimmed = raw.trim();
    if (trimmed.length >= 10 && RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(trimmed)) {
      return trimmed.substring(0, 10);
    }
    return trimmed;
  }

  String get licenseTypeAndExpiry {
    final type = licenseType.value;
    final exp = licenseExpiry.value;
    if (type != '—' && exp != '—') return '$type — $exp';
    if (type != '—') return type;
    if (exp != '—') return exp;
    return '—';
  }

  Future<void> onRefresh() async {
    await fetchProfile();
  }

  // ==========================================================
  // Actions
  // ==========================================================
  Future<void> onOpenSettings() async {
    final result = await Get.toNamed(Routes.DRIVER_EDIT_PROFILE);
    if (result == true) {
      await fetchProfile();
    }
  }

  void onViewCompanyDetails() {
    final p = DriverPalette.current;
    Get.snackbar(
      companyName.value,
      'organization_prefix'.trParams({'name': companyName.value}),
      backgroundColor: p.cardBg,
      colorText: p.textPrimary,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void onChangeAvatar() {
    final p = DriverPalette.current;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: p.isDark ? 0.54 : 0.14),
              blurRadius: 20,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'change_profile_photo'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'choose_photo_camera_gallery'.tr,
              style: TextStyle(color: p.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 18),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              title: Text(
                'take_photo'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'open_camera_capture'.tr,
                style: TextStyle(color: p.textSubtle, fontSize: 11),
              ),
              onTap: () {
                Get.back();
                _pickAndUploadAvatar(ImageSource.camera);
              },
            ),
            Divider(color: p.border),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: p.blue.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.photo_library_outlined,
                  color: p.blueText,
                  size: 22,
                ),
              ),
              title: Text(
                'choose_from_gallery'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'select_photo_device'.tr,
                style: TextStyle(color: p.textSubtle, fontSize: 11),
              ),
              onTap: () {
                Get.back();
                _pickAndUploadAvatar(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> _pickAndUploadAvatar(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;

      isUploadingAvatar.value = true;
      Get.snackbar(
        'uploading_avatar'.tr,
        'uploading_profile_photo'.tr,
        backgroundColor: const Color(0xFF6366F1),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );

      final res = await HttpClientService.to.uploadFile(
        filePath: picked.path,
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
            await AuthService.to.updateMe({
              'avatar_url': rawUrl,
              'avatarUrl': rawUrl,
            });
          }

          if (Get.isRegistered<StorageService>()) {
            final currentUser = StorageService.to.getUser();
            if (currentUser != null) {
              await StorageService.to.saveUser(
                currentUser.copyWith(avatarUrl: rawUrl),
              );
            }
          }

          if (Get.isRegistered<DriverHomeController>()) {
            Get.find<DriverHomeController>().avatarUrl.value = rawUrl;
          }

          Get.snackbar(
            'success'.tr,
            'profile_photo_updated'.tr,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
            icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
          );
        }
      } else {
        Get.snackbar(
          'submission_failed'.tr,
          res.message ?? 'could_not_upload_photo'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('Error uploading avatar: $e');
      Get.snackbar(
        'common.error'.tr,
        'error_uploading_photo_generic'.tr,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isUploadingAvatar.value = false;
    }
  }

  void onSecurityTap() {
    Get.toNamed(Routes.CHANGE_PASSWORD);
  }

  void onNotificationPreferencesTap() {
    Get.toNamed(Routes.NOTIFICATION_SETTINGS);
  }

  void onHelpSupportTap() {
    Get.toNamed(Routes.DRIVER_HELP_SUPPORT);
  }

  void onAboutTap() {
    final p = DriverPalette.current;
    Get.defaultDialog(
      title: 'about_vmovexa'.tr,
      titleStyle: TextStyle(
        color: p.textPrimary,
        fontWeight: FontWeight.bold,
      ),
      backgroundColor: p.dialogBg,
      content: Column(
        children: [
          Image.asset(
            p.isDark
                ? 'assets/app_logo/vmovexa_one_transparent.png'
                : 'assets/app_logo/vmovexa_one_black.png',
            width: p.isDark ? 170 : 130,
            height: p.isDark ? 65 : 42,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 12),
          Text(
            'about_vmovexa_dialog_desc'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(color: p.textMuted, fontSize: 12),
          ),
        ],
      ),
      confirm: ElevatedButton(
        onPressed: () => Get.back(),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6366F1),
        ),
        child: Text('close'.tr, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  /// Shows logout confirmation dialog before logging out.
  void confirmLogout() => showAppLogoutConfirmDialog(logout);

  Future<void> logout() => performAppLogout();

  String _getDutyStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'on_duty':
        return 'on_duty'.tr;
      case 'off_duty':
        return 'off_duty'.tr;
      case 'on_break':
        return 'on_break'.tr;
      default:
        return status.replaceAll('_', ' ').toUpperCase();
    }
  }
}
