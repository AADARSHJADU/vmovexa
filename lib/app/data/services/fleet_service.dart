import 'package:get/get.dart';
import '../constants/api_constants.dart';
import '../models/api_response_model.dart';
import '../models/fleet_models.dart';
import '../models/gps_device_model.dart';
import '../models/vehicle_telemetry_model.dart';
import '../models/trip_models.dart';
import '../models/work_order_model.dart';
import '../models/incident_model.dart';
import '../models/activity_log_model.dart';
import '../models/notification_model.dart';
import 'http_client_service.dart';

class FleetService extends GetxService {
  static FleetService get to => Get.find<FleetService>();

  HttpClientService get _http => HttpClientService.to;

  /// GET /dashboard/admin/kpis
  Future<ApiResponseModel<FleetKpisModel>> getDashboardKpis() async {
    return _http.get<FleetKpisModel>(
      ApiConstants.dashboardKpis,
      requiresAuth: true,
      create: (data) => FleetKpisModel.fromJson(
        data is Map ? Map<String, dynamic>.from(data) : {},
      ),
    );
  }

  /// GET /fleets
  Future<ApiResponseModel<List<FleetItemModel>>> getFleets({
    int page = 1,
    int limit = 20,
    String search = '',
    String status = '',
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search.isNotEmpty) 'search': search,
      if (status.isNotEmpty) 'status': status,
    };

