import 'device_telemetry_model.dart';

class EdgeDisplayItem {
  final dynamic id;
  final String name;
  final String code;
  final String type;
  final String resolution;
  final String size;
  final String port;
  final String status;

  const EdgeDisplayItem({
    this.id,
    this.name = '',
    this.code = '',
    this.type = '',
    this.resolution = '',
    this.size = '',
    this.port = '',
    this.status = 'Offline',
  });

  factory EdgeDisplayItem.fromJson(Map<String, dynamic> json) {
    return EdgeDisplayItem(
      id: json['id'],
      name: (json['name'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      resolution: (json['resolution'] ?? '').toString(),
      size: (json['size'] ?? '').toString(),
      port: (json['port'] ?? '').toString(),
      status: (json['status'] ?? 'Offline').toString(),
    );
  }
}

class EdgeDeviceModel {
  final dynamic id;
  final String boxId;
  final String deviceId;
  final String name;
  final String serialNumber;
  final String mac;
  final String model;
  final String deviceType;
  final String screenSize;
  final String resolution;
  final String orientation;
  final String status;
  final bool isActive;
  final dynamic vehicleId;
  final String vehicleRegistration;
  final String vehicleModel;
  final String vehicleVin;
  final dynamic depotId;
  final String depotName;
  final dynamic organizationId;
  final String organizationName;
  final String organizationCode;
  final dynamic fleetId;
  final String ipAddress;
  final String firmwareVersion;
  final String agentVersion;
  final String simNetwork;
  final String lastHeartbeat;
  final String lastMqttPingAt;
  final String configUpdatedAt;
  final String notes;
  final String createdAt;
  final String updatedAt;
  final String createdByName;
  final String createdByEmail;
  final String updatedByName;
  final String updatedByEmail;
  final DeviceTelemetryModel? telemetry;
  final Map<String, dynamic>? latestGps;
  final List<EdgeDisplayItem> displays;

  EdgeDeviceModel({
    required this.id,
    this.boxId = '',
    this.deviceId = '',
    this.name = '',
    this.serialNumber = '',
    this.mac = '',
    this.model = '',
    this.deviceType = 'Display Device',
    this.screenSize = '22"',
    this.resolution = '1920x1080',
    this.orientation = 'Landscape',
    this.status = 'offline',
    this.isActive = true,
    this.vehicleId,
    String? vehicleReg,
    String vehicleRegistration = '—',
    this.vehicleModel = '',
    this.vehicleVin = '',
    this.depotId,
    this.depotName = '—',
    this.organizationId,
    this.organizationName = '',
    this.organizationCode = '',
    this.fleetId,
    this.ipAddress = '—',
    this.firmwareVersion = 'v1.0.0',
    this.agentVersion = 'v2.4.1',
    this.simNetwork = 'Airtel 4G IoT',
    this.lastHeartbeat = '',
    this.lastMqttPingAt = '',
    this.configUpdatedAt = '',
    this.notes = '',
    this.createdAt = '',
    this.updatedAt = '',
    this.createdByName = 'System',
    this.createdByEmail = '',
    this.updatedByName = '',
    this.updatedByEmail = '',
    this.telemetry,
    this.latestGps,
    this.displays = const [],
  }) : vehicleRegistration = (vehicleReg != null && vehicleReg.isNotEmpty) ? vehicleReg : vehicleRegistration;

  bool get isOnline => status.toLowerCase() == 'online';
  String get vehicleReg => vehicleRegistration;
  bool get isOffline => status.toLowerCase() == 'offline';
  bool get hasIssues =>
      status.toLowerCase() == 'maintenance' ||
      status.toLowerCase() == 'warning' ||
      status.toLowerCase() == 'error';

  String get displayId => boxId.isNotEmpty
      ? boxId
      : (deviceId.isNotEmpty ? deviceId : 'VMX-DEV-$id');
  String get idStr => id?.toString() ?? '';

  factory EdgeDeviceModel.fromJson(Map<String, dynamic> json) {
    DeviceTelemetryModel? tele;
    final rawTelemetry = json['telemetry'];
    if (rawTelemetry is Map) {
      tele = DeviceTelemetryModel.fromJson(Map<String, dynamic>.from(rawTelemetry));
    } else if (rawTelemetry is List && rawTelemetry.isNotEmpty && rawTelemetry.first is Map) {
      tele = DeviceTelemetryModel.fromJson(Map<String, dynamic>.from(rawTelemetry.first as Map));
    }

    final rawLatestGps = json['latestGps'] is Map
        ? Map<String, dynamic>.from(json['latestGps'] as Map)
        : (json['latest_gps'] is Map ? Map<String, dynamic>.from(json['latest_gps'] as Map) : null);

    final rawDisplaysList = json['displays'] ?? json['Displays'];
    final parsedDisplays = <EdgeDisplayItem>[];
    if (rawDisplaysList is List) {
      for (final d in rawDisplaysList) {
        if (d is Map) {
          parsedDisplays.add(EdgeDisplayItem.fromJson(Map<String, dynamic>.from(d)));
        }
      }
    }

    final vehStr = (json['vehicle_registration'] ??
            json['vehicleRegistration'] ??
            json['bus_number'] ??
            json['busNumber'] ??
            json['vehicle']?['registration_number'] ??
            json['vehicle']?['bus_number'] ??
            '—')
        .toString();

    final depStr = (json['depot_name'] ??
            json['depotName'] ??
            json['depot']?['name'] ??
            json['vehicle']?['depot']?['name'] ??
            '—')
        .toString();

    final rawBoxId = (json['box_id'] ?? json['boxId'] ?? json['device_id'] ?? json['deviceId'] ?? json['code'] ?? '').toString();
    final rawMac = (json['mac'] ?? json['mac_address'] ?? json['macAddress'] ?? json['serial_number'] ?? json['serialNumber'] ?? '').toString();
    final rawAgent = (json['agent_version'] ?? json['agentVersion'] ?? json['firmware_version'] ?? json['firmwareVersion'] ?? 'v2.4.1').toString();
    final rawSim = (json['sim_network'] ?? json['simNetwork'] ?? json['network_type'] ?? 'Airtel 4G IoT').toString();
    final orgMap = json['organization'] is Map ? Map<String, dynamic>.from(json['organization'] as Map) : null;
    final vehMap = json['vehicle'] is Map ? Map<String, dynamic>.from(json['vehicle'] as Map) : null;

    return EdgeDeviceModel(
      id: (json['id'] ?? json['_id'] ?? json['device_id'] ?? '').toString(),
      boxId: rawBoxId,
      deviceId: rawBoxId,
      name: (json['name'] ?? json['device_name'] ?? json['deviceName'] ?? rawBoxId).toString(),
      serialNumber: rawMac,
      mac: rawMac,
      model: (json['model'] ?? json['hardware_model'] ?? json['hardwareModel'] ?? 'VMX-DISP-PRO').toString(),
      deviceType: (json['device_type'] ?? json['deviceType'] ?? json['type'] ?? 'Passenger Display').toString(),
      screenSize: (json['screen_size'] ?? json['screenSize'] ?? '22"').toString(),
      resolution: (json['resolution'] ?? '1920x1080').toString(),
      orientation: (json['orientation'] ?? 'Landscape').toString(),
      status: (json['status'] ?? (json['is_active'] == false ? 'offline' : 'online')).toString().toLowerCase(),
      isActive: json['is_active'] ?? json['isActive'] ?? true,
      vehicleId: json['vehicle_id'] ?? json['vehicleId'] ?? vehMap?['id'],
      vehicleRegistration: vehStr,
      vehicleModel: (vehMap?['model'] ?? '').toString(),
      vehicleVin: (vehMap?['vin'] ?? vehMap?['chassis_number'] ?? '').toString(),
      depotId: json['depot_id'] ?? json['depotId'] ?? json['depot']?['id'],
      depotName: depStr,
      organizationId: json['organization_id'] ?? json['organizationId'] ?? orgMap?['id'],
      organizationName: (orgMap?['name'] ?? json['organization_name'] ?? '').toString(),
      organizationCode: (orgMap?['code'] ?? '').toString(),
      fleetId: json['fleet_id'] ?? json['fleetId'] ?? vehMap?['fleet_id'],
      ipAddress: (json['ip_address'] ?? json['ipAddress'] ?? tele?.ipAddress ?? '—').toString(),
      firmwareVersion: (json['firmware_version'] ?? json['firmwareVersion'] ?? 'v1.0.0').toString(),
      agentVersion: rawAgent,
      simNetwork: rawSim,
      lastHeartbeat: (json['last_heartbeat_at'] ?? json['last_heartbeat'] ?? json['lastHeartbeat'] ?? tele?.lastHeartbeat ?? '').toString(),
      lastMqttPingAt: (json['last_mqtt_ping_at'] ?? '').toString(),
      configUpdatedAt: (json['config_updated_at'] ?? '').toString(),
      notes: (json['notes'] ?? '').toString(),
      createdAt: (json['created_at'] ?? json['createdAt'] ?? '').toString(),
      updatedAt: (json['updated_at'] ?? json['updatedAt'] ?? '').toString(),
      createdByName: (json['createdByUser']?['name'] ?? json['created_by_name'] ?? 'System').toString(),
      createdByEmail: (json['createdByUser']?['email'] ?? '').toString(),
      updatedByName: (json['updatedByUser']?['name'] ?? json['updated_by_name'] ?? '').toString(),
      updatedByEmail: (json['updatedByUser']?['email'] ?? '').toString(),
      telemetry: tele,
      latestGps: rawLatestGps,
      displays: parsedDisplays,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'box_id': boxId,
    'boxId': boxId,
    'device_id': deviceId,
    'name': name,
    'serial_number': serialNumber,
    'mac': mac,
    'model': model,
    'device_type': deviceType,
    'screen_size': screenSize,
    'resolution': resolution,
    'orientation': orientation,
    'status': status,
    'is_active': isActive,
    'isActive': isActive,
    if (vehicleId != null) 'vehicle_id': vehicleId,
    if (vehicleId != null) 'vehicleId': vehicleId,
    'vehicle_registration': vehicleRegistration,
    if (depotId != null) 'depot_id': depotId,
    if (depotId != null) 'depotId': depotId,
    'depot_name': depotName,
    'ip_address': ipAddress,
    'firmware_version': firmwareVersion,
    'agent_version': agentVersion,
    'sim_network': simNetwork,
    'last_heartbeat': lastHeartbeat,
    'notes': notes,
    'created_at': createdAt,
    if (telemetry != null) 'telemetry': telemetry!.toJson(),
  };
}
