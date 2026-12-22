import 'package:get/get.dart';

class VehicleSlotModel {
  final String id;
  final String slotCode;
  final String slotName;
  final String vehicleId;
  final String? busNumber;
  final String? vehiclePlate;
  final String? vehicleModel;
  final String? vehicleType;
  final int? vehicleCapacity;
  final String? vehicleStatus;

  final String routeId;
  final String? routeName;
  final String? routeCode;
  final String? routeStartPoint;
  final String? routeEndPoint;
  final double? routeDistanceKm;

  final String? driverId;
  final String? driverName;
  final String? driverEmpId;
  final String? driverPhone;
  final String? driverStatus;

  final String? fleetId;
  final String? fleetName;
  final String? fleetCode;

  final String? depotId;
  final String? depotName;
  final String? depotCode;
  final String? depotCity;
  final String? depotAddress;

  final String shiftType;
  final String startTime;
  final String endTime;
  final String operatingDays;
  final int headwayMinutes;
  final String status;
  final String? notes;

  final String? effectiveFrom;
  final String? effectiveUntil;
  final String? createdAt;
  final String? updatedAt;
  final String? createdByName;
  final String? updatedByName;

  VehicleSlotModel({
    required this.id,
    required this.slotCode,
    required this.slotName,
    required this.vehicleId,
    this.busNumber,
    this.vehiclePlate,
    this.vehicleModel,
    this.vehicleType,
    this.vehicleCapacity,
    this.vehicleStatus,
    required this.routeId,
    this.routeName,
    this.routeCode,
    this.routeStartPoint,
    this.routeEndPoint,
    this.routeDistanceKm,
    this.driverId,
    this.driverName,
    this.driverEmpId,
    this.driverPhone,
    this.driverStatus,
    this.fleetId,
    this.fleetName,
    this.fleetCode,
    this.depotId,
    this.depotName,
    this.depotCode,
    this.depotCity,
    this.depotAddress,
    this.shiftType = 'morning_peak',
    this.startTime = '07:00',
    this.endTime = '11:30',
    this.operatingDays = 'ALL',
    this.headwayMinutes = 15,
    this.status = 'active',
    this.notes,
    this.effectiveFrom,
    this.effectiveUntil,
    this.createdAt,
    this.updatedAt,
    this.createdByName,
    this.updatedByName,
  });

  static String _shortTime(dynamic raw, String fallback) {
    final s = (raw ?? fallback).toString().trim();
    if (s.isEmpty) return fallback;
    return s.length >= 5 ? s.substring(0, 5) : s;
  }

  static String? _nonEmpty(dynamic raw) {
    if (raw == null) return null;
    final s = raw.toString().trim();
    return s.isEmpty ? null : s;
  }

