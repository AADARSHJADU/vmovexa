class GpsDeviceModel {
  final dynamic id;
  final String boxId;
  final String code;
  final String imei;
  final String mac;
  final String type;
  final String vendor;
  final String model;
  final String serialNumber;
  final String aliasName;
  final String status;
  final String sim;
  final String simProvider;
  final String network;
  final String networkType;
  final String batteryCapacity;
  final String firmware;
  final String agentVersion;
  final int storageUsedGb;
  final int storageTotalGb;
  final double? latestLatitude;
  final double? latestLongitude;
  final double? latestSpeed;
  final String mountingPosition;
  final String powerWire;
  final String? installedAt;
  final String notes;
  final String imageUrl;
  final String organizationName;
  final String fleetName;
  final String depotName;
  final String depotCity;
  final dynamic vehicleId;
  final GpsBoundVehicleModel? vehicle;

  GpsDeviceModel({
    required this.id,
    this.boxId = '',
    this.code = '',
    this.imei = '',
    this.mac = '',
    this.type = '',
    this.vendor = '',
    this.model = '',
    this.serialNumber = '',
    this.aliasName = '',
    this.status = 'standby',
    this.sim = '',
    this.simProvider = '',
    this.network = '',
    this.networkType = '',
    this.batteryCapacity = '',
    this.firmware = '',
    this.agentVersion = '',
    this.storageUsedGb = 0,
    this.storageTotalGb = 64,
    this.latestLatitude,
    this.latestLongitude,
    this.latestSpeed,
    this.mountingPosition = '',
    this.powerWire = '',
    this.installedAt,
    this.notes = '',
    this.imageUrl = '',
    this.organizationName = '',
    this.fleetName = '',
    this.depotName = '',
    this.depotCity = '',
    this.vehicleId,
    this.vehicle,
  });

  bool get isOnline {
    final s = status.toLowerCase();
    return s == 'online' || s == 'active' || s == 'available';
  }

  bool get isAvailable {
    final s = status.toLowerCase();
    return s == 'available' || s == 'online' || s == 'standby';
  }

  bool get isAssigned {
    final s = status.toLowerCase();
    return s == 'assigned' ||
        (vehicleId != null &&
            vehicleId.toString().isNotEmpty &&
            vehicleId != 0 &&
            vehicleId != '0') ||
        (vehicle != null && vehicle!.busNumber.isNotEmpty);
  }

  bool get isPending => status.toLowerCase() == 'pending_approval';
  bool get isRejected => status.toLowerCase() == 'rejected';
  bool get isMaintenance => status.toLowerCase() == 'maintenance';

  bool get hasLiveTelemetry =>
      latestLatitude != null || latestLongitude != null || latestSpeed != null;

  String get displayCode {
    if (boxId.isNotEmpty) return boxId;
    if (code.isNotEmpty) return code;
    return 'EDGE-$id';
  }

  String get displayMacOrImei {
    if (mac.isNotEmpty) return mac;
    if (imei.isNotEmpty) return imei;
    if (serialNumber.isNotEmpty) return serialNumber;
    return '—';
  }

  String get effectiveOrgName {
    if (vehicle?.orgName.isNotEmpty == true) return vehicle!.orgName;
    if (organizationName.isNotEmpty) return organizationName;
    return '';
  }

  String get effectiveFleetName {
    if (vehicle?.fleetName.isNotEmpty == true) return vehicle!.fleetName;
    if (fleetName.isNotEmpty) return fleetName;
    return '';
  }

  String get effectiveDepotName {
    if (vehicle?.depotName.isNotEmpty == true) return vehicle!.depotName;
    return depotName;
  }

  String get effectiveDepotCity {
    if (vehicle?.depotCity.isNotEmpty == true) return vehicle!.depotCity;
    return depotCity;
  }

  static String _cleanStr(dynamic raw) {
    if (raw == null) return '';
    return raw.toString().trim();
  }

  factory GpsDeviceModel.fromJson(Map<String, dynamic> rawJson) {
    final json = (rawJson['id'] == null && rawJson['device'] is Map)
        ? Map<String, dynamic>.from(rawJson['device'] as Map)
        : rawJson;

    GpsBoundVehicleModel? boundVehicle;
    if (json['vehicle'] is Map) {
      boundVehicle = GpsBoundVehicleModel.fromJson(
        Map<String, dynamic>.from(json['vehicle'] as Map),
      );
    }

    final rawBoxId = _cleanStr(
      json['box_id'] ??
          json['boxId'] ??
          json['device_id'] ??
          json['deviceId'] ??
          json['code'],
    );
    final rawMac = _cleanStr(
      json['mac'] ?? json['mac_address'] ?? json['macAddress'],
    );
    final rawImei = _cleanStr(json['imei']);
    final rawSerial = _cleanStr(
      json['serial_number'] ??
          json['serialNumber'] ??
          (rawMac.isNotEmpty ? rawMac : rawImei),
    );
    final rawAgent = _cleanStr(
      json['agent_version'] ??
          json['agentVersion'] ??
          json['firmware_version'] ??
          json['firmwareVersion'],
    );

    // Latest GPS telemetry parsing
    double? lat;
    double? lng;
    double? speed;
    final rawGps = json['latestGps'] ??
        (json['telemetry'] is List && (json['telemetry'] as List).isNotEmpty
            ? (json['telemetry'] as List).first
            : json['telemetry']);
    if (rawGps is Map) {
      lat = double.tryParse(rawGps['latitude']?.toString() ?? '');
      lng = double.tryParse(rawGps['longitude']?.toString() ?? '');
      speed = double.tryParse(rawGps['speed']?.toString() ?? '');
    }

    final usedGb = int.tryParse(
          (json['storage_used_gb'] ?? json['storageUsedGb'] ?? 0).toString(),
        ) ??
        0;
    final totalGb = int.tryParse(
          (json['storage_total_gb'] ?? json['storageTotalGb'] ?? 64).toString(),
        ) ??
        64;

    final orgMap = json['organization'] is Map
        ? Map<String, dynamic>.from(json['organization'] as Map)
        : null;
    final fleetMap = json['fleet'] is Map
        ? Map<String, dynamic>.from(json['fleet'] as Map)
        : null;
    final depotMap = json['depot'] is Map
        ? Map<String, dynamic>.from(json['depot'] as Map)
        : null;

    final rawSim = _cleanStr(
      json['sim_network'] ?? json['simNetwork'] ?? json['sim'] ?? json['sim_number'],
    );

    return GpsDeviceModel(
      id: json['id'] ?? rawBoxId,
      boxId: rawBoxId,
      code: _cleanStr(json['code']).isNotEmpty ? _cleanStr(json['code']) : rawBoxId,
      imei: rawImei,
      mac: rawMac.isNotEmpty ? rawMac : rawImei,
      type: _cleanStr(json['type'] ?? json['device_type']),
      vendor: _cleanStr(json['vendor']),
      model: _cleanStr(json['model'] ?? json['hardware_model']),
      serialNumber: rawSerial,
      aliasName: _cleanStr(json['alias_name'] ?? json['aliasName'] ?? json['name']),
      status: _cleanStr(
        json['status'] ?? (json['is_active'] == false ? 'offline' : 'standby'),
      ),
      sim: rawSim,
      simProvider: _cleanStr(json['sim_provider'] ?? json['simProvider']),
      network: rawSim.isNotEmpty ? rawSim : _cleanStr(json['network']),
      networkType: _cleanStr(json['network_type'] ?? json['networkType']),
      batteryCapacity: _cleanStr(json['battery_capacity'] ?? json['batteryCapacity']),
      firmware: _cleanStr(json['firmware']),
      agentVersion: rawAgent,
      storageUsedGb: usedGb,
      storageTotalGb: totalGb,
      latestLatitude: lat,
      latestLongitude: lng,
      latestSpeed: speed,
      mountingPosition: _cleanStr(json['mounting_position'] ?? json['mountingPosition']),
      powerWire: _cleanStr(json['power_wire'] ?? json['powerWire']),
      installedAt: json['installed_at']?.toString() ?? json['installation_date']?.toString(),
      notes: _cleanStr(json['notes']),
      imageUrl: _cleanStr(json['image_url'] ?? json['imageUrl']),
      organizationName: _cleanStr(
        orgMap?['name'] ?? json['organization_name'] ?? json['organizationName'],
      ),
      fleetName: _cleanStr(
        fleetMap?['name'] ?? fleetMap?['code'] ?? json['fleet_name'] ?? json['fleetName'],
      ),
      depotName: _cleanStr(depotMap?['name'] ?? json['depot_name'] ?? json['depotName']),
      depotCity: _cleanStr(depotMap?['city'] ?? json['depot_city'] ?? json['depotCity']),
      vehicleId: json['vehicle_id'] ?? json['vehicleId'] ?? json['vehicle']?['id'],
      vehicle: boundVehicle,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'box_id': boxId,
      'code': code,
      'imei': imei,
      'mac': mac,
      'type': type,
      'vendor': vendor,
      'model': model,
      'serial_number': serialNumber,
      'alias_name': aliasName,
      'status': status,
      'sim': sim,
      'sim_provider': simProvider,
      'network': network,
      'network_type': networkType,
      'battery_capacity': batteryCapacity,
      'firmware': firmware,
      'agent_version': agentVersion,
      'storage_used_gb': storageUsedGb,
      'storage_total_gb': storageTotalGb,
      'mounting_position': mountingPosition,
      'power_wire': powerWire,
      if (installedAt != null) 'installed_at': installedAt,
      'notes': notes,
      'image_url': imageUrl,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (vehicleId != null) 'vehicleId': vehicleId,
    };
  }
}

