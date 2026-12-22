import 'package:get/get.dart';

class FleetKpisModel {
  final int totalFleets;
  final int activeFleets;
  final int totalVehicles;
  final int activeVehicles;
  final int totalDrivers;
  final int activeDrivers;
  final int totalGps;
  final int onlineGps;
  final int openIncidents;
  final int activeTrips;

  FleetKpisModel({
    this.totalFleets = 0,
    this.activeFleets = 0,
    this.totalVehicles = 0,
    this.activeVehicles = 0,
    this.totalDrivers = 0,
    this.activeDrivers = 0,
    this.totalGps = 0,
    this.onlineGps = 0,
    this.openIncidents = 0,
    this.activeTrips = 0,
  });

  factory FleetKpisModel.fromJson(Map<String, dynamic> json) {
    return FleetKpisModel(
      totalFleets: _toInt(json['total_fleets'] ?? json['fleets'] ?? json['totalFleets']),
      activeFleets: _toInt(json['active_fleets'] ?? json['activeFleets']),
      totalVehicles: _toInt(json['total_vehicles'] ?? json['vehicles'] ?? json['totalVehicles']),
      activeVehicles: _toInt(json['active_vehicles'] ?? json['activeVehicles']),
      totalDrivers: _toInt(json['total_drivers'] ?? json['drivers'] ?? json['totalDrivers']),
      activeDrivers: _toInt(json['active_drivers'] ?? json['activeDrivers']),
      totalGps: _toInt(json['total_gps'] ?? json['gps'] ?? json['devices'] ?? json['totalGps']),
      onlineGps: _toInt(json['online_gps'] ?? json['onlineGps']),
      openIncidents: _toInt(json['open_incidents'] ?? json['incidents'] ?? json['openIncidents']),
      activeTrips: _toInt(json['active_trips'] ?? json['trips'] ?? json['activeTrips']),
    );
  }

  static int _toInt(dynamic val) {
    if (val == null) return 0;
    if (val is int) return val;
    final str = val.toString().trim();
    final match = RegExp(r'\d+').firstMatch(str);
    if (match != null) {
      return int.tryParse(match.group(0)!) ?? 0;
    }
    return int.tryParse(str) ?? 0;
  }
}

class FleetItemModel {
  final String id;
  final String name;
  final String description;
  final String status;
  final int vehicleCount;
  final int driverCount;
  final String? depotName;
  final dynamic depotId;
  final dynamic organizationId;
  final String fleetType;
  final String? email;
  final String? code;
  final String? updatedAt;

  FleetItemModel({
    required this.id,
    required this.name,
    this.description = '',
    this.status = 'active',
    this.vehicleCount = 0,
    this.driverCount = 0,
    this.depotName,
    this.depotId,
    this.organizationId,
    this.fleetType = '',
    this.email,
    this.code,
    this.updatedAt,
  });

  factory FleetItemModel.fromJson(Map<String, dynamic> json) {
    return FleetItemModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'unnamed_fleet'.tr,
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? 'active',
      vehicleCount: _toInt(json['vehicle_count'] ?? json['vehiclesCount'] ?? (json['vehicles'] is List ? json['vehicles'].length : 0)),
      driverCount: _toInt(json['driver_count'] ?? json['driversCount'] ?? (json['drivers'] is List ? json['drivers'].length : 0)),
      depotName: json['depot_name'] ?? json['depot']?['name'],
      depotId: json['depot_id'] ?? json['depotId'] ?? json['depot']?['id'],
      organizationId: json['organization_id'] ?? json['organizationId'] ?? json['organization']?['id'],
      fleetType: json['fleet_type']?.toString() ?? json['type']?.toString() ?? 'fleet_fallback_name'.tr,
      email: json['email']?.toString(),
      code: json['code']?.toString(),
      updatedAt: json['updated_at'] ?? json['updatedAt'] ?? json['created_at'],
    );
  }

  static int _toInt(dynamic val) {
    if (val == null) return 0;
    if (val is int) return val;
    final str = val.toString().trim();
    final match = RegExp(r'\d+').firstMatch(str);
    if (match != null) {
      return int.tryParse(match.group(0)!) ?? 0;
    }
    return int.tryParse(str) ?? 0;
  }
}

class OrganizationItemModel {
  final String id;
  final String name;
  final String code;

  OrganizationItemModel({
    required this.id,
    required this.name,
    this.code = '',
  });

  factory OrganizationItemModel.fromJson(Map<String, dynamic> json) {
    return OrganizationItemModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['company_name']?.toString() ?? 'organization'.tr,
      code: json['code']?.toString() ?? json['tenant_id']?.toString() ?? '',
    );
  }
}

class VehicleItemModel {
  final String id;
  final String registrationNumber;
  final String vin;
  final String make;
  final String model;
  final int? year;
  final int capacity;
  final String capacityLabel;
  final String vehicleType;
  final String fuelType;
  final String status;
  final dynamic fleetId;
  final String? fleetName;
  final dynamic depotId;
  final String? depotName;
  final dynamic organizationId;
  final String? organizationName;
  final dynamic assignedDriverId;
  final String? assignedDriverName;
  final dynamic routeId;
  final String? assignedRoute;
  final String? source;
  final String? destination;
  final int displaysCount;
  final int frontDisplays;
  final int leftDisplays;
  final int rightDisplays;
  final int rearDisplays;
  final int emergencyDisplays;
  final Map<String, String> hdmiOutputMapping;
  final String? gpsDeviceId;
  final List<FleetDocumentModel> documents;
  final List<String> photos;
  final double? speedKmh;
  final int? batterySocPct;
  final String? driverPhone;
  final String? driverEmpId;
  final String? routePolyline;
  final double? routeDistanceKm;
  final int? routeDurationMin;
  final double? startLatitude;
  final double? startLongitude;
  final String? edgeDeviceBoxId;
  final String? rejectionReason;
  final int? heading;
  final int? satellites;
  final String? lastTelemetryAt;
  final double? efficiency;
  final String? gpsStatus;
  final double? temperature;
  final String? telematicsHealth;
  final String? createdAt;
  final String? updatedAt;
  final Map<String, dynamic>? rawDriver;

  VehicleItemModel({
    required this.id,
    required this.registrationNumber,
    this.vin = '',
    this.make = '',
    this.model = '',
    this.year,
    this.capacity = 42,
    this.capacityLabel = '42 Seater',
    this.vehicleType = 'Non-Sleeper',
    this.fuelType = 'electric',
    this.status = 'active',
    this.fleetId,
    this.fleetName,
    this.depotId,
    this.depotName,
    this.organizationId,
    this.organizationName,
    this.assignedDriverId,
    this.assignedDriverName,
    this.routeId,
    this.assignedRoute,
    this.source,
    this.destination,
    this.displaysCount = 6,
    this.frontDisplays = 1,
    this.leftDisplays = 2,
    this.rightDisplays = 2,
    this.rearDisplays = 1,
    this.emergencyDisplays = 0,
    this.hdmiOutputMapping = const {
      'front': 'HDMI_1',
      'left': 'HDMI_2',
      'right': 'HDMI_3',
      'rear': 'HDMI_4',
    },
    this.gpsDeviceId,
    this.documents = const [],
    this.photos = const [],
    this.speedKmh,
    this.batterySocPct,
    this.driverPhone,
    this.driverEmpId,
    this.routePolyline,
    this.routeDistanceKm,
    this.routeDurationMin,
    this.startLatitude,
    this.startLongitude,
    this.edgeDeviceBoxId,
    this.rejectionReason,
    this.heading,
    this.satellites,
    this.lastTelemetryAt,
    this.efficiency,
    this.gpsStatus,
    this.temperature,
    this.telematicsHealth,
    this.createdAt,
    this.updatedAt,
    this.rawDriver,
  });

