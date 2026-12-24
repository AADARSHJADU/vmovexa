import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../data/constants/api_constants.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../../../../data/models/gps_device_model.dart';
import '../../../../../data/services/fleet_service.dart';
import '../../../../../data/services/http_client_service.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';

// Alias for backwards compatibility if needed
typedef GpsModel = GpsDeviceModel;

class AddGpsController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final RxBool isEditMode = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  late final String deviceId;

  // Controllers
  final codeController = TextEditingController();
  final imeiController = TextEditingController();
  final serialNoController = TextEditingController();
  final aliasController = TextEditingController();
  final simNoController = TextEditingController();
  final networkController = TextEditingController();
  final batteryController = TextEditingController();
  final firmwareController = TextEditingController();
  final dateController = TextEditingController();
  final notesController = TextEditingController();

  // Selections
  final RxString selectedType = 'external'.obs;
  final RxString selectedVendor = 'Teltonika'.obs;
  final RxString selectedModel = 'EdgeBox-500'.obs;
  final RxString selectedProvider = 'Jio'.obs;
  final RxString selectedNetworkType = '4G LTE-M'.obs;
  final RxString selectedMountingPosition = 'Behind Driver Dashboard'.obs;
  final RxString selectedPowerWire = 'Direct Battery Constant (+12V/24V)'.obs;
  final RxString status = 'available'.obs;
  final Rxn<String> selectedVehicleId = Rxn<String>();

  // Available options matching Web Admin
  final List<String> vendors = ['Teltonika', 'Concox', 'Queclink', 'Coban', 'VMovexa'];
  final List<String> models = [
    'EdgeBox-500',
    'Teltonika FMB920',
    'Queclink GV57',
    'Teltonika FMB125',
    'Coban GPS303',
  ];
  final List<String> providers = ['Jio', 'Airtel', 'Vodafone Idea', 'BSNL', 'International'];
  final List<String> networkTypes = ['4G LTE-M', '4G NB-IoT', '2G/GPRS Legacy', '5G NR'];
  final List<String> mountingPositions = [
    'Behind Driver Dashboard',
    'Under Glove Compartment',
    'Under Front Bumper',
    'Roof Box',
  ];
  final List<String> powerWires = [
    'Direct Battery Constant (+12V/24V)',
    'Switched Ignition ACC',
    'OBD-II Port Passthrough',
    'Solar Trickle Charger',
  ];

  // Vehicles list for dropdown
  final RxList<VehicleItemModel> vehiclesList = <VehicleItemModel>[].obs;

  // Image Upload
  final Rxn<File> selectedImageFile = Rxn<File>();
  final RxString imageUrl = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args['id'] != null) {
      isEditMode.value = true;
      deviceId = args['id'].toString();
    } else {
      isEditMode.value = false;
      deviceId = '';
      // Generate default code
      codeController.text = 'EDGE-${10000 + Random().nextInt(90000)}';
      batteryController.text = '1200 mAh';
      firmwareController.text = 'v1.0.4';
      networkController.text = 'Jio 4G IoT';
      dateController.text = DateTime.now().toIso8601String().split('T')[0];
    }

    // Preselect vehicle if passed in arguments
    if (args is Map && args['vehicleId'] != null) {
      selectedVehicleId.value = args['vehicleId'].toString();
      status.value = 'assigned';
    }

    _loadVehicles();

    if (isEditMode.value) {
      if (args is Map && args['device'] is GpsDeviceModel) {
        _populateFieldsFromDevice(args['device'] as GpsDeviceModel);
      } else {
        _fetchDeviceDetails();
      }
    }
  }

  Future<void> _loadVehicles() async {
    try {
      final res = await FleetService.to.getVehicles(limit: 100);
      if (res.success && res.data != null) {
        vehiclesList.assignAll(res.data!);
      }
    } catch (e) {
      debugPrint('Error loading vehicles: $e');
    }
  }

  Future<void> _fetchDeviceDetails() async {
    isLoading.value = true;
    try {
      final res = await FleetService.to.getGpsDevice(deviceId);
      if (res.success && res.data != null) {
        _populateFieldsFromDevice(res.data!);
      }
    } catch (e) {
      debugPrint('Error fetching GPS details: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _populateFieldsFromDevice(GpsDeviceModel d) {
    codeController.text = d.code;
    imeiController.text = d.imei;
    serialNoController.text = d.serialNumber;
    aliasController.text = d.aliasName;
    simNoController.text = d.sim;
    networkController.text = d.network;
    batteryController.text = d.batteryCapacity;
    firmwareController.text = d.firmware;
    notesController.text = d.notes;
    imageUrl.value = d.imageUrl;
    status.value = d.status;

    if (d.installedAt != null && d.installedAt!.isNotEmpty) {
      dateController.text = d.installedAt!.split('T')[0];
    }

    if (vendors.contains(d.vendor)) selectedVendor.value = d.vendor;
    if (models.contains(d.model)) selectedModel.value = d.model;
    if (providers.contains(d.simProvider)) selectedProvider.value = d.simProvider;
    if (networkTypes.contains(d.networkType)) selectedNetworkType.value = d.networkType;
    if (mountingPositions.contains(d.mountingPosition)) selectedMountingPosition.value = d.mountingPosition;
    if (powerWires.contains(d.powerWire)) selectedPowerWire.value = d.powerWire;

    if (d.vehicleId != null && d.vehicleId.toString().isNotEmpty) {
      selectedVehicleId.value = d.vehicleId.toString();
    }
  }

  void selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (ctx, child) => Theme(
        data: FleetOpPalette.current.pickerTheme(ctx),
        child: child!,
      ),
    );
    if (picked != null) {
      dateController.text = picked.toIso8601String().split('T')[0];
    }
  }

  void scanImeiCode() {
    // Generate/scan valid 15-digit simulated IMEI
    final randomDigits = List.generate(15, (_) => Random().nextInt(10)).join();
    imeiController.text = randomDigits;
    if (serialNoController.text.isEmpty) {
      serialNoController.text = 'SN-${randomDigits.substring(7)}';
    }
    Get.snackbar(
      'imei_captured_title'.tr,
      'imei_captured_msg'.trParams({'code': randomDigits}),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
    );
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source, maxWidth: 1024, maxHeight: 1024, imageQuality: 85);
      if (picked != null) {
        selectedImageFile.value = File(picked.path);
        // Upload immediately
        _uploadImage(File(picked.path));
      }
    } catch (e) {
      Get.snackbar('image_error_title'.tr, '${'failed_pick_image'.tr}: $e');
    }
  }

  Future<void> _uploadImage(File file) async {
    try {
      final res = await HttpClientService.to.uploadFile(
        filePath: file.path,
        endpoint: ApiConstants.uploads,
        fileField: 'file',
        purpose: 'gps_device',
      );
      if (res.success && res.data != null) {
        final url = res.data!['url'] ?? res.data!['path'] ?? res.data!['file_url'];
        if (url != null) {
          imageUrl.value = url.toString();
          Get.snackbar(
            'photo_uploaded_title'.tr,
            'hardware_photo_uploaded_msg'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      debugPrint('Upload failed: $e');
    }
  }

  Future<void> submitForm() async {
    if (imeiController.text.trim().isEmpty) {
      Get.snackbar(
        'required_field_missing'.tr,
        'enter_scan_imei_msg'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    isSubmitting.value = true;
    try {
      final codeVal = codeController.text.trim().isNotEmpty
          ? codeController.text.trim()
          : 'EDGE-${10000 + Random().nextInt(90000)}';
      final macVal = imeiController.text.trim();

      final payload = <String, dynamic>{
        'box_id': codeVal,
        'code': codeVal,
        'mac': macVal,
        'imei': macVal,
        'type': selectedType.value,
        'vendor': selectedVendor.value,
        'model': selectedModel.value,
        'serial_number': serialNoController.text.trim().isNotEmpty ? serialNoController.text.trim() : macVal,
        'alias_name': aliasController.text.trim(),
        'sim': simNoController.text.trim(),
        'sim_provider': selectedProvider.value,
        'network': networkController.text.trim().isNotEmpty
            ? networkController.text.trim()
            : '${selectedProvider.value} 4G IoT',
        'network_type': selectedNetworkType.value,
        'battery_capacity': batteryController.text.trim().isNotEmpty ? batteryController.text.trim() : '1200 mAh',
        'firmware': firmwareController.text.trim().isNotEmpty ? firmwareController.text.trim() : 'v1.0.4',
        'agent_version': firmwareController.text.trim().isNotEmpty ? firmwareController.text.trim() : '1.0.4',
        'mounting_position': selectedMountingPosition.value,
        'power_wire': selectedPowerWire.value,
        'installation_date': dateController.text.trim(),
        'notes': notesController.text.trim(),
        'image_url': imageUrl.value,
        'status': selectedVehicleId.value != null ? 'assigned' : status.value,
        if (selectedVehicleId.value != null) 'vehicle_id': selectedVehicleId.value,
        if (selectedVehicleId.value != null) 'vehicleId': selectedVehicleId.value,
      };

      if (isEditMode.value) {
        final res = await FleetService.to.updateGpsDevice(deviceId, payload);
        if (res.success) {
          if (selectedVehicleId.value != null && selectedVehicleId.value!.isNotEmpty) {
            try {
              await FleetService.to.assignGpsVehicle(deviceId, selectedVehicleId.value);
            } catch (_) {}
          }
          Get.back(result: true);
          Get.snackbar(
            'updated_title'.tr,
            'edge_device_updated_msg'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
          );
        } else {
          Get.snackbar(
            'error'.tr,
            res.message ?? 'failed_update_edge'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.redAccent,
            colorText: Colors.white,
          );
        }
      } else {
        final res = await FleetService.to.createGpsDevice(payload);
        if (res.success) {
          final newId = res.data is Map ? (res.data['id'] ?? res.data['data']?['id']) : null;
          if (newId != null && selectedVehicleId.value != null && selectedVehicleId.value!.isNotEmpty) {
            try {
              await FleetService.to.assignGpsVehicle(newId.toString(), selectedVehicleId.value);
            } catch (_) {}
          }
          Get.back(result: true);
          Get.snackbar(
            'registered_title'.tr,
            'edge_device_registered_msg'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
          );
        } else {
          Get.snackbar(
            'error'.tr,
            res.message ?? 'failed_register_edge'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.redAccent,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      Get.snackbar('error'.tr, '${'submission_failed'.tr}: $e');
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    codeController.dispose();
    imeiController.dispose();
    serialNoController.dispose();
    aliasController.dispose();
    simNoController.dispose();
    networkController.dispose();
    batteryController.dispose();
    firmwareController.dispose();
    dateController.dispose();
    notesController.dispose();
    super.onClose();
  }
}