    return _http.get<List<FleetItemModel>>(
      ApiConstants.fleets,
      queryParams: queryParams,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data.map((item) => FleetItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List).map((item) => FleetItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['items'] is List) {
          return (data['items'] as List).map((item) => FleetItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        }
        return <FleetItemModel>[];
      },
    );
  }

  /// POST /fleets
  Future<ApiResponseModel<dynamic>> createFleet(Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.fleets,
      body: data,
      requiresAuth: true,
    );
  }

  /// GET /fleets/:id
  Future<ApiResponseModel<dynamic>> getFleet(String id) async {
    return _http.get(
      ApiConstants.fleetOne(id),
      requiresAuth: true,
    );
  }

  /// PATCH /fleets/:id
  Future<ApiResponseModel<dynamic>> updateFleet(String id, Map<String, dynamic> data) async {
    return _http.patch(
      ApiConstants.fleetOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// PATCH /fleets/:id/approve
  Future<ApiResponseModel<dynamic>> approveFleet(String id) async {
    return _http.patch(
      ApiConstants.fleetApprove(id),
      requiresAuth: true,
    );
  }

  /// PATCH /fleets/:id/reject
  Future<ApiResponseModel<dynamic>> rejectFleet(String id, String reason) async {
    return _http.patch(
      ApiConstants.fleetReject(id),
      body: {'reason': reason},
      requiresAuth: true,
    );
  }

  /// PATCH /fleets/:id (status update)
  Future<ApiResponseModel<dynamic>> updateFleetStatus(String id, String status) async {
    return _http.patch(
      ApiConstants.fleetOne(id),
      body: {'status': status},
      requiresAuth: true,
    );
  }

  /// POST /fleets/:id/assign-vehicle
  Future<ApiResponseModel<dynamic>> assignVehicleToFleet(String fleetId, String vehicleId) async {
    return _http.post(
      ApiConstants.fleetAssignVehicle(fleetId),
      body: {'vehicle_id': vehicleId},
      requiresAuth: true,
    );
  }

  /// POST /fleets/:id/unassign-vehicle
  Future<ApiResponseModel<dynamic>> unassignVehicleFromFleet(String fleetId, String vehicleId) async {
    return _http.post(
      ApiConstants.fleetUnassignVehicle(fleetId),
      body: {'vehicle_id': vehicleId},
      requiresAuth: true,
    );
  }


  /// GET /depots
  Future<ApiResponseModel<List<DepotItemModel>>> getDepots({
    int page = 1,
    int limit = 100,
    String search = '',
    String status = '',
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search.isNotEmpty) 'search': search,
      if (status.isNotEmpty && status != 'all') 'status': status,
    };

    return _http.get<List<DepotItemModel>>(
      ApiConstants.depots,
      queryParams: queryParams,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data.map((item) => DepotItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List).map((item) => DepotItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['items'] is List) {
          return (data['items'] as List).map((item) => DepotItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        }
        return <DepotItemModel>[];
      },
    );
  }

  /// GET /depots/:id
  Future<ApiResponseModel<DepotItemModel>> getDepot(String id) async {
    return _http.get<DepotItemModel>(
      ApiConstants.depotOne(id),
      requiresAuth: true,
      create: (data) => DepotItemModel.fromJson(
        data is Map ? Map<String, dynamic>.from(data) : {},
      ),
    );
  }

  /// POST /depots
  Future<ApiResponseModel<dynamic>> addDepot(Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.depots,
      body: data,
      requiresAuth: true,
    );
  }

  /// PATCH /depots/:id
  Future<ApiResponseModel<dynamic>> updateDepot(String id, Map<String, dynamic> data) async {
    return _http.patch(
      ApiConstants.depotOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// DELETE /depots/:id
  Future<ApiResponseModel<dynamic>> deleteDepot(String id) async {
    return _http.delete(
      ApiConstants.depotOne(id),
      requiresAuth: true,
    );
  }

  /// PATCH /depots/:id (Status Toggle)
  Future<ApiResponseModel<dynamic>> updateDepotStatus(String id, String status) async {
    return _http.patch(
      ApiConstants.depotOne(id),
      body: {'status': status},
      requiresAuth: true,
    );
  }


  /// GET /users?roleCode=ROLE-FLEET-OPERATOR (matches AdminVehiclesPage All Operators dropdown)
  Future<ApiResponseModel<List<FleetItemModel>>> getFleetOperators({
    int page = 1,
    int limit = 100,
    String search = '',
  }) async {
    final queryParams = <String, dynamic>{
      'roleCode': 'ROLE-FLEET-OPERATOR',
      'page': page,
      'limit': limit,
      if (search.isNotEmpty) 'search': search,
    };

    return _http.get<List<FleetItemModel>>(
      ApiConstants.users,
      queryParams: queryParams,
      requiresAuth: true,
      create: (data) {
        List raw = const [];
        if (data is List) {
          raw = data;
        } else if (data is Map && data['rows'] is List) {
          raw = data['rows'] as List;
        } else if (data is Map && data['items'] is List) {
          raw = data['items'] as List;
        } else if (data is Map && data['users'] is List) {
          raw = data['users'] as List;
        } else if (data is Map && data['data'] is List) {
          raw = data['data'] as List;
        }
        return raw.whereType<Map>().map((item) {
          final m = Map<String, dynamic>.from(item);
          return FleetItemModel.fromJson({
            ...m,
            'name': (m['name'] ?? m['full_name'] ?? m['company_name'] ?? m['email'] ?? 'Operator #${m['id']}').toString(),
          });
        }).toList();
      },
    );
  }

  /// GET /vehicles
  Future<ApiResponseModel<List<VehicleItemModel>>> getVehicles({
    int page = 1,
    int limit = 20,
    String search = '',
    String status = '',
    String fleetId = '',
    String routeId = '',
    String excludeStatus = '',
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search.isNotEmpty) 'search': search,
      if (status.isNotEmpty) 'status': status,
      if (fleetId.isNotEmpty) 'fleet_id': fleetId,
      if (routeId.isNotEmpty) 'route_id': routeId,
      if (excludeStatus.isNotEmpty) 'exclude_status': excludeStatus,
    };

    return _http.get<List<VehicleItemModel>>(
      ApiConstants.vehicles,
      queryParams: queryParams,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data.map((item) => VehicleItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List).map((item) => VehicleItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['items'] is List) {
          return (data['items'] as List).map((item) => VehicleItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        }
        return <VehicleItemModel>[];
      },
    );
  }

  /// POST /vehicles
  Future<ApiResponseModel<dynamic>> addVehicle(Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.vehicles,
      body: data,
      requiresAuth: true,
    );
  }

  /// GET /vehicles/:id
  Future<ApiResponseModel<VehicleItemModel>> getVehicle(String id) async {
    return _http.get<VehicleItemModel>(
      ApiConstants.vehicleOne(id),
      requiresAuth: true,
      create: (data) {
        if (data is Map) {
          final map = Map<String, dynamic>.from(data);
          if (map['vehicle'] is Map) {
            return VehicleItemModel.fromJson(Map<String, dynamic>.from(map['vehicle']));
          }
          return VehicleItemModel.fromJson(map);
        }
        return VehicleItemModel.fromJson({});
      },
    );
  }

  /// PATCH /vehicles/:id
  Future<ApiResponseModel<dynamic>> updateVehicle(String id, Map<String, dynamic> data) async {
    return _http.patch(
      ApiConstants.vehicleOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// DELETE /vehicles/:id
  Future<ApiResponseModel<dynamic>> deleteVehicle(String id) async {
    return _http.delete(
      ApiConstants.vehicleOne(id),
      requiresAuth: true,
    );
  }

  /// PATCH /vehicles/:id/assign-driver
  Future<ApiResponseModel<dynamic>> assignDriverToVehicle(String vehicleId, String driverId) async {
    return _http.patch(
      ApiConstants.vehicleAssignDriver(vehicleId),
      body: {'driverId': driverId, 'driver_id': driverId},
      requiresAuth: true,
    );
  }

  /// PATCH /vehicles/:id/assign-gps
  Future<ApiResponseModel<dynamic>> assignGpsToVehicle(String vehicleId, String gpsDeviceId) async {
    return _http.patch(
      ApiConstants.vehicleAssignGps(vehicleId),
      body: {'gpsDeviceId': gpsDeviceId, 'gps_device_id': gpsDeviceId},
      requiresAuth: true,
    );
  }

  /// GET /vehicles/:id/telemetry
  Future<ApiResponseModel<VehicleTelemetryModel>> getVehicleTelemetry(String id) async {
    return _http.get<VehicleTelemetryModel>(
      ApiConstants.vehicleTelemetry(id),
      requiresAuth: true,
      create: (data) {
        if (data is Map<String, dynamic>) {
          return VehicleTelemetryModel.fromJson(data);
        } else if (data is Map) {
          return VehicleTelemetryModel.fromJson(Map<String, dynamic>.from(data));
        }
        return VehicleTelemetryModel(vehicleId: id);
      },
    );
  }

  /// GET /routes
  Future<ApiResponseModel<List<RouteItemModel>>> getRoutes({
    int page = 1,
    int limit = 100,
    String search = '',
    String status = '',
    String excludeStatus = '',
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search.isNotEmpty) 'search': search,
      if (status.isNotEmpty) 'status': status,
      if (excludeStatus.isNotEmpty) 'exclude_status': excludeStatus,
    };

    return _http.get<List<RouteItemModel>>(
      ApiConstants.routes,
      queryParams: queryParams,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data.map((item) => RouteItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List).map((item) => RouteItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['items'] is List) {
          return (data['items'] as List).map((item) => RouteItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['routes'] is List) {
          return (data['routes'] as List).map((item) => RouteItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['data'] is List) {
          return (data['data'] as List).map((item) => RouteItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        }
        return <RouteItemModel>[];
      },
    );
  }

  /// GET /routes/:id
  Future<ApiResponseModel<RouteItemModel>> getRoute(String id) async {
    return _http.get<RouteItemModel>(
      ApiConstants.routeOne(id),
      requiresAuth: true,
      create: (data) {
        if (data is Map<String, dynamic>) {
          return RouteItemModel.fromJson(data);
        } else if (data is Map) {
          return RouteItemModel.fromJson(Map<String, dynamic>.from(data));
        }
        throw Exception('Invalid route data format');
      },
    );
  }

  /// POST /routes
  Future<ApiResponseModel<dynamic>> addRoute(Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.routes,
      body: data,
      requiresAuth: true,
    );
  }

  /// PATCH /routes/:id
  Future<ApiResponseModel<dynamic>> updateRoute(String id, Map<String, dynamic> data) async {
    return _http.patch(
      ApiConstants.routeOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// DELETE /routes/:id
  Future<ApiResponseModel<dynamic>> deleteRoute(String id) async {
    return _http.delete(
      ApiConstants.routeOne(id),
      requiresAuth: true,
    );
  }

  /// POST /routes/:id/approve
  Future<ApiResponseModel<dynamic>> approveRoute(String id) async {
    return _http.post(
      ApiConstants.routeApprove(id),
      requiresAuth: true,
    );
  }

  /// POST /routes/:id/reject
  Future<ApiResponseModel<dynamic>> rejectRoute(String id, String reason) async {
    return _http.post(
      ApiConstants.routeReject(id),
      body: {'reason': reason},
      requiresAuth: true,
    );
  }

  /// POST /routes/:id/assign-vehicle
  Future<ApiResponseModel<dynamic>> assignVehicleToRoute(String id, Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.routeAssignVehicle(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// GET /routes/:id/vehicles
  Future<ApiResponseModel<List<RouteAssignmentModel>>> getRouteVehicles(String id) async {
    return _http.get<List<RouteAssignmentModel>>(
      ApiConstants.routeVehicles(id),
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data.map((item) => RouteAssignmentModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List).map((item) => RouteAssignmentModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['items'] is List) {
          return (data['items'] as List).map((item) => RouteAssignmentModel.fromJson(Map<String, dynamic>.from(item))).toList();
        }
        return <RouteAssignmentModel>[];
      },
    );
  }

  /// POST /routes/assignments/:id/approve
  Future<ApiResponseModel<dynamic>> approveRouteAssignment(String assignmentId) async {
    return _http.post(
      ApiConstants.routeAssignmentApprove(assignmentId),
      requiresAuth: true,
    );
  }

  /// POST /routes/assignments/:id/reject
  Future<ApiResponseModel<dynamic>> rejectRouteAssignment(String assignmentId, String reason) async {
    return _http.post(
      ApiConstants.routeAssignmentReject(assignmentId),
      body: {'reason': reason},
      requiresAuth: true,
    );
  }

  /// DELETE /routes/assignments/:id
  Future<ApiResponseModel<dynamic>> deleteRouteAssignment(String assignmentId) async {
    return _http.delete(
      ApiConstants.routeAssignmentDelete(assignmentId),
      requiresAuth: true,
    );
  }

  /// POST /google-apis/demo/places (Google Places Search)
  Future<ApiResponseModel<List<GooglePlaceItemModel>>> searchGooglePlaces(String query) async {
    return _http.post<List<GooglePlaceItemModel>>(
      ApiConstants.googlePlacesDemo,
      body: {'query': query},
      requiresAuth: true,
      create: (data) {
        if (data is Map && data['places'] is List) {
          return (data['places'] as List)
              .map((p) => GooglePlaceItemModel.fromJson(Map<String, dynamic>.from(p)))
              .toList();
        } else if (data is List) {
          return data
              .map((p) => GooglePlaceItemModel.fromJson(Map<String, dynamic>.from(p)))
              .toList();
        }
        return <GooglePlaceItemModel>[];
      },
    );
  }

  /// POST /google-apis/demo/routes (Google Routes Driving Path Computation)
  Future<ApiResponseModel<GoogleRouteComputeResult>> computeGoogleRoute({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
    List<Map<String, double>> intermediates = const [],
  }) async {
    final payload = <String, dynamic>{
      'origin': '$startLat,$startLng',
      'destination': '$endLat,$endLng',
      if (intermediates.isNotEmpty) 'intermediates': intermediates,
    };

    return _http.post<GoogleRouteComputeResult>(
      ApiConstants.googleRoutesDemo,
      body: payload,
      requiresAuth: true,
      create: (data) {
        if (data is Map<String, dynamic>) {
          return GoogleRouteComputeResult.fromJson(data);
        } else if (data is Map) {
          return GoogleRouteComputeResult.fromJson(Map<String, dynamic>.from(data));
        }
        throw Exception('Invalid route computation response');
      },
    );
  }

  /// Build Google Static Maps URL with origin, destination, intermediate stops and polyline path
  String buildStaticMapUrl({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
    List<Map<String, dynamic>> stops = const [],
    String? polyline,
    String mapType = 'roadmap',
    int width = 640,
    int height = 340,
  }) {
    final buffer = StringBuffer('https://maps.googleapis.com/maps/api/staticmap?');
    buffer.write('size=${width}x$height');
    buffer.write('&maptype=$mapType');

    // Origin Pin (Green 'A')
    buffer.write('&markers=color:green%7Clabel:A%7C$startLat,$startLng');

    // Intermediate Waypoints (Blue '1', '2', '3'...)
    for (int i = 0; i < stops.length; i++) {
      final s = stops[i];
      final sLat = s['latitude'] ?? s['lat'];
      final sLng = s['longitude'] ?? s['lng'];
      if (sLat != null && sLng != null) {
        final label = (i + 1) <= 9 ? '${i + 1}' : 'S';
        buffer.write('&markers=color:blue%7Clabel:$label%7C$sLat,$sLng');
      }
    }

    // Destination Pin (Red 'B')
    buffer.write('&markers=color:red%7Clabel:B%7C$endLat,$endLng');

    // Driving Polyline path
    if (polyline != null && polyline.isNotEmpty) {
      buffer.write('&path=color:0x2563ebff%7Cweight:5%7Cenc:${Uri.encodeComponent(polyline)}');
    }

    buffer.write('&key=${ApiConstants.googleMapsApiKey}');
    return buffer.toString();
  }

  /// GET /gps-devices (typed as `List<GpsDeviceItemModel>`)
  Future<ApiResponseModel<List<GpsDeviceItemModel>>> getGpsDevicesList({
    int page = 1,
    int limit = 100,
  }) async {
    return _http.get<List<GpsDeviceItemModel>>(
      ApiConstants.gpsDevices,
      queryParams: {'page': page, 'limit': limit},
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data.map((item) => GpsDeviceItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List).map((item) => GpsDeviceItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['items'] is List) {
          return (data['items'] as List).map((item) => GpsDeviceItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        }
        return <GpsDeviceItemModel>[];
      },
    );
  }


  /// GET /drivers
  Future<ApiResponseModel<List<DriverItemModel>>> getDrivers({
    int page = 1,
    int limit = 100,
    String search = '',
    String status = '',
    String excludeStatus = '',
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search.isNotEmpty) 'search': search,
      if (status.isNotEmpty) 'status': status,
      if (excludeStatus.isNotEmpty) 'exclude_status': excludeStatus,
    };

    return _http.get<List<DriverItemModel>>(
      ApiConstants.drivers,
      queryParams: queryParams,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data.map((item) => DriverItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List).map((item) => DriverItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['items'] is List) {
          return (data['items'] as List).map((item) => DriverItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['drivers'] is List) {
          return (data['drivers'] as List).map((item) => DriverItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['data'] is List) {
          return (data['data'] as List).map((item) => DriverItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['data'] is Map && data['data']['rows'] is List) {
          return (data['data']['rows'] as List).map((item) => DriverItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['data'] is Map && data['data']['items'] is List) {
          return (data['data']['items'] as List).map((item) => DriverItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['data'] is Map && data['data']['drivers'] is List) {
          return (data['data']['drivers'] as List).map((item) => DriverItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        }
        return <DriverItemModel>[];
      },
    );
  }

  /// GET /drivers/:id
  Future<ApiResponseModel<dynamic>> getDriver(String id) async {
    return _http.get(
      ApiConstants.driverOne(id),
      requiresAuth: true,
    );
  }

  /// POST /drivers
  Future<ApiResponseModel<dynamic>> addDriver(Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.drivers,
      body: data,
      requiresAuth: true,
    );
  }

  /// PATCH /drivers/:id
  Future<ApiResponseModel<dynamic>> updateDriver(String id, Map<String, dynamic> data) async {
    return _http.patch(
      ApiConstants.driverOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// DELETE /drivers/:id
  Future<ApiResponseModel<dynamic>> deleteDriver(String id) async {
    return _http.delete(
      ApiConstants.driverOne(id),
      requiresAuth: true,
    );
  }

  /// PATCH /drivers/:id/status
  Future<ApiResponseModel<dynamic>> updateDriverStatus(String id, String status) async {
    return _http.patch(
      ApiConstants.driverStatus(id),
      body: {'status': status},
      requiresAuth: true,
    );
  }

  /// PATCH /drivers/:id/assign-bus
  Future<ApiResponseModel<dynamic>> assignBusToDriver(String driverId, String vehicleId) async {
    return _http.patch(
      ApiConstants.driverAssignBus(driverId),
      body: {'vehicle_id': vehicleId, 'vehicleId': vehicleId},
      requiresAuth: true,
    );
  }

  /// PATCH /drivers/:id/verify-documents
  Future<ApiResponseModel<dynamic>> verifyDriverDocuments(String id) async {
    return _http.patch(
      ApiConstants.driverVerifyDocs(id),
      body: {'verified': true, 'documents_verified': true},
      requiresAuth: true,
    );
  }

  /// PATCH /drivers/:id/approve
  Future<ApiResponseModel<dynamic>> approveDriver(String id) async {
    return _http.patch(
      ApiConstants.driverApprove(id),
      requiresAuth: true,
    );
  }

  /// PATCH /drivers/:id/reject
  Future<ApiResponseModel<dynamic>> rejectDriver(String id, String reason) async {
    return _http.patch(
      ApiConstants.driverReject(id),
      body: {'reason': reason, 'rejection_reason': reason},
      requiresAuth: true,
    );
  }

  /// GET /dashboard/live-summary
  Future<ApiResponseModel<dynamic>> getLiveSummary() async {
    return _http.get(
      ApiConstants.liveSummary,
      requiresAuth: true,
    );
  }

  /// GET /trips
  Future<ApiResponseModel<List<TripItemModel>>> getTrips({
    int page = 1,
    int limit = 20,
    String search = '',
    String status = '',
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search.isNotEmpty) 'search': search,
      if (status.isNotEmpty && status.toLowerCase() != 'all') 'status': status,
    };

    return _http.get<List<TripItemModel>>(
      ApiConstants.trips,
      queryParams: queryParams,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data
              .whereType<Map>()
              .map((item) => TripItemModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List)
              .whereType<Map>()
              .map((item) => TripItemModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && data['items'] is List) {
          return (data['items'] as List)
              .whereType<Map>()
              .map((item) => TripItemModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
        return <TripItemModel>[];
      },
    );
  }

  /// GET /trips/:id
  Future<ApiResponseModel<TripItemModel>> getTrip(String id) async {
    return _http.get<TripItemModel>(
      ApiConstants.tripOne(id),
      requiresAuth: true,
      create: (data) {
        if (data is Map<String, dynamic>) {
          return TripItemModel.fromJson(data);
        } else if (data is Map && data['rows'] is List && (data['rows'] as List).isNotEmpty) {
          return TripItemModel.fromJson(Map<String, dynamic>.from(data['rows'][0]));
        } else if (data is Map && data['data'] is Map) {
          return TripItemModel.fromJson(Map<String, dynamic>.from(data['data']));
        } else if (data is Map) {
          return TripItemModel.fromJson(Map<String, dynamic>.from(data));
        }
        return TripItemModel(id: id, code: 'TRIP-$id');
      },
    );
  }

  /// PATCH /trips/:id/end
  Future<ApiResponseModel<dynamic>> endTrip(String id) async {
    return _http.patch(
      ApiConstants.tripEnd(id),
      body: {'status': 'completed'},
      requiresAuth: true,
    );
  }

  /// POST /trips
  Future<ApiResponseModel<dynamic>> createTrip(Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.trips,
      body: data,
      requiresAuth: true,
    );
  }


  /// GET /incidents
  Future<ApiResponseModel<List<IncidentItemModel>>> getIncidents({
    int page = 1,
    int limit = 20,
    String? status,
    String? severity,
    String? search,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (status != null && status.isNotEmpty && status != 'ALL') 'status': status,
      if (severity != null && severity.isNotEmpty && severity != 'ALL') 'severity': severity,
      if (search != null && search.isNotEmpty) 'search': search,
    };
    return _http.get<List<IncidentItemModel>>(
      ApiConstants.incidents,
      queryParams: queryParams,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data.map((item) => IncidentItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List).map((item) => IncidentItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['items'] is List) {
          return (data['items'] as List).map((item) => IncidentItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        } else if (data is Map && data['incidents'] is List) {
          return (data['incidents'] as List).map((item) => IncidentItemModel.fromJson(Map<String, dynamic>.from(item))).toList();
        }
        return <IncidentItemModel>[];
      },
    );
  }

  /// GET /incidents/:id
  Future<ApiResponseModel<IncidentItemModel>> getIncidentById(String id) async {
    return _http.get<IncidentItemModel>(
      ApiConstants.incidentOne(id),
      requiresAuth: true,
      create: (data) => IncidentItemModel.fromJson(
        data is Map ? Map<String, dynamic>.from(data) : {},
      ),
    );
  }

  /// POST /incidents
  Future<ApiResponseModel<dynamic>> createIncident(Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.incidents,
      body: data,
      requiresAuth: true,
    );
  }

  /// PATCH /incidents/:id/resolution
  Future<ApiResponseModel<dynamic>> updateIncidentResolution(String id, Map<String, dynamic> data) async {
    return _http.patch(
      ApiConstants.incidentResolution(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// PATCH /incidents/:id/status
  Future<ApiResponseModel<dynamic>> updateIncidentStatus(String id, String status) async {
    return _http.patch(
      ApiConstants.incidentStatus(id),
      body: {'status': status},
      requiresAuth: true,
    );
  }

  /// GET /notifications/settings
  Future<ApiResponseModel<dynamic>> getNotificationSettings() async {
    return _http.get(
      ApiConstants.notificationSettings,
      requiresAuth: true,
    );
  }

  /// PATCH /notifications/settings
  Future<ApiResponseModel<dynamic>> updateNotificationSettings(Map<String, dynamic> settings) async {
    return _http.patch(
      ApiConstants.notificationSettings,
      body: settings,
      requiresAuth: true,
    );
  }

  /// GET /content/:type?role=ROLE-FLEET-OPERATOR
  Future<ApiResponseModel<dynamic>> getContentPage(String type, {String role = 'ROLE-FLEET-OPERATOR'}) async {
    return _http.get(
      ApiConstants.contentPage(type),
      queryParams: {'role': role},
      requiresAuth: true,
    );
  }

  // ==================== GPS / EDGE TRACKING DEVICES ====================

  /// GET /edge-devices (primary) or /gps-devices (fallback)
  Future<ApiResponseModel<List<GpsDeviceModel>>> getGpsDevices({
    int page = 1,
    int limit = 50,
    String search = '',
    String status = '',
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search.isNotEmpty) 'search': search,
      if (status.isNotEmpty && status.toLowerCase() != 'all') 'status': status,
    };

    List<GpsDeviceModel> parseList(dynamic data) {
      if (data is List) {
        return data
            .whereType<Map>()
            .map((item) => GpsDeviceModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      } else if (data is Map && data['rows'] is List) {
        return (data['rows'] as List)
            .whereType<Map>()
            .map((item) => GpsDeviceModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      } else if (data is Map && data['items'] is List) {
        return (data['items'] as List)
            .whereType<Map>()
            .map((item) => GpsDeviceModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      } else if (data is Map && data['devices'] is List) {
        return (data['devices'] as List)
            .whereType<Map>()
            .map((item) => GpsDeviceModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      } else if (data is Map && data['edge_devices'] is List) {
        return (data['edge_devices'] as List)
            .whereType<Map>()
            .map((item) => GpsDeviceModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
      return <GpsDeviceModel>[];
    }

    // Try edge-devices first (matching web frontend fleetGpsService.getGpsDevices)
    final res = await _http.get<List<GpsDeviceModel>>(
      ApiConstants.edgeDevices,
      queryParams: queryParams,
      requiresAuth: true,
      create: parseList,
    );

    if (res.success && res.data != null && res.data!.isNotEmpty) {
      return res;
    }

    // Fallback to gps-devices if edge-devices returned empty or failed
    final fallbackRes = await _http.get<List<GpsDeviceModel>>(
      ApiConstants.gpsDevices,
      queryParams: queryParams,
      requiresAuth: true,
      create: parseList,
    );

    if (fallbackRes.success && fallbackRes.data != null && fallbackRes.data!.isNotEmpty) {
      return fallbackRes;
    }

    return res.success ? res : fallbackRes;
  }

  /// GET /edge-devices/:id or /gps-devices/:id
  Future<ApiResponseModel<GpsDeviceModel>> getGpsDevice(String id) async {
    final res = await _http.get<GpsDeviceModel>(
      ApiConstants.edgeDeviceOne(id),
      requiresAuth: true,
      create: (data) => GpsDeviceModel.fromJson(
        data is Map ? Map<String, dynamic>.from(data) : {},
      ),
    );
    if (res.success && res.data != null) return res;

    return _http.get<GpsDeviceModel>(
      ApiConstants.gpsDeviceOne(id),
      requiresAuth: true,
      create: (data) => GpsDeviceModel.fromJson(
        data is Map ? Map<String, dynamic>.from(data) : {},
      ),
    );
  }

  /// POST /edge-devices or /gps-devices
  Future<ApiResponseModel<dynamic>> createGpsDevice(Map<String, dynamic> data) async {
    final res = await _http.post(
      ApiConstants.edgeDevices,
      body: data,
      requiresAuth: true,
    );
    if (res.success) return res;

    return _http.post(
      ApiConstants.gpsDevices,
      body: data,
      requiresAuth: true,
    );
  }

  /// PATCH /edge-devices/:id or /gps-devices/:id
  Future<ApiResponseModel<dynamic>> updateGpsDevice(String id, Map<String, dynamic> data) async {
    final res = await _http.patch(
      ApiConstants.edgeDeviceOne(id),
      body: data,
      requiresAuth: true,
    );
    if (res.success) return res;

    return _http.patch(
      ApiConstants.gpsDeviceOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// POST /edge-devices/:id/assign or /gps-devices/:id/assign
  Future<ApiResponseModel<dynamic>> assignGpsVehicle(String id, dynamic vehicleId) async {
    final res = await _http.post(
      ApiConstants.edgeDeviceAssign(id),
      body: {'vehicleId': vehicleId},
      requiresAuth: true,
    );
    if (res.success) return res;

    return _http.post(
      ApiConstants.gpsDeviceAssign(id),
      body: {'vehicleId': vehicleId},
      requiresAuth: true,
    );
  }

  /// POST /edge-devices/:id/reboot
  Future<ApiResponseModel<dynamic>> rebootEdgeDevice(String id) async {
    return _http.post(
      ApiConstants.edgeDeviceReboot(id),
      requiresAuth: true,
    );
  }

  /// POST /edge-devices/:id/connectivity-tests
  Future<ApiResponseModel<dynamic>> testEdgeDeviceConnectivity(String id) async {
    return _http.post(
      ApiConstants.edgeDeviceConnectivityTests(id),
      requiresAuth: true,
    );
  }

  /// POST /gps-devices/:id/approve or /edge-devices/:id/toggle
  Future<ApiResponseModel<dynamic>> approveGpsDevice(String id) async {
    final res = await _http.patch(
      ApiConstants.edgeDeviceToggle(id),
      body: {'isActive': true},
      requiresAuth: true,
    );
    if (res.success) return res;

    return _http.post(
      ApiConstants.gpsDeviceApprove(id),
      requiresAuth: true,
    );
  }

  /// POST /gps-devices/:id/reject or /edge-devices/:id/toggle
  Future<ApiResponseModel<dynamic>> rejectGpsDevice(String id, String reason) async {
    final res = await _http.patch(
      ApiConstants.edgeDeviceToggle(id),
      body: {'isActive': false, 'reason': reason},
      requiresAuth: true,
    );
    if (res.success) return res;

    return _http.post(
      ApiConstants.gpsDeviceReject(id),
      body: {'reason': reason},
      requiresAuth: true,
    );
  }

  /// DELETE /edge-devices/:id or /gps-devices/:id
  Future<ApiResponseModel<dynamic>> deleteGpsDevice(String id) async {
    final res = await _http.delete(
      ApiConstants.edgeDeviceOne(id),
      requiresAuth: true,
    );
    if (res.success) return res;

    return _http.delete(
      ApiConstants.gpsDeviceOne(id),
      requiresAuth: true,
    );
  }

  // ==================== WORK ORDERS & TECHNICIAN REQUESTS ====================

  /// GET /work-orders
  Future<ApiResponseModel<List<WorkOrderModel>>> getWorkOrders({
    int page = 1,
    int limit = 20,
    String search = '',
    String urgency = '',
    String status = '',
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search.isNotEmpty) 'search': search,
      if (urgency.isNotEmpty && urgency.toLowerCase() != 'all') 'urgency': urgency,
      if (status.isNotEmpty && status.toLowerCase() != 'all') 'status': status,
    };

    return _http.get<List<WorkOrderModel>>(
      ApiConstants.workOrders,
      queryParams: queryParams,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data
              .whereType<Map>()
              .map((item) => WorkOrderModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List)
              .whereType<Map>()
              .map((item) => WorkOrderModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && data['items'] is List) {
          return (data['items'] as List)
              .whereType<Map>()
              .map((item) => WorkOrderModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
        return <WorkOrderModel>[];
      },
    );
  }

  /// GET /work-orders/:id
  Future<ApiResponseModel<WorkOrderModel>> getWorkOrder(String id) async {
    return _http.get<WorkOrderModel>(
      ApiConstants.workOrderOne(id),
      requiresAuth: true,
      create: (data) {
        if (data is Map<String, dynamic>) {
          return WorkOrderModel.fromJson(data);
        } else if (data is Map && data['rows'] is List && (data['rows'] as List).isNotEmpty) {
          return WorkOrderModel.fromJson(Map<String, dynamic>.from(data['rows'][0]));
        } else if (data is Map && data['data'] is Map) {
          return WorkOrderModel.fromJson(Map<String, dynamic>.from(data['data']));
        } else if (data is Map) {
          return WorkOrderModel.fromJson(Map<String, dynamic>.from(data));
        }
        return WorkOrderModel(id: id, code: 'WO-$id');
      },
    );
  }

  /// POST /work-orders
  Future<ApiResponseModel<dynamic>> createWorkOrder(Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.workOrders,
      body: data,
      requiresAuth: true,
    );
  }

  /// PATCH /work-orders/:id
  Future<ApiResponseModel<dynamic>> updateWorkOrder(String id, Map<String, dynamic> data) async {
    return _http.patch(
      ApiConstants.workOrderOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// POST /work-orders/:id/rate
  Future<ApiResponseModel<dynamic>> rateWorkOrder(String id, Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.workOrderRate(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// GET /activity-logs
  Future<ApiResponseModel<ActivityLogsResult>> getActivityLogs({
    int page = 1,
    int limit = 10,
    String? search,
    String? category,
    String? event,
    String? severity,
    String? startDate,
    String? endDate,
    String? sortBy,
    String? sortOrder,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search != null && search.isNotEmpty) 'search': search,
      if (category != null && category != 'All') 'category': category,
      if (event != null && event != 'All') 'event': event,
      if (severity != null && severity != 'All') 'severity': severity,
      if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
      if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
      if (sortBy != null && sortBy.isNotEmpty) 'sortBy': sortBy,
      if (sortOrder != null && sortOrder.isNotEmpty) 'sortOrder': sortOrder,
    };

    return _http.get<ActivityLogsResult>(
      ApiConstants.activityLogs,
      queryParams: queryParams,
      requiresAuth: true,
      create: (data) => ActivityLogsResult.fromJson(data),
    );
  }

  /// GET /activity-logs/categories
  Future<ApiResponseModel<List<String>>> getActivityCategories() async {
    return _http.get<List<String>>(
      ApiConstants.activityLogsCategories,
      requiresAuth: true,
      create: (data) {
        if (data is List) return data.map((e) => e.toString()).toList();
        if (data is Map && data['categories'] is List) {
          return (data['categories'] as List).map((e) => e.toString()).toList();
        }
        return <String>[];
      },
    );
  }

  /// GET /activity-logs/filters
  Future<ApiResponseModel<Map<String, dynamic>>> getActivityFilters() async {
    return _http.get<Map<String, dynamic>>(
      ApiConstants.activityLogsFilters,
      requiresAuth: true,
      create: (data) => data is Map ? Map<String, dynamic>.from(data) : {},
    );
  }

  /// GET /notifications
  Future<ApiResponseModel<List<AppNotificationModel>>> getNotifications({
    int page = 1,
    int limit = 50,
    String? search,
    String? read,
    String? severity,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (read != null && read.trim().isNotEmpty) 'read': read.trim(),
      if (severity != null && severity.trim().isNotEmpty) 'severity': severity.trim(),
    };
    return _http.get<List<AppNotificationModel>>(
      ApiConstants.notifications,
      queryParams: query,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data
              .map((e) => AppNotificationModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
        } else if (data is Map && (data['rows'] is List || data['items'] is List || data['notifications'] is List)) {
          final list = (data['rows'] ?? data['items'] ?? data['notifications']) as List;
          return list
              .map((e) => AppNotificationModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
        }
        return <AppNotificationModel>[];
      },
    );
  }

  /// POST /notifications/:id/read
  Future<ApiResponseModel<dynamic>> markNotificationRead(String id) async {
    return _http.post(
      ApiConstants.notificationRead(id),
      body: {},
      requiresAuth: true,
    );
  }

  /// POST /notifications/read-all
  Future<ApiResponseModel<dynamic>> markAllNotificationsRead() async {
    return _http.post(
      ApiConstants.notificationReadAll,
      body: {},
      requiresAuth: true,
    );
  }

  /// DELETE /notifications/:id
  Future<ApiResponseModel<dynamic>> deleteNotification(String id) async {
    return _http.delete(
      ApiConstants.notificationDelete(id),
      requiresAuth: true,
    );
  }

  /// DELETE /notifications
  Future<ApiResponseModel<dynamic>> clearAllNotifications() async {
    return _http.delete(
      ApiConstants.notifications,
      requiresAuth: true,
    );
  }

  // ==================== FLEET EXTENSIONS & QUOTAS ====================

  /// GET /fleets/quotas
  Future<ApiResponseModel<dynamic>> getFleetQuotas() async {
    return _http.get(
      ApiConstants.fleetQuotas,
      requiresAuth: true,
    );
  }

  /// DELETE /fleets/:id
  Future<ApiResponseModel<dynamic>> deleteFleet(String id) async {
    return _http.delete(
      ApiConstants.fleetOne(id),
      requiresAuth: true,
    );
  }

  /// PUT /fleets/:id
  Future<ApiResponseModel<dynamic>> replaceFleet(String id, Map<String, dynamic> data) async {
    return _http.put(
      ApiConstants.fleetOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// PUT /depots/:id
  Future<ApiResponseModel<dynamic>> replaceDepot(String id, Map<String, dynamic> data) async {
    return _http.put(
      ApiConstants.depotOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// PUT /drivers/:id
  Future<ApiResponseModel<dynamic>> replaceDriver(String id, Map<String, dynamic> data) async {
    return _http.put(
      ApiConstants.driverOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// GET /drivers/:id/documents
  Future<ApiResponseModel<dynamic>> getDriverDocuments(String id) async {
    return _http.get(
      ApiConstants.driverDocs(id),
      requiresAuth: true,
    );
  }

  /// PUT /vehicles/:id
  Future<ApiResponseModel<dynamic>> replaceVehicle(String id, Map<String, dynamic> data) async {
    return _http.put(
      ApiConstants.vehicleOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// PATCH /vehicles/:id/approve
  Future<ApiResponseModel<dynamic>> approveVehicle(String id) async {
    return _http.patch(
      ApiConstants.vehicleApprove(id),
      requiresAuth: true,
    );
  }

  /// PATCH /vehicles/:id/reject
  Future<ApiResponseModel<dynamic>> rejectVehicle(String id, String reason) async {
    return _http.patch(
      ApiConstants.vehicleReject(id),
      body: {'reason': reason},
      requiresAuth: true,
    );
  }

  /// GET /vehicles/:id/documents
  Future<ApiResponseModel<dynamic>> getVehicleDocuments(String id) async {
    return _http.get(
      ApiConstants.vehicleDocuments(id),
      requiresAuth: true,
    );
  }

  /// PATCH /vehicles/:id/documents/:docId/approve
  Future<ApiResponseModel<dynamic>> approveVehicleDocument(String vehicleId, String docId) async {
    return _http.patch(
      ApiConstants.vehicleDocumentApprove(vehicleId, docId),
      requiresAuth: true,
    );
  }

  /// PATCH /vehicles/:id/documents/:docId/reject
  Future<ApiResponseModel<dynamic>> rejectVehicleDocument(String vehicleId, String docId, String reason) async {
    return _http.patch(
      ApiConstants.vehicleDocumentReject(vehicleId, docId),
      body: {'reason': reason},
      requiresAuth: true,
    );
  }

  /// PUT /routes/:id
  Future<ApiResponseModel<dynamic>> replaceRoute(String id, Map<String, dynamic> data) async {
    return _http.put(
      ApiConstants.routeOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// DELETE /incidents/:id
  Future<ApiResponseModel<dynamic>> deleteIncident(String id) async {
    return _http.delete(
      ApiConstants.incidentOne(id),
      requiresAuth: true,
    );
  }

  /// PATCH /incidents/:id
  Future<ApiResponseModel<dynamic>> updateIncident(String id, Map<String, dynamic> data) async {
    return _http.patch(
      ApiConstants.incidentOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// PUT /incidents/:id
  Future<ApiResponseModel<dynamic>> replaceIncident(String id, Map<String, dynamic> data) async {
    return _http.put(
      ApiConstants.incidentOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// DELETE /trips/:id
  Future<ApiResponseModel<dynamic>> deleteTrip(String id) async {
    return _http.delete(
      ApiConstants.tripOne(id),
      requiresAuth: true,
    );
  }

  /// PATCH /trips/:id
  Future<ApiResponseModel<dynamic>> updateTrip(String id, Map<String, dynamic> data) async {
    return _http.patch(
      ApiConstants.tripOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// PUT /trips/:id
  Future<ApiResponseModel<dynamic>> replaceTrip(String id, Map<String, dynamic> data) async {
    return _http.put(
      ApiConstants.tripOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  // ==================== VEHICLE SLOTS (TIMETABLE SCHEDULING) ====================

  /// GET /vehicle-slots
  Future<ApiResponseModel<dynamic>> getVehicleSlots({
    int page = 1,
    int limit = 50,
    String? vehicleId,
    String? routeId,
    String? status,
    String? shiftType,
    String? search,
    String? date,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (vehicleId != null && vehicleId.isNotEmpty) 'vehicleId': vehicleId,
      if (routeId != null && routeId.isNotEmpty) 'routeId': routeId,
      if (status != null && status.isNotEmpty) 'status': status,
      if (shiftType != null && shiftType.isNotEmpty) 'shift_type': shiftType,
      if (search != null && search.isNotEmpty) 'search': search,
      if (date != null && date.isNotEmpty) 'date': date,
    };
    return _http.get(
      ApiConstants.vehicleSlots,
      queryParams: queryParams,
      requiresAuth: true,
    );
  }

  /// POST /vehicle-slots
  Future<ApiResponseModel<dynamic>> createVehicleSlot(Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.vehicleSlots,
      body: data,
      requiresAuth: true,
    );
  }

  /// GET /vehicle-slots/:id
  Future<ApiResponseModel<dynamic>> getVehicleSlot(String id) async {
    return _http.get(
      ApiConstants.vehicleSlotOne(id),
      requiresAuth: true,
    );
  }

  /// PATCH /vehicle-slots/:id
  Future<ApiResponseModel<dynamic>> updateVehicleSlot(String id, Map<String, dynamic> data) async {
    return _http.patch(
      ApiConstants.vehicleSlotOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// PUT /vehicle-slots/:id
  Future<ApiResponseModel<dynamic>> replaceVehicleSlot(String id, Map<String, dynamic> data) async {
    return _http.put(
      ApiConstants.vehicleSlotOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// DELETE /vehicle-slots/:id
  Future<ApiResponseModel<dynamic>> deleteVehicleSlot(String id) async {
    return _http.delete(
      ApiConstants.vehicleSlotOne(id),
      requiresAuth: true,
    );
  }

  /// POST /vehicle-slots/check-conflict
  Future<ApiResponseModel<dynamic>> checkVehicleSlotConflict(Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.vehicleSlotsCheckConflict,
      body: data,
      requiresAuth: true,
    );
  }

  /// GET /vehicle-slots/timetable/grid
  Future<ApiResponseModel<dynamic>> getVehicleSlotsTimetableGrid({
    String? date,
    String? depotId,
    String? routeId,
  }) async {
    final queryParams = <String, dynamic>{
      if (date != null && date.isNotEmpty) 'date': date,
      if (depotId != null && depotId.isNotEmpty) 'depotId': depotId,
      if (routeId != null && routeId.isNotEmpty) 'routeId': routeId,
    };
    return _http.get(
      ApiConstants.vehicleSlotsTimetableGrid,
      queryParams: queryParams,
      requiresAuth: true,
    );
  }
}
