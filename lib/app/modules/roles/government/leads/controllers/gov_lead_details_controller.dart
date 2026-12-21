import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/api_response_model.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import 'package:vmovexa/app/data/services/government_service.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_l10n_helper.dart';
import 'package:vmovexa/app/routes/app_routes.dart';

class GovLeadDetailsController extends GetxController {
  late final GovernmentService _govService;

  late final String leadId;
  GovLeadSummaryRow? selectedSummary;

  final Rxn<GovLeadModel> lead = Rxn<GovLeadModel>();
  final RxList<GovLeadFollowupModel> followups = <GovLeadFollowupModel>[].obs;

  final RxBool isLoading = true.obs;
  final RxBool isSavingFollowup = false.obs;
  final RxBool isTogglingContacted = false.obs;
  final RxBool didMutate = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString successMessage = ''.obs;

  // Follow-up CRM form state (matching CampaignLeadDetailsPage.jsx)
  final RxString method = 'phone'.obs; // 'phone' | 'email' | 'whatsapp' | 'other'
  final RxString outcome = 'connected'.obs; // 'connected' | 'no_answer' | 'follow_up' | 'closed'
  final Rx<DateTime> contactedAt = DateTime.now().obs;
  final Rxn<DateTime> nextFollowUpAt = Rxn<DateTime>();
  final TextEditingController notesController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    try {
      _govService = Get.find<GovernmentService>();
    } catch (_) {
      _govService = GovernmentService();
    }

    final arg = Get.arguments;
    GovLeadModel? passedLead;
    String id = '';

    if (arg is Map) {
      id = (arg['leadId'] ?? '').toString().trim();
      if (arg['lead'] is GovLeadModel) {
        passedLead = arg['lead'] as GovLeadModel;
        if (id.isEmpty) id = passedLead.id;
      }
      if (arg['selected'] is GovLeadSummaryRow) {
        selectedSummary = arg['selected'] as GovLeadSummaryRow;
      }
    } else if (arg is GovLeadModel) {
      passedLead = arg;
      id = arg.id;
    } else if (arg is String) {
      id = arg.trim();
    }

    leadId = id;
    if (passedLead != null) {
      lead.value = passedLead;
    }

