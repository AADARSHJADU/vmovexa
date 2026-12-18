// lib/app/modules/roles/government/emergency_details/views/gov_edit_emergency_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:vmovexa/app/modules/roles/government/dashboard/controllers/government_dashboard_controller.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controllers/gov_edit_emergency_controller.dart';

class GovEditEmergencyView extends GetView<GovEditEmergencyController> {
  const GovEditEmergencyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF131826),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'gov_emergency.edit_broadcast'.tr,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Headline
            _buildFieldLabel('gov_emergency.headline_label'.tr, required: true),
            const SizedBox(height: 6),
            TextField(
              controller: controller.alertHeadlineController,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: _inputDecoration(hint: 'gov_emergency.headline_ph'.tr),
            ),
            const SizedBox(height: 16),

            // 2. Emergency Helpline Number
            _buildFieldLabel('gov_emergency.emergency_number_label'.tr),
            const SizedBox(height: 6),
            TextField(
              controller: controller.emergencyNumberController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: _inputDecoration(
                hint: 'gov_emergency.emergency_number_placeholder'.tr,
                prefixIcon: const Icon(Icons.phone_in_talk_rounded, size: 16, color: Color(0xFFEF4444)),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Severity Level
            _buildFieldLabel('gov_emergency.severity_level'.tr, required: true),
            const SizedBox(height: 8),
            _buildSeveritySelector(),
            const SizedBox(height: 16),

            // 4. Creative Assets
            _buildCreativeSection(),
            const SizedBox(height: 16),

            // 5. Target Broadcast Scope
            _buildTargetScopeSection(),
            const SizedBox(height: 16),

            // 6. Push Notification & Auto Expire
            _buildDispatchOptionsSection(context),
            const SizedBox(height: 24),

            // 7. Save Changes Button
            Obx(() => Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFEF4444).withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: controller.isSubmitting.value ? null : controller.submitUpdatedBroadcast,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: controller.isSubmitting.value
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  'gov_emergency.updating_broadcast'.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          )
                        : Text(
                            'gov_emergency.save_changes'.tr.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                          ),
                  ),
                )),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label, {bool required = false}) {
    return Row(
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        if (required) ...[
          const SizedBox(width: 4),
          const Text('*', style: TextStyle(color: Color(0xFFEF4444), fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ],
    );
  }

  InputDecoration _inputDecoration({required String hint, Widget? prefixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: const Color(0xFF131826),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1E293B)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
    );
  }

  Widget _buildSeveritySelector() {
    const severities = [
      {'label': 'Critical', 'color': Color(0xFFEF4444), 'icon': Icons.flash_on_rounded},
      {'label': 'High', 'color': Color(0xFFF97316), 'icon': Icons.warning_amber_rounded},
      {'label': 'Medium', 'color': Color(0xFFF59E0B), 'icon': Icons.info_outline_rounded},
      {'label': 'Low', 'color': Color(0xFF3B82F6), 'icon': Icons.notifications_none_rounded},
    ];

    return Obx(() {
      final selected = controller.selectedSeverity.value;
      return Row(
        children: severities.map((s) {
          final label = s['label'] as String;
          final color = s['color'] as Color;
          final icon = s['icon'] as IconData;
          final isSelected = selected == label;

          return Expanded(
            child: GestureDetector(
              onTap: () => controller.selectedSeverity.value = label,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? color.withValues(alpha: 0.15) : const Color(0xFF131826),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? color : const Color(0xFF1E293B),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(icon, color: isSelected ? color : const Color(0xFF64748B), size: 18),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          GovernmentDashboardController.localizedSeverity(label),
                          maxLines: 1,
                          style: TextStyle(
                            color: isSelected ? color : const Color(0xFF94A3B8),
                            fontSize: 10.5,
                            fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildCreativeSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131826),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'gov_emergency.creative_assets_count'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Obx(() => Text(
                    'gov_emergency.n_assets'.trParams({'count': '${controller.mediaItems.length}'}),
                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                  )),
            ],
          ),
          const SizedBox(height: 12),

          // Upload action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => controller.pickCreativeMedia('Image'),
                  icon: const Icon(Icons.image_outlined, size: 15),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('gov_emergency.type_image'.tr, maxLines: 1),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    side: const BorderSide(color: Color(0xFF334155)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => controller.pickCreativeMedia('Video'),
                  icon: const Icon(Icons.videocam_outlined, size: 15),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('gov_emergency.type_video'.tr, maxLines: 1),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    side: const BorderSide(color: Color(0xFF334155)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => controller.pickCreativeMedia('PDF'),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 15),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('gov_campaign_pdf'.tr, maxLines: 1),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    side: const BorderSide(color: Color(0xFF334155)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // URL Input
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller.mediaUrlInputController,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  decoration: _inputDecoration(hint: 'gov_emergency.paste_url_ph'.tr),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: controller.addWebMediaUrl,
                icon: const Icon(Icons.add_circle, color: Color(0xFFEF4444), size: 28),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Media List
          Obx(() {
            if (controller.mediaItems.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF1E293B)),
                ),
                child: Center(
                  child: Text(
                    'gov_emergency.err_visual_required'.tr,
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                  ),
                ),
              );
            }

            return Column(
              children: controller.mediaItems.asMap().entries.map((entry) {
                final idx = entry.key;
                final item = entry.value;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF1E293B)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          item.type == 'Video'
                              ? Icons.videocam_outlined
                              : (item.type == 'PDF' ? Icons.picture_as_pdf_outlined : Icons.image_outlined),
                          color: const Color(0xFFEF4444),
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${GovernmentDashboardController.localizedMediaType(item.type)} · ${item.displayDurationSec} ${'gov_emergency.sec'.tr}',
                              style: const TextStyle(color: Color(0xFF64748B), fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => controller.removeMediaItem(idx),
                        icon: const Icon(Icons.close_rounded, size: 16, color: Color(0xFF94A3B8)),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTargetScopeSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131826),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'gov_emergency.target_scope'.tr,
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Scope Toggle (All screens vs Location Based)
          Obx(() {
            final isAll = controller.targetAllScreens.value;
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => controller.targetAllScreens.value = true,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isAll ? const Color(0xFFEF4444).withValues(alpha: 0.15) : const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isAll ? const Color(0xFFEF4444) : const Color(0xFF1E293B),
                            width: isAll ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.hub_rounded, size: 16, color: isAll ? const Color(0xFFEF4444) : const Color(0xFF94A3B8)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'gov_emergency.all_screens_opt'.tr,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isAll ? Colors.white : const Color(0xFF94A3B8),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'gov_emergency.all_screens_desc'.tr,
                              style: const TextStyle(color: Color(0xFF64748B), fontSize: 9.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => controller.targetAllScreens.value = false,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: !isAll ? const Color(0xFFEF4444).withValues(alpha: 0.15) : const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: !isAll ? const Color(0xFFEF4444) : const Color(0xFF1E293B),
                            width: !isAll ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.radar_rounded, size: 16, color: !isAll ? const Color(0xFFEF4444) : const Color(0xFF94A3B8)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'gov_emergency.location_based'.tr,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: !isAll ? Colors.white : const Color(0xFF94A3B8),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'gov_emergency.location_based_desc'.tr,
                              style: const TextStyle(color: Color(0xFF64748B), fontSize: 9.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          // Location picker section if not all screens
          Obx(() {
            if (controller.targetAllScreens.value) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 14),
                // Search Location Field
                TextField(
                  controller: controller.locationSearchController,
                  onChanged: controller.onEmergencyLocationSearchChanged,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  decoration: _inputDecoration(
                    hint: 'create_camp_step3_search_location_ph'.tr,
                    prefixIcon: const Icon(Icons.search_rounded, size: 16, color: Color(0xFF64748B)),
                  ),
                ),

                // Live Predictions List
                Obx(() {
                  if (controller.locationPredictions.isEmpty) return const SizedBox.shrink();
                  return Container(
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF1E293B)),
                    ),
                    constraints: const BoxConstraints(maxHeight: 160),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: controller.locationPredictions.length,
                      separatorBuilder: (_, _) => const Divider(color: Color(0xFF1E293B), height: 1),
                      itemBuilder: (ctx, i) {
                        final p = controller.locationPredictions[i];
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFFEF4444)),
                          title: Text(p.name, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          subtitle: Text(p.formattedAddress, style: const TextStyle(color: Color(0xFF64748B), fontSize: 9.5), maxLines: 1),
                          onTap: () => controller.selectEmergencyLocation(p),
                        );
                      },
                    ),
                  );
                }),
                const SizedBox(height: 12),

                // Interactive Map
                _buildMapPreview(),
                const SizedBox(height: 12),

                // Radius slider and "+ Add location"
                _buildRadiusAndAddBar(),
                const SizedBox(height: 12),

                // Selected Geofences List
                _buildGeofencesList(),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMapPreview() {
    return Container(
      height: 170,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Obx(() {
          final cur = controller.activeEmergencyGeofence;
          final lat = cur?.latitude ?? 22.7196;
          final lng = cur?.longitude ?? 75.8577;

          return FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(lat, lng),
              initialZoom: 12.0,
              onTap: (_, pt) => controller.updateEmergencyCoordinates(pt.latitude, pt.longitude),
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.vmovexa.app',
              ),
              CircleLayer(
                circles: controller.emergencyGeofences
                    .where((g) => g.latitude != null && g.longitude != null)
                    .map((g) => CircleMarker(
                          point: LatLng(g.latitude!, g.longitude!),
                          radius: g.radiusM.toDouble(),
                          useRadiusInMeter: true,
                          color: const Color(0xFFEF4444).withValues(alpha: 0.25),
                          borderColor: const Color(0xFFEF4444),
                          borderStrokeWidth: 2,
                        ))
                    .toList(),
              ),
              MarkerLayer(
                markers: controller.emergencyGeofences
                    .where((g) => g.latitude != null && g.longitude != null)
                    .map((g) => Marker(
                          point: LatLng(g.latitude!, g.longitude!),
                          width: 32,
                          height: 32,
                          child: const Icon(Icons.location_pin, color: Color(0xFFEF4444), size: 32),
                        ))
                    .toList(),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildRadiusAndAddBar() {
    return Obx(() {
      final cur = controller.activeEmergencyGeofence;
      final radiusKm = cur?.radiusKm ?? 2.0;

      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'create_camp_step3_radius_label'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${radiusKm.toStringAsFixed(1)} ${'km_short'.tr}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
                SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: const Color(0xFFEF4444),
                    inactiveTrackColor: const Color(0xFF1E293B),
                    thumbColor: const Color(0xFFEF4444),
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                  ),
                  child: Slider(
                    value: radiusKm.clamp(0.1, 50.0),
                    min: 0.1,
                    max: 50.0,
                    onChanged: controller.updateEmergencyRadius,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: ElevatedButton.icon(
                onPressed: () => controller.addEmergencyGeofence(),
                icon: const Icon(Icons.add, size: 14, color: Colors.white),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'create_camp_step3_add_location_btn'.tr,
                    maxLines: 1,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildGeofencesList() {
    return Obx(() {
      if (controller.emergencyGeofences.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              'create_camp_step3_locations_count'.trParams({'count': '0'}),
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
            ),
          ),
        );
      }

      return Column(
        children: controller.emergencyGeofences.asMap().entries.map((entry) {
          final idx = entry.key;
          final g = entry.value;
          final isSelected = controller.activeEmergencyGeofenceIndex.value == idx;

          return GestureDetector(
            onTap: () => controller.setActiveEmergencyGeofence(idx),
            child: Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFEF4444).withValues(alpha: 0.12) : const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? const Color(0xFFEF4444) : const Color(0xFF1E293B),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined, color: Color(0xFFEF4444), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.label, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                        Text(
                            'gov_emergency.lat_lng_radius'.trParams({
                              'lat': g.latitude?.toStringAsFixed(3) ?? '0.0',
                              'lng': g.longitude?.toStringAsFixed(3) ?? '0.0',
                              'km': g.radiusKm.toStringAsFixed(1),
                            }),
                            style: const TextStyle(color: Color(0xFF64748B), fontSize: 9.5)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => controller.removeEmergencyGeofence(idx),
                    icon: const Icon(Icons.close_rounded, size: 16, color: Color(0xFF94A3B8)),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildDispatchOptionsSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131826),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        children: [
          // Push notification toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('gov_emergency.send_push_notification'.tr, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text('gov_emergency.notify_crew'.tr, style: const TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                  ],
                ),
              ),
              Obx(() => Switch(
                    value: controller.sendPushNotification.value,
                    onChanged: (v) => controller.sendPushNotification.value = v,
                    activeThumbColor: const Color(0xFFEF4444),
                  )),
            ],
          ),
          const Divider(color: Color(0xFF1E293B), height: 20),

          // Auto expire duration picker
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('gov_emergency.auto_expire_alert'.tr, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text('gov_emergency.resume_regular'.tr, style: const TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                  ],
                ),
              ),
              Obx(() => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: DropdownButton<String>(
                      value: controller.autoExpireAlert.value,
                      dropdownColor: const Color(0xFF1E293B),
                      underline: const SizedBox.shrink(),
                      isDense: true,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      items: ['2 Hours', '6 Hours', '12 Hours', '24 Hours'].map((dur) {
                        return DropdownMenuItem(
                          value: dur,
                          child: Text(GovernmentDashboardController.localizedDuration(dur)),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) controller.autoExpireAlert.value = v;
                      },
                    ),
                  )),
            ],
          ),
        ],
      ),
    );
  }
}
