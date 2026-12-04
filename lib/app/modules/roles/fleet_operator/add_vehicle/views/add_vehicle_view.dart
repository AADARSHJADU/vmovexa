import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/widgets/custom_back_button.dart';
import 'package:vmovexa/app/widgets/custom_button.dart';
import '../controllers/add_vehicle_controller.dart';

class AddVehicleView extends GetView<AddVehicleController> {
  const AddVehicleView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoadingData.value) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: AppColors.primaryButtonBlue),
                  const SizedBox(height: 16),
                  Text(
                    'loading_vehicle_options'.tr,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Top App Bar
              _buildTopBar(context),

              // Form Scrollable Body
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Mode Notice Banner
                        _buildModeNoticeBanner(),
                        const SizedBox(height: 16),

                        // Validation Errors Summary Banner
                        _buildValidationErrorsBanner(),

                        // Section 1: Fleet & Base Information
                        _buildSection1FleetAndBase(context),
                        const SizedBox(height: 22),

                        // Section 2: Route & Crew Assignment
                        _buildSection2RouteAndCrew(context),
                        const SizedBox(height: 22),

                        // Section 3: Vehicle Compliance Documents
                        _buildSection3Documents(context),
                        const SizedBox(height: 22),

                        // Section 4: Display Screen Configuration (The exact Display feature!)
                        _buildSection4DisplayScreens(context),
                        const SizedBox(height: 22),

                        // Section 5: GPS Hardware & Operational Status
                        _buildSection5GpsAndStatus(context),
                        const SizedBox(height: 22),

                        // Section 6: Bus Photos Gallery
                        _buildSection6Photos(context),
                        const SizedBox(height: 28),

                        // Bottom Actions: Save / Register
                        _buildBottomActions(),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // ---------------- 1. Top Bar ----------------
  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomBackButton(onTap: () => Get.back()),
          const SizedBox(width: 8),
          Expanded(
            child: Obx(
              () => Text(
                controller.isEditMode.value ? 'edit_vehicle_profile'.tr : 'add_vehicle'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.info_outline_rounded, color: Colors.white70, size: 22),
            onPressed: () => _showHelpBottomSheet(),
          ),
        ],
      ),
    );
  }

  // ---------------- Mode Notice Banner ----------------
  Widget _buildModeNoticeBanner() {
    return Obx(() {
      final isEdit = controller.isEditMode.value;
      final Color bgColor = isEdit ? const Color(0x1A3B82F6) : const Color(0x1A10B981);
      final Color borderColor = isEdit ? const Color(0x4D3B82F6) : const Color(0x4D10B981);
      final Color textColor = isEdit ? const Color(0xFF60A5FA) : const Color(0xFF34D399);

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Icon(isEdit ? Icons.edit_note_rounded : Icons.directions_bus_rounded, color: textColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isEdit
                    ? '${'editing_vehicle_prefix'.tr} ${controller.regNoController.text.isNotEmpty ? controller.regNoController.text : "Commercial Bus"}'
                    : 'reg_new_vehicle_desc'.tr,
                style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildValidationErrorsBanner() {
    return Obx(() {
      final errors = controller.fieldErrors.values.toList();
      if (errors.isEmpty) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0x1AEF4444),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0x4DEF4444)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 16),
                const SizedBox(width: 6),
                Text(
                  'please_correct_fields'.tr,
                  style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...errors.map((err) => Padding(
                  padding: const EdgeInsets.only(left: 22, top: 2),
                  child: Text('• $err', style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 11)),
                )),
          ],
        ),
      );
    });
  }

  // ---------------- Section 1: Fleet & Base Information ----------------
  Widget _buildSection1FleetAndBase(BuildContext context) {
    return _buildCardWrapper(
      title: 'fleet_vehicle_identity'.tr,
      icon: Icons.directions_bus_outlined,
      children: [
        // Fleet Assignment Dropdown
        _buildLabel('assigned_fleet_division_req'.tr),
        Obx(() {
          final items = controller.fleetsList;
          final currentVal = controller.selectedFleetId.value;
          final fallback = controller.initialFleetName.value.isNotEmpty
              ? controller.initialFleetName.value
              : (currentVal != null ? 'Fleet #$currentVal' : null);
          return _buildDropdownContainer(
            value: currentVal,
            hint: 'select_fleet_division'.tr,
            fallbackLabel: fallback,
            items: items.map((f) => DropdownMenuItem(value: f.id.toString(), child: Text(f.name))).toList(),
            onChanged: (val) {
              controller.selectedFleetId.value = val?.toString();
              controller.fieldErrors.remove('fleetId');
            },
          );
        }),
        const SizedBox(height: 14),

        // Assigned Depot Dropdown
        _buildLabel('assigned_home_depot_req'.tr),
        Obx(() {
          final items = controller.depotsList;
          final currentVal = controller.selectedDepotId.value;
          final fallback = controller.initialDepotName.value.isNotEmpty
              ? controller.initialDepotName.value
              : (currentVal != null ? 'Depot #$currentVal' : null);
          return _buildDropdownContainer(
            value: currentVal,
            hint: 'select_home_depot'.tr,
            fallbackLabel: fallback,
            items: items.map((d) => DropdownMenuItem(value: d.id.toString(), child: Text('${d.name} (${d.city})'))).toList(),
            onChanged: (val) {
              controller.selectedDepotId.value = val?.toString();
              controller.fieldErrors.remove('depotId');
            },
          );
        }),
        const SizedBox(height: 14),

        // Registration Plate & Chassis/VIN
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('registration_plate_req'.tr),
                  _buildTextField(
                    controller: controller.regNoController,
                    hint: 'reg_plate_hint'.tr,
                    errorKey: 'plate',
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('chassis_vin_req'.tr),
                  _buildTextField(
                    controller: controller.chassisNoController,
                    hint: 'chassis_vin_hint'.tr,
                    errorKey: 'vin',
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Model & Capacity
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('model_number_req'.tr),
                  _buildTextField(
                    controller: controller.modelNoController,
                    hint: 'model_number_hint'.tr,
                    errorKey: 'model',
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('capacity_seats_req'.tr),
                  _buildTextField(
                    controller: controller.capacityController,
                    hint: '42',
                    keyboardType: TextInputType.number,
                    errorKey: 'capacity',
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Vehicle Classification Pills
        _buildLabel('vehicle_classification_req'.tr),
        SizedBox(
          height: 38,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: controller.vehicleTypes.length,
            itemBuilder: (ctx, idx) {
              final t = controller.vehicleTypes[idx];
              return Obx(() {
                final isSelected = controller.selectedVehicleType.value == t;
                return GestureDetector(
                  onTap: () => controller.selectedVehicleType.value = t,
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF6366F1).withValues(alpha: 0.15) : AppColors.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF6366F1) : AppColors.cardBorder,
                        width: 1.2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _getVehicleTypeLabel(t),
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              });
            },
          ),
        ),
        const SizedBox(height: 14),

        // Fuel Type Dropdown
        _buildLabel('fuel_propulsion_req'.tr),
        Obx(
          () => _buildDropdownContainer(
            value: controller.selectedFuelType.value,
            hint: 'select_fuel_type'.tr,
            items: controller.fuelTypes.map((ft) {
              final label = ft == 'electric' ? 'fuel_electric_ev'.tr : ft.toUpperCase();
              return DropdownMenuItem(value: ft, child: Text(label));
            }).toList(),
            onChanged: (val) {
              if (val != null) controller.selectedFuelType.value = val;
            },
          ),
        ),
      ],
    );
  }

  // ---------------- Section 2: Route & Crew Assignment ----------------
  Widget _buildSection2RouteAndCrew(BuildContext context) {
    return _buildCardWrapper(
      title: 'route_crew_assignment'.tr,
      icon: Icons.alt_route_rounded,
      children: [
        _buildLabel('assigned_transit_route_req'.tr),
        Obx(() {
          final routes = controller.routesList
              .where((r) => r.status.toLowerCase().trim() != 'pending_approval')
              .toList();
          final currentVal = controller.selectedRouteId.value;
          final fallback = controller.initialRouteName.value.isNotEmpty
              ? controller.initialRouteName.value
              : (currentVal != null ? 'Route #$currentVal' : null);
          return _buildDropdownContainer(
            value: currentVal,
            hint: 'select_transit_route'.tr,
            fallbackLabel: fallback,
            items: routes.map((r) {
              final distStr = r.totalDistanceKm > 0 ? ' (${r.totalDistanceKm} km)' : '';
              return DropdownMenuItem(value: r.id.toString(), child: Text('${r.name}$distStr'));
            }).toList(),
            onChanged: (val) => controller.onRouteChanged(val),
          );
        }),
        const SizedBox(height: 14),

        // Source & Destination
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('source_station_req'.tr),
                  _buildTextField(
                    controller: controller.sourceController,
                    hint: 'source_station_hint'.tr,
                    errorKey: 'source',
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('dest_terminal_req'.tr),
                  _buildTextField(
                    controller: controller.destController,
                    hint: 'dest_terminal_hint'.tr,
                    errorKey: 'destination',
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Assigned Driver
        _buildLabel('designated_primary_driver'.tr),
        Obx(() {
          final drivers = controller.driversList;
          final currentVal = controller.selectedDriverId.value;
          final fallback = controller.initialDriverName.value.isNotEmpty
              ? controller.initialDriverName.value
              : (currentVal != null ? 'Driver #$currentVal' : null);
          return _buildDropdownContainer(
            value: currentVal,
            hint: 'unassigned_select_driver'.tr,
            fallbackLabel: fallback,
            items: [
              DropdownMenuItem(value: null, child: Text('unassigned_select_driver'.tr)),
              ...drivers.map((d) => DropdownMenuItem(value: d.id.toString(), child: Text('${d.name} (${d.phone})'))),
            ],
            onChanged: (val) => controller.selectedDriverId.value = val?.toString(),
          );
        }),
      ],
    );
  }

  // ---------------- Section 3: Vehicle Compliance Documents ----------------
  Widget _buildSection3Documents(BuildContext context) {
    return _buildCardWrapper(
      title: 'compliance_legal_docs'.tr,
      icon: Icons.verified_outlined,
      children: [
        Text(
          'attach_vehicle_docs_desc'.tr,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            _buildDocCard(context, 'rc', 'doc_registration_rc'.tr),
            _buildDocCard(context, 'fitness', 'doc_fitness_cert'.tr),
            _buildDocCard(context, 'transport_license', 'doc_transport_license'.tr),
            _buildDocCard(context, 'insurance', 'doc_insurance_policy'.tr),
          ],
        ),
      ],
    );
  }

  Widget _buildDocCard(BuildContext context, String docType, String title) {
    return Obx(() {
      final doc = controller.documentsMap[docType];
      final isUploaded = doc != null && doc.url.isNotEmpty;
      final isCurrentUploading = controller.isUploadingDoc.value && controller.uploadingDocType.value == docType;
      final isPdf = doc != null && (doc.url.toLowerCase().contains('.pdf') || doc.name.toLowerCase().endsWith('.pdf'));

      return InkWell(
        onTap: isUploaded
            ? null
            : () => _showDocumentUploadSheet(
                  context: context,
                  docType: docType,
                  title: title,
                ),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isUploaded ? const Color(0x1A10B981) : AppColors.inputBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isUploaded ? const Color(0x4D10B981) : AppColors.cardBorder,
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (isCurrentUploading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryButtonBlue),
                    )
                  else
                    Icon(
                      isUploaded
                          ? (isPdf ? Icons.picture_as_pdf_rounded : Icons.check_circle_rounded)
                          : Icons.cloud_upload_outlined,
                      color: isUploaded
                          ? (isPdf ? const Color(0xFFEF4444) : const Color(0xFF10B981))
                          : AppColors.textSecondary,
                      size: 20,
                    ),
                  if (isUploaded)
                    GestureDetector(
                      onTap: () => controller.removeDocument(docType),
                      child: const Icon(Icons.close_rounded, color: Colors.white54, size: 16),
                    ),
                ],
              ),
              Text(
                isUploaded && doc.name.isNotEmpty ? doc.name : title,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
              if (isCurrentUploading)
                Text(
                  'uploading_label'.tr,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                )
              else if (isUploaded)
                GestureDetector(
                  onTap: () => _showDocumentPreviewDialog(
                    context,
                    doc.url,
                    isUploaded && doc.name.isNotEmpty ? doc.name : title,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.visibility_rounded, color: Color(0xFF10B981), size: 12),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'view_document'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF10B981),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              /*else if (isUploaded)
                GestureDetector(
                  onTap: () => _showDocumentPreviewDialog(context, doc.url, isUploaded && doc.name.isNotEmpty ? doc.name : title),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.visibility_rounded, color: Color(0xFF10B981), size: 12),
                        const SizedBox(width: 4),
                        Text(
                          'view_document'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF10B981),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                )*/
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryButtonBlue.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.primaryButtonBlue.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    'upload_btn_label'.tr,
                    style: const TextStyle(color: AppColors.textLink, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }

  void _showDocumentPreviewDialog(BuildContext context, String docUrl, String title) async {
    final resolved = ApiConstants.resolveFileUrl(docUrl);
    final isPdf = docUrl.toLowerCase().contains('.pdf') || title.toLowerCase().contains('.pdf');

    if (isPdf) {
      final uri = Uri.parse(resolved);
      try {
        final can = await canLaunchUrl(uri);
        if (can) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          await launchUrl(uri);
        }
      } catch (e) {
        Get.snackbar('error'.tr, 'Could not open PDF: $e', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
      return;
    }

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.description_rounded, color: Color(0xFF10B981), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 22),
                      onPressed: () => Get.back(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFF334155)),
              // Interactive Image with pinch-to-zoom and pan
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.65,
                  maxWidth: MediaQuery.of(context).size.width,
                ),
                child: InteractiveViewer(
                  panEnabled: true,
                  boundaryMargin: const EdgeInsets.all(20),
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    child: Image.network(
                      resolved,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const SizedBox(
                          height: 250,
                          child: Center(
                            child: CircularProgressIndicator(color: Color(0xFF10B981), strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 200,
                        color: Colors.black26,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.broken_image_rounded, color: Colors.white38, size: 48),
                              const SizedBox(height: 8),
                              Text('failed_load_document'.tr, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Section 4: Display Screen Configuration (The exact Display feature!) ----------------
  Widget _buildSection4DisplayScreens(BuildContext context) {
    return _buildCardWrapper(
      title: 'display_screen_config'.tr,
      icon: Icons.tv_rounded,
      children: [
        Text(
          'config_display_screens_desc'.tr,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 14),

        // Schematic Graphic of bus
        Container(
          height: 140,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.inputBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder, width: 1.2),
          ),
          child: Image.asset(
            'assets/images/bus-image1.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Center(
              child: Icon(Icons.directions_bus_filled_rounded, color: Color(0xFF60A5FA), size: 48),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Total Displays Header Row
        Obx(
          () => Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0x1A2563EB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0x332563EB)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'total_display_screens'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${controller.totalDisplays} ',
                    //Screens Installed
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 4 Display Screen Placement Counters (+ / -)
        Obx(
          () => Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildCounterItem(
                      'left_side_displays'.tr,
                      controller.leftDisplay.value,
                      controller.incrementLeft,
                      controller.decrementLeft,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCounterItem(
                      'right_side_displays'.tr,
                      controller.rightDisplay.value,
                      controller.incrementRight,
                      controller.decrementRight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildCounterItem(
                      'rear_window_display'.tr,
                      controller.rearDisplay.value,
                      controller.incrementRear,
                      controller.decrementRear,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCounterItem(
                      'emergency_exit_display'.tr,
                      controller.emergencyDisplay.value,
                      controller.incrementEmergency,
                      controller.decrementEmergency,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCounterItem(String label, int count, VoidCallback onInc, VoidCallback onDec) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: onDec,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: const Icon(Icons.remove, color: Colors.white, size: 14),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '$count',
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
              GestureDetector(
                onTap: onInc,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: AppColors.primaryButtonBlue,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------- Section 5: GPS Hardware & Operational Status ----------------
 /* Widget _buildSection5GpsAndStatus(BuildContext context) {
    return _buildCardWrapper(
      title: 'telematics_hardware_status'.tr,
      icon: Icons.sensors_rounded,
      children: [
        _buildLabel('iot_gps_telematics_hardware'.tr),
        Obx(() {
          final gpsList = controller.gpsList;
          final currentVal = controller.selectedGpsDeviceId.value;
          final fallback = currentVal != null && currentVal.isNotEmpty ? 'GPS Device ($currentVal)' : null;
          return _buildDropdownContainer(
            value: currentVal,
            hint: 'select_gps_hardware'.tr,
            fallbackLabel: fallback,
            items: [
              DropdownMenuItem(value: null, child: Text('unassigned_select_gps'.tr)),
              ...gpsList.map((g) {
                final serial = g.serialNumber.isNotEmpty ? g.serialNumber : (g.deviceName.isNotEmpty ? g.deviceName : g.id.toString());
                return DropdownMenuItem(value: serial, child: Text('$serial (${g.status.toUpperCase()})'));
              }),
            ],
            onChanged: (val) => controller.selectedGpsDeviceId.value = val?.toString(),
          );
        }),
        const SizedBox(height: 14),

        _buildLabel('operational_duty_status_req'.tr),
        Obx(
          () => Row(
            children: [
              _buildStatusPill('active', 'status_active_live'.tr, const Color(0xFF10B981)),
              const SizedBox(width: 8),
              _buildStatusPill('in_depot', 'status_in_depot'.tr, const Color(0xFF38BDF8)),
              const SizedBox(width: 8),
              _buildStatusPill('maintenance', 'status_maintenance'.tr, const Color(0xFFF59E0B)),
            ],
          ),
        ),
      ],
    );
  }*/
  Widget _buildSection5GpsAndStatus(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('operational_duty_status_req'.tr),
        Obx(
              () => Row(
            children: [
              _buildStatusPill('active', 'status_active_live'.tr, const Color(0xFF10B981)),
              const SizedBox(width: 8),
              _buildStatusPill('in_depot', 'status_in_depot'.tr, const Color(0xFF38BDF8)),
              const SizedBox(width: 8),
              _buildStatusPill('maintenance', 'status_maintenance'.tr, const Color(0xFFF59E0B)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusPill(String statusKey, String label, Color color) {
    final isSelected = controller.status.value.toLowerCase() == statusKey.toLowerCase();
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.status.value = statusKey,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.15) : AppColors.inputBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? color : AppColors.cardBorder,
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? color : AppColors.textSecondary,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  // ---------------- Section 6: Bus Photos Gallery ----------------
  Widget _buildSection6Photos(BuildContext context) {
    return _buildCardWrapper(
      title: 'bus_photos_media'.tr,
      icon: Icons.photo_library_outlined,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'attach_bus_photos_desc'.tr,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
            GestureDetector(
              onTap: () => _showMediaSourceSheet(
                context: context,
                onSourceSelected: controller.pickAndUploadBusPhoto,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primaryButtonBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.add_a_photo_rounded, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text('add_photo'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Obx(() {
          final photos = controller.busPhotos;
          if (photos.isEmpty) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.inputBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Text(
                'no_photos_added_desc'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            );
          }

          return SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (ctx, idx) {
                final photoUrl = photos[idx];
                final resolved = ApiConstants.resolveFileUrl(photoUrl);

                return Stack(
                  children: [
                    GestureDetector(
                      onTap: () => _showPhotoPreviewDialog(ctx, resolved, idx, photos.length),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                resolved,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Center(
                                  child: Icon(Icons.broken_image_rounded, color: Colors.white38),
                                ),
                              ),
                              // Bottom translucent "View" bar with eye icon

                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 3,
                                    horizontal: 2,
                                  ),
                                  color: Colors.black87.withValues(alpha: 0.75),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      const Icon(
                                        Icons.visibility_rounded,
                                        color: Colors.white,
                                        size: 11,
                                      ),
                                      const SizedBox(width: 3),
                                      Flexible(
                                        child: Text(
                                          'view_photo'.tr,
                                          maxLines: 1,
                                          softWrap: false,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Delete Photo Button
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => controller.removeBusPhoto(idx),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black87,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 12),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        }),
      ],
    );
  }

  void _showPhotoPreviewDialog(BuildContext context, String photoUrl, int index, int total) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.photo_rounded, color: Color(0xFF38BDF8), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '${'bus_photo'.tr} ${index + 1} of $total',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 22),
                      onPressed: () => Get.back(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFF334155)),
              // Interactive Image with pinch-to-zoom and pan
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.65,
                  maxWidth: MediaQuery.of(context).size.width,
                ),
                child: InteractiveViewer(
                  panEnabled: true,
                  boundaryMargin: const EdgeInsets.all(20),
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    child: Image.network(
                      photoUrl,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const SizedBox(
                          height: 250,
                          child: Center(
                            child: CircularProgressIndicator(color: Color(0xFF38BDF8), strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 200,
                        color: Colors.black26,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.broken_image_rounded, color: Colors.white38, size: 48),
                              const SizedBox(height: 8),
                              Text('failed_load_photo'.tr, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Bottom Actions ----------------
  Widget _buildBottomActions() {
    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;
      final isEdit = controller.isEditMode.value;

      final btnText = isSubmitting
          ? (isEdit ? 'saving_changes'.tr : 'registering_vehicle'.tr)
          : isEdit
              ? 'save_vehicle_changes'.tr
              : 'register_vehicle'.tr;

      return Column(
        children: [
          CustomButton(
            text: btnText,
            isLoading: isSubmitting,
            onTap: controller.submitVehicle,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: isSubmitting ? null : () => Get.back(),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.cardBorder, width: 1.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'cancel'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      );
    });
  }

  // ---------------- UI Helper Builders ----------------
  Widget _buildCardWrapper({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF60A5FA), size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required String errorKey,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Obx(() {
      final hasError = this.controller.fieldErrors.containsKey(errorKey);
      return Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.inputBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hasError ? const Color(0xFFEF4444) : AppColors.inputBorder,
            width: 1.2,
          ),
        ),
        alignment: Alignment.center,
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            border: InputBorder.none,
            isDense: true,
          ),
          onChanged: (_) => this.controller.fieldErrors.remove(errorKey),
        ),
      );
    });
  }

  Widget _buildDropdownContainer({
    required dynamic value,
    required String hint,
    required List<DropdownMenuItem<dynamic>> items,
    required ValueChanged<dynamic> onChanged,
    String? fallbackLabel,
  }) {
    final String? valStr = value?.toString();

    // 1. Deduplicate items by string value to prevent duplicate item assertions
    final seen = <String?>{};
    final uniqueItems = <DropdownMenuItem<dynamic>>[];
    for (final item in items) {
      final key = item.value?.toString();
      if (!seen.contains(key)) {
        seen.add(key);
        uniqueItems.add(item);
      }
    }

    // 2. Resolve matched value
    dynamic matchedValue;
    if (valStr != null && valStr.isNotEmpty && valStr != 'null') {
      for (final item in uniqueItems) {
        if (item.value != null && item.value.toString() == valStr) {
          matchedValue = item.value;
          break;
        }
      }
      // If the value is present but not in items (e.g. data still loading or custom ID),
      // synthesize a fallback item so Flutter never asserts
      if (matchedValue == null) {
        final label = fallbackLabel ?? 'Selected ($valStr)';
        final fallbackItem = DropdownMenuItem<dynamic>(
          value: value,
          child: Text(label, style: const TextStyle(color: Colors.white70)),
        );
        uniqueItems.insert(0, fallbackItem);
        matchedValue = value;
      }
    } else {
      // value is null
      final hasNullItem = uniqueItems.any((i) => i.value == null);
      if (hasNullItem) {
        matchedValue = null;
      }
    }

    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.inputBorder, width: 1.2),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<dynamic>(
          value: matchedValue,
          hint: Text(hint, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          dropdownColor: const Color(0xFF161926),
          icon: const Icon(Icons.arrow_drop_down_rounded, color: Colors.white70),
          isExpanded: true,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          items: uniqueItems,
          onChanged: onChanged,
        ),
      ),
    );
  }

  void _showDocumentUploadSheet({
    required BuildContext context,
    required String docType,
    required String title,
  }) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        decoration: const BoxDecoration(
          color: Color(0xFF161926),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'upload_category_title'.trParams({'category': title}),
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'select_attachment_source'.tr,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFEF4444), size: 22),
              ),
              title: Text('choose_document_file'.tr, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text('upload_pdf_doc_desc'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: AppColors.cardBg,
              onTap: () {
                Get.back();
                controller.pickAndUploadDocumentFile(docType);
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF60A5FA).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF60A5FA), size: 22),
              ),
              title: Text('capture_with_camera'.tr, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text('take_photo_desc'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: AppColors.cardBg,
              onTap: () {
                Get.back();
                controller.pickAndUploadDocument(docType, ImageSource.camera);
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF34D399).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.photo_library_rounded, color: Color(0xFF34D399), size: 22),
              ),
              title: Text('choose_from_gallery'.tr, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text('choose_gallery_desc'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: AppColors.cardBg,
              onTap: () {
                Get.back();
                controller.pickAndUploadDocument(docType, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMediaSourceSheet({
    required BuildContext context,
    required ValueChanged<ImageSource> onSourceSelected,
  }) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF161926),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'select_attachment_source'.tr,
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'choose_camera_gallery_desc'.tr,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 18),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: Color(0xFF60A5FA)),
              title: Text('capture_with_camera'.tr, style: const TextStyle(color: Colors.white, fontSize: 13)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              tileColor: AppColors.cardBg,
              onTap: () {
                Get.back();
                onSourceSelected(ImageSource.camera);
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: Color(0xFF34D399)),
              title: Text('choose_from_gallery'.tr, style: const TextStyle(color: Colors.white, fontSize: 13)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              tileColor: AppColors.cardBg,
              onTap: () {
                Get.back();
                onSourceSelected(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showHelpBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: Color(0xFF161926),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.help_outline_rounded, color: Color(0xFF60A5FA), size: 20),
                const SizedBox(width: 8),
                Text(
                  'vehicle_reg_guide_title'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'vehicle_guide_instructions'.tr,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.45),
            ),
            const SizedBox(height: 18),
            CustomButton(
              text: 'got_it'.tr,
              onTap: () => Get.back(),
              height: 46,
            ),
          ],
        ),
      ),
    );
  }

  String _getVehicleTypeLabel(String type) {
    switch (type) {
      case 'Non-Sleeper':
        return 'vt_non_sleeper'.tr;
      case '24L Sleeper':
        return 'vt_sleeper'.tr;
      case 'Mini Bus':
        return 'vt_mini_bus'.tr;
      case 'AC Bus':
        return 'vt_ac_bus'.tr;
      case 'Electric Bus':
        return 'vt_electric_bus'.tr;
      default:
        return type;
    }
  }
}