    loadData();
  }

  @override
  void onClose() {
    notesController.dispose();
    super.onClose();
  }

  Future<void> loadData() async {
    if (leadId.isEmpty) {
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final results = await Future.wait([
        _govService.getCampaignLeadDetails(leadId),
        _govService.getCampaignLeadFollowups(leadId),
      ]);

      final leadRes = results[0] as ApiResponseModel<GovLeadModel>;
      final followupsRes = results[1] as ApiResponseModel<List<GovLeadFollowupModel>>;

      if (leadRes.success && leadRes.data != null && leadRes.data!.id.isNotEmpty) {
        lead.value = leadRes.data;
      } else if (lead.value == null) {
        errorMessage.value = 'leads.details_error'.tr;
      }

      if (followupsRes.success && followupsRes.data != null) {
        followups.assignAll(followupsRes.data!);
      }
    } catch (_) {
      if (lead.value == null) {
        errorMessage.value = 'leads.details_error'.tr;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickDateTime(BuildContext context, {required bool isNextFollowUp}) async {
    final initial = isNextFollowUp
        ? (nextFollowUpAt.value ?? DateTime.now().add(const Duration(days: 1)))
        : contactedAt.value;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2032),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF3B82F6),
            surface: Color(0xFF0F172A),
          ),
        ),
        child: child!,
      ),
    );
    if (pickedDate == null || !context.mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF3B82F6),
            surface: Color(0xFF0F172A),
          ),
        ),
        child: child!,
      ),
    );
    if (pickedTime == null) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    if (isNextFollowUp) {
      nextFollowUpAt.value = combined;
    } else {
      contactedAt.value = combined;
    }
  }

  void clearNextFollowUp() {
    nextFollowUpAt.value = null;
  }

  void _showStatusSnackbar({
    required String title,
    required String message,
    required Color backgroundColor,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 3),
    );
  }

  Future<void> saveFollowup() async {
    if (isSavingFollowup.value || leadId.isEmpty) return;

    final notes = notesController.text.trim();
    if (notes.isEmpty) {
      errorMessage.value = 'leads.notes_required'.tr;
      successMessage.value = '';
      Get.closeAllSnackbars();
      _showStatusSnackbar(
        title: 'warning'.tr,
        message: 'leads.notes_required'.tr,
        backgroundColor: const Color(0xFFD97706),
      );
      return;
    }

    isSavingFollowup.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      final res = await _govService.addCampaignLeadFollowup(
        leadId,
        method: method.value,
        outcome: outcome.value,
        notes: notes,
        contactedAt: contactedAt.value,
        nextFollowUpAt: nextFollowUpAt.value,
      );

      if (res.success) {
        didMutate.value = true;
        if (outcome.value != 'no_answer' && lead.value != null) {
          lead.value = lead.value!.copyWith(contacted: true);
        }
        successMessage.value = 'leads.followup_saved'.tr;

        // Reset form matching initialForm() in CampaignLeadDetailsPage.jsx
        method.value = 'phone';
        outcome.value = 'connected';
        contactedAt.value = DateTime.now();
        nextFollowUpAt.value = null;
        notesController.clear();

        // Clear any open snackbar and pop route BEFORE showing confirmation snackbar
        Get.closeAllSnackbars();
        Get.back(result: true);
        _showStatusSnackbar(
          title: 'success'.tr,
          message: 'leads.followup_saved'.tr,
          backgroundColor: const Color(0xFF059669),
        );
      } else {
        final errMsg = res.message?.isNotEmpty == true
            ? res.message!
            : 'leads.save_followup_error'.tr;
        errorMessage.value = errMsg;
        Get.closeAllSnackbars();
        _showStatusSnackbar(
          title: 'error'.tr,
          message: errMsg,
          backgroundColor: const Color(0xFFEF4444),
        );
      }
    } catch (_) {
      errorMessage.value = 'leads.save_followup_error'.tr;
      Get.closeAllSnackbars();
      _showStatusSnackbar(
        title: 'error'.tr,
        message: 'leads.save_followup_error'.tr,
        backgroundColor: const Color(0xFFEF4444),
      );
    } finally {
      isSavingFollowup.value = false;
    }
  }

  Future<void> toggleContacted() async {
    final current = lead.value;
    if (current == null || isTogglingContacted.value || leadId.isEmpty) return;

    isTogglingContacted.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    final target = !current.contacted;
    try {
      final res = await _govService.updateCampaignLeadContacted(leadId, target);
      if (res.success) {
        didMutate.value = true;
        lead.value = current.copyWith(contacted: target);
        Get.closeAllSnackbars();
        _showStatusSnackbar(
          title: 'success'.tr,
          message: target ? 'leads.contacted'.tr : 'leads.mark_contacted'.tr,
          backgroundColor: const Color(0xFF059669),
        );
      } else {
        errorMessage.value = res.displayErrorMessage;
        Get.closeAllSnackbars();
        _showStatusSnackbar(
          title: 'error'.tr,
          message: res.displayErrorMessage,
          backgroundColor: const Color(0xFFEF4444),
        );
      }
    } catch (_) {
      errorMessage.value = 'leads.save_followup_error'.tr;
      Get.closeAllSnackbars();
      _showStatusSnackbar(
        title: 'error'.tr,
        message: 'leads.save_followup_error'.tr,
        backgroundColor: const Color(0xFFEF4444),
      );
    } finally {
      isTogglingContacted.value = false;
    }
  }

  void openCampaignDetails() {
    final cid = lead.value?.campaignId ?? selectedSummary?.campaignId;
    if (cid == null || cid.isEmpty) return;
    Get.toNamed(Routes.GOV_CAMPAIGN_DETAILS, arguments: {'campaignId': cid});
  }

  Future<void> copyText(String value, String label) async {
    if (value.trim().isEmpty) return;
    await Clipboard.setData(ClipboardData(text: value.trim()));
    Get.snackbar(
      'copied_title'.tr,
      '$label: ${'copied_to_clipboard_msg'.tr}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF1E293B),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(12),
    );
  }

  String localizedMethod(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'phone':
        return 'leads.phone'.tr;
      case 'email':
        return 'leads.email'.tr;
      case 'whatsapp':
        return 'whatsapp_label'.tr;
      case 'other':
        return 'leads.other'.tr;
      default:
        return raw;
    }
  }

  String localizedOutcome(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'connected':
        return 'leads.connected'.tr;
      case 'no_answer':
        return 'leads.no_answer'.tr;
      case 'follow_up':
        return 'leads.follow_up'.tr;
      case 'closed':
        return 'leads.closed'.tr;
      default:
        return raw;
    }
  }

  String formatDate(DateTime? dt, [String? rawFallback]) {
    if (dt == null) {
      return (rawFallback != null && rawFallback.isNotEmpty) ? rawFallback : '—';
    }
    final local = dt.toLocal();
    final hh = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final mm = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'time_pm'.tr : 'time_am'.tr;
    return '${AdvertiserL10n.formatDate(local)}, $hh:$mm $period';
  }
}