  factory VehicleItemModel.fromJson(Map<String, dynamic> json) {
    // Displays Layout calculation (matching AddVehiclePage.jsx)
    int frontD = 1;
    int leftD = 2;
    int rightD = 2;
    int rearD = 1;
    int emergD = 0;
    final hdmiMap = <String, String>{
      'front': 'HDMI_1',
      'left': 'HDMI_2',
      'right': 'HDMI_3',
      'rear': 'HDMI_4',
    };

    final rawLayout = json['display_layout'] ?? json['displayLayout'];
    if (rawLayout is Map) {
      final layout = Map<String, dynamic>.from(rawLayout);
      frontD = _toInt(layout['front'] ?? 1);
      leftD = _toInt(layout['left_side'] ?? layout['leftSide'] ?? 2);
      rightD = _toInt(layout['right_side'] ?? layout['rightSide'] ?? 2);
      rearD = _toInt(layout['rear'] ?? 1);
      emergD = _toInt(layout['emergency_exit'] ?? layout['emergencyExit'] ?? 0);

      final rawOutputs = layout['output_mapping'] ?? layout['outputMapping'];
      if (rawOutputs is List) {
        for (final item in rawOutputs) {
          if (item is Map) {
            final pos = (item['logicalPosition'] ?? item['logical_position'] ?? '').toString().trim();
            final port = (item['port'] ?? item['hdmiOutput'] ?? item['hdmi_output'] ?? '').toString().trim();
            if (hdmiMap.containsKey(pos) && port.isNotEmpty) {
              hdmiMap[pos] = port;
            }
          }
        }
      }
    } else if (json['displays_count'] != null) {
      final total = _toInt(json['displays_count']);
      final perSide = total > 0 ? (total ~/ 4).clamp(1, 10) : 2;
      frontD = 1;
      leftD = perSide;
      rightD = perSide;
      rearD = 1;
      emergD = 0;
    }

    final totalD = _toInt(json['displays_count'] ?? (frontD + leftD + rightD + rearD));

    // Compliance documents
    List<FleetDocumentModel> docs = [];
    if (json['documents'] is List) {
      docs = (json['documents'] as List)
          .whereType<Map>()
          .map((d) => FleetDocumentModel.fromJson(Map<String, dynamic>.from(d)))
          .toList();
    }

    // Bus photos
    List<String> photoList = [];
    final rawPhotos = json['photos'] ??
        json['bus_images'] ??
        json['bus_photos'] ??
        json['vehicle_photos'] ??
        json['vehicle_images'] ??
        json['images'];
    if (rawPhotos is List) {
      for (final p in rawPhotos) {
        if (p is Map) {
          final u = (p['url'] ?? p['file_url'] ?? p['filePath'] ?? p['path'] ?? '').toString();
          if (u.isNotEmpty && !photoList.contains(u)) photoList.add(u);
        } else if (p != null && p.toString().isNotEmpty) {
          final u = p.toString();
          if (!photoList.contains(u)) photoList.add(u);
        }
      }
    }
    // Also include any bus_photo from documents if not already in photoList
    for (final d in docs) {
      if (d.isBusPhoto || d.category.toLowerCase().contains('photo')) {
        if (d.url.isNotEmpty && !photoList.contains(d.url)) {
          photoList.add(d.url);
        }
      }
    }

    return VehicleItemModel(
      id: json['id']?.toString() ?? '',
      registrationNumber: json['registration_number']?.toString() ?? json['registrationNumber']?.toString() ?? json['bus_number']?.toString() ?? json['busNumber']?.toString() ?? 'na_short'.tr,
      vin: json['vin']?.toString() ?? json['chassis_number']?.toString() ?? json['chassisNumber']?.toString() ?? '',
      make: json['make']?.toString() ?? '',
      model: json['model']?.toString() ?? '',
      year: json['year'] is int ? json['year'] : int.tryParse(json['year']?.toString() ?? ''),
      capacity: _toInt(json['capacity']),
      capacityLabel: (json['capacity'] != null && json['capacity'].toString().trim().isNotEmpty)
          ? json['capacity'].toString().trim()
          : 'seats_42_default'.tr,
      vehicleType: json['vehicle_type']?.toString() ?? json['vehicleType']?.toString() ?? 'non_sleeper_type'.tr,
      fuelType: json['fuel_type']?.toString() ?? json['fuelType']?.toString() ?? 'electric',
      status: json['status']?.toString() ?? 'active',
      fleetId: json['fleet_id'] ?? json['fleetId'] ?? json['fleet']?['id'],
      fleetName: json['fleet_name'] ?? json['fleet']?['name'],
      depotId: json['depot_id'] ?? json['depotId'] ?? json['depot']?['id'],
      depotName: json['depot_name'] ?? json['depot']?['name'],
      organizationId: json['organization_id'] ?? json['organizationId'] ?? json['organization']?['id'] ?? json['fleet']?['organization_id'],
      organizationName: json['organization_name'] ?? json['organization']?['name'] ?? json['fleet']?['organization']?['name'],
      assignedDriverId: json['assigned_driver_id'] ?? json['driver_id'] ?? json['driver']?['id'],
      assignedDriverName: json['assigned_driver_name']?.toString() ??
          json['assignedDriverName']?.toString() ??
          json['driver']?['name']?.toString() ??
          json['driver']?['full_name']?.toString() ??
          json['driver']?['user']?['name']?.toString(),
      routeId: json['route_id'] ?? json['routeId'] ?? json['route']?['id'],
      assignedRoute: json['assigned_route'] ?? json['route']?['name'],
      source: json['source']?.toString() ?? json['route']?['start_point']?.toString() ?? '',
      destination: json['destination']?.toString() ?? json['route']?['end_point']?.toString() ?? '',
      displaysCount: totalD,
      frontDisplays: frontD,
      leftDisplays: leftD,
      rightDisplays: rightD,
      rearDisplays: rearD,
      emergencyDisplays: emergD,
      hdmiOutputMapping: hdmiMap,
      gpsDeviceId: json['edgeDevice']?['serial_number']?.toString() ??
          json['gpsDevice']?['serial_number']?.toString() ??
          json['gps_device_id']?.toString() ??
          (json['edge_device_id'] != null ? 'EDG-${json['edge_device_id']}' : null),
      documents: docs,
      photos: photoList,
      speedKmh: (json['speed_kmh'] ?? json['speed'] ?? json['last_speed']) != null ? double.tryParse((json['speed_kmh'] ?? json['speed'] ?? json['last_speed']).toString()) : null,
      batterySocPct: (json['battery_soc_pct'] ?? json['battery_level'] ?? json['battery']) != null ? int.tryParse((json['battery_soc_pct'] ?? json['battery_level'] ?? json['battery']).toString()) : null,
      driverPhone: json['driver_phone']?.toString() ??
          json['driverPhone']?.toString() ??
          json['driver']?['phone']?.toString() ??
          json['driver']?['phoneNumber']?.toString() ??
          json['driver']?['phone_number']?.toString() ??
          json['driver']?['mobile']?.toString() ??
          json['driver']?['contact_number']?.toString() ??
          json['driver']?['contactNumber']?.toString() ??
          json['driver']?['user']?['phone']?.toString() ??
          json['driver']?['user']?['mobile']?.toString(),
      driverEmpId: json['driver_emp_id']?.toString() ?? json['driver']?['emp_id']?.toString() ?? json['driver']?['badge_id']?.toString(),
      routePolyline: json['polyline']?.toString() ?? json['route']?['polyline']?.toString(),
      routeDistanceKm: (json['route_distance_km'] ?? json['route']?['distance_km'] ?? json['distance_km']) != null
          ? double.tryParse((json['route_distance_km'] ?? json['route']?['distance_km'] ?? json['distance_km']).toString())
          : null,
      routeDurationMin: (json['route_duration_min'] ?? json['route']?['total_duration_min'] ?? json['total_duration_min']) != null
          ? int.tryParse((json['route_duration_min'] ?? json['route']?['total_duration_min'] ?? json['total_duration_min']).toString())
          : null,
      startLatitude: (json['start_latitude'] ?? json['route']?['start_latitude'] ?? json['latitude'] ?? json['lat']) != null
          ? double.tryParse((json['start_latitude'] ?? json['route']?['start_latitude'] ?? json['latitude'] ?? json['lat']).toString())
          : null,
      startLongitude: (json['start_longitude'] ?? json['route']?['start_longitude'] ?? json['longitude'] ?? json['lng']) != null
          ? double.tryParse((json['start_longitude'] ?? json['route']?['start_longitude'] ?? json['longitude'] ?? json['lng']).toString())
          : null,
      edgeDeviceBoxId: json['box_id']?.toString() ?? json['edgeDevice']?['box_id']?.toString() ?? json['gpsDevice']?['box_id']?.toString() ?? json['gpsDevice']?['serial_number']?.toString(),
      rejectionReason: json['rejection_reason']?.toString() ?? json['rejectionReason']?.toString(),
      heading: (json['heading'] ?? json['bearing']) != null ? int.tryParse((json['heading'] ?? json['bearing']).toString()) : null,
      satellites: (json['satellites'] ?? json['sat_count']) != null ? int.tryParse((json['satellites'] ?? json['sat_count']).toString()) : null,
      lastTelemetryAt: json['last_telemetry_at']?.toString() ?? json['last_ping_at']?.toString(),
      efficiency: (json['efficiency'] ?? json['efficiency_percent']) != null
          ? double.tryParse((json['efficiency'] ?? json['efficiency_percent']).toString())
          : null,
      gpsStatus: json['gps_status']?.toString() ??
          json['gpsStatus']?.toString() ??
          json['gpsDevice']?['status']?.toString() ??
          json['edgeDevice']?['status']?.toString(),
      temperature: (json['temperature'] ?? json['temp_c']) != null
          ? double.tryParse((json['temperature'] ?? json['temp_c']).toString())
          : null,
      telematicsHealth: json['telematics_health']?.toString() ?? json['telematicsHealth']?.toString(),
      createdAt: json['created_at']?.toString() ?? json['createdAt']?.toString(),
      updatedAt: json['updated_at']?.toString() ?? json['updatedAt']?.toString(),
      rawDriver: json['driver'] is Map ? Map<String, dynamic>.from(json['driver'] as Map) : null,
    );
  }

