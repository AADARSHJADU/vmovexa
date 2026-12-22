// lib/app/modules/roles/government/emergency_details/controllers/gov_edit_emergency_controller.dart
import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/models/fleet_models.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/data/services/government_service.dart';
import 'package:vmovexa/app/data/services/http_client_service.dart';

class GovEditEmergencyController extends GetxController {
  final GovernmentService _govService = GovernmentService.to;
  final FleetService _fleetService = FleetService.to;
  final ImagePicker _mediaPicker = ImagePicker();

  EmergencyBroadcastModel? broadcast;

  final alertHeadlineController = TextEditingController();
  final emergencyNumberController = TextEditingController();

  final RxString selectedSeverity = 'Critical'.obs;
  final RxBool targetAllScreens = true.obs;
  final RxBool sendPushNotification = true.obs;
  final RxString autoExpireAlert = '6 Hours'.obs;

  final RxList<EmergencyMediaItem> mediaItems = <EmergencyMediaItem>[].obs;
  final RxInt selectedPreviewIndex = 0.obs;
  final RxString activeCreativeTab = 'All'.obs;
  final mediaUrlInputController = TextEditingController();

  // Geofence Targeting
  final RxList<GovGeofenceModel> emergencyGeofences = <GovGeofenceModel>[].obs;
  final RxInt activeEmergencyGeofenceIndex = 0.obs;
  final locationSearchController = TextEditingController();
  final RxList<GooglePlaceItemModel> locationPredictions = <GooglePlaceItemModel>[].obs;
  final RxBool isSearchingLocation = false.obs;
  final RxBool isCoordinatesExpanded = false.obs;
  final latitudeInputController = TextEditingController();
  final longitudeInputController = TextEditingController();
  final radiusInputController = TextEditingController();
  Timer? _locationSearchDebounce;

  final RxBool isSubmitting = false.obs;

