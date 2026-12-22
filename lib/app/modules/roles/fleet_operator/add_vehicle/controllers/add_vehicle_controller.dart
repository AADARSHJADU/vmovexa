import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vmovexa/app/data/models/fleet_models.dart';
import 'package:vmovexa/app/data/services/auth_service.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/data/services/http_client_service.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../vehicle_list/views/vehicle_list_view.dart';

class AddVehicleController extends GetxController {
  final formKey = GlobalKey<FormState>();

  // Mode & Loading state
  final RxBool isEditMode = false.obs;
  String? editVehicleId;
  final RxBool isLoadingData = false.obs;
  final RxBool isSubmitting = false.obs;

  // Text Form Controllers
  final regNoController = TextEditingController();
  final chassisNoController = TextEditingController();
  final modelNoController = TextEditingController();
  final capacityController = TextEditingController(text: 'seats_42_default'.tr);
  final sourceController = TextEditingController();
  final destController = TextEditingController();

  // Dropdown Lists & Auto-linked Fleet / Depot
  final RxList<FleetItemModel> fleetsList = <FleetItemModel>[].obs;
  final RxnString selectedFleetId = RxnString();
  final RxString initialFleetName = ''.obs;

  final RxList<DepotItemModel> depotsList = <DepotItemModel>[].obs;
  final RxnString selectedDepotId = RxnString();
  final RxString initialDepotName = ''.obs;

  final RxList<RouteItemModel> routesList = <RouteItemModel>[].obs;
  final RxnString selectedRouteId = RxnString();
  final RxString initialRouteName = ''.obs;

  // Classification & Fuel types (matching AddVehiclePage.jsx)
  final List<String> vehicleTypes = const [
    '24L Sleeper',
    'Non-Sleeper',
    'Mini Bus',
    'AC Bus',
    'Electric Bus',
  ];
  final RxString selectedVehicleType = 'Non-Sleeper'.obs;

  final List<String> fuelTypes = const [
    'Electric (EV)',
    'CNG',
    'Diesel',
    'Hybrid',
  ];
  final RxString selectedFuelType = 'Electric (EV)'.obs;

  // Fleet Portal: create => 'pending_approval'; edit => 'Active' | 'Inactive'
  final RxString status = 'pending_approval'.obs;

  // Display Screen Configuration Counters (matching AddVehiclePage.jsx)
  final RxInt frontDisplay = 1.obs;
  final RxInt leftDisplay = 2.obs;
  final RxInt rightDisplay = 2.obs;
  final RxInt rearDisplay = 1.obs;

  int get totalDisplays =>
      frontDisplay.value + leftDisplay.value + rightDisplay.value + rearDisplay.value;

  void incrementFront() => frontDisplay.value++;
  void decrementFront() {
    if (frontDisplay.value > 0) frontDisplay.value--;
  }

  void incrementLeft() => leftDisplay.value++;
  void decrementLeft() {
    if (leftDisplay.value > 0) leftDisplay.value--;
  }

  void incrementRight() => rightDisplay.value++;
  void decrementRight() {
    if (rightDisplay.value > 0) rightDisplay.value--;
  }

  void incrementRear() => rearDisplay.value++;
  void decrementRear() {
    if (rearDisplay.value > 0) rearDisplay.value--;
  }

  // Edge HDMI Output Mapping (matching AddVehiclePage.jsx)
  static const List<String> hdmiPorts = [
    'HDMI_1',
    'HDMI_2',
    'HDMI_3',
    'HDMI_4',
  ];

  final RxMap<String, String> hdmiMapping = <String, String>{
    'front': 'HDMI_1',
    'left': 'HDMI_2',
    'right': 'HDMI_3',
    'rear': 'HDMI_4',
  }.obs;

  void updateHdmiMapping(String logicalPosition, String port) {
    final previousPort = hdmiMapping[logicalPosition];
    String? occupiedPosition;
    for (final entry in hdmiMapping.entries) {
      if (entry.key != logicalPosition && entry.value == port) {
        occupiedPosition = entry.key;
        break;
      }
    }
    hdmiMapping[logicalPosition] = port;
    if (occupiedPosition != null && previousPort != null) {
      hdmiMapping[occupiedPosition] = previousPort;
    }
  }