  String get busNumber => registrationNumber;
  String get code => registrationNumber;

  static int _toInt(dynamic val) {
    if (val == null) return 0;
    if (val is int) return val;
    final str = val.toString().trim();
    final match = RegExp(r'\d+').firstMatch(str);
    if (match != null) {
      return int.tryParse(match.group(0)!) ?? 0;
    }
    return int.tryParse(str) ?? 0;
  }
}

class DriverItemModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String empId;
  final String badgeId;
  final String dob;
  final String gender;
  final String bloodGroup;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String country;
  final String? latitudeStr;
  final double? latitude;
  final double? longitude;
  final String placeId;
  final String emergencyContactName;
  final String emergencyContactRelation;
  final String emergencyContact;
  final String licenseNumber;
  final String licenseType;
  final String issueDate;
  final String dlExpiry;
  final String issuingAuthority;
  final String medicalFitnessValidUntil;
  final bool aadhaarVerified;
  final bool documentsVerified;
  final bool kycRejected;
  final String? rejectionReason;
  final String? fleetId;
  final String? fleetOperatorId;
  final String? depotId;
  final String depotName;
  final String? assignedBusId;
  final String? assignedVehicleReg;
  final String activeShift;
  final String joiningDate;
  final String experienceYears;
  final int totalTrips;
  final String notes;
  final String avatarUrl;
  final String status;
  final String userStatus;
  final double rating;
  final String dlStatus;
  final String verifierName;
  final String creatorName;
  final String createdById;
  final String updaterName;
  final String updatedById;
  final String createdAt;
  final String updatedAt;
  final List<FleetDocumentModel> documents;

  DriverItemModel({
    required this.id,
    required this.name,
    this.phone = '',
    this.email = '',
    this.empId = '',
    this.badgeId = '',
    this.dob = '',
    this.gender = '',
    this.bloodGroup = '',
    this.address = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
    this.country = 'India',
    this.latitudeStr,
    this.latitude,
    this.longitude,
    this.placeId = '',
    this.emergencyContactName = '',
    this.emergencyContactRelation = '',
    this.emergencyContact = '',
    this.licenseNumber = '',
    this.licenseType = 'Commercial Heavy (HMV)',
    this.issueDate = '',
    this.dlExpiry = '',
    this.issuingAuthority = '',
    this.medicalFitnessValidUntil = '',
    this.aadhaarVerified = false,
    this.documentsVerified = false,
    this.kycRejected = false,
    this.rejectionReason,
    this.fleetId,
    this.fleetOperatorId,
    this.depotId,
    this.depotName = '',
    this.assignedBusId,
    this.assignedVehicleReg,
    this.activeShift = '',
    this.joiningDate = '',
    this.experienceYears = '',
    this.totalTrips = 0,
    this.notes = '',
    this.avatarUrl = '',
    this.status = 'available',
    this.userStatus = '',
    this.rating = 5.0,
    this.dlStatus = 'valid',
    this.verifierName = '',
    this.creatorName = '',
    this.createdById = '',
    this.updaterName = '',
    this.updatedById = '',
    this.createdAt = '',
    this.updatedAt = '',
    this.documents = const [],
  });

  bool get isRejected =>
      kycRejected ||
      status.toLowerCase() == 'rejected' ||
      (rejectionReason != null && rejectionReason!.trim().isNotEmpty);
  bool get isVerified => !isRejected && (documentsVerified || aadhaarVerified);
  bool get isPendingApproval =>
      !isRejected && (status.toLowerCase() == 'pending_approval' || status.toLowerCase() == 'pending');
  bool get isOnDuty => status.toLowerCase() == 'on_duty' || status.toLowerCase() == 'on duty';
  bool get isAvailable => status.toLowerCase() == 'available' || status.toLowerCase() == 'active';
  bool get isOffDuty => status.toLowerCase() == 'off_duty' || status.toLowerCase() == 'off duty';
  bool get isComplianceBlocked => status.toLowerCase() == 'compliance_blocked';

  String get displayBadgeId =>
      badgeId.isNotEmpty ? badgeId : (empId.isNotEmpty ? empId : (id.isNotEmpty ? id : '—'));

  String get displayBus {
    if (assignedVehicleReg != null && assignedVehicleReg!.trim().isNotEmpty) {
      return assignedVehicleReg!;
    }
    if (assignedBusId != null && assignedBusId!.trim().isNotEmpty) {
      return '${'bus_hash_prefix'.tr} #${assignedBusId!}';
    }
    return 'unassigned'.tr;
  }

  String get displayDepot => depotName.isNotEmpty ? depotName : '—';
  String get displayShift => activeShift.isNotEmpty ? activeShift : 'general_shift'.tr;

  factory DriverItemModel.fromJson(Map<String, dynamic> json) {
    List<FleetDocumentModel> docs = [];
    if (json['documents'] is List) {
      docs = (json['documents'] as List)
          .whereType<Map>()
          .map((d) => FleetDocumentModel.fromJson(Map<String, dynamic>.from(d)))
          .toList();
    } else if (json['docs'] is List) {
      docs = (json['docs'] as List)
          .whereType<Map>()
          .map((d) => FleetDocumentModel.fromJson(Map<String, dynamic>.from(d)))
          .toList();
    }

    final rawAadhaar = json['aadhaar_verified'] ?? json['aadhaarVerified'];
    final rawDocsVerified = json['documents_verified'] ?? json['documentsVerified'] ?? json['verified'];
    final isAadhaar = rawAadhaar == true || rawAadhaar == 1 || rawAadhaar?.toString() == 'true';
    final isDocsVer = rawDocsVerified == true || rawDocsVerified == 1 || rawDocsVerified?.toString() == 'true';

    final rawNotes = json['notes']?.toString() ?? '';
    String? rejReason = json['rejection_reason']?.toString() ?? json['rejectionReason']?.toString();
    if ((rejReason == null || rejReason.trim().isEmpty) && rawNotes.isNotEmpty) {
      final m = RegExp(r'\[Rejection Reason\]:\s*([^\n\r]+)', caseSensitive: false).firstMatch(rawNotes);
      if (m != null) rejReason = m.group(1)?.trim();
    }

    final isKycRej = json['kyc_rejected'] == true ||
        json['kycRejected'] == true ||
        (rejReason != null && rejReason.trim().isNotEmpty && !isDocsVer);

    // Extract depot name
    String dName = '';
    if (json['depot'] is Map) {
      dName = json['depot']['name']?.toString() ?? json['depot']['code']?.toString() ?? '';
    } else if (json['depot'] is String && double.tryParse(json['depot'].toString()) == null) {
      dName = json['depot'].toString();
    } else {
      dName = json['depot_name']?.toString() ?? json['depotName']?.toString() ?? '';
    }

    // Extract bus reg / number
    String? busReg;
    if (json['assignedBus'] is Map) {
      busReg = json['assignedBus']['bus_number']?.toString() ??
          json['assignedBus']['busNumber']?.toString() ??
          json['assignedBus']['registration_number']?.toString();
    } else if (json['vehicle'] is Map) {
      busReg = json['vehicle']['registration_number']?.toString() ?? json['vehicle']['bus_number']?.toString();
    }
    busReg ??= json['assigned_bus_number']?.toString() ??
        json['assignedBusNumber']?.toString() ??
        json['assigned_bus_no']?.toString() ??
        json['assigned_vehicle_reg']?.toString() ??
        (json['assignedBus'] is String &&
                json['assignedBus'].toString().trim().isNotEmpty &&
                double.tryParse(json['assignedBus'].toString()) == null
            ? json['assignedBus'].toString()
            : null);

    final verifier = json['verifier'] is Map ? Map<String, dynamic>.from(json['verifier'] as Map) : null;
    final creator = json['creator'] is Map ? Map<String, dynamic>.from(json['creator'] as Map) : null;
    final updater = json['updater'] is Map ? Map<String, dynamic>.from(json['updater'] as Map) : null;
    final createdAtStr = json['created_at']?.toString() ?? json['createdAt']?.toString() ?? '';
    final updatedAtStr = json['updated_at']?.toString() ?? json['updatedAt']?.toString() ?? '';
    final joiningStr = json['joining_date']?.toString() ?? json['joiningDate']?.toString() ?? createdAtStr;

    return DriverItemModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['full_name']?.toString() ?? json['user']?['name']?.toString() ?? 'unnamed_driver'.tr,
      phone: json['phone']?.toString() ?? json['user']?['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? json['user']?['email']?.toString() ?? '',
      empId: json['emp_id']?.toString() ?? json['empId']?.toString() ?? '',
      badgeId: json['badge_id']?.toString() ?? json['badgeId']?.toString() ?? json['code']?.toString() ?? '',
      dob: json['dob']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      bloodGroup: json['blood_group']?.toString() ?? json['bloodGroup']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? '',
      country: json['country']?.toString() ?? 'India',
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      placeId: json['place_id']?.toString() ?? json['placeId']?.toString() ?? '',
      emergencyContactName: json['emergency_contact_name']?.toString() ?? json['emergencyContactName']?.toString() ?? '',
      emergencyContactRelation: json['emergency_contact_relation']?.toString() ?? json['emergencyContactRelation']?.toString() ?? '',
      emergencyContact: json['emergency_contact']?.toString() ?? json['emergencyContact']?.toString() ?? '',
      licenseNumber: json['license_number']?.toString() ?? json['licenseNumber']?.toString() ?? json['dl_number']?.toString() ?? json['dlNumber']?.toString() ?? '',
      licenseType: json['license_type']?.toString() ?? json['licenseType']?.toString() ?? 'Commercial Heavy (HMV)',
      issueDate: json['issue_date']?.toString() ?? json['issueDate']?.toString() ?? '',
      dlExpiry: json['license_expiry']?.toString() ?? json['licenseExpiry']?.toString() ?? json['dl_expiry']?.toString() ?? json['dlExpiry']?.toString() ?? '',
      issuingAuthority: json['issuing_authority']?.toString() ?? json['issuingAuthority']?.toString() ?? '',
      medicalFitnessValidUntil: json['medical_fitness_valid_until']?.toString() ?? json['medicalFitnessValidUntil']?.toString() ?? '',
      aadhaarVerified: isAadhaar,
      documentsVerified: isDocsVer,
      kycRejected: isKycRej,
      rejectionReason: rejReason,
      fleetId: json['fleet_id']?.toString() ?? json['fleetId']?.toString() ?? (json['fleet'] is Map ? json['fleet']['id']?.toString() : null),
      fleetOperatorId: json['fleet_operator_id']?.toString() ?? json['fleetOperatorId']?.toString(),
      depotId: json['depot_id']?.toString() ?? json['depotId']?.toString() ?? (json['depot'] is Map ? json['depot']['id']?.toString() : null),
      depotName: dName,
      assignedBusId: json['assigned_bus_id']?.toString() ?? json['assignedBusId']?.toString() ?? json['vehicle_id']?.toString() ?? (json['assignedBus'] is Map ? json['assignedBus']['id']?.toString() : null),
      assignedVehicleReg: busReg,
      activeShift: json['active_shift']?.toString() ?? json['activeShift']?.toString() ?? '',
      joiningDate: joiningStr,
      experienceYears: json['experience_years']?.toString() ?? json['experienceYears']?.toString() ?? '',
      totalTrips: int.tryParse((json['total_trips'] ?? json['totalTrips'] ?? 0).toString()) ?? 0,
      notes: rawNotes,
      avatarUrl: json['avatar_url']?.toString() ?? json['avatarUrl']?.toString() ?? json['avatar']?.toString() ?? json['user']?['avatar_url']?.toString() ?? '',
      status: json['status']?.toString() ?? 'available',
      userStatus: (json['user'] is Map ? json['user']['status']?.toString() : json['user_status']?.toString()) ?? '',
      rating: json['rating'] != null ? (double.tryParse(json['rating'].toString()) ?? 5.0) : 5.0,
      dlStatus: json['dl_status']?.toString() ?? json['dlStatus']?.toString() ?? 'valid',
      verifierName: (verifier?['name'] ?? verifier?['email'] ?? '').toString(),
      creatorName: (creator?['name'] ?? creator?['email'] ?? '').toString(),
      createdById: (json['created_by'] ?? json['createdBy'] ?? '').toString(),
      updaterName: (updater?['name'] ?? updater?['email'] ?? '').toString(),
      updatedById: (json['updated_by'] ?? json['updatedBy'] ?? '').toString(),
      createdAt: createdAtStr,
      updatedAt: updatedAtStr,
      documents: docs,
    );
  }
}