  static double? _toDouble(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString());
  }

  static int? _toInt(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw.toString());
  }

  factory VehicleSlotModel.fromJson(Map<String, dynamic> json) {
    final vMap = json['vehicle'] is Map
        ? Map<String, dynamic>.from(json['vehicle'] as Map)
        : null;
    final rMap = json['route'] is Map
        ? Map<String, dynamic>.from(json['route'] as Map)
        : null;
    final dMap = json['driver'] is Map
        ? Map<String, dynamic>.from(json['driver'] as Map)
        : null;

    final rawDepot = json['depot'] ?? vMap?['depot'];
    final depotMap = rawDepot is Map ? Map<String, dynamic>.from(rawDepot) : null;

    final rawFleet = json['fleet'] ?? vMap?['fleet'];
    final fleetMap = rawFleet is Map ? Map<String, dynamic>.from(rawFleet) : null;

    final rawCreator = json['creator'];
    final creatorMap =
        rawCreator is Map ? Map<String, dynamic>.from(rawCreator) : null;
    final rawUpdater = json['updater'];
    final updaterMap =
        rawUpdater is Map ? Map<String, dynamic>.from(rawUpdater) : null;

    final vBus = _nonEmpty(vMap?['bus_number']) ?? _nonEmpty(json['bus_number']);
    final vPlate = _nonEmpty(vMap?['plate']) ??
        _nonEmpty(vMap?['registration_number']) ??
        _nonEmpty(json['vehicle_registration']);
    final bNum = vBus ?? vPlate;

    final rName = _nonEmpty(rMap?['name']) ??
        _nonEmpty(rMap?['route_name']) ??
        _nonEmpty(json['route_name']);
    final rCode = _nonEmpty(rMap?['code']) ??
        _nonEmpty(rMap?['route_code']) ??
        _nonEmpty(json['route_code']);

    final dName = _nonEmpty(dMap?['name']) ??
        _nonEmpty(dMap?['full_name']) ??
        _nonEmpty(json['driver_name']);

    final idVal = (json['id'] ?? json['_id'] ?? '').toString();
    final codeVal = _nonEmpty(json['slot_code']) ?? 'SLOT-$idVal';
    final nameVal = _nonEmpty(json['slot_name']) ?? codeVal;

    return VehicleSlotModel(
      id: idVal,
      slotCode: codeVal,
      slotName: nameVal,
      vehicleId:
          (json['vehicle_id'] ?? json['vehicleId'] ?? vMap?['id'] ?? '').toString(),
      busNumber: bNum,
      vehiclePlate: vPlate,
      vehicleModel: _nonEmpty(vMap?['model']),
      vehicleType: _nonEmpty(vMap?['vehicle_type']),
      vehicleCapacity: _toInt(vMap?['capacity']),
      vehicleStatus: _nonEmpty(vMap?['status']),
      routeId:
          (json['route_id'] ?? json['routeId'] ?? rMap?['id'] ?? '').toString(),
      routeName: rName,
      routeCode: rCode,
      routeStartPoint: _nonEmpty(rMap?['start_point']),
      routeEndPoint: _nonEmpty(rMap?['end_point']),
      routeDistanceKm: _toDouble(rMap?['distance_km']),
      driverId: _nonEmpty(json['driver_id'] ?? json['driverId'] ?? dMap?['id']),
      driverName: dName,
      driverEmpId: _nonEmpty(dMap?['emp_id']),
      driverPhone: _nonEmpty(dMap?['phone']),
      driverStatus: _nonEmpty(dMap?['status']),
      fleetId: _nonEmpty(fleetMap?['id'] ?? json['fleet_id']),
      fleetName: _nonEmpty(fleetMap?['name']),
      fleetCode: _nonEmpty(fleetMap?['code']),
      depotId: _nonEmpty(depotMap?['id'] ?? json['depot_id']),
      depotName: _nonEmpty(depotMap?['name']),
      depotCode: _nonEmpty(depotMap?['code']),
      depotCity: _nonEmpty(depotMap?['city']),
      depotAddress: _nonEmpty(depotMap?['address']),
      shiftType:
          (json['shift_type'] ?? 'morning_peak').toString().toLowerCase(),
      startTime: _shortTime(json['start_time'], '07:00'),
      endTime: _shortTime(json['end_time'], '11:30'),
      operatingDays: _nonEmpty(json['operating_days']) ?? 'ALL',
      headwayMinutes: _toInt(json['headway_minutes']) ?? 15,
      status: (json['status'] ?? 'active').toString().toLowerCase(),
      notes: _nonEmpty(json['notes']),
      effectiveFrom: _nonEmpty(json['effective_from']),
      effectiveUntil: _nonEmpty(json['effective_until']),
      createdAt: _nonEmpty(json['createdAt'] ?? json['created_at']),
      updatedAt: _nonEmpty(json['updatedAt'] ?? json['updated_at']),
      createdByName: _nonEmpty(creatorMap?['name']),
      updatedByName: _nonEmpty(updaterMap?['name']),
    );
  }

  /// Display vehicle identifier (matches Admin Panel: bus_number || plate)
  String get displayVehicleNumber =>
      (busNumber != null && busNumber!.isNotEmpty)
          ? busNumber!
          : (vehiclePlate != null && vehiclePlate!.isNotEmpty
              ? vehiclePlate!
              : '—');

  /// Overlap check matching frontend/utils/slotDisplay.js (`slotOverlapsHour`)
  bool overlapsHour(int hour) {
    final start = _timeMinutes(startTime);
    final end = _timeMinutes(endTime);
    if (start == null || end == null || start == end) return false;
    final hourStart = hour * 60;
    final hourEnd = hourStart + 60;
    return end > start
        ? start < hourEnd && end > hourStart
        : start < hourEnd || end > hourStart;
  }

  static int? _timeMinutes(String value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?$').firstMatch(value.trim());
    if (match == null) return null;
    final hours = int.tryParse(match.group(1)!);
    final minutes = int.tryParse(match.group(2)!);
    if (hours == null || minutes == null || hours >= 24 || minutes >= 60) {
      return null;
    }
    return hours * 60 + minutes;
  }

  /// Format HH:MM as 12-hour AM/PM (matches VehicleSlotDetailsPage.jsx)
  static String formatTime12h(String? timeStr) {
    if (timeStr == null || timeStr.trim().isEmpty) return '—';
    final clean = timeStr.trim().length >= 5
        ? timeStr.trim().substring(0, 5)
        : timeStr.trim();
    final parts = clean.split(':');
    if (parts.length < 2) return clean;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return clean;
    final period = h >= 12 ? 'pm_label'.tr : 'am_label'.tr;
    final displayH = h % 12 == 0 ? 12 : h % 12;
    return '$displayH:${m.toString().padLeft(2, '0')} $period';
  }

  /// Shift duration calculation matching ScheduleSlotPage.jsx
  static String calculateDuration(String start, String end) {
    final sMin = _timeMinutes(start);
    final eMin = _timeMinutes(end);
    if (sMin == null || eMin == null) return '—';
    final diff = eMin - sMin;
    if (diff <= 0) return '—';
    final h = diff ~/ 60;
    final m = diff % 60;
    final parts = <String>[
      if (h > 0) '${h}h',
      if (m > 0) '${m}m',
    ];
    return parts.isEmpty ? '0m' : parts.join(' ');
  }

  bool isDayActive(String dayKey) {
    if (operatingDays.trim().toUpperCase() == 'ALL') return true;
    final days = operatingDays
        .split(',')
        .map((d) => d.trim().toLowerCase())
        .where((d) => d.isNotEmpty)
        .toList();
    return days.contains(dayKey.toLowerCase());
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slot_code': slotCode,
      'slot_name': slotName,
      'vehicle_id': vehicleId,
      'route_id': routeId,
      if (driverId != null) 'driver_id': driverId,
      'shift_type': shiftType,
      'start_time': startTime,
      'end_time': endTime,
      'operating_days': operatingDays,
      'headway_minutes': headwayMinutes,
      'status': status,
      if (notes != null) 'notes': notes,
    };
  }
}

