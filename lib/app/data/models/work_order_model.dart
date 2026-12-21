import 'dart:convert';

class WorkOrderTechnician {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String certLevel;
  final bool isBusy;

  WorkOrderTechnician({
    this.id = '',
    this.name = '',
    this.phone = '',
    this.email = '',
    this.certLevel = '',
    this.isBusy = false,
  });

  factory WorkOrderTechnician.fromJson(Map<String, dynamic> json) {
    return WorkOrderTechnician(
      id: json['id']?.toString() ?? '',
      name: (json['name'] ?? json['full_name'] ?? '').toString().trim(),
      phone: (json['phone'] ?? json['phone_number'] ?? '').toString().trim(),
      email: (json['email'] ?? '').toString().trim(),
      certLevel: (json['cert_level'] ?? json['role'] ?? '').toString().trim(),
      isBusy: json['is_busy'] == true || json['isBusy'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'cert_level': certLevel,
        'is_busy': isBusy,
      };
}

class WorkOrderTimelineEntry {
  final String id;
  final String title;
  final String description;
  final String timestamp;
  final String status;
  final String event;
  final String severity;
  final String actorId;
  final String actorName;
  final String actorEmail;
  final String actorRole;
  final bool isSystemActor;
  final Map<String, dynamic> properties;

  WorkOrderTimelineEntry({
    this.id = '',
    required this.title,
    required this.description,
    required this.timestamp,
    required this.status,
    this.event = '',
    this.severity = 'INFO',
    this.actorId = '',
    this.actorName = '',
    this.actorEmail = '',
    this.actorRole = '',
    this.isSystemActor = false,
    this.properties = const {},
  });

  factory WorkOrderTimelineEntry.fromJson(Map<String, dynamic> json) {
    final actorMap = json['actor'] is Map
        ? Map<String, dynamic>.from(json['actor'] as Map)
        : null;

    final rawActorName = (actorMap?['name'] ?? json['actor_name'] ?? '')
        .toString()
        .trim();
    final rawActorId = (actorMap?['id'] ?? json['causer_id'] ?? '')
        .toString()
        .trim();
    final rawActorEmail = (actorMap?['email'] ?? json['actor_email'] ?? '')
        .toString()
        .trim();
    final rawActorRole = (actorMap?['roleCode'] ??
            actorMap?['role_code'] ??
            actorMap?['role'] ??
            json['actor_role'] ??
            '')
        .toString()
        .trim();
    final isSystem = actorMap?['isSystem'] == true ||
        json['causer_type']?.toString() == 'System' ||
        (rawActorName.isEmpty && rawActorId.isEmpty);

    Map<String, dynamic> parsedProps = {};
    final rawProps = json['properties'];
    if (rawProps is Map) {
      parsedProps = Map<String, dynamic>.from(rawProps);
    } else if (rawProps is String && rawProps.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawProps);
        if (decoded is Map) {
          parsedProps = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    final ts = (json['createdAt'] ??
            json['created_at'] ??
            json['timestamp'] ??
            '')
        .toString()
        .trim();
    final ev = (json['event'] ?? '').toString().trim();
    final sev = (json['severity'] ?? 'INFO').toString().trim();
    final desc = (json['description'] ?? json['notes'] ?? '').toString().trim();

    return WorkOrderTimelineEntry(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? ev).toString().trim(),
      description: desc,
      timestamp: ts,
      status: (json['status'] ?? ev).toString().trim(),
      event: ev,
      severity: sev,
      actorId: rawActorId,
      actorName: rawActorName,
      actorEmail: rawActorEmail,
      actorRole: rawActorRole,
      isSystemActor: isSystem,
      properties: parsedProps,
    );
  }
}

class WorkOrderSlaResult {
  final String kind; // 'resolved' | 'overdue' | 'urgent' | 'normal'
  final int hours;
  final int minutes;

  const WorkOrderSlaResult({
    required this.kind,
    this.hours = 0,
    this.minutes = 0,
  });
}

class WorkOrderModel {
  final String id;
  final String code;
  final String issueCategory;
  final String busNumber;
  final String? vehicleId;
  final String depotName;
  final String? depotId;
  final String urgency; // critical, high, normal, low
  final String status; // submitted, approved, dispatched, on_site, resolved, closed, rejected
  final String description;
  final String? instructions;
  final String? slaDueAt;
  final String? requestedAt;
  final String? resolvedAt;
  final String? resolutionNotes;
  final String? dispatchedAt;
  final String? onSiteAt;
  final String? vehicleModel;
  final String? organizationName;
  final String? depotAddress;
  final String? depotCity;
  final String? depotState;
  final String? depotPincode;
  final String? depotCountry;
  final double? depotLatitude;
  final double? depotLongitude;
  final String? depotOperatorName;
  final String? depotOperatorPhone;
  final String? depotContactPerson;
  final String? depotContactPhone;
  final String? depotEmergencyPhone;
  final String? vehicleType;
  final String? vin;
  final String? assignedRoute;
  final String? fleetName;
  final String? fleetType;
  final String? fleetContactPerson;
  final String? fleetDesignation;
  final String? fleetPhone;
  final String? fleetEmail;
  final String? eta;
  final String? maintenanceBay;
  final List<String> partsReplaced;
  final String? assignedByName;
  final String? assignedByEmail;
  final String? resolvedByName;
  final String? requestedByName;
  final String? requestedByPhone;
  final String? requestedByEmail;
  final String? assignedTechnicianId;
  final double? rating;
  final List<String> ratingTags;
  final String? ratingComment;
  final String? ratedByName;
  final String? ratedAt;
  final bool? canEditCapability;
  final bool? canRateCapability;
  final WorkOrderTechnician? technician;
  final List<WorkOrderTimelineEntry> timeline;

  WorkOrderModel({
    required this.id,
    required this.code,
    this.issueCategory = '—',
    this.busNumber = '—',
    this.vehicleId,
    this.depotName = '',
    this.depotId,
    this.urgency = '',
    this.status = '',
    this.description = '',
    this.instructions,
    this.slaDueAt,
    this.requestedAt,
    this.resolvedAt,
    this.resolutionNotes,
    this.dispatchedAt,
    this.onSiteAt,
    this.vehicleModel,
    this.organizationName,
    this.depotAddress,
    this.depotCity,
    this.depotState,
    this.depotPincode,
    this.depotCountry,
    this.depotLatitude,
    this.depotLongitude,
    this.depotOperatorName,
    this.depotOperatorPhone,
    this.depotContactPerson,
    this.depotContactPhone,
    this.depotEmergencyPhone,
    this.vehicleType,
    this.vin,
    this.assignedRoute,
    this.fleetName,
    this.fleetType,
    this.fleetContactPerson,
    this.fleetDesignation,
    this.fleetPhone,
    this.fleetEmail,
    this.eta,
    this.maintenanceBay,
    this.partsReplaced = const [],
    this.assignedByName,
    this.assignedByEmail,
    this.resolvedByName,
    this.requestedByName,
    this.requestedByPhone,
    this.requestedByEmail,
    this.assignedTechnicianId,
    this.rating,
    this.ratingTags = const [],
    this.ratingComment,
    this.ratedByName,
    this.ratedAt,
    this.canEditCapability,
    this.canRateCapability,
    this.technician,
    this.timeline = const [],
  });

  String get fullDepotAddress {
    final parts = [depotAddress, depotCity, depotState, depotPincode, depotCountry]
        .where((e) => e != null && e.trim().isNotEmpty)
        .map((e) => e!.trim())
        .toList();
    return parts.join(', ');
  }

  bool get hasDepotCoordinates =>
      depotLatitude != null &&
      depotLongitude != null &&
      depotLatitude!.abs() <= 90 &&
      depotLongitude!.abs() <= 180;

  static String _nonEmpty(dynamic val, [String fallback = '']) {
    if (val == null) return fallback;
    final s = val.toString().trim();
    return s.isEmpty ? fallback : s;
  }

  factory WorkOrderModel.fromJson(Map<String, dynamic> rawJson) {
    final json = (rawJson['id'] == null && rawJson['workOrder'] is Map)
        ? Map<String, dynamic>.from(rawJson['workOrder'] as Map)
        : (rawJson['id'] == null && rawJson['request'] is Map)
            ? Map<String, dynamic>.from(rawJson['request'] as Map)
            : rawJson;

    final idStr = (json['id'] ?? '').toString().trim();
    final rawCode = _nonEmpty(
      json['code'] ?? json['work_order_number'] ?? json['workOrderNumber'],
    );
    final codeStr =
        rawCode.isNotEmpty ? rawCode : (idStr.isNotEmpty ? 'WO-$idStr' : 'WO-—');

    WorkOrderTechnician? tech;
    final rawTech =
        json['assignedTechnician'] ?? json['technician'] ?? json['assignedTech'];
    if (rawTech is Map) {
      tech = WorkOrderTechnician.fromJson(Map<String, dynamic>.from(rawTech));
    } else if (_nonEmpty(json['technician_name'] ?? json['technicianName'])
        .isNotEmpty) {
      tech = WorkOrderTechnician(
        id: _nonEmpty(json['assigned_technician_id'] ?? json['technician_id']),
        name: _nonEmpty(json['technician_name'] ?? json['technicianName']),
        phone: _nonEmpty(json['technician_phone']),
      );
    }

    final rawTimeline = json['activities'] ??
        json['activityLogs'] ??
        json['timeline'] ??
        json['audit_trail'] ??
        json['history'];
    List<WorkOrderTimelineEntry> timelineEntries = [];
    if (rawTimeline is List) {
      timelineEntries = rawTimeline
          .whereType<Map>()
          .map(
            (item) => WorkOrderTimelineEntry.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    final vehicleMap = json['vehicle'] is Map
        ? Map<String, dynamic>.from(json['vehicle'] as Map)
        : null;
    final fleetMap = (vehicleMap?['fleet'] is Map
            ? Map<String, dynamic>.from(vehicleMap!['fleet'] as Map)
            : (json['fleet'] is Map ? Map<String, dynamic>.from(json['fleet'] as Map) : null));
    final depotMap = json['depot'] is Map
        ? Map<String, dynamic>.from(json['depot'] as Map)
        : null;
    final depotOpMap = depotMap?['assignedOperator'] is Map
        ? Map<String, dynamic>.from(depotMap!['assignedOperator'] as Map)
        : (depotMap?['assigned_operator'] is Map
            ? Map<String, dynamic>.from(depotMap!['assigned_operator'] as Map)
            : null);
    final orgMap = json['organization'] is Map
        ? Map<String, dynamic>.from(json['organization'] as Map)
        : null;
    final assignedByMap = json['assignedByUser'] is Map
        ? Map<String, dynamic>.from(json['assignedByUser'] as Map)
        : null;
    final resolvedByMap = json['resolvedByUser'] is Map
        ? Map<String, dynamic>.from(json['resolvedByUser'] as Map)
        : null;
    final ratedByMap = json['ratedByUser'] is Map
        ? Map<String, dynamic>.from(json['ratedByUser'] as Map)
        : null;
    final reqByMap = json['requestedBy'] is Map
        ? Map<String, dynamic>.from(json['requestedBy'] as Map)
        : null;
    final capsMap = json['capabilities'] is Map
        ? Map<String, dynamic>.from(json['capabilities'] as Map)
        : null;

    final busStr = _nonEmpty(
      json['bus_number'] ??
          json['busNumber'] ??
          vehicleMap?['bus_number'] ??
          vehicleMap?['registration_number'] ??
          json['vehicle_registration'],
      '—',
    );

    final depotStr = _nonEmpty(
      json['depot_name'] ?? json['depotName'] ?? depotMap?['name'],
    );

    final issueStr = _nonEmpty(
      json['issue_category'] ?? json['issueCategory'] ?? json['title'],
      '—',
    );

    final urgStr = _nonEmpty(json['urgency'] ?? json['priority']).toLowerCase();
    final statStr = _nonEmpty(json['status']).toLowerCase();

    final dispatchedStr =
        json['dispatched_at']?.toString() ?? json['dispatchedAt']?.toString();
    final onSiteStr =
        json['on_site_at']?.toString() ?? json['onSiteAt']?.toString();
    final vehModel = vehicleMap?['model']?.toString() ??
        json['vehicle_model']?.toString() ??
        json['vehicleModel']?.toString();
    final orgName = orgMap?['name']?.toString() ??
        json['organization_name']?.toString() ??
        json['organizationName']?.toString();
    final depotAddr = depotMap?['address']?.toString() ??
        json['depot_address']?.toString() ??
        json['depotAddress']?.toString();
    final depotLat = double.tryParse(depotMap?['latitude']?.toString() ?? '');
    final depotLng = double.tryParse(depotMap?['longitude']?.toString() ?? '');
    final routeFallback = (vehicleMap?['source'] != null && vehicleMap?['destination'] != null)
        ? '${vehicleMap!['source']} -> ${vehicleMap['destination']}'
        : null;
    final assignedRouteStr = _nonEmpty(vehicleMap?['assigned_route'] ?? routeFallback);
    final vinStr = _nonEmpty(vehicleMap?['vin'] ?? vehicleMap?['chassis_number']);
    final bayStr = json['maintenance_bay']?.toString() ??
        json['bay']?.toString() ??
        json['slot']?.toString();
    final assignedBy = assignedByMap?['name']?.toString() ??
        json['assigned_by_name']?.toString() ??
        json['assignedByName']?.toString();
    final assignedByMail = assignedByMap?['email']?.toString() ??
        json['assigned_by_email']?.toString();
    final resolvedBy = resolvedByMap?['name']?.toString() ??
        json['resolved_by_name']?.toString();
    final reqByName = reqByMap?['name']?.toString() ??
        json['requested_by_name']?.toString() ??
        json['requestedByName']?.toString();
    final reqByPhone = reqByMap?['phone']?.toString() ?? json['requested_by_phone']?.toString();
    final reqByEmail = reqByMap?['email']?.toString() ?? json['requested_by_email']?.toString();
    final techIdStr = _nonEmpty(
      json['assigned_technician_id'] ??
          json['technician_id'] ??
          tech?.id,
    );

    final ratingVal = json['rating'] is num
        ? (json['rating'] as num).toDouble()
        : double.tryParse(json['rating']?.toString() ?? '');
    List<String> rTags = [];
    final rawRatingTags = json['rating_tags'] ?? json['ratingTags'];
    if (rawRatingTags is List) {
      rTags = rawRatingTags.map((t) => t.toString()).where((s) => s.isNotEmpty).toList();
    }

    List<String> parts = [];
    final rawParts = json['parts_replaced'] ?? json['partsReplaced'] ?? json['parts'];
    if (rawParts is List) {
      parts = rawParts.map((p) => p.toString()).toList();
    }

    return WorkOrderModel(
      id: idStr,
      code: codeStr,
      issueCategory: issueStr,
      busNumber: busStr,
      vehicleId:
          json['vehicle_id']?.toString() ?? json['vehicleId']?.toString(),
      depotName: depotStr,
      depotId: json['depot_id']?.toString() ?? json['depotId']?.toString(),
      urgency: urgStr,
      status: statStr,
      description: _nonEmpty(json['description'] ?? json['issue_details']),
      instructions: json['instructions']?.toString(),
      slaDueAt:
          json['sla_due_at']?.toString() ?? json['slaDueAt']?.toString(),
      requestedAt: json['created_at']?.toString() ??
          json['requested_at']?.toString() ??
          json['requestedAt']?.toString(),
      resolvedAt:
          json['resolved_at']?.toString() ?? json['completed_at']?.toString(),
      resolutionNotes: json['resolution_notes']?.toString(),
      dispatchedAt: dispatchedStr,
      onSiteAt: onSiteStr,
      vehicleModel: vehModel,
      organizationName: orgName,
      depotAddress: depotAddr,
      depotCity: depotMap?['city']?.toString(),
      depotState: depotMap?['state']?.toString(),
      depotPincode: depotMap?['pincode']?.toString(),
      depotCountry: depotMap?['country']?.toString(),
      depotLatitude: depotLat,
      depotLongitude: depotLng,
      depotOperatorName: depotOpMap?['name']?.toString(),
      depotOperatorPhone: depotOpMap?['phone']?.toString(),
      depotContactPerson: depotMap?['contact_person']?.toString(),
      depotContactPhone: depotMap?['contact_phone']?.toString(),
      depotEmergencyPhone: depotMap?['emergency_phone']?.toString(),
      vehicleType: vehicleMap?['vehicle_type']?.toString(),
      vin: vinStr.isNotEmpty ? vinStr : null,
      assignedRoute: assignedRouteStr.isNotEmpty ? assignedRouteStr : null,
      fleetName: fleetMap?['name']?.toString(),
      fleetType: fleetMap?['fleet_type']?.toString(),
      fleetContactPerson: fleetMap?['contact_person']?.toString(),
      fleetDesignation: fleetMap?['designation']?.toString(),
      fleetPhone: fleetMap?['phone']?.toString(),
      fleetEmail: fleetMap?['email']?.toString(),
      eta: json['eta']?.toString(),
      maintenanceBay: bayStr,
      partsReplaced: parts,
      assignedByName: assignedBy,
      assignedByEmail: assignedByMail,
      resolvedByName: resolvedBy,
      requestedByName: reqByName,
      requestedByPhone: reqByPhone,
      requestedByEmail: reqByEmail,
      assignedTechnicianId: techIdStr.isNotEmpty ? techIdStr : null,
      rating: ratingVal,
      ratingTags: rTags,
      ratingComment: json['rating_comment']?.toString() ?? json['ratingComment']?.toString(),
      ratedByName: ratedByMap?['name']?.toString(),
      ratedAt: json['rated_at']?.toString() ?? json['ratedAt']?.toString(),
      canEditCapability: capsMap?['canEdit'] is bool
          ? capsMap!['canEdit'] as bool
          : null,
      canRateCapability: capsMap?['canRate'] is bool
          ? capsMap!['canRate'] as bool
          : null,
      technician: tech,
      timeline: timelineEntries,
    );
  }

  bool get canEdit {
    if (canEditCapability != null) return canEditCapability!;
    return !['resolved', 'closed', 'rejected'].contains(status.toLowerCase());
  }

  bool get canRate {
    if (rating != null && rating! > 0) return false;
    if (canRateCapability == true) return true;
    final st = status.toLowerCase().trim();
    final hasTech = (assignedTechnicianId != null && assignedTechnicianId!.isNotEmpty) ||
        (technician != null && technician!.name.isNotEmpty);
    return (st == 'resolved' || st == 'closed') && hasTech;
  }

  /// Exact SLA calculation matching frontend/features/workOrders/workOrderPresentation.js
  WorkOrderSlaResult? computeSlaStatus() {
    final st = status.toLowerCase().trim();
    if (st == 'resolved' || st == 'closed' || st == 'rejected') {
      return const WorkOrderSlaResult(kind: 'resolved');
    }
    if (slaDueAt == null || slaDueAt!.trim().isEmpty) return null;
    DateTime? due;
    try {
      due = DateTime.parse(slaDueAt!.trim());
    } catch (_) {
      return null;
    }
    final diffMs = due.millisecondsSinceEpoch - DateTime.now().millisecondsSinceEpoch;
    if (diffMs <= 0) {
      final overdueMins = (diffMs.abs() / 60000).round();
      return WorkOrderSlaResult(
        kind: 'overdue',
        hours: overdueMins ~/ 60,
        minutes: overdueMins % 60,
      );
    }
    final remMins = (diffMs / 60000).round();
    return WorkOrderSlaResult(
      kind: diffMs < 3600000 ? 'urgent' : 'normal',
      hours: remMins ~/ 60,
      minutes: remMins % 60,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'issueCategory': issueCategory,
        'busNumber': busNumber,
        'vehicleId': vehicleId,
        'depotName': depotName,
        'depotId': depotId,
        'urgency': urgency,
        'status': status,
        'description': description,
        'instructions': instructions,
        'slaDueAt': slaDueAt,
        'requestedAt': requestedAt,
        'resolvedAt': resolvedAt,
        'resolutionNotes': resolutionNotes,
        'dispatchedAt': dispatchedAt,
        'onSiteAt': onSiteAt,
        'vehicleModel': vehicleModel,
        'organizationName': organizationName,
        'depotAddress': depotAddress,
        'maintenanceBay': maintenanceBay,
        'partsReplaced': partsReplaced,
        'assignedByName': assignedByName,
        if (assignedByEmail != null) 'assignedByEmail': assignedByEmail,
        if (resolvedByName != null) 'resolvedByName': resolvedByName,
        if (requestedByName != null) 'requestedByName': requestedByName,
        if (assignedTechnicianId != null)
          'assignedTechnicianId': assignedTechnicianId,
        if (rating != null) 'rating': rating,
        if (ratingTags.isNotEmpty) 'ratingTags': ratingTags,
        if (ratingComment != null) 'ratingComment': ratingComment,
        if (ratedByName != null) 'ratedByName': ratedByName,
        if (ratedAt != null) 'ratedAt': ratedAt,
        'technician': technician?.toJson(),
      };

  WorkOrderModel copyWith({
    String? id,
    String? code,
    String? issueCategory,
    String? busNumber,
    String? vehicleId,
    String? depotName,
    String? depotId,
    String? urgency,
    String? status,
    String? description,
    String? instructions,
    String? slaDueAt,
    String? requestedAt,
    String? resolvedAt,
    String? resolutionNotes,
    String? dispatchedAt,
    String? onSiteAt,
    String? vehicleModel,
    String? organizationName,
    String? depotAddress,
    String? maintenanceBay,
    List<String>? partsReplaced,
    String? assignedByName,
    String? assignedByEmail,
    String? resolvedByName,
    String? requestedByName,
    String? assignedTechnicianId,
    double? rating,
    List<String>? ratingTags,
    String? ratingComment,
    String? ratedByName,
    String? ratedAt,
    bool? canEditCapability,
    bool? canRateCapability,
    WorkOrderTechnician? technician,
    List<WorkOrderTimelineEntry>? timeline,
  }) {
    return WorkOrderModel(
      id: id ?? this.id,
      code: code ?? this.code,
      issueCategory: issueCategory ?? this.issueCategory,
      busNumber: busNumber ?? this.busNumber,
      vehicleId: vehicleId ?? this.vehicleId,
      depotName: depotName ?? this.depotName,
      depotId: depotId ?? this.depotId,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      description: description ?? this.description,
      instructions: instructions ?? this.instructions,
      slaDueAt: slaDueAt ?? this.slaDueAt,
      requestedAt: requestedAt ?? this.requestedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
      dispatchedAt: dispatchedAt ?? this.dispatchedAt,
      onSiteAt: onSiteAt ?? this.onSiteAt,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      organizationName: organizationName ?? this.organizationName,
      depotAddress: depotAddress ?? this.depotAddress,
      maintenanceBay: maintenanceBay ?? this.maintenanceBay,
      partsReplaced: partsReplaced ?? this.partsReplaced,
      assignedByName: assignedByName ?? this.assignedByName,
      assignedByEmail: assignedByEmail ?? this.assignedByEmail,
      resolvedByName: resolvedByName ?? this.resolvedByName,
      requestedByName: requestedByName ?? this.requestedByName,
      assignedTechnicianId: assignedTechnicianId ?? this.assignedTechnicianId,
      rating: rating ?? this.rating,
      ratingTags: ratingTags ?? this.ratingTags,
      ratingComment: ratingComment ?? this.ratingComment,
      ratedByName: ratedByName ?? this.ratedByName,
      ratedAt: ratedAt ?? this.ratedAt,
      canEditCapability: canEditCapability ?? this.canEditCapability,
      canRateCapability: canRateCapability ?? this.canRateCapability,
      technician: technician ?? this.technician,
      timeline: timeline ?? this.timeline,
    );
  }
}