  GovGeofenceModel? get activeEmergencyGeofence {
    if (emergencyGeofences.isEmpty) return null;
    final idx = activeEmergencyGeofenceIndex.value.clamp(0, emergencyGeofences.length - 1);
    return emergencyGeofences[idx];
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is EmergencyBroadcastModel) {
      broadcast = args;
      _populateData(args);
    }
  }

  void _populateData(EmergencyBroadcastModel b) {
    alertHeadlineController.text = b.displayHeadline;
    emergencyNumberController.text = b.emergencyNumber ?? '';

    final sev = b.severity?.trim();
    if (sev != null && sev.isNotEmpty) {
      final formatted = sev[0].toUpperCase() + sev.substring(1).toLowerCase();
      if (['Critical', 'High', 'Medium', 'Low'].contains(formatted)) {
        selectedSeverity.value = formatted;
      }
    }

    targetAllScreens.value = b.targetScope == 'all';
    sendPushNotification.value = b.pushNotification;
    final dur = b.displayDuration;
    autoExpireAlert.value = const ['2 Hours', '6 Hours', '12 Hours', '24 Hours'].contains(dur) ? dur : '6 Hours';

    if (b.geofences != null && b.geofences!.isNotEmpty) {
      emergencyGeofences.assignAll(b.geofences!);
      activeEmergencyGeofenceIndex.value = 0;
      syncActiveEmergencyGeofenceInputs();
    } else {
      radiusInputController.text = '2.0';
    }

    // Media
    final existingMedia = b.allMediaItems;
    for (int i = 0; i < existingMedia.length; i++) {
      final m = existingMedia[i];
      final url = m['mediaUrl']?.toString() ?? '';
      final type = (m['mediaType']?.toString() ?? 'image').toLowerCase();
      mediaItems.add(EmergencyMediaItem(
        id: 'existing_$i',
        name: m['name']?.toString() ?? 'creative_asset_num'.trParams({'num': '${i + 1}'}),
        type: type == 'video' ? 'Video' : (type == 'pdf' ? 'PDF' : 'Image'),
        url: url,
        previewUrl: url,
        size: 'ready_label'.tr,
        resolution: '1920x1080',
        durationSec: int.tryParse(m['displayDurationSec']?.toString() ?? '15') ?? 15,
        displayDurationSec: int.tryParse(m['displayDurationSec']?.toString() ?? '15') ?? 15,
      ));
    }
    if (mediaItems.isNotEmpty) {
      selectedPreviewIndex.value = 0;
    }
  }

  void syncActiveEmergencyGeofenceInputs() {
    final cur = activeEmergencyGeofence;
    if (cur != null) {
      latitudeInputController.text = cur.latitude != null ? cur.latitude.toString() : '';
      longitudeInputController.text = cur.longitude != null ? cur.longitude.toString() : '';
      radiusInputController.text = cur.radiusKm.toStringAsFixed(1);
    } else {
      latitudeInputController.clear();
      longitudeInputController.clear();
      radiusInputController.text = '2.0';
    }
  }

  void setActiveEmergencyGeofence(int index) {
    if (index >= 0 && index < emergencyGeofences.length) {
      activeEmergencyGeofenceIndex.value = index;
      syncActiveEmergencyGeofenceInputs();
      final cur = emergencyGeofences[index];
      if (cur.label.isNotEmpty && !cur.label.startsWith('Zone ')) {
        locationSearchController.text = cur.label;
      } else {
        locationSearchController.clear();
      }
      locationPredictions.clear();
    }
  }

  void addEmergencyGeofence({
    String label = '',
    String address = '',
    double latitude = 22.7196,
    double longitude = 75.8577,
    int radiusM = 2000,
  }) {
    final newFence = GovGeofenceModel(
      label: label.isNotEmpty ? label : 'geofence_selected_location'.tr,
      address: address,
      latitude: latitude,
      longitude: longitude,
      radiusM: radiusM,
    );
    emergencyGeofences.add(newFence);
    activeEmergencyGeofenceIndex.value = emergencyGeofences.length - 1;
    syncActiveEmergencyGeofenceInputs();
    locationSearchController.clear();
    locationPredictions.clear();
  }

  void updateActiveEmergencyGeofence(GovGeofenceModel updated) {
    if (emergencyGeofences.isEmpty) {
      addEmergencyGeofence(
        label: updated.label,
        address: updated.address,
        latitude: updated.latitude ?? 22.7196,
        longitude: updated.longitude ?? 75.8577,
        radiusM: updated.radiusM,
      );
      return;
    }
    final idx = activeEmergencyGeofenceIndex.value.clamp(0, emergencyGeofences.length - 1);
    emergencyGeofences[idx] = updated;
    syncActiveEmergencyGeofenceInputs();
  }

  void updateEmergencyRadius(double radiusKm) {
    final cur = activeEmergencyGeofence;
    final rM = (radiusKm * 1000).round().clamp(100, 50000);
    radiusInputController.text = radiusKm.toStringAsFixed(1);
    if (cur != null) {
      updateActiveEmergencyGeofence(cur.copyWith(radiusM: rM));
    }
  }

  void updateEmergencyCoordinates(double lat, double lng) {
    final cur = activeEmergencyGeofence;
    if (cur != null) {
      updateActiveEmergencyGeofence(cur.copyWith(latitude: lat, longitude: lng));
    } else {
      addEmergencyGeofence(latitude: lat, longitude: lng);
    }
  }

  void removeEmergencyGeofence(int index) {
    if (index >= 0 && index < emergencyGeofences.length) {
      emergencyGeofences.removeAt(index);
      if (emergencyGeofences.isEmpty) {
        activeEmergencyGeofenceIndex.value = 0;
        syncActiveEmergencyGeofenceInputs();
      } else {
        activeEmergencyGeofenceIndex.value = (index - 1).clamp(0, emergencyGeofences.length - 1);
        syncActiveEmergencyGeofenceInputs();
      }
    }
  }

  void onEmergencyLocationSearchChanged(String val) {
    _locationSearchDebounce?.cancel();
    final query = val.trim();
    if (query.length < 3) {
      locationPredictions.clear();
      isSearchingLocation.value = false;
      return;
    }

    _locationSearchDebounce = Timer(const Duration(milliseconds: 350), () async {
      isSearchingLocation.value = true;
      try {
        final res = await _fleetService.searchGooglePlaces(query);
        if (res.success && res.data != null) {
          locationPredictions.assignAll(res.data!);
        } else {
          locationPredictions.clear();
        }
      } catch (e) {
        locationPredictions.clear();
      } finally {
        isSearchingLocation.value = false;
      }
    });
  }

  void selectEmergencyLocation(GooglePlaceItemModel place) {
    final lat = place.latitude ?? 22.7196;
    final lng = place.longitude ?? 75.8577;
    final label = place.name.isNotEmpty
        ? place.name
        : (place.formattedAddress.isNotEmpty ? place.formattedAddress : 'geofence_selected_location'.tr);
    final address = place.formattedAddress;

    final rKm = double.tryParse(radiusInputController.text.trim()) ?? 2.0;
    final rM = (rKm * 1000).round().clamp(100, 50000);

    updateActiveEmergencyGeofence(GovGeofenceModel(
      label: label,
      address: address,
      latitude: lat,
      longitude: lng,
      radiusM: rM,
    ));

    locationSearchController.text = label;
    locationPredictions.clear();
  }

  Future<void> pickCreativeMedia(String format) async {
    try {
      if (format == 'Video') {
        final XFile? file = await _mediaPicker.pickVideo(source: ImageSource.gallery);
        if (file != null) {
          if (!HttpClientService.isSupportedVideoPath(file.path)) {
            Get.snackbar(
              'common.error'.tr,
              'unsupported_video_format'.tr,
              backgroundColor: const Color(0xFFEF4444),
              colorText: Colors.white,
            );
            return;
          }
          final int length = await file.length();
          final sizeMb = (length / (1024 * 1024)).toStringAsFixed(1);
          mediaItems.add(EmergencyMediaItem(
            id: 'emg_${DateTime.now().millisecondsSinceEpoch}',
            name: file.name,
            type: 'Video',
            localPath: file.path,
            previewUrl: file.path,
            size: '$sizeMb ${'unit_mb'.tr}',
            resolution: '1920x1080',
            durationSec: 15,
            displayDurationSec: 15,
          ));
          selectedPreviewIndex.value = mediaItems.length - 1;
        }
      } else if (format == 'PDF') {
        final List<PlatformFile> files = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf'],
        );
        if (files.isNotEmpty) {
          final picked = files.first;
          final path = picked.path;
          if (path == null || path.isEmpty) return;
          final int fileBytes = await File(path).length();
          final sizeMb = (fileBytes / (1024 * 1024)).toStringAsFixed(1);
          mediaItems.add(EmergencyMediaItem(
            id: 'emg_${DateTime.now().millisecondsSinceEpoch}',
            name: picked.name,
            type: 'PDF',
            localPath: path,
            previewUrl: path,
            size: '$sizeMb ${'unit_mb'.tr}',
            resolution: '1920x1080',
            durationSec: 15,
            displayDurationSec: 15,
          ));
          selectedPreviewIndex.value = mediaItems.length - 1;
        }
      } else if (format == 'All') {
        final List<PlatformFile> files = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: [
            'jpg',
            'jpeg',
            'png',
            'webp',
            'gif',
            'mp4',
            'webm',
            'mov',
            'avi',
            'mkv',
            'pdf',
          ],
        );
        if (files.isNotEmpty) {
          for (final picked in files) {
            final path = picked.path;
            if (path == null || path.isEmpty) continue;
            final ext = HttpClientService.extractExtension(path.isNotEmpty ? path : picked.name);
            final String resolvedType;
            if (ext == 'pdf') {
              resolvedType = 'PDF';
            } else if (HttpClientService.allowedVideoExtensions.contains(ext)) {
              resolvedType = 'Video';
            } else {
              resolvedType = 'Image';
            }
            final int fileBytes = await File(path).length();
            final sizeMb = (fileBytes / (1024 * 1024)).toStringAsFixed(1);
            mediaItems.add(EmergencyMediaItem(
              id: 'emg_${DateTime.now().millisecondsSinceEpoch}_${mediaItems.length}',
              name: picked.name,
              type: resolvedType,
              localPath: path,
              previewUrl: path,
              size: '$sizeMb ${'unit_mb'.tr}',
              resolution: '1920x1080',
              durationSec: 15,
              displayDurationSec: 15,
            ));
          }
          if (mediaItems.isNotEmpty) {
            selectedPreviewIndex.value = mediaItems.length - 1;
          }
        }
      } else {
        final XFile? file = await _mediaPicker.pickImage(source: ImageSource.gallery);
        if (file != null) {
          final int length = await file.length();
          final sizeMb = (length / (1024 * 1024)).toStringAsFixed(1);
          mediaItems.add(EmergencyMediaItem(
            id: 'emg_${DateTime.now().millisecondsSinceEpoch}',
            name: file.name,
            type: 'Image',
            localPath: file.path,
            previewUrl: file.path,
            size: '$sizeMb ${'unit_mb'.tr}',
            resolution: '1920x1080',
            durationSec: 15,
            displayDurationSec: 15,
          ));
          selectedPreviewIndex.value = mediaItems.length - 1;
        }
      }
    } catch (e) {
      Get.snackbar('error'.tr, e.toString(),
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  void addWebMediaUrl() {
    final raw = mediaUrlInputController.text.trim();
    if (raw.isEmpty) return;
    if (!raw.startsWith('http://') && !raw.startsWith('https://')) {
      Get.snackbar('error'.tr, 'gov_emergency.invalid_url'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return;
    }

    String type = 'Image';
    final lower = raw.toLowerCase();
    if (lower.endsWith('.mp4') || lower.endsWith('.webm') || lower.endsWith('.mov')) {
      type = 'Video';
    } else if (lower.endsWith('.pdf')) {
      type = 'PDF';
    }

    mediaItems.add(EmergencyMediaItem(
      id: 'emg_${DateTime.now().millisecondsSinceEpoch}',
      name: raw.split('/').last.split('?').first.isNotEmpty ? raw.split('/').last.split('?').first : 'gov_emergency.fallback_online_media'.tr,
      type: type,
      url: raw,
      previewUrl: raw,
      size: 'gov_emergency.web_stream'.tr,
      resolution: 'gov_emergency.adaptive_resolution'.tr,
      durationSec: 15,
      displayDurationSec: 15,
    ));
    mediaUrlInputController.clear();
    selectedPreviewIndex.value = mediaItems.length - 1;
  }

  void removeMediaItem(int index) {
    if (index >= 0 && index < mediaItems.length) {
      mediaItems.removeAt(index);
      if (selectedPreviewIndex.value >= mediaItems.length) {
        selectedPreviewIndex.value = mediaItems.isEmpty ? 0 : mediaItems.length - 1;
      }
    }
  }

  void updateMediaDuration(int index, int sec) {
    if (index >= 0 && index < mediaItems.length) {
      final item = mediaItems[index];
      item.displayDurationSec = sec;
      item.durationSec = sec;
      mediaItems.refresh();
    }
  }

  Future<void> submitUpdatedBroadcast() async {
    if (broadcast == null || broadcast!.id == null) return;

    final headline = alertHeadlineController.text.trim();
    if (headline.isEmpty) {
      Get.snackbar('required_field'.tr, 'gov_emergency.err_headline_required'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white);
      return;
    }

    if (mediaItems.isEmpty) {
      Get.snackbar('required_field'.tr, 'gov_emergency.err_visual_required'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white);
      return;
    }

    if (!targetAllScreens.value && emergencyGeofences.isEmpty) {
      Get.snackbar('required_field'.tr, 'gov_emergency.err_geofence_required'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white);
      return;
    }

    isSubmitting.value = true;
    try {
      final uploadedMediaList = <Map<String, dynamic>>[];
      for (final item in mediaItems) {
        String uploadedUrl = item.url ?? '';
        final isHttp = uploadedUrl.startsWith('http://') || uploadedUrl.startsWith('https://');
        if (!isHttp && item.localPath != null && item.localPath!.isNotEmpty) {
          try {
            final isVideo = item.type.toLowerCase() == 'video';
            final upRes = isVideo
                ? await _govService.uploadVideoFile(item.localPath!, purpose: 'emergency')
                : await _govService.uploadCampaignMedia(item.localPath!, purpose: 'emergency');
            if (upRes.success && upRes.data != null) {
              final raw = upRes.data!['url']?.toString() ??
                  upRes.data!['file_url']?.toString() ??
                  upRes.data!['path']?.toString() ??
                  '';
              uploadedUrl = ApiConstants.resolveFileUrl(raw);
              item.url = uploadedUrl;
            } else {
              isSubmitting.value = false;
              Get.snackbar(
                'upload_error_title'.tr,
                upRes.message ?? 'file_upload_failed'.tr,
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: const Color(0xFFEF4444),
                colorText: Colors.white,
              );
              return;
            }
          } catch (e) {
            isSubmitting.value = false;
            Get.snackbar(
              'upload_error_title'.tr,
              e.toString(),
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: const Color(0xFFEF4444),
              colorText: Colors.white,
            );
            return;
          }
        } else if (uploadedUrl.isNotEmpty) {
          uploadedUrl = ApiConstants.resolveFileUrl(uploadedUrl);
        }

        if (!uploadedUrl.startsWith('http://') && !uploadedUrl.startsWith('https://')) {
          isSubmitting.value = false;
          Get.snackbar(
            'error'.tr,
            'gov_emergency.invalid_url'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
          );
          return;
        }

        String mediaType = item.type.toLowerCase();
        if (mediaType != 'video' && mediaType != 'pdf') {
          mediaType = 'image';
        }

        uploadedMediaList.add({
          'name': item.name,
          'mediaType': mediaType,
          'mediaUrl': uploadedUrl,
          'displayDurationSec': item.displayDurationSec > 0 ? item.displayDurationSec : 15,
        });
      }

      int autoExpireMins = 360;
      if (autoExpireAlert.value.contains('2')) autoExpireMins = 120;
      if (autoExpireAlert.value.contains('12')) autoExpireMins = 720;
      if (autoExpireAlert.value.contains('24')) autoExpireMins = 1440;

      final payload = {
        'title': '$headline: ${'gov_emergency.transit_override_suffix'.tr}',
        'headline': headline,
        'message': headline,
        'bodyText': headline,
        'tickerText': null,
        'severity': selectedSeverity.value.toLowerCase(),
        'targetScope': targetAllScreens.value ? 'all' : 'geofence',
        'targetArea': targetAllScreens.value
            ? 'Entire Transit Network'
            : (emergencyGeofences.isNotEmpty ? emergencyGeofences[0].label : 'Geofence Zone'),
        'emergencyNumber': emergencyNumberController.text.trim().isNotEmpty
            ? emergencyNumberController.text.trim()
            : null,
        'pushNotification': sendPushNotification.value,
        'autoExpireMinutes': autoExpireMins,
        'geofences': targetAllScreens.value ? [] : emergencyGeofences.map((g) => g.toJson()).toList(),
        'media': uploadedMediaList,
        'mediaUrl': uploadedMediaList.isNotEmpty ? uploadedMediaList[0]['mediaUrl'] : null,
        'mediaType': uploadedMediaList.isNotEmpty ? uploadedMediaList[0]['mediaType'] : null,
      };

      final res = await _govService.updateEmergencyBroadcast(broadcast!.id!, payload);
      if (res.success) {
        // Pop Edit Screen BEFORE showing snackbar so Get.back() closes the route, not the snackbar overlay.
        Get.back(result: true, closeOverlays: true);
        Get.snackbar(
          'common.success'.tr,
          'gov_emergency.broadcast_updated'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_to_update'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    _locationSearchDebounce?.cancel();
    alertHeadlineController.dispose();
    emergencyNumberController.dispose();
    locationSearchController.dispose();
    latitudeInputController.dispose();
    longitudeInputController.dispose();
    radiusInputController.dispose();
    mediaUrlInputController.dispose();
    super.onClose();
  }
}
