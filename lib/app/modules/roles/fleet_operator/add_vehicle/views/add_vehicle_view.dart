import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:vmovexa/app/widgets/custom_back_button.dart';
import 'package:vmovexa/app/widgets/custom_button.dart';
import '../controllers/add_vehicle_controller.dart';

class AddVehicleView extends GetView<AddVehicleController> {
  const AddVehicleView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoadingData.value) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: p.blue),
                  const SizedBox(height: 16),
                  Text(
                    'loading_vehicle_options'.tr,
                    style: TextStyle(color: p.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Top App Bar
              _buildTopBar(context, p),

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
                        _buildModeNoticeBanner(p),
                        const SizedBox(height: 16),

                        // Validation Errors Summary Banner
                        _buildValidationErrorsBanner(p),

                        // Section 1: Fleet & Base Information
                        _buildSection1FleetAndBase(context, p),
                        const SizedBox(height: 22),

                        // Section 2: Route & Crew Assignment
                        _buildSection2RouteAndCrew(context, p),
                        const SizedBox(height: 22),

                        // Section 3: Vehicle Compliance Documents
                        _buildSection3Documents(context, p),
                        const SizedBox(height: 22),

                        // Section 4: Display Screen Configuration (The exact Display feature!)
                        _buildSection4DisplayScreens(context, p),
                        const SizedBox(height: 22),

                        // Section 5: GPS Hardware & Operational Status
                        _buildSection5GpsAndStatus(context, p),
                        const SizedBox(height: 22),

                        // Section 6: Bus Photos Gallery
                        _buildSection6Photos(context, p),
                        const SizedBox(height: 28),

                        // Bottom Actions: Save / Register
                        _buildBottomActions(p),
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
  Widget _buildTopBar(BuildContext context, FleetOpPalette p) {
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
                style: TextStyle(
                  color: p.textPrimary,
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
            icon: Icon(Icons.info_outline_rounded, color: p.iconSecondary, size: 22),
            onPressed: () => _showHelpBottomSheet(p),
          ),
        ],
      ),
    );
  }

  // ---------------- Mode / Approval Notice Banner ----------------
  Widget _buildModeNoticeBanner(FleetOpPalette p) {
    return Obx(() {
      final isEdit = controller.isEditMode.value;
      final Color bgColor = isEdit ? p.bluePillBg : p.amberPillBg;
      final Color borderColor = isEdit ? p.blue.withValues(alpha: 0.35) : p.amber.withValues(alpha: 0.35);
      final Color textColor = isEdit ? p.blueText : p.amberText;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isEdit ? Icons.edit_note_rounded : Icons.warning_amber_rounded,
              color: textColor,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: isEdit
                  ? Text(
                      '${'editing_vehicle_prefix'.tr} ${controller.regNoController.text.isNotEmpty ? controller.regNoController.text : "Commercial Bus"}',
                      style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w600),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'awaiting_admin_approval'.tr,
                          style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'fleet_op_vehicle_approval_desc'.tr,
                          style: TextStyle(color: p.textSecondary, fontSize: 11, height: 1.3),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildValidationErrorsBanner(FleetOpPalette p) {
    return Obx(() {
      final errors = controller.fieldErrors.values.toList();
      if (errors.isEmpty) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.redPillBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.red.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline_rounded, color: p.red, size: 16),
                const SizedBox(width: 6),
                Text(
                  'please_correct_fields'.tr,
                  style: TextStyle(color: p.redText, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...errors.map((err) => Padding(
                  padding: const EdgeInsets.only(left: 22, top: 2),
                  child: Text('• $err', style: TextStyle(color: p.redText, fontSize: 11)),
                )),
          ],
        ),
      );
    });
  }

  // ---------------- Section 1: Fleet & Base Information ----------------
  Widget _buildSection1FleetAndBase(BuildContext context, FleetOpPalette p) {
    return _buildCardWrapper(
      p: p,
      title: 'fleet_vehicle_identity'.tr,
      icon: Icons.directions_bus_outlined,
      children: [
        // Auto-linked Fleet & Depot Chips (matching AddVehiclePage.jsx isFleetPortal)
        Obx(() {
          final fleetLabel = controller.initialFleetName.value.isNotEmpty
              ? controller.initialFleetName.value
              : (controller.selectedFleetId.value != null
                  ? 'fleet_numbered_badge'.trParams({'id': '${controller.selectedFleetId.value}'})
                  : 'my_fleet_label'.tr);
          final depotLabel = controller.initialDepotName.value.isNotEmpty
              ? controller.initialDepotName.value
              : (controller.selectedDepotId.value != null
                  ? 'fleet_depot_numbered'.trParams({'id': '${controller.selectedDepotId.value}'})
                  : 'assigned_depot_label'.tr);

          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'assignment_details_label'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildAutoLinkedChip(
                      p: p,
                      prefix: 'fleet_label_short'.tr,
                      value: fleetLabel,
                      badge: 'auto_linked_badge'.tr,
                      icon: Icons.directions_bus_rounded,
                      accentColor: p.blue,
                    ),
                    _buildAutoLinkedChip(
                      p: p,
                      prefix: 'depot_label_short'.tr,
                      value: depotLabel,
                      badge: 'fixed_badge'.tr,
                      icon: Icons.location_on_rounded,
                      accentColor: p.green,
                    ),
                  ],
                ),
              ],
            ),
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
                  _buildLabel(p, 'registration_plate_req'.tr),
                  _buildTextField(
                    p: p,
                    controller: controller.regNoController,
                    hint: 'reg_plate_hint'.tr,
                    errorKey: 'plate',
                    uppercase: true,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel(p, 'chassis_vin_req'.tr),
                  _buildTextField(
                    p: p,
                    controller: controller.chassisNoController,
                    hint: 'chassis_vin_hint'.tr,
                    errorKey: 'vin',
                    uppercase: true,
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
                  _buildLabel(p, 'model_number_req'.tr),
                  _buildTextField(
                    p: p,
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
                  _buildLabel(p, 'capacity_seats_req'.tr),
                  _buildTextField(
                    p: p,
                    controller: controller.capacityController,
                    hint: '42 ${'seater_suffix'.tr}',
                    keyboardType: TextInputType.text,
                    errorKey: 'capacity',
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Vehicle Classification Pills
        _buildLabel(p, 'vehicle_classification_req'.tr),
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
                      color: isSelected ? p.indigoPillBg : p.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? p.indigo : p.cardBorder,
                        width: 1.2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _getVehicleTypeLabel(t),
                      style: TextStyle(
                        color: isSelected ? p.indigoText : p.textSecondary,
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

        // Fuel Type Dropdown (matching AddVehiclePage.jsx: Electric (EV), CNG, Diesel, Hybrid)
        _buildLabel(p, 'fuel_propulsion_req'.tr),
        Obx(
          () => _buildDropdownContainer(
            p: p,
            value: controller.selectedFuelType.value,
            hint: 'select_fuel_type'.tr,
            items: controller.fuelTypes.map((ft) {
              return DropdownMenuItem(value: ft, child: Text(_getFuelTypeLabel(ft)));
            }).toList(),
            onChanged: (val) {
              if (val != null) controller.selectedFuelType.value = val.toString();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAutoLinkedChip({
    required FleetOpPalette p,
    required String prefix,
    required String value,
    required String badge,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            prefix,
            style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 6),
          Icon(icon, color: accentColor, size: 13),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: accentColor.withValues(alpha: 0.4)),
            ),
            child: Text(
              badge,
              style: TextStyle(color: accentColor, fontSize: 9.5, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Section 2: Route Details (matching AddVehiclePage.jsx) ----------------
  Widget _buildSection2RouteAndCrew(BuildContext context, FleetOpPalette p) {
    return _buildCardWrapper(
      p: p,
      title: 'route_details_section'.tr,
      icon: Icons.alt_route_rounded,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'assigned_transit_route_req'.tr,
                style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            GestureDetector(
              onTap: controller.createNewRoute,
              child: Text(
                'create_route_link'.tr,
                style: TextStyle(color: p.blueText, fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Obx(() {
          final routes = controller.routesList
              .where((r) => r.status.toLowerCase().trim() != 'pending_approval')
              .toList();
          final currentVal = controller.selectedRouteId.value;
          final fallback = controller.initialRouteName.value.isNotEmpty
              ? controller.initialRouteName.value
              : (currentVal != null ? 'Route #$currentVal' : null);
          return _buildDropdownContainer(
            p: p,
            value: currentVal,
            hint: 'select_transit_route'.tr,
            fallbackLabel: fallback,
            hasError: controller.fieldErrors.containsKey('assignedRoute'),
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
                  _buildLabel(p, 'source_station_req'.tr),
                  _buildTextField(
                    p: p,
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
                  _buildLabel(p, 'dest_terminal_req'.tr),
                  _buildTextField(
                    p: p,
                    controller: controller.destController,
                    hint: 'dest_terminal_hint'.tr,
                    errorKey: 'destination',
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------- Section 3: Vehicle Compliance Documents ----------------
  Widget _buildSection3Documents(BuildContext context, FleetOpPalette p) {
    return _buildCardWrapper(
      p: p,
      title: 'compliance_legal_docs'.tr,
      icon: Icons.verified_outlined,
      children: [
        Text(
          'attach_vehicle_docs_desc'.tr,
          style: TextStyle(color: p.textSecondary, fontSize: 12),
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
            _buildDocCard(context, p, 'rc', 'doc_registration_rc'.tr),
            _buildDocCard(context, p, 'fitness', 'doc_fitness_cert'.tr),
            _buildDocCard(context, p, 'transport_license', 'doc_transport_license'.tr),
            _buildDocCard(context, p, 'insurance', 'doc_insurance_policy'.tr),
          ],
        ),
      ],
    );
  }

  Widget _buildDocCard(BuildContext context, FleetOpPalette p, String docType, String title) {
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
                  p: p,
                  docType: docType,
                  title: title,
                ),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isUploaded ? p.greenPillBg : p.inputBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isUploaded ? p.green.withValues(alpha: 0.4) : p.cardBorder,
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
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: p.blue),
                    )
                  else
                    Icon(
                      isUploaded
                          ? (isPdf ? Icons.picture_as_pdf_rounded : Icons.check_circle_rounded)
                          : Icons.cloud_upload_outlined,
                      color: isUploaded
                          ? (isPdf ? p.red : p.green)
                          : p.textSecondary,
                      size: 20,
                    ),
                  if (isUploaded)
                    GestureDetector(
                      onTap: () => controller.removeDocument(docType),
                      child: Icon(Icons.close_rounded, color: p.iconMuted, size: 16),
                    ),
                ],
              ),
              Text(
                isUploaded && doc.name.isNotEmpty ? doc.name : title,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
              ),
              if (isCurrentUploading)
                Text(
                  'uploading_label'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 10),
                )
              else if (isUploaded)
                GestureDetector(
                  onTap: () => _showDocumentPreviewDialog(
                    context,
                    p,
                    doc.url,
                    isUploaded && doc.name.isNotEmpty ? doc.name : title,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.greenPillBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: p.green.withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.visibility_rounded, color: p.greenText, size: 12),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'view_document'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.greenText,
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
                    color: p.bluePillBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: p.blue.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    'upload_btn_label'.tr,
                    style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }

  void _showDocumentPreviewDialog(BuildContext context, FleetOpPalette p, String docUrl, String title) async {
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
        Get.snackbar('error'.tr, 'fleet_could_not_open_pdf'.trParams({'error': '$e'}), snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
      return;
    }

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: p.dialogBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.border),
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
                          Icon(Icons.description_rounded, color: p.green, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: p.iconSecondary, size: 22),
                      onPressed: () => Get.back(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: p.divider),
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
                        return SizedBox(
                          height: 250,
                          child: Center(
                            child: CircularProgressIndicator(color: p.green, strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 200,
                        color: p.fieldBg,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.broken_image_rounded, color: p.textSubtle, size: 48),
                              const SizedBox(height: 8),
                              Text('failed_load_document'.tr, style: TextStyle(color: p.textMuted, fontSize: 12)),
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
  Widget _buildSection4DisplayScreens(BuildContext context, FleetOpPalette p) {
    return _buildCardWrapper(
      p: p,
      title: 'display_screen_config'.tr,
      icon: Icons.tv_rounded,
      children: [
        Text(
          'config_display_screens_desc'.tr,
          style: TextStyle(color: p.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 14),

        // Schematic Graphic of bus
        Container(
          height: 140,
          width: double.infinity,
          decoration: BoxDecoration(
            color: p.inputBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.cardBorder, width: 1.2),
          ),
          child: Image.asset(
            'assets/images/bus-image1.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Center(
              child: Icon(Icons.directions_bus_filled_rounded, color: p.blueText, size: 48),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Total Displays Header Row
        Obx(
          () => Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: p.bluePillBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.blue.withValues(alpha: 0.25)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'total_display_screens'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: p.blue,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${controller.totalDisplays} ${'screens_installed_suffix'.tr}',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 4 Display Screen Placement Counters (Front, Left, Right, Rear — matching AddVehiclePage.jsx)
        Obx(
          () => Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildCounterItem(
                      p,
                      'front_screen_label'.tr,
                      controller.frontDisplay.value,
                      controller.incrementFront,
                      controller.decrementFront,
                      accentColor: p.amber,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCounterItem(
                      p,
                      'left_side_displays'.tr,
                      controller.leftDisplay.value,
                      controller.incrementLeft,
                      controller.decrementLeft,
                      accentColor: p.purple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildCounterItem(
                      p,
                      'right_side_displays'.tr,
                      controller.rightDisplay.value,
                      controller.incrementRight,
                      controller.decrementRight,
                      accentColor: p.purple,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCounterItem(
                      p,
                      'rear_window_display'.tr,
                      controller.rearDisplay.value,
                      controller.incrementRear,
                      controller.decrementRear,
                      accentColor: const Color(0xFFEC4899),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Edge HDMI Output Mapping Card (matching AddVehiclePage.jsx)
        _buildHdmiMappingSection(p),
      ],
    );
  }

  Widget _buildHdmiMappingSection(FleetOpPalette p) {
    final positions = [
      ('front', 'front_screen_dropdown'.tr),
      ('left', 'left_screen_dropdown'.tr),
      ('right', 'right_screen_dropdown'.tr),
      ('rear', 'rear_screen_dropdown'.tr),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'edge_hdmi_output_mapping'.tr,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'hdmi_mapping_desc'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 10.5, height: 1.35),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: p.cyan.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.cyan.withValues(alpha: 0.38)),
            ),
            child: Text(
              'hdmi_emergency_badge'.tr,
              style: TextStyle(color: p.cyanText, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          Obx(() {
            // Read observable map so Obx tracks changes
            final currentMap = Map<String, String>.from(controller.hdmiMapping);
            return GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.05,
              children: positions.map((pos) {
                final key = pos.$1;
                final label = pos.$2;
                final selectedPort = currentMap[key] ?? 'HDMI_1';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: p.cardBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: p.inputBorder),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: AddVehicleController.hdmiPorts.contains(selectedPort)
                                ? selectedPort
                                : 'HDMI_1',
                            isExpanded: true,
                            dropdownColor: p.dialogBg,
                            icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.iconSecondary, size: 18),
                            style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                            items: AddVehicleController.hdmiPorts
                                .map((port) => DropdownMenuItem<String>(
                                      value: port,
                                      child: Text(port.replaceAll('_', ' ')),
                                    ))
                                .toList(),
                            onChanged: (port) {
                              if (port != null) {
                                controller.updateHdmiMapping(key, port);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCounterItem(
    FleetOpPalette p,
    String label,
    int count,
    VoidCallback onInc,
    VoidCallback onDec, {
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.cardBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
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
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Icon(Icons.remove, color: p.iconPrimary, size: 14),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '$count',
                  style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
              GestureDetector(
                onTap: onInc,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: accentColor,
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
  Widget _buildSection5GpsAndStatus(BuildContext context, FleetOpPalette p) {
    return Obx(() {
      if (!controller.isEditMode.value) {
        return const SizedBox.shrink();
      }
      return _buildCardWrapper(
        p: p,
        title: 'vehicle_status_section'.tr,
        icon: Icons.toggle_on_outlined,
        children: [
          Text(
            'select_vehicle_status_desc'.tr,
            style: TextStyle(color: p.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatusPill(p, 'Active', 'status_active_label'.tr, p.green),
              const SizedBox(width: 10),
              _buildStatusPill(p, 'Inactive', 'status_inactive_label'.tr, p.blue),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildStatusPill(FleetOpPalette p, String statusKey, String label, Color color) {
    final isSelected = controller.status.value.toLowerCase() == statusKey.toLowerCase();
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.status.value = statusKey,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.15) : p.inputBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? color : p.cardBorder,
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? color : p.textSecondary,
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
  Widget _buildSection6Photos(BuildContext context, FleetOpPalette p) {
    return _buildCardWrapper(
      p: p,
      title: 'bus_photos_media'.tr,
      icon: Icons.photo_library_outlined,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'attach_bus_photos_desc'.tr,
                style: TextStyle(color: p.textSecondary, fontSize: 12),
              ),
            ),
            GestureDetector(
              onTap: () => _showMediaSourceSheet(
                context: context,
                p: p,
                onSourceSelected: controller.pickAndUploadBusPhoto,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: p.blue,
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
                color: p.inputBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.cardBorder),
              ),
              child: Text(
                'no_photos_added_desc'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textMuted, fontSize: 11),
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
                      onTap: () => _showPhotoPreviewDialog(ctx, p, resolved, idx, photos.length),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: p.fieldBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.cardBorder),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                resolved,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Center(
                                  child: Icon(Icons.broken_image_rounded, color: p.textSubtle),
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

  void _showPhotoPreviewDialog(BuildContext context, FleetOpPalette p, String photoUrl, int index, int total) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: p.dialogBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.border),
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
                        Icon(Icons.photo_rounded, color: p.cyanText, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '${'bus_photo'.tr} ${index + 1} of $total',
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: p.iconSecondary, size: 22),
                      onPressed: () => Get.back(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: p.divider),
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
                        return SizedBox(
                          height: 250,
                          child: Center(
                            child: CircularProgressIndicator(color: p.cyan, strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 200,
                        color: p.fieldBg,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.broken_image_rounded, color: p.textSubtle, size: 48),
                              const SizedBox(height: 8),
                              Text('failed_load_photo'.tr, style: TextStyle(color: p.textMuted, fontSize: 12)),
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
  Widget _buildBottomActions(FleetOpPalette p) {
    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;
      final isEdit = controller.isEditMode.value;

      final btnText = isSubmitting
          ? (isEdit ? 'saving_changes'.tr : 'registering_vehicle'.tr)
          : isEdit
              ? 'save_vehicle_changes'.tr
              : 'submit_for_approval'.tr;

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
                side: BorderSide(color: p.cardBorder, width: 1.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'cancel'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textSecondary, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      );
    });
  }

  // ---------------- UI Helper Builders ----------------
  Widget _buildCardWrapper({
    required FleetOpPalette p,
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: p.blueText, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: p.textPrimary,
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

  Widget _buildLabel(FleetOpPalette p, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildTextField({
    required FleetOpPalette p,
    required TextEditingController controller,
    required String hint,
    required String errorKey,
    TextInputType keyboardType = TextInputType.text,
    bool uppercase = false,
  }) {
    return Obx(() {
      final hasError = this.controller.fieldErrors.containsKey(errorKey);
      return Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: p.inputBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hasError ? p.red : p.inputBorder,
            width: 1.2,
          ),
        ),
        alignment: Alignment.center,
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: uppercase ? TextCapitalization.characters : TextCapitalization.none,
          style: TextStyle(color: p.textPrimary, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
            border: InputBorder.none,
            isDense: true,
          ),
          onChanged: (val) {
            if (uppercase) {
              final upper = val.toUpperCase();
              if (upper != val) {
                controller.value = TextEditingValue(
                  text: upper,
                  selection: TextSelection.collapsed(offset: upper.length),
                );
              }
            }
            this.controller.fieldErrors.remove(errorKey);
          },
        ),
      );
    });
  }

  Widget _buildDropdownContainer({
    required FleetOpPalette p,
    required dynamic value,
    required String hint,
    required List<DropdownMenuItem<dynamic>> items,
    required ValueChanged<dynamic> onChanged,
    String? fallbackLabel,
    bool hasError = false,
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
        final label = fallbackLabel ?? 'fleet_selected_val_fallback'.trParams({'val': valStr});
        final fallbackItem = DropdownMenuItem<dynamic>(
          value: value,
          child: Text(label, style: TextStyle(color: p.textSecondary)),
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
        color: p.inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: hasError ? p.red : p.inputBorder,
          width: 1.2,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<dynamic>(
          value: matchedValue,
          hint: Text(hint, style: TextStyle(color: p.textMuted, fontSize: 12)),
          dropdownColor: p.dialogBg,
          icon: Icon(Icons.arrow_drop_down_rounded, color: p.iconSecondary),
          isExpanded: true,
          style: TextStyle(color: p.textPrimary, fontSize: 13),
          items: uniqueItems,
          onChanged: onChanged,
        ),
      ),
    );
  }

  void _showDocumentUploadSheet({
    required BuildContext context,
    required FleetOpPalette p,
    required String docType,
    required String title,
  }) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          border: Border(top: BorderSide(color: p.border)),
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
                        style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'select_attachment_source'.tr,
                        style: TextStyle(color: p.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: p.iconSecondary),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: p.redPillBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.picture_as_pdf_rounded, color: p.red, size: 22),
              ),
              title: Text('choose_document_file'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text('upload_pdf_doc_desc'.tr, style: TextStyle(color: p.textMuted, fontSize: 11)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: p.fieldBg,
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
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.camera_alt_rounded, color: p.blueText, size: 22),
              ),
              title: Text('capture_with_camera'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text('take_photo_desc'.tr, style: TextStyle(color: p.textMuted, fontSize: 11)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: p.fieldBg,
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
                  color: p.greenPillBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.photo_library_rounded, color: p.greenText, size: 22),
              ),
              title: Text('choose_from_gallery'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text('choose_gallery_desc'.tr, style: TextStyle(color: p.textMuted, fontSize: 11)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: p.fieldBg,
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
    required FleetOpPalette p,
    required ValueChanged<ImageSource> onSourceSelected,
  }) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(top: BorderSide(color: p.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'select_attachment_source'.tr,
              style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'choose_camera_gallery_desc'.tr,
              style: TextStyle(color: p.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 18),
            ListTile(
              leading: Icon(Icons.camera_alt_rounded, color: p.blueText),
              title: Text('capture_with_camera'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              tileColor: p.fieldBg,
              onTap: () {
                Get.back();
                onSourceSelected(ImageSource.camera);
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: Icon(Icons.photo_library_rounded, color: p.greenText),
              title: Text('choose_from_gallery'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              tileColor: p.fieldBg,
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

  void _showHelpBottomSheet(FleetOpPalette p) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          border: Border(top: BorderSide(color: p.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.help_outline_rounded, color: p.blueText, size: 20),
                const SizedBox(width: 8),
                Text(
                  'vehicle_reg_guide_title'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'vehicle_guide_instructions'.tr,
              style: TextStyle(color: p.textSecondary, fontSize: 12, height: 1.45),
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

  String _getFuelTypeLabel(String fuel) {
    switch (fuel) {
      case 'Electric (EV)':
        return 'fuel_electric_ev_opt'.tr;
      case 'CNG':
        return 'fuel_cng_opt'.tr;
      case 'Diesel':
        return 'fuel_diesel_opt'.tr;
      case 'Hybrid':
        return 'fuel_hybrid_opt'.tr;
      default:
        return fuel;
    }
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