class DepotItemModel {
  final dynamic id;
  final String name;
  final String code;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String country;
  final int capacity;
  final int vehicleCount;
  final int currentParked;
  final int evChargers;
  final int maintenanceBays;
  final int washingBays;
  final String depotType;
  final String status;
  final List<String> fuelTypes;
  final List<String> amenities;
  final double? latitude;
  final double? longitude;
  final int geofenceRadius;
  final String contactPerson;
  final String contactPhone;
  final String emergencyPhone;
  final String email;
  final String operatingHours;
  final dynamic assignedOperatorId;
  final String createdAt;
  final String updatedAt;

  DepotItemModel({
    required this.id,
    required this.name,
    this.code = '',
    this.address = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
    this.country = 'India',
    this.capacity = 0,
    this.vehicleCount = 0,
    this.currentParked = 0,
    this.evChargers = 0,
    this.maintenanceBays = 0,
    this.washingBays = 0,
    this.depotType = 'main_terminal',
    this.status = 'operational',
    this.fuelTypes = const [],
    this.amenities = const [],
    this.latitude,
    this.longitude,
    this.geofenceRadius = 300,
    this.contactPerson = '',
    this.contactPhone = '',
    this.emergencyPhone = '',
    this.email = '',
    this.operatingHours = '24x7',
    this.assignedOperatorId,
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory DepotItemModel.fromJson(Map<String, dynamic> json) {
    // Parse fuel types
    List<String> parsedFuels = [];
    final rawFuels = json['fuel_types'] ?? json['fuelTypes'];
    if (rawFuels is List) {
      parsedFuels = rawFuels.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
    } else if (rawFuels is String && rawFuels.isNotEmpty) {
      parsedFuels = rawFuels.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }

    // Parse amenities
    List<String> parsedAmenities = [];
    final rawAmenities = json['amenities'];
    if (rawAmenities is List) {
      parsedAmenities = rawAmenities.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
    } else if (rawAmenities is String && rawAmenities.isNotEmpty) {
      parsedAmenities = rawAmenities.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }

    final cap = _toInt(json['capacity']);
    final vCount = _toInt(json['vehicle_count'] ?? json['vehiclesCount'] ?? json['vehicles_count'] ?? json['vehicleCount']);
    final parked = _toInt(json['current_parked'] ?? json['currentParked'] ?? vCount);

    return DepotItemModel(
      id: json['id'],
      name: json['name']?.toString() ?? json['code']?.toString() ?? 'fleet_depot_numbered'.trParams({'id': '${json['id']}'}),
      code: json['code']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? '',
      country: json['country']?.toString() ?? 'India',
      capacity: cap,
      vehicleCount: vCount,
      currentParked: parked,
      evChargers: _toInt(json['ev_chargers'] ?? json['evChargers']),
      maintenanceBays: _toInt(json['maintenance_bays'] ?? json['maintenanceBays']),
      washingBays: _toInt(json['washing_bays'] ?? json['washingBays']),
      depotType: json['depot_type']?.toString() ?? json['depotType']?.toString() ?? 'main_terminal',
      status: json['status']?.toString() ?? 'operational',
      fuelTypes: parsedFuels,
      amenities: parsedAmenities,
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      geofenceRadius: _toInt(json['geofence_radius'] ?? json['geofenceRadius'] ?? 300),
      contactPerson: json['contact_person']?.toString() ?? json['contactPerson']?.toString() ?? json['contact_name']?.toString() ?? '',
      contactPhone: json['contact_phone']?.toString() ?? json['contactPhone']?.toString() ?? '',
      emergencyPhone: json['emergency_phone']?.toString() ?? json['emergencyPhone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      operatingHours: json['operating_hours']?.toString() ?? json['operatingHours']?.toString() ?? '24x7',
      assignedOperatorId: json['assigned_operator_id'] ?? json['assignedOperatorId'],
      createdAt: json['created_at']?.toString() ?? json['createdAt']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? json['updatedAt']?.toString() ?? '',
    );
  }

  String get displayCode => code.isNotEmpty ? code : 'DEP-$id';

  bool get isOperational => status.toLowerCase() == 'operational';
  bool get isClosed => status.toLowerCase() == 'closed';
  bool get isMaintenance => status.toLowerCase() == 'maintenance';

  int get fillPercentage {
    if (capacity <= 0) return 0;
    return ((currentParked / capacity) * 100).clamp(0, 100).round();
  }

  String get displayType {
    switch (depotType.toLowerCase()) {
      case 'main_terminal':
        return 'main_operating_terminal'.tr;
      case 'sub_depot':
        return 'sub_depot_outstation'.tr;
      case 'maintenance_yard':
        return 'heavy_maintenance_yard'.tr;
      case 'parking_lot':
        return 'night_stabling_lot'.tr;
      default:
        return depotType.replaceAll('_', ' ').toUpperCase();
    }
  }

  static int _toInt(dynamic val) {
    if (val == null) return 0;
    if (val is int) return val;
    final str = val.toString().trim();
    final match = RegExp(r'\d+').firstMatch(str);
    if (match != null) {
      return int.tryParse(match.group(0)!) ?? 0;
    }
    return int.tryParse(str) ?? 0;
  }
}

class FleetDocumentModel {
  final String name;
  final String category;
  final String purpose;
  final String url;
  final String? localPath;
  final String uploadedAt;
  final bool hasServerUploadDate;
  final bool isUploading;
  final String? docType;
  final String? approvalStatus;
  final bool verified;
  final String? formattedSize;

  bool get isBusPhoto =>
      (docType ?? '').toLowerCase() == 'bus_photo' ||
      category.toLowerCase() == 'bus_photo' ||
      purpose.toLowerCase() == 'bus_photo';

  FleetDocumentModel({
    required this.name,
    required this.category,
    required this.purpose,
    required this.url,
    this.localPath,
    String? uploadedAt,
    this.hasServerUploadDate = true,
    this.isUploading = false,
    this.docType,
    this.approvalStatus = 'approved',
    this.verified = false,
    this.formattedSize,
  }) : uploadedAt = uploadedAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'purpose': purpose,
      'url': url,
      'uploadedAt': uploadedAt,
      if (docType != null) 'doc_type': docType,
      if (approvalStatus != null) 'approval_status': approvalStatus,
    };
  }

  factory FleetDocumentModel.fromJson(Map<String, dynamic> json) {
    final dType = json['doc_type']?.toString() ??
        json['docType']?.toString() ??
        json['doc_subtype']?.toString() ??
        json['category']?.toString();
    final serverDate = json['uploadedAt']?.toString() ??
        json['uploaded_at']?.toString() ??
        json['uploaded_on']?.toString() ??
        json['created_at']?.toString();
    final rawName = json['name'] ??
        json['doc_name'] ??
        json['file_name'] ??
        json['originalName'] ??
        json['purpose'];
    final rawApproval = json['approval_status']?.toString() ??
        json['approvalStatus']?.toString() ??
        json['verification_status']?.toString();
    final isVer = json['verified'] == true ||
        json['is_verified'] == true ||
        rawApproval?.toLowerCase() == 'verified' ||
        rawApproval?.toLowerCase() == 'approved';

    String? fSize = json['formattedSize']?.toString();
    if (fSize == null || fSize.isEmpty) {
      final rawSize = json['size'] ?? json['file_size'];
      final numSize = rawSize != null ? double.tryParse(rawSize.toString()) : null;
      if (numSize != null && numSize > 0) {
        fSize = '${(numSize / 1024).toStringAsFixed(1)} ${'fleet_unit_kb'.tr}';
      }
    }

    return FleetDocumentModel(
      name: rawName?.toString() ??
          (dType != null ? dType.replaceAll('_', ' ').toUpperCase() : 'fleet_doc_fallback'.tr),
      category: json['category']?.toString() ?? dType ?? 'fleet_doc_kyc_fallback'.tr,
      purpose: json['purpose']?.toString() ?? json['category']?.toString() ?? 'fleet_doc_kyc_fallback'.tr,
      url: json['url']?.toString() ??
          json['file_url']?.toString() ??
          json['filePath']?.toString() ??
          '',
      uploadedAt: serverDate,
      hasServerUploadDate: serverDate != null && serverDate.trim().isNotEmpty,
      docType: dType,
      approvalStatus: rawApproval ?? (isVer ? 'approved' : 'pending'),
      verified: isVer,
      formattedSize: fSize,
    );
  }

  FleetDocumentModel copyWith({
    String? name,
    String? category,
    String? purpose,
    String? url,
    String? localPath,
    String? uploadedAt,
    bool? isUploading,
    String? docType,
    String? approvalStatus,
  }) {
    return FleetDocumentModel(
      name: name ?? this.name,
      category: category ?? this.category,
      purpose: purpose ?? this.purpose,
      url: url ?? this.url,
      localPath: localPath ?? this.localPath,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      isUploading: isUploading ?? this.isUploading,
      docType: docType ?? this.docType,
      approvalStatus: approvalStatus ?? this.approvalStatus,
    );
  }
}

class FleetDetailModel {
  final String id;
  final String name;
  final String code;
  final String description;
  final String fleetType;
  final String contactPerson;
  final String email;
  final String phone;
  final String designation;
  final String department;
  final String timeZone;
  final String location;
  final String workingHours;
  final int assignedBuses;
  final int activeDriversCount;
  final String status;
  final String logoUrl;
  final String depotName;
  final dynamic depotId;
  final List<FleetDocumentModel> documents;
  final String createdAt;
  final String updatedAt;