class GpsBoundVehicleModel {
  final dynamic id;
  final String busNumber;
  final String registrationNumber;
  final String model;
  final String status;
  final String vin;
  final String fleetName;
  final String orgName;
  final String depotName;
  final String depotCity;
  final dynamic fleetId;
  final dynamic orgId;
  final dynamic depotId;

  GpsBoundVehicleModel({
    required this.id,
    this.busNumber = '',
    this.registrationNumber = '',
    this.model = '',
    this.status = '',
    this.vin = '',
    this.fleetName = '',
    this.orgName = '',
    this.depotName = '',
    this.depotCity = '',
    this.fleetId,
    this.orgId,
    this.depotId,
  });

  factory GpsBoundVehicleModel.fromJson(Map<String, dynamic> json) {
    String fName = '';
    dynamic fId;
    if (json['fleet'] is Map) {
      fName = (json['fleet']['name'] ?? json['fleet']['code'] ?? '').toString().trim();
      fId = json['fleet']['id'];
    } else {
      fName = (json['fleet_name'] ?? json['fleetName'] ?? '').toString().trim();
      fId = json['fleet_id'] ?? json['fleetId'];
    }

    String oName = '';
    dynamic oId;
    if (json['organization'] is Map) {
      oName = (json['organization']['name'] ?? '').toString().trim();
      oId = json['organization']['id'];
    } else {
      oName = (json['organization_name'] ?? json['organizationName'] ?? '').toString().trim();
      oId = json['organization_id'] ?? json['organizationId'];
    }

    String dName = '';
    String dCity = '';
    dynamic dId;
    if (json['depot'] is Map) {
      dName = (json['depot']['name'] ?? '').toString().trim();
      dCity = (json['depot']['city'] ?? '').toString().trim();
      dId = json['depot']['id'];
    } else {
      dName = (json['depot_name'] ?? json['depotName'] ?? '').toString().trim();
      dCity = (json['depot_city'] ?? json['depotCity'] ?? '').toString().trim();
      dId = json['depot_id'] ?? json['depotId'];
    }

    return GpsBoundVehicleModel(
      id: json['id'],
      busNumber: (json['bus_number'] ?? json['busNumber'] ?? json['registration_number'] ?? '').toString().trim(),
      registrationNumber: (json['registration_number'] ?? json['registrationNumber'] ?? '').toString().trim(),
      model: (json['model'] ?? '').toString().trim(),
      status: (json['status'] ?? '').toString().trim(),
      vin: (json['vin'] ?? '').toString().trim(),
      fleetName: fName,
      orgName: oName,
      depotName: dName,
      depotCity: dCity,
      fleetId: fId,
      orgId: oId,
      depotId: dId,
    );
  }
}