class SlotConflictResult {
  final bool hasConflict;
  final String? message;
  final Map<String, dynamic>? conflictingSlot;
  final List<dynamic> overlappingSlots;

  SlotConflictResult({
    required this.hasConflict,
    this.message,
    this.conflictingSlot,
    this.overlappingSlots = const [],
  });

  factory SlotConflictResult.fromJson(Map<String, dynamic> json) {
    final conflict = json['hasConflict'] == true ||
        json['conflict'] == true ||
        json['has_conflict'] == true ||
        (json['overlappingSlots'] is List &&
            (json['overlappingSlots'] as List).isNotEmpty);

    Map<String, dynamic>? firstConflict;
    if (json['conflictingSlot'] is Map) {
      firstConflict = Map<String, dynamic>.from(json['conflictingSlot'] as Map);
    } else if (json['overlappingSlots'] is List &&
        (json['overlappingSlots'] as List).isNotEmpty &&
        (json['overlappingSlots'] as List).first is Map) {
      firstConflict = Map<String, dynamic>.from(
        (json['overlappingSlots'] as List).first as Map,
      );
    }

    return SlotConflictResult(
      hasConflict: conflict,
      message: json['message']?.toString(),
      conflictingSlot: firstConflict,
      overlappingSlots: json['overlappingSlots'] is List
          ? json['overlappingSlots'] as List
          : (json['conflicts'] is List ? json['conflicts'] as List : []),
    );
  }
}