  // Documents Map (keys: 'rc', 'fitness', 'transport_license', 'insurance')
  final RxMap<String, FleetDocumentModel> documentsMap = <String, FleetDocumentModel>{}.obs;
  final RxBool isUploadingDoc = false.obs;
  final RxString uploadingDocType = ''.obs;

  // Bus Photos
  final RxList<String> busPhotos = <String>[].obs;
  final RxBool isUploadingPhoto = false.obs;

  final ImagePicker _picker = ImagePicker();

  // Field validation errors
  final RxMap<String, String> fieldErrors = <String, String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadDropdownsData();
    _handleArguments();
  }

  void _handleArguments() {
    final args = Get.arguments;
    if (args == null) return;

    if (args is VehicleItemModel) {
      isEditMode.value = true;
      editVehicleId = args.id;
      _populateFromVehicleModel(args);
      _loadVehicleDetails(args.id);
    } else if (args is Map) {
      final mapArgs = Map<String, dynamic>.from(args);
      if (mapArgs['id'] != null || mapArgs['vehicleId'] != null) {
        isEditMode.value = true;
        editVehicleId = (mapArgs['id'] ?? mapArgs['vehicleId']).toString();
        if (mapArgs['vehicle'] is VehicleItemModel) {
          _populateFromVehicleModel(mapArgs['vehicle'] as VehicleItemModel);
        }
        _loadVehicleDetails(editVehicleId!);
      } else if (mapArgs['fleet_id'] != null) {
        // Pre-select fleet when creating from fleet details
        selectedFleetId.value = mapArgs['fleet_id']?.toString();
      }
    } else if (args is String && args.isNotEmpty) {
      isEditMode.value = true;
      editVehicleId = args;
      _loadVehicleDetails(args);
    }
  }

  Future<void> loadDropdownsData() async {
    isLoadingData.value = true;
    try {
      await Future.wait([
        _loadFleets(),
        _loadDepots(),
        _loadRoutes(),
      ]);
      _resolveFleetPortalAutoLink();
    } catch (e) {
      debugPrint('Error loading vehicle form options: $e');
    } finally {
      isLoadingData.value = false;
    }
  }

  Future<void> _loadFleets() async {
    try {
      final res = await FleetService.to.getFleets(limit: 100);
      if (res.success && res.data != null) {
        fleetsList.assignAll(res.data!);
      }
    } catch (_) {}
  }

  Future<void> _loadDepots() async {
    try {
      final res = await FleetService.to.getDepots(limit: 100);
      if (res.success && res.data != null) {
        depotsList.assignAll(res.data!);
      }
    } catch (_) {}
  }

  void _resolveFleetPortalAutoLink() {
    final user = Get.isRegistered<AuthService>() ? AuthService.to.currentUser : null;

    if (isEditMode.value) {
      if (initialFleetName.value.isEmpty && selectedFleetId.value != null) {
        final f = fleetsList.firstWhereOrNull((e) => e.id.toString() == selectedFleetId.value);
        if (f != null) initialFleetName.value = f.name;
      }
      if (initialDepotName.value.isEmpty && selectedDepotId.value != null) {
        final d = depotsList.firstWhereOrNull((e) => e.id.toString() == selectedDepotId.value);
        if (d != null) initialDepotName.value = d.name;
      }
      return;
    }

    // Match AddVehiclePage.jsx isFleetPortal auto-linked Fleet & Depot logic
    final userId = user?.id?.trim() ?? '';
    final userFleetId = user?.fleetId?.trim() ?? '';
    final userEmail = user?.email?.trim().toLowerCase() ?? '';
    final userName = user?.name?.trim().toLowerCase() ?? '';

    FleetItemModel? matchedFleet;
    if (selectedFleetId.value != null && selectedFleetId.value!.isNotEmpty) {
      matchedFleet = fleetsList.firstWhereOrNull((f) => f.id.toString() == selectedFleetId.value);
    }
    matchedFleet ??= fleetsList.firstWhereOrNull((f) {
      if (userFleetId.isNotEmpty && f.id.toString() == userFleetId) return true;
      if (userId.isNotEmpty && f.id.toString() == userId) return true;
      if (userEmail.isNotEmpty && (f.email ?? '').trim().toLowerCase() == userEmail) return true;
      if (userName.isNotEmpty && f.name.trim().toLowerCase() == userName) return true;
      return false;
    });
    if (matchedFleet == null && fleetsList.length == 1) {
      matchedFleet = fleetsList.first;
    }

    final resolvedFleetId = selectedFleetId.value?.isNotEmpty == true
        ? selectedFleetId.value
        : (matchedFleet?.id ?? (userFleetId.isNotEmpty ? userFleetId : (userId.isNotEmpty ? userId : null)));
    final resolvedFleetName = matchedFleet?.name ??
        ((user?.fleetName?.trim().isNotEmpty == true)
            ? user!.fleetName!
            : ((user?.name?.trim().isNotEmpty == true) ? user!.name! : 'my_fleet_label'.tr));

    if (resolvedFleetId != null && resolvedFleetId.isNotEmpty) {
      selectedFleetId.value = resolvedFleetId;
    }
    initialFleetName.value = resolvedFleetName;

    final rawDepotId = user?.depotId?.trim().isNotEmpty == true
        ? user!.depotId!.trim()
        : (matchedFleet?.depotId?.toString().trim() ?? '');
    DepotItemModel? matchedDepot;
    if (rawDepotId.isNotEmpty) {
      matchedDepot = depotsList.firstWhereOrNull((d) => d.id.toString() == rawDepotId);
    } else if (depotsList.length == 1) {
      matchedDepot = depotsList.first;
    }

    final resolvedDepotId = matchedDepot?.id.toString() ?? (rawDepotId.isNotEmpty ? rawDepotId : null);
    final resolvedDepotName = matchedDepot?.name ??
        matchedFleet?.depotName ??
        user?.depotName ??
        (resolvedDepotId != null && resolvedDepotId.isNotEmpty
            ? 'fleet_depot_numbered'.trParams({'id': resolvedDepotId})
            : 'assigned_depot_label'.tr);

    if (resolvedDepotId != null && resolvedDepotId.isNotEmpty) {
      selectedDepotId.value = resolvedDepotId;
    }
    initialDepotName.value = resolvedDepotName;
  }

  Future<void> _loadRoutes() async {
    try {
      final res = await FleetService.to.getRoutes(limit: 100, status: 'active');
      if (res.success && res.data != null) {
        final approvedRoutes = res.data!.where((r) {
          final s = r.status.toLowerCase().trim();
          if (s == 'pending_approval') return false;
          return s == 'active' ||
              s == 'approved' ||
              (isEditMode.value && selectedRouteId.value != null && r.id.toString() == selectedRouteId.value);
        }).toList();
        routesList.assignAll(approvedRoutes);
      }
    } catch (_) {}
  }

  Future<void> createNewRoute() async {
    await Get.toNamed(Routes.ADD_ROUTE);
    await _loadRoutes();
  }

  Future<void> _loadVehicleDetails(String id) async {
    try {
      final res = await FleetService.to.getVehicle(id);
      if (res.success && res.data != null) {
        if (res.data is VehicleItemModel) {
          _populateFromVehicleModel(res.data!);
        } else if (res.data is Map) {
          final data = Map<String, dynamic>.from(res.data as dynamic);
          _populateFromMap(data);
        }
      }
    } catch (e) {
      debugPrint('Error loading single vehicle details: $e');
    }
  }

  String _normalizeFuelType(String? raw) {
    final lower = (raw ?? '').trim().toLowerCase();
    if (lower.contains('hybrid')) return 'Hybrid';
    if (lower.contains('cng')) return 'CNG';
    if (lower.contains('diesel')) return 'Diesel';
    if (lower.contains('electric') || lower == 'ev') return 'Electric (EV)';
    if (fuelTypes.contains(raw)) return raw!;
    return 'Electric (EV)';
  }

  void _populateFromVehicleModel(VehicleItemModel v) {
    regNoController.text = v.registrationNumber;
    chassisNoController.text = v.vin;
    modelNoController.text = v.model;
    capacityController.text = v.capacityLabel.isNotEmpty ? v.capacityLabel : '${v.capacity} ${'seater_suffix'.tr}';
    sourceController.text = v.source ?? '';
    destController.text = v.destination ?? '';

    if (vehicleTypes.contains(v.vehicleType)) {
      selectedVehicleType.value = v.vehicleType;
    }
    selectedFuelType.value = _normalizeFuelType(v.fuelType);

    final rawSt = v.status.toLowerCase().trim();
    status.value = (rawSt == 'offline' || rawSt == 'inactive') ? 'Inactive' : 'Active';

    if (v.fleetName != null && v.fleetName!.isNotEmpty) initialFleetName.value = v.fleetName!;
    if (v.depotName != null && v.depotName!.isNotEmpty) initialDepotName.value = v.depotName!;
    if (v.assignedRoute != null && v.assignedRoute!.isNotEmpty) initialRouteName.value = v.assignedRoute!;

    if (v.fleetId != null) selectedFleetId.value = v.fleetId.toString();
    if (v.depotId != null) selectedDepotId.value = v.depotId.toString();
    if (v.routeId != null) selectedRouteId.value = v.routeId.toString();

    frontDisplay.value = v.frontDisplays;
    leftDisplay.value = v.leftDisplays;
    rightDisplay.value = v.rightDisplays;
    rearDisplay.value = v.rearDisplays;
    hdmiMapping.assignAll(v.hdmiOutputMapping);
    _resolveFleetPortalAutoLink();

    for (final doc in v.documents) {
      final cat = doc.category.toLowerCase();
      final purp = doc.purpose.toLowerCase();
      if (cat.contains('rc') || purp.contains('rc')) {
        documentsMap['rc'] = doc;
      } else if (cat.contains('fitness') || purp.contains('fitness')) {
        documentsMap['fitness'] = doc;
      } else if (cat.contains('transport') || cat.contains('license') || purp.contains('transport') || purp.contains('license')) {
        documentsMap['transport_license'] = doc;
      } else if (cat.contains('insurance') || purp.contains('insurance')) {
        documentsMap['insurance'] = doc;
      }
    }

    final Set<String> uniquePhotos = {};
    for (final p in v.photos) {
      if (p.isNotEmpty) uniquePhotos.add(p);
    }
    for (final doc in v.documents) {
      final cat = doc.category.toLowerCase();
      if (cat == 'bus_photo' || cat.contains('bus_photo') || cat.contains('photo')) {
        if (doc.url.isNotEmpty) uniquePhotos.add(doc.url);
      }
    }
    if (uniquePhotos.isNotEmpty) {
      busPhotos.assignAll(uniquePhotos);
    }
  }

  void _populateFromMap(Map<String, dynamic> data) {
    regNoController.text = (data['bus_number'] ?? data['registration_number'] ?? data['registrationNumber'] ?? '').toString();
    chassisNoController.text = (data['vin'] ?? data['chassis_number'] ?? data['chassisNumber'] ?? '').toString();
    modelNoController.text = (data['model'] ?? '').toString();
    capacityController.text = (data['capacity'] ?? '42 ${'seater_suffix'.tr}').toString();
    sourceController.text = (data['source'] ?? '').toString();
    destController.text = (data['destination'] ?? '').toString();

    final vt = data['vehicle_type'] ?? data['vehicleType'];
    if (vt != null && vehicleTypes.contains(vt.toString())) {
      selectedVehicleType.value = vt.toString();
    }

    selectedFuelType.value = _normalizeFuelType((data['fuel_type'] ?? data['fuelType'])?.toString());

    final st = (data['status'] ?? '').toString().toLowerCase().trim();
    status.value = (st == 'offline' || st == 'inactive') ? 'Inactive' : 'Active';

    final fName = data['fleet_name'] ?? data['fleet']?['name'];
    if (fName != null) initialFleetName.value = fName.toString();
    final dName = data['depot_name'] ?? data['depot']?['name'];
    if (dName != null) initialDepotName.value = dName.toString();
    final rName = data['assigned_route'] ?? data['route']?['name'];
    if (rName != null) initialRouteName.value = rName.toString();

    final fId = data['fleet_id'] ?? data['fleetId'] ?? data['fleet']?['id'];
    if (fId != null) selectedFleetId.value = fId.toString();

    final dId = data['depot_id'] ?? data['depotId'] ?? data['depot']?['id'];
    if (dId != null) selectedDepotId.value = dId.toString();

    final rId = data['route_id'] ?? data['routeId'] ?? data['route']?['id'];
    if (rId != null) selectedRouteId.value = rId.toString();

    // Display Layout & HDMI Output Mapping
    final rawLayout = data['display_layout'] ?? data['displayLayout'];
    if (rawLayout is Map) {
      final layout = Map<String, dynamic>.from(rawLayout);
      frontDisplay.value = int.tryParse(layout['front']?.toString() ?? '1') ?? 1;
      leftDisplay.value = int.tryParse((layout['left_side'] ?? layout['leftSide'])?.toString() ?? '2') ?? 2;
      rightDisplay.value = int.tryParse((layout['right_side'] ?? layout['rightSide'])?.toString() ?? '2') ?? 2;
      rearDisplay.value = int.tryParse(layout['rear']?.toString() ?? '1') ?? 1;

      final savedOutputs = layout['output_mapping'] ?? layout['outputMapping'];
      if (savedOutputs is List) {
        for (final output in savedOutputs) {
          if (output is Map) {
            final pos = (output['logicalPosition'] ?? output['logical_position'] ?? '').toString().trim();
            final port = (output['port'] ?? output['hdmiOutput'] ?? output['hdmi_output'] ?? '').toString().trim();
            if (hdmiMapping.containsKey(pos) && port.isNotEmpty) {
              hdmiMapping[pos] = port;
            }
          }
        }
      }
    } else if (data['displays_count'] != null) {
      final total = int.tryParse(data['displays_count'].toString()) ?? 6;
      final perSide = total > 0 ? (total ~/ 4).clamp(1, 10) : 2;
      frontDisplay.value = 1;
      leftDisplay.value = perSide;
      rightDisplay.value = perSide;
      rearDisplay.value = 1;
    }
    _resolveFleetPortalAutoLink();

    // Documents
    if (data['documents'] is List) {
      for (final docRaw in (data['documents'] as List)) {
        if (docRaw is Map) {
          final doc = FleetDocumentModel.fromJson(Map<String, dynamic>.from(docRaw));
          final docType = (docRaw['doc_type'] ?? docRaw['purpose'] ?? doc.category).toString().toLowerCase();
          if (docType.contains('rc')) {
            documentsMap['rc'] = doc;
          } else if (docType.contains('fitness')) {
            documentsMap['fitness'] = doc;
          } else if (docType.contains('transport') || docType.contains('license')) {
            documentsMap['transport_license'] = doc;
          } else if (docType.contains('insurance')) {
            documentsMap['insurance'] = doc;
          }
        }
      }
    }

    // Bus Photos
    final Set<String> uniquePhotos = {};
    final rawPhotos = data['photos'] ??
        data['bus_images'] ??
        data['bus_photos'] ??
        data['vehicle_photos'] ??
        data['vehicle_images'] ??
        data['images'];
    if (rawPhotos is List) {
      for (final p in rawPhotos) {
        if (p is Map) {
          final u = (p['url'] ?? p['file_url'] ?? p['filePath'] ?? p['path'] ?? '').toString();
          if (u.isNotEmpty) uniquePhotos.add(u);
        } else if (p != null && p.toString().isNotEmpty) {
          uniquePhotos.add(p.toString());
        }
      }
    }
    if (data['documents'] is List) {
      for (final docRaw in (data['documents'] as List)) {
        if (docRaw is Map) {
          final docType = (docRaw['doc_type'] ?? docRaw['category'] ?? docRaw['purpose'] ?? '').toString().toLowerCase();
          if (docType == 'bus_photo' || docType.contains('bus_photo') || docType.contains('photo')) {
            final u = (docRaw['file_url'] ?? docRaw['url'] ?? docRaw['filePath'] ?? '').toString();
            if (u.isNotEmpty) uniquePhotos.add(u);
          }
        }
      }
    }
    if (uniquePhotos.isNotEmpty) {
      busPhotos.assignAll(uniquePhotos);
    }
  }

  void onRouteChanged(dynamic routeId) {
    selectedRouteId.value = routeId?.toString();
    fieldErrors.remove('assignedRoute');
    if (routeId == null) return;

    final matched = routesList.firstWhereOrNull((r) => r.id.toString() == routeId.toString());
    if (matched != null) {
      if (matched.origin.isNotEmpty) sourceController.text = matched.origin;
      if (matched.destination.isNotEmpty) destController.text = matched.destination;
      fieldErrors.remove('source');
      fieldErrors.remove('destination');
    }
  }

  // ---------------- Documents & Photos Upload ----------------
  Future<void> pickAndUploadDocument(String docType, ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(source: source, imageQuality: 85);
      if (file == null) return;
      await _uploadSelectedDocFile(docType, file.path, file.name);
    } catch (e) {
      Get.snackbar('error'.tr, '${'upload_failed'.tr}: $e', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  Future<void> pickAndUploadDocumentFile(String docType) async {
    try {
      final List<PlatformFile> files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'doc', 'docx'],
      );
      if (files.isEmpty) return;
      final pickedFile = files.first;
      final filePath = pickedFile.path;
      if (filePath == null || filePath.isEmpty) return;

      await _uploadSelectedDocFile(docType, filePath, pickedFile.name);
    } catch (e) {
      Get.snackbar('error'.tr, '${'upload_failed'.tr}: $e', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  Future<void> _uploadSelectedDocFile(String docType, String filePath, String fileName) async {
    try {
      isUploadingDoc.value = true;
      uploadingDocType.value = docType;

      Get.snackbar(
        'uploading_label'.tr,
        'uploading_doc_msg'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF1E2235),
        colorText: Colors.white,
      );

      final res = await HttpClientService.to.uploadFile(
        filePath: filePath,
        purpose: 'vehicle_document',
      );

      if (res.success && res.data != null) {
        final uploadedUrl = res.data?['url'] ?? res.data?['file_url'] ?? res.data?['filePath'] ?? '';
        final doc = FleetDocumentModel(
          name: fileName,
          category: _formatDocTypeTitle(docType),
          purpose: docType,
          url: uploadedUrl.toString(),
          localPath: filePath,
          uploadedAt: DateTime.now().toIso8601String(),
        );

        documentsMap[docType] = doc;
        Get.snackbar(
          'uploaded'.tr,
          'doc_uploaded_success'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'upload_failed'.tr,
          res.message ?? 'failed_upload_doc'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar('error'.tr, '${'upload_failed'.tr}: $e', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isUploadingDoc.value = false;
      uploadingDocType.value = '';
    }
  }

  void removeDocument(String docType) {
    documentsMap.remove(docType);
  }

  Future<void> pickAndUploadBusPhoto(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(source: source, imageQuality: 85);
      if (file == null) return;

      isUploadingPhoto.value = true;
      final res = await HttpClientService.to.uploadFile(
        filePath: file.path,
        purpose: 'vehicle_photo',
      );

      if (res.success && res.data != null) {
        final uploadedUrl = res.data?['url'] ?? res.data?['file_url'] ?? res.data?['filePath'] ?? '';
        busPhotos.add(uploadedUrl.toString());
        Get.snackbar(
          'photo_added'.tr,
          'bus_photo_success'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar('upload_failed'.tr, res.message ?? 'failed_upload_bus_photo'.tr, snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('error'.tr, '${'failed_upload_bus_photo'.tr}: $e', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isUploadingPhoto.value = false;
    }
  }

  void removeBusPhoto(int index) {
    if (index >= 0 && index < busPhotos.length) {
      busPhotos.removeAt(index);
    }
  }

  String _formatDocTypeTitle(String docType) {
    switch (docType) {
      case 'rc':
        return 'fleet_doc_rc_title'.tr;
      case 'fitness':
        return 'fleet_doc_fitness_title'.tr;
      case 'transport_license':
        return 'fleet_doc_license_title'.tr;
      case 'insurance':
        return 'fleet_doc_insurance_title'.tr;
      default:
        return docType.toUpperCase();
    }
  }

  // ---------------- Validation & Submission (matching AddVehiclePage.jsx + 4 required docs) ----------------
  bool validateForm() {
    fieldErrors.clear();

    final plate = regNoController.text.trim();
    if (plate.isEmpty) {
      fieldErrors['plate'] = 'plate_required'.tr;
    } else if (plate.length < 5) {
      fieldErrors['plate'] = 'plate_min5'.tr;
    } else if (!RegExp(r'^[A-Z0-9\s-]{5,20}$', caseSensitive: false).hasMatch(plate)) {
      fieldErrors['plate'] = 'plate_format_invalid'.tr;
    }

    final vin = chassisNoController.text.trim();
    if (vin.isEmpty) {
      fieldErrors['vin'] = 'vin_required'.tr;
    } else if (vin.length < 6) {
      fieldErrors['vin'] = 'vin_min6'.tr;
    } else if (!RegExp(r'^[A-Z0-9-]{6,30}$', caseSensitive: false).hasMatch(vin)) {
      fieldErrors['vin'] = 'vin_format_invalid'.tr;
    }

    final model = modelNoController.text.trim();
    if (model.isEmpty) {
      fieldErrors['model'] = 'model_required'.tr;
    } else if (model.length < 2) {
      fieldErrors['model'] = 'model_min2'.tr;
    }

    final capacityStr = capacityController.text.trim();
    if (capacityStr.isEmpty) {
      fieldErrors['capacity'] = 'capacity_required_msg'.tr;
    } else {
      final numMatch = RegExp(r'\d+').firstMatch(capacityStr);
      final parsedCap = numMatch != null ? int.tryParse(numMatch.group(0)!) : null;
      if (parsedCap == null || parsedCap < 1 || parsedCap > 150) {
        fieldErrors['capacity'] = 'capacity_valid_range'.tr;
      }
    }

    if ((selectedRouteId.value == null || selectedRouteId.value!.trim().isEmpty) &&
        initialRouteName.value.trim().isEmpty) {
      fieldErrors['assignedRoute'] = 'route_required_msg'.tr;
    }

    if (sourceController.text.trim().isEmpty) {
      fieldErrors['source'] = 'source_required'.tr;
    }

    if (destController.text.trim().isEmpty) {
      fieldErrors['destination'] = 'dest_required'.tr;
    }

    final requiredDocs = <String, String>{
      'rc': 'doc_registration_rc'.tr,
      'fitness': 'doc_fitness_cert'.tr,
      'transport_license': 'doc_transport_license'.tr,
      'insurance': 'doc_insurance_policy'.tr,
    };
    final missingDocs = requiredDocs.entries
        .where((e) => !documentsMap.containsKey(e.key) || documentsMap[e.key]!.url.trim().isEmpty)
        .map((e) => e.value)
        .toList();
    if (missingDocs.isNotEmpty) {
      fieldErrors['documents'] = 'docs_required_msg'.trParams({'docs': missingDocs.join(', ')});
    }

    if (fieldErrors.isNotEmpty) {
      Get.snackbar(
        'validation_required'.tr,
        'validation_required_desc'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
      return false;
    }

    return true;
  }

  Future<void> submitVehicle() async {
    if (!validateForm()) return;

    isSubmitting.value = true;

    try {
      final docsPayload = documentsMap.entries.map((e) {
        return {
          'doc_type': e.key,
          'category': e.value.category,
          'file_url': e.value.url,
          'name': e.value.name,
          'approval_status': 'pending',
        };
      }).toList();

      for (final photoUrl in busPhotos) {
        docsPayload.add({
          'doc_type': 'bus_photo',
          'category': 'bus_photo',
          'file_url': photoUrl,
          'name': 'Bus Photo',
          'approval_status': 'approved',
        });
      }

      final matchedRoute = routesList.firstWhereOrNull((r) => r.id.toString() == selectedRouteId.value?.toString());
      final submitStatus = isEditMode.value
          ? ((status.value == 'Inactive' || status.value == 'offline') ? 'offline' : 'in_depot')
          : 'pending_approval';
      final user = Get.isRegistered<AuthService>() ? AuthService.to.currentUser : null;

      final payload = {
        if (user?.organizationId != null && user!.organizationId!.isNotEmpty)
          'organization_id': int.tryParse(user.organizationId!) ?? user.organizationId,
        'bus_number': regNoController.text.trim(),
        'registration_number': regNoController.text.trim(),
        'vin': chassisNoController.text.trim(),
        'chassis_number': chassisNoController.text.trim(),
        'model': modelNoController.text.trim(),
        'vehicle_type': selectedVehicleType.value,
        'capacity': capacityController.text.trim(),
        'fuel_type': selectedFuelType.value,
        if (selectedFleetId.value != null && selectedFleetId.value!.isNotEmpty) ...{
          'fleet_id': int.tryParse(selectedFleetId.value!) ?? selectedFleetId.value,
          'fleetId': int.tryParse(selectedFleetId.value!) ?? selectedFleetId.value,
        },
        if (selectedDepotId.value != null && selectedDepotId.value!.isNotEmpty) ...{
          'depot_id': int.tryParse(selectedDepotId.value!) ?? selectedDepotId.value,
          'depotId': int.tryParse(selectedDepotId.value!) ?? selectedDepotId.value,
        },
        if (selectedRouteId.value != null && selectedRouteId.value!.isNotEmpty) ...{
          'route_id': int.tryParse(selectedRouteId.value!) ?? selectedRouteId.value,
        },
        'assigned_route': matchedRoute?.name ?? (initialRouteName.value.isNotEmpty ? initialRouteName.value : sourceController.text.trim()),
        'source': sourceController.text.trim(),
        'destination': destController.text.trim(),
        'displays_count': totalDisplays,
        'display_layout': {
          'front': frontDisplay.value,
          'left_side': leftDisplay.value,
          'right_side': rightDisplay.value,
          'rear': rearDisplay.value,
          'emergency_exit': 0,
          'output_mapping': ['front', 'left', 'right', 'rear']
              .map((logicalPosition) => {
                    'logicalPosition': logicalPosition,
                    'port': hdmiMapping[logicalPosition] ?? 'HDMI_1',
                    'enabled': true,
                    'rotationDeg': 0,
                  })
              .toList(),
          'emergency_mode': 'all_enabled_outputs',
          'total': totalDisplays,
        },
        'status': submitStatus,
        'documents': docsPayload,
        'photos': busPhotos.toList(),
        'bus_images': busPhotos.toList(),
      };

      if (isEditMode.value && editVehicleId != null) {
        final res = await FleetService.to.updateVehicle(editVehicleId!, payload);
        if (res.success) {
          Get.back(result: true);

          if (Get.isRegistered<FleetOpDashboardController>()) {
            Get.find<FleetOpDashboardController>().setNavIndex(1);
            Get.find<FleetOpDashboardController>().refreshDashboard();
          }
          if (Get.isRegistered<VehicleListController>()) {
            Get.find<VehicleListController>().loadVehicles();
          }

          Get.snackbar(
            'vehicle_updated'.tr,
            'vehicle_updated_success'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
          );
        } else {
          _handleServerValidationError(res.message, isUpdate: true);
        }
      } else {
        final res = await FleetService.to.addVehicle(payload);
        if (res.success) {
          Get.back(result: true);

          if (Get.isRegistered<FleetOpDashboardController>()) {
            Get.find<FleetOpDashboardController>().setNavIndex(1);
            Get.find<FleetOpDashboardController>().refreshDashboard();
          }
          if (Get.isRegistered<VehicleListController>()) {
            Get.find<VehicleListController>().loadVehicles();
          }

          Get.snackbar(
            'vehicle_registered'.tr,
            'vehicle_submitted_approval_success'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
          );
        } else {
          _handleServerValidationError(res.message, isUpdate: false);
        }
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        '${'unexpected_error_occurred'.tr}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  void _handleServerValidationError(String? rawMsg, {required bool isUpdate}) {
    final msg = (rawMsg ?? '').trim();
    final msgLower = msg.toLowerCase();
    if (msgLower.contains('unique') ||
        msgLower.contains('already exists') ||
        msgLower.contains('duplicate')) {
      if (msgLower.contains('vin') || msgLower.contains('chassis')) {
        fieldErrors['vin'] = 'vin_already_registered'.tr;
      } else {
        fieldErrors['plate'] = 'plate_already_registered'.tr;
      }
    }
    Get.snackbar(
      isUpdate ? 'update_failed'.tr : 'registration_failed'.tr,
      msg.isNotEmpty
          ? msg
          : (isUpdate ? 'failed_update_vehicle'.tr : 'failed_add_vehicle'.tr),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.redAccent,
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    regNoController.dispose();
    chassisNoController.dispose();
    modelNoController.dispose();
    capacityController.dispose();
    sourceController.dispose();
    destController.dispose();
    super.onClose();
  }
}
