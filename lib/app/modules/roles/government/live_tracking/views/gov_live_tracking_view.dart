import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:vmovexa/app/modules/roles/government/utils/gov_palette.dart';
import '../../../../../data/models/government_models.dart';
import '../../../../../theme/app_theme.dart';
import '../controllers/gov_live_tracking_controller.dart';

class GovLiveTrackingView extends GetView<GovLiveTrackingController> {
  const GovLiveTrackingView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.gov;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Obx(() {
          if (controller.isInitialLoading.value) {
            return Center(
              child: CircularProgressIndicator(color: p.blue),
            );
          }

          return RefreshIndicator(
            onRefresh: () => controller.fetchTracking(),
            color: p.blue,
            backgroundColor: p.cardBg,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderBanner(p),
                  const SizedBox(height: 16),
                  _buildTopControlsCard(p),
                  const SizedBox(height: 16),
                  _buildInteractiveMapCard(p),
                  const SizedBox(height: 16),
                  _buildFleetListSection(p),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // ==========================================
  // 1. HEADER BANNER
  // ==========================================
  Widget _buildHeaderBanner(GovPalette p) {
    return Container(
      padding: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: p.cardBorder, width: 1.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => Get.back(),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.cardBorder),
                    boxShadow: p.cardShadows,
                  ),
                  child: Icon(Icons.arrow_back_rounded, color: p.iconPrimary, size: 20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'gov_tracking.breadcrumb'.tr,
                      style: TextStyle(
                        color: p.blueText,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'gov_tracking.title'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Live GPS Count Pill
              Flexible(
                flex: 0,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 150),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: p.greenPillBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.green.withValues(alpha: 0.45)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: p.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '${controller.statWithGps} ${'gov_tracking.on_live_gps_badge'.tr}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.greenText,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: controller.trackingLoading.value ? null : () => controller.fetchTracking(),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.cardBorder),
                    boxShadow: p.cardShadows,
                  ),
                  child: controller.trackingLoading.value
                      ? Padding(
                          padding: const EdgeInsets.all(10),
                          child: CircularProgressIndicator(strokeWidth: 2, color: p.blueText),
                        )
                      : Icon(Icons.refresh_rounded, color: p.iconSecondary, size: 19),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${controller.statTotal} ${'gov_tracking.buses_label'.tr}',
                style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
              Text('·', style: TextStyle(color: p.textMuted)),
              Text(
                '${controller.statBroadcasting} ${'gov_tracking.status_broadcasting'.tr}',
                style: TextStyle(color: p.greenText, fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
              Text('·', style: TextStyle(color: p.textMuted)),
              Text(
                '${controller.statStandby} ${'gov_tracking.status_standby'.tr}',
                style: TextStyle(color: p.amberText, fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
              Text('·', style: TextStyle(color: p.textMuted)),
              Text(
                '${controller.statWithGps} ${'gov_tracking.on_live_gps_badge'.tr}',
                style: TextStyle(color: p.blueText, fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 2. TOP CONTROLS CARD (Vehicle + Route + Pills + Current Location/ETA)
  // ==========================================
  Widget _buildTopControlsCard(GovPalette p) {
    final options = controller.vehicleOptions;
    final filteredOpts = controller.filteredVehicleOptions;
    final activeId = controller.activeVehicleId.value;
    final hasDropdownValue = activeId == null ||
        activeId.isEmpty ||
        filteredOpts.any((v) => v.id == activeId);
    final dropdownVehicleValue = hasDropdownValue ? (activeId ?? '') : '';

    final routes = controller.trackingRoutes;
    final selRoute = controller.selectedRoute.value;
    final validRoute = selRoute == 'all' || routes.any((r) => r.id == selRoute) ? selRoute : 'all';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vehicle Number Label + Show all buses
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.directions_bus_rounded, color: p.blueText, size: 17),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'gov_tracking.vehicle_number'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              if (activeId != null && activeId.isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: InkWell(
                    onTap: () => controller.selectVehicle(null),
                    child: Text(
                      'gov_tracking.show_all_buses'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.blueText,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                        decorationColor: p.blueText,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),

          // Search Vehicle Number Input
          Container(
            height: 42,
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: p.inputBorder),
            ),
            child: TextField(
              controller: controller.vehicleSearchController,
              style: TextStyle(color: p.textPrimary, fontSize: 12.5),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search_rounded, color: p.textMuted, size: 18),
                hintText: 'gov_tracking.search_vehicle_number'.tr,
                hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
                suffixIcon: controller.vehicleSearchQuery.value.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close_rounded, color: p.textMuted, size: 17),
                        onPressed: controller.clearVehicleSearch,
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // All Vehicles Dropdown
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: p.inputBorder),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: dropdownVehicleValue,
                isExpanded: true,
                dropdownColor: p.elevatedBg,
                style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w600),
                icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.textSecondary),
                items: [
                  DropdownMenuItem<String>(
                    value: '',
                    child: Text(
                      '${'gov_tracking.all_vehicles'.tr} (${options.length})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ...filteredOpts.map((v) {
                    final info = v.hasGps ? v.displaySpeed : 'gov_tracking.signal_no_fix'.tr;
                    return DropdownMenuItem<String>(
                      value: v.id,
                      child: Text(
                        '${v.id} — ${v.displayRoute} ($info)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }),
                ],
                onChanged: (val) => controller.selectVehicle(val),
              ),
            ),
          ),

          if (controller.vehicleSearchQuery.value.trim().isNotEmpty && filteredOpts.isEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'gov_tracking.no_vehicle_found'.tr,
              style: TextStyle(color: p.textSecondary, fontSize: 11.5),
            ),
          ],

          const SizedBox(height: 12),

          // Select Transit Route Label + Dropdown
          Row(
            children: [
              Icon(Icons.alt_route_rounded, color: p.textSecondary, size: 17),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'gov_tracking.select_route'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: p.inputBorder),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: validRoute,
                isExpanded: true,
                dropdownColor: p.elevatedBg,
                style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w600),
                icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.textSecondary),
                items: [
                  DropdownMenuItem<String>(
                    value: 'all',
                    child: Text(
                      '${'gov_tracking.all_routes'.tr} (${controller.statTotal} ${'gov_tracking.buses_label'.tr})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ...routes.map((r) {
                    final label = r.code != null && r.code!.isNotEmpty ? '${r.name} (${r.code})' : r.name;
                    return DropdownMenuItem<String>(
                      value: r.id,
                      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                    );
                  }),
                ],
                onChanged: (val) {
                  if (val != null) controller.selectRoute(val);
                },
              ),
            ),
          ),

          // Quick 1-click Vehicle Number Pill Tab Bar
          if (options.isNotEmpty) ...[
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildVehiclePill(
                    p: p,
                    label: '${'gov_tracking.tab_all'.tr} (${options.length})',
                    selected: activeId == null || activeId.isEmpty,
                    showDot: false,
                    hasGps: false,
                    onTap: () => controller.selectVehicle(null),
                  ),
                  const SizedBox(width: 8),
                  ...filteredOpts.map((v) {
                    final isSel = activeId == v.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildVehiclePill(
                        p: p,
                        label: v.id,
                        selected: isSel,
                        showDot: true,
                        hasGps: v.hasGps,
                        monospace: true,
                        onTap: () => controller.selectVehicle(isSel ? null : v.id),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),
          Divider(color: p.cardBorder, height: 1),
          const SizedBox(height: 14),

          // Row 2: Current Location Input + Set Location + Auto Fetch + Pick on Map
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.location_on_outlined, color: p.indigoText, size: 17),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'gov_tracking.current_location_eta'.tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (controller.userLocation.value != null)
                InkWell(
                  onTap: controller.clearUserLocation,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      'gov_tracking.clear'.tr,
                      style: TextStyle(
                        color: p.redText,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          Container(
            height: 44,
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: p.inputBorder),
            ),
            child: TextField(
              controller: controller.locationInputController,
              style: TextStyle(color: p.textPrimary, fontSize: 12.5),
              onChanged: controller.onLocationInputChanged,
              onSubmitted: (_) => controller.handleManualLocationSubmit(),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search_rounded, color: p.textMuted, size: 18),
                hintText: 'gov_tracking.location_placeholder'.tr,
                hintStyle: TextStyle(color: p.textMuted, fontSize: 11.5),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              ),
            ),
          ),

          // Places Autocomplete Suggestions Dropdown
          if (controller.searchingPlaces.value || controller.placeSuggestions.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                color: p.elevatedBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.borderStrong),
              ),
              constraints: const BoxConstraints(maxHeight: 210),
              child: controller.searchingPlaces.value && controller.placeSuggestions.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: p.blueText),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'gov_tracking.loading'.tr,
                            style: TextStyle(color: p.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: controller.placeSuggestions.length,
                      separatorBuilder: (_, _) => Divider(color: p.divider, height: 1),
                      itemBuilder: (ctx, idx) {
                        final place = controller.placeSuggestions[idx];
                        return InkWell(
                          onTap: () => controller.selectPlaceSuggestion(place),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  place.name.isNotEmpty ? place.name : place.formattedAddress,
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (place.formattedAddress.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    place.formattedAddress,
                                    style: TextStyle(color: p.textSecondary, fontSize: 11),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

          const SizedBox(height: 10),

          // 3 Location Action Buttons: Set Location, Auto Fetch, Pick on Map
          Row(
            children: [
              // Set Location (Primary Gradient)
              Expanded(
                child: InkWell(
                  onTap: controller.locatingManual.value ? null : controller.handleManualLocationSubmit,
                  borderRadius: BorderRadius.circular(11),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: controller.locatingManual.value
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(
                            'gov_tracking.set_location'.tr,
                            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Auto Fetch
              Expanded(
                child: InkWell(
                  onTap: controller.locatingAuto.value ? null : controller.handleAutoFetchLocation,
                  borderRadius: BorderRadius.circular(11),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4F46E5),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (controller.locatingAuto.value)
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        else
                          const Icon(Icons.my_location_rounded, color: Colors.white, size: 15),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            controller.locatingAuto.value
                                ? 'gov_tracking.detecting_gps'.tr
                                : 'gov_tracking.auto_fetch_gps'.tr,
                            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Pick on Map
              Expanded(
                child: InkWell(
                  onTap: controller.togglePickOnMap,
                  borderRadius: BorderRadius.circular(11),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: controller.isPickingOnMap.value ? AppTheme.primaryGradient : null,
                      color: controller.isPickingOnMap.value ? null : p.elevatedBg,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: controller.isPickingOnMap.value ? Colors.transparent : p.borderStrong,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.push_pin_rounded,
                          color: controller.isPickingOnMap.value ? Colors.white : p.indigoText,
                          size: 15,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            controller.isPickingOnMap.value
                                ? 'gov_tracking.tap_map_cancel'.tr
                                : 'gov_tracking.pick_on_map'.tr,
                            style: TextStyle(
                              color: controller.isPickingOnMap.value ? Colors.white : p.textPrimary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          if (controller.isPickingOnMap.value) ...[
            const SizedBox(height: 8),
            Text(
              'gov_tracking.tap_map_hint'.tr,
              style: TextStyle(color: p.indigoText, fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
          ],

          // Live ETA & Distance Measurement Strip
          if (controller.userLocation.value != null) ...[
            const SizedBox(height: 12),
            _buildEtaMeasurementStrip(p),
          ],
        ],
      ),
    );
  }

  Widget _buildVehiclePill({
    required GovPalette p,
    required String label,
    required bool selected,
    required bool showDot,
    required bool hasGps,
    bool monospace = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? AppTheme.primaryGradient : null,
          color: selected ? null : p.inputBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? Colors.transparent : p.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showDot) ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: hasGps ? p.greenText : p.textMuted,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : p.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                fontFamily: monospace ? 'monospace' : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEtaMeasurementStrip(GovPalette p) {
    final uLoc = controller.userLocation.value!;
    final bus = controller.activeVehicle;
    final eta = controller.etaInfo.value;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.indigoPillBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.indigo.withValues(alpha: 0.4)),
      ),
      child: bus == null
          ? Row(
              children: [
                Icon(Icons.directions_bus_rounded, color: p.indigoText, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${'gov_tracking.select_bus_for_eta'.tr}: ${uLoc.label}. ${'gov_tracking.choose_vehicle_above'.tr}',
                    style: TextStyle(color: p.textSecondary, fontSize: 11.5, height: 1.35),
                  ),
                ),
              ],
            )
          : (bus.lat == null || bus.lng == null)
              ? Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: p.amberText, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${bus.id} ${'gov_tracking.no_gps_for_eta'.tr}',
                        style: TextStyle(color: p.amberText, fontSize: 11.5, height: 1.35),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(Icons.access_time_rounded, color: p.indigoText, size: 17),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'gov_tracking.estimated_time'.tr.toUpperCase(),
                                      style: TextStyle(
                                        color: p.indigoText,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      controller.etaLoading.value
                                          ? 'gov_tracking.calculating'.tr
                                          : (eta?.formattedDuration ?? '—'),
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(width: 1, height: 28, color: p.indigo.withValues(alpha: 0.4)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'gov_tracking.distance'.tr.toUpperCase(),
                                style: TextStyle(
                                  color: p.indigoText,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                eta != null ? '${eta.distanceKm} ${'km_short'.tr}' : '—',
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${bus.id} (${bus.displaySpeed}) → ${uLoc.label}',
                      style: TextStyle(color: p.textSecondary, fontSize: 11),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (eta != null) ...[
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: p.cardBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: p.indigo.withValues(alpha: 0.45)),
                              ),
                              child: Text(
                                eta.mode == 'google_routes'
                                    ? 'gov_tracking.traffic_eta'.tr
                                    : '${'gov_tracking.estimated_eta'.tr} (${eta.assumedSpeedKmh} ${'kmh_unit'.tr})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.indigoText,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          flex: 0,
                          child: InkWell(
                            onTap: controller.etaLoading.value ? null : controller.recalculateEta,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: p.cardBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: p.borderStrong),
                              ),
                              child: Text(
                                'gov_tracking.recalculate'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
    );
  }

  // ==========================================
  // 3. INTERACTIVE MAP HERO CARD
  // ==========================================
  Widget _buildInteractiveMapCard(GovPalette p) {
    final activeId = controller.activeVehicleId.value;
    final pins = controller.visibleMapPins;
    final activeBus = controller.activeVehicle;
    final uLoc = controller.userLocation.value;
    final eta = controller.etaInfo.value;
    final tileUrl = controller.getGoogleTileUrl(controller.mapStyle.value);

    final layers = [
      {'id': 'roadmap', 'label': 'gov_tracking.layer_map'.tr},
      {'id': 'satellite', 'label': 'gov_tracking.layer_satellite'.tr},
      {'id': 'traffic', 'label': 'gov_tracking.layer_traffic'.tr},
      {'id': 'terrain', 'label': 'gov_tracking.layer_terrain'.tr},
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title Row
          Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: p.blue,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  activeId != null && activeId.isNotEmpty
                      ? '${'gov_tracking.showing_single_bus'.tr}: $activeId'
                      : '${'gov_tracking.showing_all_buses'.tr} (${pins.length})',
                  style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              InkWell(
                onTap: controller.recenterMap,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: p.inputBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.center_focus_strong_rounded, color: p.blueText, size: 15),
                      const SizedBox(width: 5),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 115),
                        child: Text(
                          'gov_tracking.center_map'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Layer Switcher Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.cardBorder),
              ),
              child: Row(
                children: layers.map((l) {
                  final isSel = controller.mapStyle.value == l['id'];
                  return GestureDetector(
                    onTap: () => controller.mapStyle.value = l['id']!,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: isSel ? AppTheme.primaryGradient : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l['label']!,
                        style: TextStyle(
                          color: isSel ? Colors.white : p.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Map Canvas
          Container(
            height: 330,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: controller.isPickingOnMap.value ? p.indigoText : p.cardBorder,
                width: controller.isPickingOnMap.value ? 1.8 : 1.0,
              ),
              color: p.darkSurface,
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: controller.mapController,
                  options: MapOptions(
                    initialCenter: pins.isNotEmpty
                        ? LatLng(pins.first.lat!, pins.first.lng!)
                        : GovLiveTrackingController.defaultMapCenter,
                    initialZoom: 12.0,
                    minZoom: 3.0,
                    maxZoom: 19.0,
                    onTap: (_, point) => controller.handleMapTap(point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: tileUrl,
                      userAgentPackageName: 'com.vmovexa.app',
                      maxZoom: 20,
                    ),
                    if (activeId != null &&
                        activeBus?.lat != null &&
                        activeBus?.lng != null &&
                        uLoc != null &&
                        eta != null &&
                        eta.polylineCoords.length > 1)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: eta.polylineCoords,
                            color: eta.mode == 'google_routes'
                                ? const Color(0xFF2563EB)
                                : const Color(0xFF6366F1),
                            strokeWidth: 4.5,
                            strokeCap: StrokeCap.round,
                            strokeJoin: StrokeJoin.round,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        ...pins.map((v) => _buildVehicleMarker(v, isSelected: activeId == v.id)),
                        if (uLoc != null) _buildUserMarker(uLoc),
                      ],
                    ),
                  ],
                ),

                // Waiting GPS banner if selected bus has no coordinates
                if (activeBus != null && (activeBus.lat == null || activeBus.lng == null))
                  Positioned(
                    bottom: 10,
                    left: 12,
                    right: 12,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: p.cardBg.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: p.amber.withValues(alpha: 0.55)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(color: p.amberText, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                '${activeBus.id}: ${'gov_tracking.waiting_gps_signal'.tr}',
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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

          // Selected Vehicle Summary Bar Below Map
          if (activeBus != null) ...[
            const SizedBox(height: 12),
            _buildSelectedVehicleSummaryBar(p, activeBus),
          ],
        ],
      ),
    );
  }

  Marker _buildVehicleMarker(LiveTrackingVehicle v, {required bool isSelected}) {
    final markerColor = v.statusColor;
    return Marker(
      point: LatLng(v.lat!, v.lng!),
      width: 124,
      height: 54,
      child: GestureDetector(
        onTap: () => controller.selectVehicle(v.id),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: markerColor.withValues(alpha: 0.28),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: isSelected ? 18 : 15,
                  height: isSelected ? 18 : 15,
                  decoration: BoxDecoration(
                    color: markerColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.2),
                    boxShadow: [
                      BoxShadow(
                        color: (isSelected ? markerColor : Colors.black).withValues(alpha: 0.45),
                        blurRadius: isSelected ? 10 : 5,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
              ),
              child: Text(
                '${v.id} ${v.displaySpeed}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'monospace',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Marker _buildUserMarker(GovUserLocation uLoc) {
    return Marker(
      point: LatLng(uLoc.lat, uLoc.lng),
      width: 72,
      height: 46,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFF4F46E5),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4F46E5).withValues(alpha: 0.55),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF312E81),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: Text(
              'gov_tracking.you_pin'.tr,
              style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedVehicleSummaryBar(GovPalette p, LiveTrackingVehicle v) {
    final sig = controller.formatSignal(v.signal);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  v.id,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(flex: 0, child: _buildStatusBadge(p, v.screenStatus)),
              const Spacer(),
              InkWell(
                onTap: () => controller.selectVehicle(null),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.close_rounded, color: p.textSecondary, size: 17),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            v.displayRoute,
            style: TextStyle(color: p.textSecondary, fontSize: 11.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 11.5),
                  children: [
                    TextSpan(
                      text: '${'gov_tracking.driver'.tr}: ',
                      style: TextStyle(color: p.textSecondary),
                    ),
                    TextSpan(
                      text: v.displayDriver,
                      style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 11.5),
                  children: [
                    TextSpan(
                      text: '${'gov_tracking.speed'.tr}: ',
                      style: TextStyle(color: p.textSecondary),
                    ),
                    TextSpan(
                      text: v.displaySpeed,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                sig.label,
                style: TextStyle(color: sig.color, fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
              if (v.campaign != null && v.campaign!.trim().isNotEmpty && v.campaign != '—')
                Text(
                  v.campaign!,
                  style: TextStyle(color: p.blueText, fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 4. FLEET LIST SECTION (Search + Status Tabs + Card/Table + Pagination)
  // ==========================================
  Widget _buildFleetListSection(GovPalette p) {
    final vehicles = controller.vehicles;
    final activeId = controller.activeVehicleId.value;
    final selStatus = controller.selectedStatus.value;
    final isCard = controller.viewMode.value == 'card';
    final pag = controller.pagination;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Controls Card: Search + Status Tabs + Card/Table Toggle
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.cardBorder, width: 1.2),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              Container(
                height: 42,
                decoration: BoxDecoration(
                  color: p.inputBg,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: p.inputBorder),
                ),
                child: TextField(
                  controller: controller.listSearchController,
                  style: TextStyle(color: p.textPrimary, fontSize: 12.5),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded, color: p.textMuted, size: 18),
                    hintText: 'gov_tracking.search_ph'.tr,
                    hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                    suffixIcon: controller.searchQuery.value.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.close_rounded, color: p.textMuted, size: 17),
                            onPressed: controller.clearListSearch,
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Status Tabs + View Mode Toggle
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', 'Broadcasting', 'Standby', 'Offline'].map((status) {
                          final isSel = selStatus == status;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: InkWell(
                              onTap: () => controller.selectStatus(status),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: isSel ? AppTheme.primaryGradient : null,
                                  color: isSel ? null : p.inputBg,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSel ? Colors.transparent : p.cardBorder,
                                  ),
                                ),
                                child: Text(
                                  controller.localizedStatus(status),
                                  style: TextStyle(
                                    color: isSel ? Colors.white : p.textSecondary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // View Mode Toggle (Card / Table)
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: p.inputBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.cardBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildViewModeBtn(
                          p: p,
                          icon: Icons.grid_view_rounded,
                          selected: isCard,
                          onTap: () => controller.viewMode.value = 'card',
                        ),
                        const SizedBox(width: 3),
                        _buildViewModeBtn(
                          p: p,
                          icon: Icons.table_rows_rounded,
                          selected: !isCard,
                          onTap: () => controller.viewMode.value = 'table',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Vehicle List (Card or Table)
        if (vehicles.isEmpty && !controller.trackingLoading.value)
          _buildEmptyStateCard(p)
        else if (isCard)
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: vehicles.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, idx) => _buildVehicleCard(p, vehicles[idx], isSelected: activeId == vehicles[idx].id),
          )
        else
          _buildVehiclesTable(p, vehicles, activeId),

        const SizedBox(height: 14),

        // Pagination Footer
        _buildPaginationCard(p, pag, vehicles.length),
      ],
    );
  }

  Widget _buildViewModeBtn({
    required GovPalette p,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          gradient: selected ? AppTheme.primaryGradient : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: selected ? Colors.white : p.textSecondary,
        ),
      ),
    );
  }

  Widget _buildVehicleCard(GovPalette p, LiveTrackingVehicle v, {required bool isSelected}) {
    final sig = controller.formatSignal(v.signal);
    return InkWell(
      onTap: () => controller.selectVehicle(v.id),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? p.blue : p.cardBorder,
            width: isSelected ? 1.8 : 1.2,
          ),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: p.bluePillBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.blue.withValues(alpha: 0.35)),
                  ),
                  child: Icon(Icons.directions_bus_rounded, color: p.blueText, size: 19),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        v.id,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        v.displayRoute,
                        style: TextStyle(color: p.textSecondary, fontSize: 11.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge(p, v.screenStatus),
              ],
            ),
            const SizedBox(height: 10),
            Divider(color: p.cardBorder, height: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      style: const TextStyle(fontSize: 11.5),
                      children: [
                        TextSpan(
                          text: '${'gov_tracking.driver'.tr}: ',
                          style: TextStyle(color: p.textSecondary),
                        ),
                        TextSpan(
                          text: v.displayDriver,
                          style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  flex: 0,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        v.displaySpeed,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        sig.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: sig.color, fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehiclesTable(GovPalette p, List<LiveTrackingVehicle> vehicles, String? activeId) {
    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(p.inputBg),
          dataRowMinHeight: 48,
          dataRowMaxHeight: 56,
          columnSpacing: 18,
          showCheckboxColumn: false,
          columns: [
            DataColumn(label: _tableHeader(p, 'gov_tracking.col_vehicle_id'.tr)),
            DataColumn(label: _tableHeader(p, 'gov_tracking.col_route'.tr)),
            DataColumn(label: _tableHeader(p, 'gov_tracking.col_driver'.tr)),
            DataColumn(label: _tableHeader(p, 'gov_tracking.col_speed'.tr)),
            DataColumn(label: _tableHeader(p, 'gov_tracking.col_gps_signal'.tr)),
            DataColumn(label: _tableHeader(p, 'gov_tracking.col_status'.tr)),
          ],
          rows: vehicles.map((v) {
            final sig = controller.formatSignal(v.signal);
            final isSel = activeId == v.id;
            return DataRow(
              selected: isSel,
              color: WidgetStateProperty.resolveWith<Color?>(
                (states) => isSel ? p.bluePillBg : null,
              ),
              onSelectChanged: (_) => controller.selectVehicle(v.id),
              cells: [
                DataCell(
                  Text(
                    v.id,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
                DataCell(
                  SizedBox(
                    width: 150,
                    child: Text(
                      v.displayRoute,
                      style: TextStyle(color: p.textSecondary, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    v.displayDriver,
                    style: TextStyle(color: p.textSecondary, fontSize: 12),
                  ),
                ),
                DataCell(
                  Text(
                    v.displaySpeed,
                    style: TextStyle(color: p.textPrimary, fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
                DataCell(
                  Text(
                    sig.label,
                    style: TextStyle(color: sig.color, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                DataCell(_buildStatusBadge(p, v.screenStatus)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _tableHeader(GovPalette p, String text) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        color: p.textSecondary,
        fontSize: 10.5,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.4,
      ),
    );
  }

  Widget _buildStatusBadge(GovPalette p, String status) {
    final normalized = status.trim().toLowerCase();
    Color bg;
    Color border;
    Color fg;
    if (normalized == 'broadcasting') {
      bg = p.greenPillBg;
      border = p.green.withValues(alpha: 0.4);
      fg = p.greenText;
    } else if (normalized == 'standby') {
      bg = p.amberPillBg;
      border = p.amber.withValues(alpha: 0.4);
      fg = p.amberText;
    } else {
      bg = p.subtleOverlay;
      border = p.borderStrong;
      fg = p.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            controller.localizedStatus(status),
            style: TextStyle(color: fg, fontSize: 10.5, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateCard(GovPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: p.bluePillBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.search_off_rounded, color: p.blueText, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            'gov_tracking.no_vehicles'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'gov_tracking.no_vehicles_desc'.tr,
            style: TextStyle(color: p.textSecondary, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationCard(GovPalette p, LiveTrackingPagination pag, int visibleCount) {
    final cur = pag.currentPage;
    final totalPages = pag.totalPages;
    final totalItems = pag.totalItems > 0 ? pag.totalItems : visibleCount;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              '${'gov_tracking.page_label'.tr} $cur / $totalPages ($totalItems ${'gov_tracking.buses_label'.tr})',
              style: TextStyle(color: p.textSecondary, fontSize: 11.5, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Page size selector [6, 12, 24, 48]
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: p.inputBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: p.cardBorder),
                ),
                child: DropdownButton<int>(
                  value: [6, 12, 24, 48].contains(controller.itemsPerPage.value)
                      ? controller.itemsPerPage.value
                      : 6,
                  dropdownColor: p.elevatedBg,
                  underline: const SizedBox.shrink(),
                  isDense: true,
                  style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold),
                  items: [6, 12, 24, 48]
                      .map((n) => DropdownMenuItem<int>(value: n, child: Text('$n')))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) controller.changePageSize(v);
                  },
                ),
              ),
              const SizedBox(width: 8),
              _buildPageNavBtn(
                p: p,
                icon: Icons.chevron_left_rounded,
                enabled: cur > 1,
                onTap: () => controller.changePage(cur - 1),
              ),
              const SizedBox(width: 6),
              _buildPageNavBtn(
                p: p,
                icon: Icons.chevron_right_rounded,
                enabled: cur < totalPages,
                onTap: () => controller.changePage(cur + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPageNavBtn({
    required GovPalette p,
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          gradient: enabled ? AppTheme.primaryGradient : null,
          color: enabled ? null : p.inputBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: enabled ? Colors.transparent : p.cardBorder),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? Colors.white : p.textMuted,
        ),
      ),
    );
  }
}
