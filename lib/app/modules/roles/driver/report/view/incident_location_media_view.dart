import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:vmovexa/app/modules/roles/driver/report/controller/report_incident_controller.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';

class IncidentLocationMediaView extends GetView<ReportIncidentController> {
  const IncidentLocationMediaView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  _buildHeader(p),
                  const SizedBox(height: 16),
                  _buildStepper(p),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  _buildStepHeader(p),
                  const SizedBox(height: 14),
                  _buildGooglePlacesSearch(p),
                  const SizedBox(height: 14),
                  _buildInteractiveMap(p),
                  const SizedBox(height: 16),
                  _buildAddressFields(p),
                  const SizedBox(height: 16),
                  _buildLandmarkCard(p),
                  const SizedBox(height: 20),
                  _buildPhotosSection(context, p),
                  const SizedBox(height: 20),
                  _buildVideosSection(context, p),
                ],
              ),
            ),
            _buildFooterButtons(p),
          ],
        ),
      ),
    );
  }

  // ---------------- Header ----------------
  Widget _buildHeader(DriverPalette p) {
    return Row(
      children: [
        GestureDetector(
          onTap: controller.onStep2BackPressed,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.border),
            ),
            child: Icon(Icons.arrow_back, color: p.iconPrimary, size: 18),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'report_incident'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                'driver_incident.hero_desc'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: p.redPillBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.red.withValues(alpha: 0.3)),
          ),
          child: Text(
            '${'driver_incident.step_indicator'.tr} 2 ${'driver_incident.of_4'.tr}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.redText, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  // ---------------- 4-Step Stepper Bar ----------------
  Widget _buildStepper(DriverPalette p) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.border),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: List.generate(controller.stepLabels.length, (index) {
            final stepNumber = index + 1;
            final isActive = stepNumber == controller.currentStep.value;
            final isCompleted = stepNumber < controller.currentStep.value;
            final isLast = stepNumber == controller.stepLabels.length;

            return Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: (isActive || isCompleted) ? AppTheme.primaryGradient : null,
                            color: (isActive || isCompleted) ? null : p.fieldBg,
                            border: Border.all(
                              color: isActive ? Colors.transparent : (isCompleted ? Colors.transparent : p.borderStrong),
                              width: isActive ? 2 : 1,
                            ),
                            boxShadow: isActive
                                ? [
                                    BoxShadow(
                                      color: AppTheme.gradientBlue.withValues(alpha: 0.4),
                                      blurRadius: 8,
                                    ),
                                  ]
                                : null,
                          ),
                          child: isCompleted
                              ? const Icon(Icons.check, color: Colors.white, size: 14)
                              : Text(
                                  '$stepNumber',
                                  style: TextStyle(
                                    color: isActive ? Colors.white : p.textSubtle,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          controller.stepLabels[index],
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isActive ? p.textPrimary : (isCompleted ? p.textSecondary : p.textSubtle),
                            fontSize: 9.5,
                            fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: SizedBox(
                        width: 10,
                        child: Divider(
                          color: isCompleted ? AppTheme.gradientBlue : p.borderStrong,
                          thickness: 1.5,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  // ---------------- Step Title + GPS Auto-Detect Button ----------------
  Widget _buildStepHeader(DriverPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'driver_incident.step_2_title'.tr,
          style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 3),
        Text(
          'driver_incident.step_2_sub'.tr,
          style: TextStyle(color: p.textMuted, fontSize: 11),
        ),
        const SizedBox(height: 10),
        Obx(
          () => GestureDetector(
            onTap: controller.isDetectingGps.value ? null : controller.onAutoDetectGps,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: p.bluePillBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.blue.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  controller.isDetectingGps.value
                      ? SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: p.blueSoftText),
                        )
                      : Icon(Icons.my_location_rounded, color: p.blueSoftText, size: 15),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      controller.isDetectingGps.value ? 'driver_incident.detecting_gps'.tr : 'driver_incident.auto_detect_gps'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.blueSoftText, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- Google Places Search Field + Dropdown ----------------
  Widget _buildGooglePlacesSearch(DriverPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'driver_incident.search_places_label'.tr,
          style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.border),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            children: [
              TextField(
                controller: controller.searchPlacesCtrl,
                onChanged: controller.onSearchPlacesChanged,
                style: TextStyle(color: p.textPrimary, fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'driver_incident.search_places_hint'.tr,
                  hintStyle: TextStyle(color: p.textSubtle, fontSize: 11),
                  prefixIcon: Icon(Icons.search_rounded, color: p.textMuted, size: 18),
                  suffixIcon: Obx(
                    () => controller.isSearchingPlaces.value
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.gradientBlue),
                            ),
                          )
                        : (controller.searchPlacesCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.clear, color: p.textMuted, size: 16),
                                onPressed: () {
                                  controller.searchPlacesCtrl.clear();
                                  controller.placesPredictions.clear();
                                  controller.showPlacesDropdown.value = false;
                                },
                              )
                            : const SizedBox.shrink()),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
              Obx(() {
                if (!controller.showPlacesDropdown.value || controller.placesPredictions.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Container(
                  constraints: const BoxConstraints(maxHeight: 180),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    border: Border(top: BorderSide(color: p.border)),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: controller.placesPredictions.length,
                    separatorBuilder: (context, index) => Divider(color: p.divider, height: 1),
                    itemBuilder: (context, idx) {
                      final place = controller.placesPredictions[idx];
                      return ListTile(
                        dense: true,
                        visualDensity: VisualDensity.compact,
                        leading: Icon(Icons.location_on_outlined, color: p.redText, size: 18),
                        title: Text(
                          place.name,
                          style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          place.formattedAddress,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textMuted, fontSize: 10),
                        ),
                        onTap: () => controller.onSelectPlace(place),
                      );
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- Interactive Map (FlutterMap with Pin) ----------------
  Widget _buildInteractiveMap(DriverPalette p) {
    return Container(
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Obx(
            () => FlutterMap(
              mapController: controller.mapController,
              options: MapOptions(
                initialCenter: LatLng(controller.currentLat.value, controller.currentLng.value),
                initialZoom: controller.hasLocationPin.value ? 15.0 : 6.0,
                onTap: (tapPosition, point) => controller.onMapTapped(point),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.vmovexa.app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(controller.currentLat.value, controller.currentLng.value),
                      width: 44,
                      height: 44,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDC2626),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 16),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: p.cardBg.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: p.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.touch_app_rounded, color: p.blueSoftText, size: 12),
                  const SizedBox(width: 4),
                  Text(
                    'tap_map_set_spot'.tr,
                    style: TextStyle(color: p.textSecondary, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          Obx(() {
            if (!controller.isReverseGeocoding.value) return const SizedBox.shrink();
            return Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: p.cardBg.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 1.5, color: p.blueSoftText)),
                    const SizedBox(width: 6),
                    Text('resolving_address'.tr, style: TextStyle(color: p.textSecondary, fontSize: 10)),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ---------------- Address Fields ----------------
  Widget _buildAddressFields(DriverPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionLabel(p, 'driver_incident.address_label'.tr, required: true),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TextField(
            controller: controller.addressCtrl,
            style: TextStyle(color: p.textPrimary, fontSize: 12),
            decoration: InputDecoration(
              hintText: 'driver_incident.address_placeholder'.tr,
              hintStyle: TextStyle(color: p.textSubtle, fontSize: 11),
              border: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _buildSmallTextField(p, 'driver_incident.city'.tr, controller.cityCtrl),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: _buildSmallTextField(p, 'driver_incident.state'.tr, controller.stateCtrl),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: _buildSmallTextField(p, 'driver_incident.pincode'.tr, controller.pincodeCtrl),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSmallTextField(DriverPalette p, String label, TextEditingController ctrl) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textSubtle, fontSize: 9, fontWeight: FontWeight.bold),
          ),
          TextField(
            controller: ctrl,
            style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w600),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 4),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Landmark & Highway Marker Card ----------------
  Widget _buildLandmarkCard(DriverPalette p) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'driver_incident.landmark_marker'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller.landmarkCtrl,
            style: TextStyle(color: p.textPrimary, fontSize: 12),
            decoration: InputDecoration(
              hintText: 'driver_incident.landmark_ph'.tr,
              hintStyle: TextStyle(color: p.textSubtle, fontSize: 11),
              filled: true,
              fillColor: p.fieldBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'driver_incident.landmark_hint'.tr,
            style: TextStyle(color: p.textSubtle, fontSize: 10),
          ),
        ],
      ),
    );
  }

  // ---------------- Photos Section ----------------
  Widget _buildPhotosSection(BuildContext context, DriverPalette p) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${'driver_incident.photos_attached'.tr} (${controller.photoPaths.length}/${ReportIncidentController.maxPhotos})',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            'driver_incident.multiple_images_allowed'.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textSubtle, fontSize: 10.5),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.photoPaths.length + (controller.photoPaths.length < ReportIncidentController.maxPhotos ? 1 : 0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.1,
            ),
            itemBuilder: (ctx, index) {
              if (index < controller.photoPaths.length) {
                final path = controller.photoPaths[index];
                return Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.border),
                        image: DecorationImage(
                          image: FileImage(File(path)),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => controller.onRemovePhoto(index),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 12),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'photo_index'.trParams({'index': '${index + 1}'}),
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                );
              }

              // Add photo card
              return GestureDetector(
                onTap: () => controller.onUploadPhoto(context),
                child: Container(
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.borderStrong, style: BorderStyle.solid),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
                        child: const Icon(Icons.add_a_photo_outlined, color: Colors.white, size: 22),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'driver_incident.add_photos'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 10.5, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------------- Videos Section ----------------
  Widget _buildVideosSection(BuildContext context, DriverPalette p) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${'driver_incident.videos_attached'.tr} (${controller.videoPaths.length}/${ReportIncidentController.maxVideos})',
            style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
          Text(
            'driver_incident.video_clips_hint'.tr,
            style: TextStyle(color: p.textSubtle, fontSize: 10.5),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.videoPaths.length + (controller.videoPaths.length < ReportIncidentController.maxVideos ? 1 : 0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.1,
            ),
            itemBuilder: (ctx, index) {
              if (index < controller.videoPaths.length) {
                return Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.border),
                      ),
                      child: const Center(
                        child: Icon(Icons.play_circle_fill_rounded, color: Color(0xFFE11D48), size: 28),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => controller.onRemoveVideo(index),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 12),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'video_index'.trParams({'index': '${index + 1}'}),
                          style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                );
              }

              // Add video card
              return GestureDetector(
                onTap: () => controller.onUploadVideo(context),
                child: Container(
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.borderStrong),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.video_call_outlined, color: Color(0xFFE11D48), size: 24),
                      const SizedBox(height: 4),
                      Text(
                        'driver_incident.add_video'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 10.5, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(DriverPalette p, String text, {required bool required}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w700),
        children: required ? [TextSpan(text: ' *', style: TextStyle(color: p.redText))] : const [],
      ),
    );
  }

  // ---------------- Footer Buttons ----------------

  Widget _buildFooterButtons(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(
          top: BorderSide(
            color: p.divider,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: controller.onStep2BackPressed,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: p.border,
                  ),
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'driver_incident.back_btn'.tr,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: controller.onStep2NextPressed,
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.gradientBlue.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'driver_incident.next_medical'.tr,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
