import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/api_response_model.dart';
import 'package:vmovexa/app/data/models/fleet_models.dart';
import 'package:vmovexa/app/data/models/trip_models.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_l10n_helper.dart';

class DailyMetricPoint {
  final String label;
  final double? value;
  final String unit;
  final List<Color> gradientColors;
  final bool isPeak;

  DailyMetricPoint({
    required this.label,
    required this.value,
    required this.unit,
    required this.gradientColors,
    this.isPeak = false,
  });
}

class VehicleAnalyticsController extends GetxController {
  final FleetService _fleetService = FleetService.to;

  // --- Loading & State ---
  final RxBool isLoading = false.obs;
  final RxBool tripsLoading = false.obs;
  final RxBool tripsError = false.obs;
  final RxBool isExporting = false.obs;

  // --- Real Data Collections ---
  final RxList<VehicleItemModel> vehicles = <VehicleItemModel>[].obs;
  final RxList<DriverItemModel> drivers = <DriverItemModel>[].obs;
  final RxList<FleetItemModel> fleets = <FleetItemModel>[].obs;
  final RxList<TripItemModel> trips = <TripItemModel>[].obs;

  // --- Filter State ---
  final RxString selectedReportType = 'vehicle'.obs; // 'vehicle' | 'driver' | 'trip' | 'fuel'
  final RxString timeframe = 'week'.obs; // 'today' | 'week' | 'month' | 'quarter'
  final RxString selectedFleetId = 'all'.obs;
  final RxString selectedStatus = 'all'.obs;
  final RxString chartMetric = 'distance'.obs; // 'distance' | 'speed' | 'trips' | 'efficiency'
  final RxInt selectedDayIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    ever(timeframe, (_) => _syncSelectedDayIndex());
    ever(chartMetric, (_) => _syncSelectedDayIndex());
    ever(selectedFleetId, (_) => _syncSelectedDayIndex());
    fetchReportData();
  }

  void _syncSelectedDayIndex() {
    final pts = chartData;
    if (pts.isEmpty) {
      selectedDayIndex.value = 0;
      return;
    }
    final peakIdx = pts.indexWhere((p) => p.isPeak);
    selectedDayIndex.value = peakIdx != -1 ? peakIdx : pts.length - 1;
  }

  // --- Fetch All Data ---
  Future<void> fetchReportData() async {
    isLoading.value = true;
    tripsLoading.value = true;
    tripsError.value = false;
    try {
      final results = await Future.wait<dynamic>([
        _fleetService.getVehicles(limit: 100),
        _fleetService.getDrivers(limit: 100),
        _fleetService.getFleets(limit: 100),
        _fetchAllTrips(),
      ]);

      final vRes = results[0];
      if (vRes is ApiResponseModel<List<VehicleItemModel>> &&
          vRes.success &&
          vRes.data != null) {
        vehicles.assignAll(vRes.data!);
      }

      final dRes = results[1];
      if (dRes is ApiResponseModel<List<DriverItemModel>> &&
          dRes.success &&
          dRes.data != null) {
        drivers.assignAll(dRes.data!);
      }

      final fRes = results[2];
      if (fRes is ApiResponseModel<List<FleetItemModel>> &&
          fRes.success &&
          fRes.data != null) {
        fleets.assignAll(fRes.data!);
      }

      _syncSelectedDayIndex();
    } catch (e) {
      Get.snackbar(
        'notice'.tr,
        'using_cached_analytics'.trParams({'err': e.toString()}),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF1E1F2E),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
      tripsLoading.value = false;
    }
  }

  Future<void> _fetchAllTrips() async {
    try {
      final first = await _fleetService.getTrips(page: 1, limit: 100);
      if (!first.success || first.data == null) {
        trips.clear();
        tripsError.value = true;
        return;
      }
      final all = <TripItemModel>[...first.data!];
      final pagRaw = first.meta?['pagination'];
      final pag = pagRaw is Map
          ? Map<String, dynamic>.from(pagRaw)
          : const <String, dynamic>{};
      final totalPages = int.tryParse((pag['totalPages'] ?? 1).toString()) ?? 1;
      for (int page = 2; page <= totalPages; page++) {
        final next = await _fleetService.getTrips(page: page, limit: 100);
        if (next.success && next.data != null) {
          all.addAll(next.data!);
        }
      }
      trips.assignAll(all);
    } catch (_) {
      trips.clear();
      tripsError.value = true;
    }
  }

  // --- Summary KPIs (Matches Admin Panel ReportsAnalyticsPage.jsx) ---
  int get totalVehiclesCount => vehicles.length;

  int get onRouteCount => vehicles
      .where((v) =>
          v.status.toLowerCase() == 'on_route' ||
          (v.gpsStatus?.toLowerCase() == 'online'))
      .length;

  int get inDepotCount => vehicles
      .where((v) => v.status.toLowerCase() == 'in_depot')
      .length;

  double get totalDistanceKm {
    final sum = trips.fold<double>(
      0.0,
      (acc, t) => acc + t.distanceKm,
    );
    return double.parse(sum.toStringAsFixed(1));
  }

  int get activeTripsCount => trips
      .where((t) => t.status.toLowerCase() == 'in_progress')
      .length;

  int get completedTripsCount => trips
      .where((t) => t.status.toLowerCase() == 'completed')
      .length;

  int get fleetUtilizationRate => totalVehiclesCount > 0
      ? ((onRouteCount / totalVehiclesCount) * 100).round()
      : 0;

  int get telemetryUnitsOnline => onRouteCount;

  int? get fleetEfficiencyScore {
    final vals = vehicles
        .map((v) => v.efficiency)
        .whereType<double>()
        .where((e) => e.isFinite)
        .toList();
    if (vals.isEmpty) return null;
    final avg = vals.reduce((a, b) => a + b) / vals.length;
    return avg.round().clamp(0, 100);
  }

  int? get onTimeRate {
    final timed = periodTrips.where((t) => t.isOnTime != null).toList();
    if (timed.isEmpty) return null;
    final onTimeCount = timed.where((t) => t.isOnTime == true).length;
    return ((onTimeCount / timed.length) * 100).round();
  }

  int? get pingReliability {
    final telemetryVehicles = vehicles
        .where((v) =>
            (v.gpsStatus != null && v.gpsStatus!.isNotEmpty) ||
            (v.gpsDeviceId != null && v.gpsDeviceId!.isNotEmpty) ||
            (v.edgeDeviceBoxId != null && v.edgeDeviceBoxId!.isNotEmpty))
        .toList();
    if (telemetryVehicles.isEmpty) return null;
    final onlineCount = telemetryVehicles.where((v) {
      final status = (v.gpsStatus ?? '').toLowerCase();
      return status == 'online' || status == 'active';
    }).length;
    return ((onlineCount / telemetryVehicles.length) * 100).round();
  }

  double? get averageSpeed {
    final vals = periodTrips
        .map((t) => t.avgSpeed)
        .whereType<double>()
        .where((s) => s.isFinite)
        .toList();
    if (vals.isEmpty) return null;
    return vals.reduce((a, b) => a + b) / vals.length;
  }

  int get activeDriversCount {
    final active = drivers
        .where((d) => d.status.toLowerCase() == 'active')
        .length;
    return active > 0 ? active : drivers.length;
  }

  // --- Filtered Lists for Active Report ---
  List<VehicleItemModel> get filteredVehicles {
    return vehicles.where((v) {
      if (selectedFleetId.value != 'all' &&
          v.fleetId?.toString() != selectedFleetId.value) {
        return false;
      }
      if (selectedStatus.value != 'all' &&
          v.status.toLowerCase() != selectedStatus.value.toLowerCase()) {
        return false;
      }
      return true;
    }).toList();
  }

  List<DriverItemModel> get filteredDrivers {
    return drivers.where((d) {
      if (selectedStatus.value != 'all' &&
          d.status.toLowerCase() != selectedStatus.value.toLowerCase()) {
        return false;
      }
      return true;
    }).toList();
  }

  List<TripItemModel> get filteredTrips {
    return trips.where((t) {
      if (selectedFleetId.value != 'all') {
        VehicleItemModel? linkedVeh = t.vehicle != null
            ? vehicles.firstWhereOrNull((v) => v.id.toString() == t.vehicle!.id.toString())
            : null;
        linkedVeh ??= vehicles.firstWhereOrNull((v) => v.id.toString() == t.vehicleId?.toString());
        if (linkedVeh == null ||
            linkedVeh.fleetId?.toString() != selectedFleetId.value) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  int get _timeframeDayCount {
    switch (timeframe.value) {
      case 'today':
        return 1;
      case 'week':
        return 7;
      case 'month':
        return 30;
      default:
        return 90;
    }
  }

  /// Trips strictly started within the active timeframe window (`ReportsAnalyticsPage.jsx`)
  List<TripItemModel> get periodTrips {
    final dayCount = _timeframeDayCount;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: dayCount - 1));
    final end = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    return filteredTrips.where((t) {
      final raw = t.startedAt;
      if (raw == null || raw.isEmpty) return false;
      final parsed = DateTime.tryParse(raw)?.toLocal();
      if (parsed == null) return false;
      return !parsed.isBefore(start) && parsed.isBefore(end);
    }).toList();
  }

  String _formatShortDate(DateTime d) {
    const monthKeys = [
      'month_jan', 'month_feb', 'month_mar', 'month_apr', 'month_may', 'month_jun',
      'month_jul', 'month_aug', 'month_sep', 'month_oct', 'month_nov', 'month_dec',
    ];
    return '${monthKeys[d.month - 1].tr} ${d.day}';
  }

  // --- Telematics Performance Trend Bar Chart Data (Matches Admin Panel Timeframe & Logic) ---
  List<DailyMetricPoint> get chartData {
    final int dayCount = _timeframeDayCount;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final metric = chartMetric.value;
    final sourceTrips = periodTrips;

    final String unit;
    final List<Color> colors;
    switch (metric) {
      case 'speed':
        unit = 'km_per_hour'.tr;
        colors = const [Color(0xFF059669), Color(0xFF14B8A6), Color(0xFFA3E635)];
        break;
      case 'trips':
        unit = 'fleet_trips_unit'.tr;
        colors = const [Color(0xFF7C3AED), Color(0xFF8B5CF6), Color(0xFFEC4899)];
        break;
      case 'efficiency':
        unit = '%';
        colors = const [Color(0xFFD97706), Color(0xFFF97316), Color(0xFFFACC15)];
        break;
      case 'distance':
      default:
        unit = 'km_unit'.tr;
        colors = const [Color(0xFF2563EB), Color(0xFF6366F1), Color(0xFF22D3EE)];
        break;
    }

    final List<DailyMetricPoint> points = [];
    double maxVal = 0.0;

    for (int index = 0; index < dayCount; index++) {
      final date = DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: dayCount - index - 1));

      final matching = sourceTrips.where((t) {
        final raw = t.startedAt;
        if (raw == null || raw.isEmpty) return false;
        final parsed = DateTime.tryParse(raw)?.toLocal();
        if (parsed == null) return false;
        return parsed.year == date.year &&
            parsed.month == date.month &&
            parsed.day == date.day;
      }).toList();

      double? val;
      if (metric == 'trips') {
        val = matching.length.toDouble();
      } else if (matching.isNotEmpty) {
        if (metric == 'speed') {
          final values = matching
              .map((t) => t.avgSpeed)
              .whereType<double>()
              .where((v) => v.isFinite)
              .toList();
          if (values.isNotEmpty) {
            val = values.reduce((a, b) => a + b) / values.length;
          }
        } else if (metric == 'efficiency') {
          final values = matching
              .map((t) => t.efficiency)
              .whereType<double>()
              .where((v) => v.isFinite)
              .toList();
          if (values.isNotEmpty) {
            val = values.reduce((a, b) => a + b) / values.length;
          }
        } else {
          final values = matching
              .map((t) => t.coveredKm)
              .where((v) => v.isFinite)
              .toList();
          if (values.isNotEmpty) {
            val = values.reduce((a, b) => a + b);
          }
        }
      }

      if (val != null) {
        val = double.parse(val.toStringAsFixed(1));
        if (val > maxVal) maxVal = val;
      }

      points.add(
        DailyMetricPoint(
          label: _formatShortDate(date),
          value: val,
          unit: unit,
          gradientColors: colors,
          isPeak: false,
        ),
      );
    }

    if (maxVal > 0) {
      final peakIndex = points.indexWhere((p) => p.value == maxVal);
      if (peakIndex != -1) {
        final p = points[peakIndex];
        points[peakIndex] = DailyMetricPoint(
          label: p.label,
          value: p.value,
          unit: p.unit,
          gradientColors: p.gradientColors,
          isPeak: true,
        );
      }
    }

    return points;
  }

  bool get hasChartTelemetry =>
      !tripsError.value &&
      !tripsLoading.value &&
      chartData.any((p) => p.value != null);

  double get maxChartValue {
    final list = chartData;
    double maxV = 0.0;
    for (final item in list) {
      final v = item.value;
      if (v != null && v > maxV) maxV = v;
    }
    return maxV;
  }

  // --- CSV Export Generation (Matches Admin Panel Format Exactly) ---
  String generateCsvContent() {
    final type = selectedReportType.value;
    final buffer = StringBuffer();

    if (type == 'vehicle') {
      buffer.writeln('csv_analytics_vehicle_header'.tr);
      for (final v in filteredVehicles) {
        final fName = v.fleetName ?? '';
        final dName = v.depotName ?? '';
        final gps = v.gpsStatus != null ? FleetL10n.statusLabel(v.gpsStatus) : '';
        final spd = v.speedKmh != null ? v.speedKmh.toString() : '';
        buffer.writeln('"${v.registrationNumber}","${v.model}","${v.year ?? ''}","$fName","$dName","${FleetL10n.statusLabel(v.status)}","$gps","$spd"');
      }
    } else if (type == 'driver') {
      buffer.writeln('csv_analytics_driver_header'.tr);
      for (final d in filteredDrivers) {
        final lic = d.licenseNumber.isNotEmpty ? d.licenseNumber : d.badgeId;
        final bus = d.assignedVehicleReg ?? '';
        buffer.writeln('"${d.name}","$lic","$bus","${FleetL10n.statusLabel(d.status)}","${d.phone}","${d.licenseType}"');
      }
    } else if (type == 'trip') {
      buffer.writeln('csv_analytics_trip_header'.tr);
      for (final t in filteredTrips) {
        final veh = t.vehicle?.busNumber ?? t.vehicleId ?? '';
        final rName = t.route?.name ?? '';
        final dist = t.distanceKm.toString();
        final orig = t.origin;
        final dest = t.destination;
        buffer.writeln('"${t.id}","$veh","$rName","${FleetL10n.statusLabel(t.status)}","$dist","$orig","$dest"');
      }
    } else {
      buffer.writeln('csv_analytics_energy_header'.tr);
      for (final v in filteredVehicles) {
        final bat = v.batterySocPct != null ? '${v.batterySocPct}' : '';
        final eff = v.efficiency != null ? '${v.efficiency}' : '';
        final health = v.telematicsHealth ?? '';
        buffer.writeln('"${v.registrationNumber}","${FleetL10n.fuelTypeLabel(v.fuelType)}","$bat","$eff","$health"');
      }
    }

    return buffer.toString();
  }

  Future<void> exportReport() async {
    isExporting.value = true;
    try {
      final csvText = generateCsvContent();
      final type = selectedReportType.value;
      final fileName = 'vmovexa_${type}_report_${DateTime.now().millisecondsSinceEpoch}.csv';

      // Show bottom sheet with formatted preview, direct copy action, and export confirmation
      Get.bottomSheet(
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xFF10121A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: Color(0xFF2563EB), width: 1.5)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.file_download_done_rounded, color: Color(0xFF10B981), size: 22),
                      const SizedBox(width: 8),
                      Text(
                        'report_ready_for_export'.tr,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.grey, size: 20),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'file_name_label'.trParams({'name': fileName}),
                style: const TextStyle(color: Color(0xFF6366F1), fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              // CSV Preview Box
              Container(
                height: 120,
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF060709),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF1C1F2E)),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    csvText,
                    style: const TextStyle(color: Colors.white70, fontSize: 11, fontFamily: 'monospace'),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF6366F1)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.copy_rounded, color: Color(0xFF6366F1), size: 16),
                      label: Text('copy_to_clipboard'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF6366F1), fontSize: 12, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: csvText));
                        Get.back();
                        Get.snackbar(
                          'copied_to_clipboard'.tr,
                          'csv_copied_clipboard_msg'.tr,
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: const Color(0xFF10B981),
                          colorText: Colors.white,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.download_rounded, color: Colors.white, size: 16),
                      label: Text('save_csv_file'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                      onPressed: () async {
                        try {
                          File? savedFile;
                          for (final candidateDir in [
                            Directory('/storage/emulated/0/Download'),
                            Directory('/storage/emulated/0/Downloads'),
                            Directory.systemTemp,
                          ]) {
                            try {
                              if (!await candidateDir.exists() &&
                                  candidateDir.path != Directory.systemTemp.path) {
                                continue;
                              }
                              final f = File('${candidateDir.path}/$fileName');
                              await f.writeAsString(csvText);
                              savedFile = f;
                              break;
                            } catch (_) {}
                          }
                          if (savedFile == null) {
                            throw Exception('could_not_write_file'.tr);
                          }
                          Get.back();
                          Get.snackbar(
                            'report_exported'.tr,
                            'saved_to_path'.trParams({'path': savedFile.path}),
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: const Color(0xFF10B981),
                            colorText: Colors.white,
                            duration: const Duration(seconds: 4),
                          );
                        } catch (_) {
                          Clipboard.setData(ClipboardData(text: csvText));
                          Get.back();
                          Get.snackbar(
                            'csv_generated'.tr,
                            'exported_data_clipboard'.tr,
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: const Color(0xFF10B981),
                            colorText: Colors.white,
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      );
    } finally {
      isExporting.value = false;
    }
  }
}