  FleetDetailModel({
    required this.id,
    required this.name,
    this.code = '',
    this.description = '',
    this.fleetType = 'Intracity Transit',
    this.contactPerson = '',
    this.email = '',
    this.phone = '',
    this.designation = 'Fleet Operator Lead',
    this.department = 'Transit Operations',
    this.timeZone = 'Asia/Kolkata (IST)',
    this.location = 'Bangalore Central Hub',
    this.workingHours = '05:00 AM - 11:30 PM',
    this.assignedBuses = 0,
    this.activeDriversCount = 0,
    this.status = 'active',
    this.logoUrl = '',
    this.depotName = 'Central Base Depot',
    this.depotId,
    this.documents = const [],
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory FleetDetailModel.fromJson(Map<String, dynamic> json) {
    String rawDepotName = 'central_base_depot'.tr;
    dynamic rawDepotId;
    if (json['depot'] is Map) {
      final d = Map<String, dynamic>.from(json['depot'] as Map);
      rawDepotName = (d['name'] ?? d['code'] ?? 'central_base_depot'.tr).toString();
      rawDepotId = d['id'];
    } else if (json['depot_name'] != null) {
      rawDepotName = json['depot_name'].toString();
    } else if (json['depot'] != null) {
      rawDepotName = json['depot'].toString();
    }
    if (json['depot_id'] != null) rawDepotId = json['depot_id'];
    if (json['depotId'] != null) rawDepotId = json['depotId'];

    List<FleetDocumentModel> docs = [];
    if (json['documents'] is List) {
      docs = (json['documents'] as List)
          .whereType<Map>()
          .map((d) => FleetDocumentModel.fromJson(Map<String, dynamic>.from(d)))
          .toList();
    }

    final idStr = json['id']?.toString() ?? '';
    final codeStr = json['code']?.toString() ?? (idStr.isNotEmpty ? 'FLT-$idStr' : 'FLT-001');

    return FleetDetailModel(
      id: idStr,
      name: json['name']?.toString() ?? 'fleet_unnamed_fallback'.tr,
      code: codeStr,
      description: json['description']?.toString() ?? '',
      fleetType: json['fleet_type']?.toString() ?? json['fleetType']?.toString() ?? 'Intracity Transit',
      contactPerson: json['contact_person']?.toString() ?? json['contactPerson']?.toString() ?? json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      designation: json['designation']?.toString() ?? 'default_designation_lead'.tr,
      department: json['department']?.toString() ?? 'default_dept_transit'.tr,
      timeZone: json['time_zone']?.toString() ?? json['timezone']?.toString() ?? 'tz_asia_kolkata'.tr,
      location: json['location']?.toString() ?? json['city']?.toString() ?? 'default_hub_location'.tr,
      workingHours: json['working_hours']?.toString() ?? json['workingHours']?.toString() ?? '05:00 AM - 11:30 PM',
      assignedBuses: _toInt(json['assigned_buses'] ?? json['assignedBuses'] ?? json['vehicle_count'] ?? json['vehiclesCount']),
      activeDriversCount: _toInt(json['active_drivers_count'] ?? json['activeDriversCount'] ?? json['driver_count'] ?? json['driversCount']),
      status: json['status']?.toString() ?? 'active',
      logoUrl: (json['logo_url'] ?? json['logoUrl'] ?? json['avatarUrl'] ?? json['avatar_url'] ?? '').toString(),
      depotName: rawDepotName,
      depotId: rawDepotId,
      documents: docs,
      createdAt: json['created_at']?.toString() ?? json['createdAt']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? json['updatedAt']?.toString() ?? '',
    );
  }

  static int _toInt(dynamic val) {
    if (val == null) return 0;
    if (val is int) return val;
    final str = val.toString().trim();
    final match = RegExp(r'\d+').firstMatch(str);
    if (match != null) {
      return int.tryParse(match.group(0)!) ?? 0;
    }
    return int.tryParse(str) ?? 0;
  }
}

class RouteStopModel {
  final dynamic id;
  final String name;
  final String address;
  final String fullAddress;
  final String? city;
  final String? state;
  final String? pincode;
  final String? country;
  final String type;
  final double? latitude;
  final double? longitude;
  final int sequence;
  final String eta;
  final double distanceKm;
  final int geofenceRadius;
  final String haltReason;

  RouteStopModel({
    required this.id,
    required this.name,
    this.address = '',
    this.fullAddress = '',
    this.city,
    this.state,
    this.pincode,
    this.country,
    this.type = 'waypoint',
    this.latitude,
    this.longitude,
    this.sequence = 1,
    this.eta = '',
    this.distanceKm = 0.0,
    this.geofenceRadius = 50,
    this.haltReason = '',
  });

  factory RouteStopModel.fromJson(Map<String, dynamic> json) {
    return RouteStopModel(
      id: json['id'] ?? 'stop-${DateTime.now().millisecondsSinceEpoch}',
      name: (json['name'] ?? '').toString(),
      address: (json['address'] ?? json['full_address'] ?? '').toString(),
      fullAddress: (json['full_address'] ?? json['address'] ?? '').toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      pincode: json['pincode']?.toString(),
      country: json['country']?.toString(),
      type: (json['type'] ?? 'waypoint').toString(),
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      sequence: json['sequence'] != null ? int.tryParse(json['sequence'].toString()) ?? 1 : 1,
      eta: (json['eta'] ?? '').toString(),
      distanceKm: json['distance_km'] != null ? double.tryParse(json['distance_km'].toString()) ?? 0.0 : 0.0,
      geofenceRadius: json['geofence_radius'] != null ? int.tryParse(json['geofence_radius'].toString()) ?? 50 : 50,
      haltReason: (json['halt_reason'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      if (address.isNotEmpty) 'address': address,
      if (fullAddress.isNotEmpty) 'full_address': fullAddress,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (pincode != null) 'pincode': pincode,
      if (country != null) 'country': country,
      'type': type,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'sequence': sequence,
      if (eta.isNotEmpty) 'eta': eta,
      if (distanceKm > 0) 'distance_km': distanceKm,
      'geofence_radius': geofenceRadius,
      if (haltReason.isNotEmpty) 'halt_reason': haltReason,
    };
  }
}

class RouteAssignmentModel {
  final dynamic id;
  final dynamic vehicleId;
  final String vehicleRegNo;
  final String vehicleModel;
  final String vehicleStatus;
  final String shift;
  final String status;
  final String notes;
  final String createdAt;

  RouteAssignmentModel({
    required this.id,
    required this.vehicleId,
    this.vehicleRegNo = '',
    this.vehicleModel = '',
    this.vehicleStatus = '',
    this.shift = 'Full Day',
    this.status = 'active',
    this.notes = '',
    this.createdAt = '',
  });

  factory RouteAssignmentModel.fromJson(Map<String, dynamic> json) {
    String regNo = '';
    String model = '';
    String vehStatus = '';
    if (json['vehicle'] is Map) {
      final v = json['vehicle'] as Map<String, dynamic>;
      regNo = (v['bus_number'] ?? v['registration_number'] ?? v['reg_no'] ?? '').toString();
      model = (v['model'] ?? v['make'] ?? '').toString();
      vehStatus = (v['status'] ?? '').toString();
    } else {
      regNo = (json['bus_number'] ?? json['vehicle_reg_no'] ?? json['registration_number'] ?? '').toString();
      model = (json['vehicle_model'] ?? json['model'] ?? '').toString();
      vehStatus = (json['vehicle_status'] ?? json['vehicleStatus'] ?? '').toString();
    }

    return RouteAssignmentModel(
      id: json['id'],
      vehicleId: json['vehicle_id'] ?? (json['vehicle'] is Map ? json['vehicle']['id'] : null),
      vehicleRegNo: regNo.isNotEmpty ? regNo : 'fleet_vehicle_numbered'.trParams({'id': '${json['vehicle_id']}'}),
      vehicleModel: model,
      vehicleStatus: vehStatus,
      shift: (json['shift'] ?? 'Full Day').toString(),
      status: (json['status'] ?? 'active').toString(),
      notes: (json['notes'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }

  bool get isActive => status.toLowerCase() == 'active';
  bool get isPendingApproval => status.toLowerCase() == 'pending_approval' || status.toLowerCase() == 'pending';
}

class RouteItemModel {
  final dynamic id;
  final String name;
  final String code;
  final String startPoint;
  final double? startLatitude;
  final double? startLongitude;
  final String? startCity;
  final String? startState;
  final String? startPincode;
  final String? startCountry;
  final String? startFullAddress;
  final String endPoint;
  final double? endLatitude;
  final double? endLongitude;
  final String? endCity;
  final String? endState;
  final String? endPincode;
  final String? endCountry;
  final String? endFullAddress;
  final double totalDistanceKm;
  final int totalDurationMin;
  final String? polyline;
  final String status;
  final List<RouteStopModel> stops;
  final List<RouteAssignmentModel> assignments;
  final int scheduledBusesCount;
  final String? creatorName;
  final String? creatorEmail;
  final String? createdAt;
  final String? updatedAt;

  RouteItemModel({
    required this.id,
    required this.name,
    this.code = '',
    this.startPoint = '',
    this.startLatitude,
    this.startLongitude,
    this.startCity,
    this.startState,
    this.startPincode,
    this.startCountry,
    this.startFullAddress,
    this.endPoint = '',
    this.endLatitude,
    this.endLongitude,
    this.endCity,
    this.endState,
    this.endPincode,
    this.endCountry,
    this.endFullAddress,
    this.totalDistanceKm = 0.0,
    this.totalDurationMin = 0,
    this.polyline,
    this.status = 'active',
    this.stops = const [],
    this.assignments = const [],
    this.scheduledBusesCount = 0,
    this.creatorName,
    this.creatorEmail,
    this.createdAt,
    this.updatedAt,
  });

  // Backwards compatibility getters
  double get distanceKm => totalDistanceKm;
  String get origin => startPoint;
  String get destination => endPoint;
  String get originDisplay => startPoint.isNotEmpty ? startPoint : 'origin_label'.tr;
  String get destinationDisplay => endPoint.isNotEmpty ? endPoint : 'destination_label'.tr;
  String get displayCode => code.isNotEmpty ? code : 'RTE-$id';
  bool get isActive => status.toLowerCase() == 'active';
  bool get isPending => status.toLowerCase() == 'pending_approval' || status.toLowerCase() == 'pending';
  bool get isRejected => status.toLowerCase() == 'rejected';
  int get stopsCount => stops.length;
  int get assignedVehiclesCount => assignments.isNotEmpty
      ? assignments.where((a) => a.status.toLowerCase() == 'active').length
      : scheduledBusesCount;

  factory RouteItemModel.fromJson(Map<String, dynamic> json) {
    // Parse stops
    List<RouteStopModel> stopsList = [];
    if (json['stops'] is List) {
      stopsList = (json['stops'] as List)
          .map((s) => RouteStopModel.fromJson(Map<String, dynamic>.from(s)))
          .toList();
    }

    // Parse assignments
    List<RouteAssignmentModel> assignList = [];
    if (json['assignments'] is List) {
      assignList = (json['assignments'] as List)
          .map((a) => RouteAssignmentModel.fromJson(Map<String, dynamic>.from(a)))
          .toList();
    }

    final sPoint = (json['start_point'] ?? json['origin'] ?? json['source'] ?? '').toString();
    final ePoint = (json['end_point'] ?? json['destination'] ?? '').toString();

    final dist = (json['distance_km'] ?? json['total_distance_km'] ?? json['distance']) != null
        ? double.tryParse((json['distance_km'] ?? json['total_distance_km'] ?? json['distance']).toString()) ?? 0.0
        : 0.0;

    final duration = json['total_duration_min'] != null
        ? int.tryParse(json['total_duration_min'].toString()) ?? 0
        : (json['duration_min'] != null ? int.tryParse(json['duration_min'].toString()) ?? 0 : 0);

    final schedBuses = json['scheduled_buses'] != null
        ? int.tryParse(json['scheduled_buses'].toString()) ?? 0
        : (json['buses_count'] != null ? int.tryParse(json['buses_count'].toString()) ?? 0 : 0);

    final creator = json['creator'] is Map ? Map<String, dynamic>.from(json['creator'] as Map) : null;

    return RouteItemModel(
      id: json['id'],
      name: (json['name'] ?? json['code'] ?? 'fleet_route_numbered'.trParams({'id': '${json['id']}'})).toString(),
      code: (json['code'] ?? '').toString(),
      startPoint: sPoint,
      startLatitude: json['start_latitude'] != null ? double.tryParse(json['start_latitude'].toString()) : null,
      startLongitude: json['start_longitude'] != null ? double.tryParse(json['start_longitude'].toString()) : null,
      startCity: json['start_city']?.toString(),
      startState: json['start_state']?.toString(),
      startPincode: json['start_pincode']?.toString(),
      startCountry: json['start_country']?.toString(),
      startFullAddress: json['start_full_address']?.toString(),
      endPoint: ePoint,
      endLatitude: json['end_latitude'] != null ? double.tryParse(json['end_latitude'].toString()) : null,
      endLongitude: json['end_longitude'] != null ? double.tryParse(json['end_longitude'].toString()) : null,
      endCity: json['end_city']?.toString(),
      endState: json['end_state']?.toString(),
      endPincode: json['end_pincode']?.toString(),
      endCountry: json['end_country']?.toString(),
      endFullAddress: json['end_full_address']?.toString(),
      totalDistanceKm: dist,
      totalDurationMin: duration,
      polyline: json['polyline']?.toString(),
      status: (json['status'] ?? 'active').toString(),
      stops: stopsList,
      assignments: assignList,
      scheduledBusesCount: schedBuses,
      creatorName: creator?['name']?.toString(),
      creatorEmail: creator?['email']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

class GpsDeviceItemModel {
  final dynamic id;
  final String deviceName;
  final String serialNumber;
  final String boxId;
  final String status;
  final String model;

  GpsDeviceItemModel({
    required this.id,
    required this.deviceName,
    this.serialNumber = '',
    this.boxId = '',
    this.status = 'online',
    this.model = '',
  });

  factory GpsDeviceItemModel.fromJson(Map<String, dynamic> json) {
    final sNum = (json['serial_number'] ?? json['serialNumber'] ?? json['code'] ?? '').toString();
    final bId = (json['box_id'] ?? json['boxId'] ?? json['imei'] ?? '').toString();
    final dName = (json['device_name'] ?? json['name'] ?? (sNum.isNotEmpty ? sNum : 'fleet_gps_numbered'.trParams({'id': '${json['id']}'}))).toString();

    return GpsDeviceItemModel(
      id: json['id'],
      deviceName: dName,
      serialNumber: sNum,
      boxId: bId,
      status: (json['status'] ?? 'online').toString(),
      model: (json['model'] ?? '').toString(),
    );
  }
}

class GooglePlaceItemModel {
  final String id;
  final String name;
  final String formattedAddress;
  final double? latitude;
  final double? longitude;
  final String? city;
  final String? state;
  final String? pincode;
  final String? country;
  final String? placeId;

  GooglePlaceItemModel({
    required this.id,
    required this.name,
    required this.formattedAddress,
    this.latitude,
    this.longitude,
    this.city,
    this.state,
    this.pincode,
    this.country,
    this.placeId,
  });

  factory GooglePlaceItemModel.fromJson(Map<String, dynamic> json) {
    String pName = '';
    if (json['displayName'] is Map) {
      pName = (json['displayName']['text'] ?? '').toString();
    } else if (json['name'] != null) {
      pName = json['name'].toString();
    }

    final pAddress = (json['formattedAddress'] ?? json['address'] ?? json['formatted_address'] ?? pName).toString();
    if (pName.isEmpty) pName = pAddress;

    double? lat;
    double? lng;
    if (json['location'] is Map) {
      lat = double.tryParse(json['location']['latitude']?.toString() ?? '');
      lng = double.tryParse(json['location']['longitude']?.toString() ?? '');
    } else {
      lat = double.tryParse(json['latitude']?.toString() ?? '');
      lng = double.tryParse(json['longitude']?.toString() ?? '');
    }

    String? city;
    String? state;
    String? pincode;
    String? country;
    String? placeId = json['id']?.toString();

    if (json['_parsed'] is Map) {
      final parsed = json['_parsed'] as Map<String, dynamic>;
      city = parsed['city']?.toString();
      state = parsed['state']?.toString();
      pincode = parsed['pincode']?.toString();
      country = parsed['country']?.toString();
      placeId = parsed['place_id']?.toString() ?? placeId;
    }

    return GooglePlaceItemModel(
      id: placeId ?? 'place-${DateTime.now().millisecondsSinceEpoch}',
      name: pName,
      formattedAddress: pAddress,
      latitude: lat,
      longitude: lng,
      city: city,
      state: state,
      pincode: pincode,
      country: country,
      placeId: placeId,
    );
  }
}

class GoogleRouteComputeResult {
  final double distanceKm;
  final int durationMinutes;
  final String polyline;
  final List<dynamic> legs;

  GoogleRouteComputeResult({
    required this.distanceKm,
    required this.durationMinutes,
    required this.polyline,
    this.legs = const [],
  });

  factory GoogleRouteComputeResult.fromJson(Map<String, dynamic> json) {
    double distKm = 0.0;
    if (json['distanceKm'] != null) {
      distKm = double.tryParse(json['distanceKm'].toString()) ?? 0.0;
    } else if (json['distanceMeters'] != null) {
      distKm = (double.tryParse(json['distanceMeters'].toString()) ?? 0.0) / 1000.0;
    }

    int durationMin = 0;
    if (json['durationMinutes'] != null) {
      durationMin = int.tryParse(json['durationMinutes'].toString()) ?? 0;
    } else if (json['duration'] != null) {
      final s = json['duration'].toString().replaceAll('s', '');
      final sec = int.tryParse(s) ?? 0;
      durationMin = (sec / 60).round();
    }

    String poly = '';
    if (json['polyline'] is Map) {
      poly = (json['polyline']['encodedPolyline'] ?? '').toString();
    } else if (json['polyline'] != null) {
      poly = json['polyline'].toString();
    }

    final legsList = json['legs'] is List ? json['legs'] as List : [];

    return GoogleRouteComputeResult(
      distanceKm: double.parse(distKm.toStringAsFixed(1)),
      durationMinutes: durationMin,
      polyline: poly,
      legs: legsList,
    );
  }
}



