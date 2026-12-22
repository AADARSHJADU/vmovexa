import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/data/models/fleet_models.dart';
import 'package:vmovexa/app/data/services/advertiser_service.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';

String _fmtKm(int radiusM) {
  final km = radiusM / 1000.0;
  return km == km.roundToDouble() ? km.toStringAsFixed(0) : km.toStringAsFixed(1);
}

class CampaignGeofenceSummaryWidget extends StatelessWidget {
  final String deliveryMode;
  final List<CampaignGeofenceModel> geofences;
  final GeofenceDeliverySummaryModel? deliverySummary;
  final bool compact;

  const CampaignGeofenceSummaryWidget({
    super.key,
    required this.deliveryMode,
    required this.geofences,
    this.deliverySummary,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (deliveryMode.toLowerCase() != 'geofence') {
      return const SizedBox.shrink();
    }

    String nameOf(CampaignGeofenceModel f, int i) {
      if (f.label.trim().isNotEmpty) return f.label.trim();
      return '${'geofence_selected_location'.tr} ${i + 1}';
    }

    if (compact) {
      final firstLabel = geofences.isNotEmpty ? nameOf(geofences.first, 0) : 'geofence_no_locations'.tr;
      final sub = geofences.length > 1
          ? '${geofences.length} ${'geofence_locations_word'.tr}'
          : '${geofences.isNotEmpty ? _fmtKm(geofences.first.radiusM) : '0'} ${'km_unit'.tr}';
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF2563EB).withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              firstLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 10.5, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 1),
            Text(
              '$sub · ${'geofence_title'.tr}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 9.5),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E3A8A).withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.radar_rounded, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  geofences.length > 1
                      ? '${'geofence_title'.tr} (${geofences.length})'
                      : 'geofence_title'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (geofences.isEmpty)
            Text(
              'geofence_no_locations'.tr,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
            )
          else
            ...List.generate(geofences.length, (i) {
              final f = geofences[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    const Icon(Icons.place_rounded, size: 13, color: Color(0xFF60A5FA)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${nameOf(f, i)} · ${_fmtKm(f.radiusM)} ${'km_unit'.tr}',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              );
            }),
          if (deliverySummary != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Text(
                '${'geofence_ready'.tr}: ${deliverySummary!.readyDevices} · '
                '${'geofence_inside'.tr}: ${deliverySummary!.insideVehicles} · '
                '${'geofence_playing'.tr}: ${deliverySummary!.playingDevices}',
                style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 10.5, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CampaignGeofenceWidget extends StatefulWidget {
  final List<CampaignGeofenceModel> values;
  final ValueChanged<List<CampaignGeofenceModel>>? onChanged;
  final bool readOnly;
  final String? campaignId;

  const CampaignGeofenceWidget({
    super.key,
    required this.values,
    this.onChanged,
    this.readOnly = false,
    this.campaignId,
  });

  @override
  State<CampaignGeofenceWidget> createState() => _CampaignGeofenceWidgetState();
}

class _CampaignGeofenceWidgetState extends State<CampaignGeofenceWidget> {
  final MapController _mapController = MapController();
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _radiusCtrl = TextEditingController(text: '2');
  final TextEditingController _latCtrl = TextEditingController();
  final TextEditingController _lngCtrl = TextEditingController();

  int _activeIndex = 0;
  List<GooglePlaceItemModel> _places = [];
  bool _busySearch = false;
  Timer? _searchDebounce;
  Timer? _coverageDebounce;
  Timer? _coveragePoll;
  CampaignLocationCoverageModel? _coverage;
  int _page = 1;
  bool _mapReady = false;
  int _searchRequestSeq = 0;
  int _coverageRequestSeq = 0;

  @override
  void initState() {
    super.initState();
    _syncActiveControllers();
    _scheduleCoverageRefresh(immediate: true);
    _coveragePoll = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) _fetchCoverage();
    });
  }

  @override
  void didUpdateWidget(covariant CampaignGeofenceWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.values.isNotEmpty && _activeIndex >= widget.values.length) {
      _activeIndex = widget.values.length - 1;
    } else if (widget.values.isEmpty) {
      _activeIndex = 0;
    }

    if (oldWidget.values.length != widget.values.length ||
        oldWidget.campaignId != widget.campaignId ||
        oldWidget.readOnly != widget.readOnly ||
        _fencesSignature(oldWidget.values) != _fencesSignature(widget.values)) {
      _syncActiveControllers();
      _fitMapToFences();
      _scheduleCoverageRefresh();
    }
  }

  String _fencesSignature(List<CampaignGeofenceModel> list) {
    return list.map((f) => '${f.latitude}:${f.longitude}:${f.radiusM}:${f.label}').join('|');
  }

  CampaignGeofenceModel get _activeFence {
    if (widget.values.isEmpty) return CampaignGeofenceModel();
    final idx = _activeIndex.clamp(0, widget.values.length - 1);
    return widget.values[idx];
  }

  bool get _allValid =>
      widget.values.isNotEmpty && widget.values.every((f) => f.isValid);

  void _syncActiveControllers() {
    final f = _activeFence;
    final kmText = _fmtKm(f.radiusM);
    if (_radiusCtrl.text != kmText && !_radiusFocus) {
      _radiusCtrl.text = kmText;
    }
    final latText = f.latitude != null ? f.latitude!.toString() : '';
    if (_latCtrl.text != latText && !_latFocus) {
      _latCtrl.text = latText;
    }
    final lngText = f.longitude != null ? f.longitude!.toString() : '';
    if (_lngCtrl.text != lngText && !_lngFocus) {
      _lngCtrl.text = lngText;
    }
  }

  bool _radiusFocus = false;
  bool _latFocus = false;
  bool _lngFocus = false;

  void _emit(List<CampaignGeofenceModel> next) {
    widget.onChanged?.call(next);
  }

  void _updateActive({
    String? label,
    String? address,
    double? latitude,
    bool clearLat = false,
    double? longitude,
    bool clearLng = false,
    int? radiusM,
  }) {
    if (widget.readOnly) return;
    final list = List<CampaignGeofenceModel>.from(widget.values);
    if (list.isEmpty) {
      list.add(CampaignGeofenceModel());
      _activeIndex = 0;
    }
    final idx = _activeIndex.clamp(0, list.length - 1);
    list[idx] = list[idx].copyWith(
      label: label,
      address: address,
      latitude: latitude,
      clearLat: clearLat,
      longitude: longitude,
      clearLng: clearLng,
      radiusM: radiusM,
    );
    _emit(list);
    if (latitude != null && longitude != null) {
      _panTo(latitude, longitude);
    }
  }

  void _addLocation() {
    if (widget.readOnly) return;
    final list = List<CampaignGeofenceModel>.from(widget.values);
    list.add(CampaignGeofenceModel());
    setState(() {
      _activeIndex = list.length - 1;
      _searchCtrl.clear();
      _places = [];
    });
    _emit(list);
  }

  void _removeLocation(int index) {
    if (widget.readOnly || index < 0 || index >= widget.values.length) return;
    final list = List<CampaignGeofenceModel>.from(widget.values)..removeAt(index);
    setState(() {
      if (list.isEmpty) {
        _activeIndex = 0;
      } else {
        _activeIndex = (_activeIndex - (index < _activeIndex ? 1 : 0)).clamp(0, list.length - 1);
      }
    });
    _emit(list);
  }

  void _panTo(double lat, double lng) {
    if (!_mapReady) return;
    try {
      _mapController.move(LatLng(lat, lng), 13.0);
    } catch (_) {}
  }

  void _fitMapToFences() {
    if (!_mapReady) return;
    final validFences = widget.values.where((f) => f.isValid).toList();
    if (validFences.isEmpty) return;
    try {
      if (!widget.readOnly && _activeIndex < widget.values.length && widget.values[_activeIndex].isValid) {
        final af = widget.values[_activeIndex];
        _mapController.move(LatLng(af.latitude!, af.longitude!), 13.0);
      } else {
        final points = validFences.map((f) => LatLng(f.latitude!, f.longitude!)).toList();
        if (points.length == 1) {
          _mapController.move(points.first, 13.0);
        } else {
          final bounds = LatLngBounds.fromPoints(points);
          _mapController.fitCamera(
            CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(36), maxZoom: 15),
          );
        }
      }
    } catch (_) {}
  }

  void _onSearchChanged(String raw) {
    _searchDebounce?.cancel();
    final q = raw.trim();
    if (q.length < 3 || widget.readOnly) {
      setState(() {
        _places = [];
        _busySearch = false;
      });
      return;
    }

    final seq = ++_searchRequestSeq;
    _searchDebounce = Timer(const Duration(milliseconds: 450), () async {
      if (!mounted) return;
      setState(() => _busySearch = true);
      try {
        final res = await AdvertiserService.to.searchPlaces(q);
        if (!mounted || seq != _searchRequestSeq) return;
        setState(() {
          _places = (res.success && res.data != null) ? res.data!.take(8).toList() : [];
          _busySearch = false;
        });
      } catch (e) {
        if (!mounted || seq != _searchRequestSeq) return;
        setState(() {
          _places = [];
          _busySearch = false;
        });
        Get.snackbar(
          'error_title'.tr,
          'geofence_search_error'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    });
  }

  void _scheduleCoverageRefresh({bool immediate = false}) {
    _coverageDebounce?.cancel();
    setState(() {
      _coverage = null;
      _page = 1;
    });
    if (!_allValid) return;
    _coverageDebounce = Timer(
      Duration(milliseconds: immediate ? 250 : 700),
      () => _fetchCoverage(),
    );
  }

  Future<void> _fetchCoverage() async {
    if (!_allValid) return;
    final seq = ++_coverageRequestSeq;
    try {
      final res = (widget.readOnly && widget.campaignId != null && widget.campaignId!.isNotEmpty)
          ? await AdvertiserService.to.getCampaignLocations(widget.campaignId!)
          : await AdvertiserService.to.previewCampaignTargeting({
              'geofences': widget.values.map((f) => f.toJson()).toList(),
              if (widget.campaignId != null && widget.campaignId!.isNotEmpty)
                'campaign_id': int.tryParse(widget.campaignId!) ?? widget.campaignId!,
            });

      if (!mounted || seq != _coverageRequestSeq) return;
      if (res.success && res.data != null) {
        setState(() => _coverage = res.data);
      }
    } catch (_) {
      if (!mounted || seq != _coverageRequestSeq) return;
      setState(() => _coverage = null);
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _coverageDebounce?.cancel();
    _coveragePoll?.cancel();
    _searchCtrl.dispose();
    _radiusCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fences = widget.values;
    final validFences = fences.where((f) => f.isValid).toList();
    final initialCenter = validFences.isNotEmpty
        ? LatLng(validFences.first.latitude!, validFences.first.longitude!)
        : const LatLng(22.7196, 75.8577);

    final vehicles = _coverage?.vehicles ?? const <CampaignLocationVehicleModel>[];
    final totalPages = vehicles.isEmpty ? 1 : ((vehicles.length + 9) ~/ 10);
    final safePage = _page.clamp(1, totalPages);
    final pageVehicles = vehicles.skip((safePage - 1) * 10).take(10).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Text(
          'geofence_title'.tr,
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'geofence_simple_help'.tr,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
        const SizedBox(height: 12),

        // Search location (editable mode)
        if (!widget.readOnly) ...[
          Text(
            'geofence_search'.tr,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _searchCtrl,
            onChanged: _onSearchChanged,
            style: const TextStyle(color: Colors.white, fontSize: 12),
            decoration: InputDecoration(
              hintText: 'geofence_search_placeholder'.tr,
              hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 11),
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 18),
              suffixIcon: _busySearch
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF8B5CF6)),
                      ),
                    )
                  : (_searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 16),
                          onPressed: () {
                            _searchCtrl.clear();
                            _onSearchChanged('');
                          },
                        )
                      : null),
              filled: true,
              fillColor: const Color(0xFF0F172A),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF8B5CF6))),
            ),
          ),
          if (_places.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 6),
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _places.length,
                separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.cardBorder),
                itemBuilder: (_, i) {
                  final p = _places[i];
                  return InkWell(
                    onTap: () {
                      if (p.latitude == null || p.longitude == null) return;
                      _updateActive(
                        label: p.name.isNotEmpty ? p.name : p.formattedAddress,
                        address: p.formattedAddress,
                        latitude: p.latitude!,
                        longitude: p.longitude!,
                        radiusM: _activeFence.radiusM > 0 ? _activeFence.radiusM : 2000,
                      );
                      setState(() {
                        _searchCtrl.clear();
                        _places = [];
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (p.formattedAddress.isNotEmpty)
                            Text(
                              p.formattedAddress,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 12),
        ],

        // Interactive Map
        Container(
          height: 290,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: initialCenter,
              initialZoom: validFences.isNotEmpty ? 12.5 : 5.0,
              onMapReady: () {
                _mapReady = true;
                _fitMapToFences();
              },
              onTap: widget.readOnly
                  ? null
                  : (_, latlng) {
                      _updateActive(
                        label: 'geofence_selected_location'.tr,
                        address: '',
                        latitude: double.parse(latlng.latitude.toStringAsFixed(7)),
                        longitude: double.parse(latlng.longitude.toStringAsFixed(7)),
                        radiusM: _activeFence.radiusM > 0 ? _activeFence.radiusM : 2000,
                      );
                    },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.vmovexa.app',
              ),
              CircleLayer(
                circles: [
                  for (int i = 0; i < fences.length; i++)
                    if (fences[i].isValid)
                      CircleMarker(
                        point: LatLng(fences[i].latitude!, fences[i].longitude!),
                        radius: fences[i].radiusM.toDouble(),
                        useRadiusInMeter: true,
                        color: (i == _activeIndex ? const Color(0xFF2563EB) : const Color(0xFF64748B))
                            .withValues(alpha: i == _activeIndex ? 0.16 : 0.08),
                        borderColor: i == _activeIndex ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                        borderStrokeWidth: i == _activeIndex ? 2.5 : 1.5,
                      ),
                ],
              ),
              MarkerLayer(
                markers: [
                  for (int i = 0; i < fences.length; i++)
                    if (fences[i].isValid)
                      Marker(
                        point: LatLng(fences[i].latitude!, fences[i].longitude!),
                        width: 24,
                        height: 24,
                        child: GestureDetector(
                          onTap: () => setState(() => _activeIndex = i),
                          child: Container(
                            decoration: BoxDecoration(
                              color: i == _activeIndex ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2.5),
                              boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4)],
                            ),
                          ),
                        ),
                      ),
                  for (final v in vehicles)
                    if (v.isFreshGps)
                      Marker(
                        point: LatLng(v.lat!, v.lng!),
                        width: 14,
                        height: 14,
                        child: Container(
                          decoration: BoxDecoration(
                            color: v.state == 'inside' ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                        ),
                      ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Radius & Add Location + Manual Coordinates
        if (!widget.readOnly) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'geofence_radius_km'.tr,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Focus(
                        onFocusChange: (has) => _radiusFocus = has,
                        child: TextField(
                          controller: _radiusCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (v) {
                            final km = double.tryParse(v.trim());
                            if (km != null && km >= 0.1 && km <= 50) {
                              _updateActive(radiusM: (km * 1000).round());
                            }
                          },
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            hintText: '2',
                            hintStyle: const TextStyle(color: AppColors.textMuted),
                            suffixText: 'km_unit'.tr,
                            suffixStyle: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                            filled: true,
                            fillColor: const Color(0xFF0F172A),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _addLocation,
                    icon: const Icon(Icons.add_location_alt_rounded, size: 16, color: Colors.white),
                    label: Text(
                      'geofence_add_location'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Manual Coordinates accordion
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Text(
                  'geofence_enter_coordinates'.tr,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5, fontWeight: FontWeight.w600),
                ),
                iconColor: AppColors.textMuted,
                collapsedIconColor: AppColors.textMuted,
                childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('geofence_latitude'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
                            const SizedBox(height: 4),
                            Focus(
                              onFocusChange: (has) => _latFocus = has,
                              child: TextField(
                                controller: _latCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                onChanged: (v) {
                                  if (v.trim().isEmpty) {
                                    _updateActive(label: 'geofence_selected_location'.tr, address: '', clearLat: true);
                                    return;
                                  }
                                  final lat = double.tryParse(v.trim());
                                  if (lat != null && lat.abs() <= 90) {
                                    _updateActive(label: 'geofence_selected_location'.tr, address: '', latitude: lat);
                                  }
                                },
                                style: const TextStyle(color: Colors.white, fontSize: 11.5),
                                decoration: InputDecoration(
                                  hintText: '22.7196',
                                  filled: true,
                                  fillColor: AppColors.cardBg,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.cardBorder)),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.cardBorder)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('geofence_longitude'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
                            const SizedBox(height: 4),
                            Focus(
                              onFocusChange: (has) => _lngFocus = has,
                              child: TextField(
                                controller: _lngCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                onChanged: (v) {
                                  if (v.trim().isEmpty) {
                                    _updateActive(label: 'geofence_selected_location'.tr, address: '', clearLng: true);
                                    return;
                                  }
                                  final lng = double.tryParse(v.trim());
                                  if (lng != null && lng.abs() <= 180) {
                                    _updateActive(label: 'geofence_selected_location'.tr, address: '', longitude: lng);
                                  }
                                },
                                style: const TextStyle(color: Colors.white, fontSize: 11.5),
                                decoration: InputDecoration(
                                  hintText: '75.8577',
                                  filled: true,
                                  fillColor: AppColors.cardBg,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.cardBorder)),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.cardBorder)),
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
            ),
          ),
          const SizedBox(height: 12),

          // Locations list
          Text(
            '${'geofence_campaign_locations'.tr} (${fences.length})',
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          if (fences.isEmpty)
            Text(
              'geofence_no_locations'.tr,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: fences.length,
              separatorBuilder: (_, _) => const SizedBox(height: 6),
              itemBuilder: (_, index) {
                final fence = fences[index];
                final isSelected = index == _activeIndex;
                return InkWell(
                  onTap: () {
                    setState(() => _activeIndex = index);
                    _syncActiveControllers();
                    if (fence.isValid) {
                      _panTo(fence.latitude!, fence.longitude!);
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF2563EB).withValues(alpha: 0.14)
                          : AppColors.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF3B82F6) : AppColors.cardBorder,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 16,
                          color: isSelected ? const Color(0xFF60A5FA) : AppColors.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fence.label.trim().isNotEmpty
                                    ? fence.label
                                    : '${'geofence_selected_location'.tr} ${index + 1}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                fence.isValid
                                    ? '${_fmtKm(fence.radiusM)} ${'km_unit'.tr}'
                                    : 'geofence_complete_location'.tr,
                                style: TextStyle(
                                  color: fence.isValid ? AppColors.textMuted : const Color(0xFFF59E0B),
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => _removeLocation(index),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFEF4444),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            minimumSize: Size.zero,
                          ),
                          child: Text('remove'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],

        if (widget.readOnly && _allValid) ...[
          CampaignGeofenceSummaryWidget(
            deliveryMode: 'geofence',
            geofences: fences,
          ),
        ],

        // Coverage Preview & Eligible Buses
        if (_coverage != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${'geofence_eligible'.tr}: ${_coverage!.eligibleDevices} · '
                  '${'geofence_supported'.tr}: ${_coverage!.supportedDevices} · '
                  '${'geofence_inside'.tr}: ${_coverage!.insideVehicles}',
                  style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'geofence_preview_note'.tr,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                ),
                if (pageVehicles.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ...pageVehicles.map((bus) {
                    final stateLabel = !bus.supported
                        ? 'geofence_upgrade'.tr
                        : 'geofence_state_${bus.state}'.tr;
                    final stateColor = !bus.supported
                        ? const Color(0xFFF59E0B)
                        : (bus.state == 'inside'
                            ? const Color(0xFF10B981)
                            : AppColors.textMuted);
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: AppColors.cardBorder, width: 0.7)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              bus.busNumber.isNotEmpty ? bus.busNumber : '#${bus.vehicleId}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              stateLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: TextStyle(color: stateColor, fontSize: 10.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  if (totalPages > 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed: safePage > 1 ? () => setState(() => _page = safePage - 1) : null,
                            icon: const Icon(Icons.chevron_left_rounded, size: 18),
                            color: Colors.white,
                          ),
                          Text(
                            '$safePage / $totalPages',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                          ),
                          IconButton(
                            onPressed: safePage < totalPages ? () => setState(() => _page = safePage + 1) : null,
                            icon: const Icon(Icons.chevron_right_rounded, size: 18),
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
