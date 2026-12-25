import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/widgets/custom_button.dart';
import '../../../utils/finance_palette.dart';
import '../controller/generate_invoice_controller.dart';

class GenerateInvoiceView extends GetView<GenerateInvoiceController> {
  const GenerateInvoiceView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    if (!Get.isRegistered<GenerateInvoiceController>()) {
      Get.put(GenerateInvoiceController());
    }

    return Scaffold(
      backgroundColor: p.bgNavy,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _buildHeader(p),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildStepperBar(p),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Obx(() {
                switch (controller.currentStep.value) {
                  case 1:
                    return _buildStep1CustomerDetails(p);
                  case 2:
                    return _buildStep2LineItems(p);
                  case 3:
                    return _buildStep3TaxesAndTerms(context, p);
                  case 4:
                    return _buildStep4ReviewAndIssue(p);
                  default:
                    return _buildStep1CustomerDetails(p);
                }
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Top Header (Mirroring GenerateInvoicePage.jsx) ----------------
  Widget _buildHeader(FinPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => Get.back(),
              icon: Icon(Icons.arrow_back, color: p.iconPrimary, size: 20),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'fin_inv_gen_breadcrumb'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textSecondary, fontSize: 11),
              ),
            ),
            const SizedBox(width: 8),
            Obx(
              () => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: p.blue.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '${'step_x_of_y'.tr} ${controller.currentStep.value} ${'of'.tr} 4',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.blueSoftText,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'generate_tax_invoice'.tr,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'issue_gst_invoice_sub'.tr,
          style: TextStyle(color: p.textFaint, fontSize: 11.5),
        ),
      ],
    );
  }

  // ---------------- Horizontal Stepper Bar (Mirroring GenerateInvoicePage.jsx) ----------------
  Widget _buildStepperBar(FinPalette p) {
    final steps = [
      {'step': 1, 'title': 'customer_details'.tr, 'desc': 'fin_step_party_info'.tr},
      {'step': 2, 'title': 'line_items'.tr, 'desc': 'fin_step_itemization'.tr},
      {'step': 3, 'title': 'taxes_terms_step'.tr, 'desc': 'fin_step_gst_due'.tr},
      {'step': 4, 'title': 'review_issue_step'.tr, 'desc': 'fin_step_dispatch'.tr},
    ];

    return Obx(
      () => Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: p.cardSlateBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.slateBorder),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: steps.map((s) {
            final int stepNum = s['step'] as int;
            final bool isActive = controller.currentStep.value == stepNum;
            final bool isCompleted = controller.currentStep.value > stepNum;

            return Expanded(
              child: InkWell(
                onTap: () => controller.goToStep(stepNum),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  decoration: BoxDecoration(
                    gradient: isActive ? AppTheme.primaryGradient : null,
                    color: isActive
                        ? null
                        : isCompleted
                            ? p.greenPillBg
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isActive
                          ? Colors.transparent
                          : isCompleted
                              ? p.green.withValues(alpha: 0.3)
                              : Colors.transparent,
                    ),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: AppTheme.gradientPink.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: isCompleted
                            ? p.green
                            : isActive
                                ? Colors.white.withValues(alpha: 0.25)
                                : p.textMuted,
                        child: isCompleted
                            ? const Icon(Icons.check, size: 12, color: Colors.white)
                            : Text(
                                '$stepNum',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s['title'] as String,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isActive ? Colors.white : p.textSecondary,
                          fontSize: 9.5,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ---------------- STEP 1: Customer Details ----------------
  Widget _buildStep1CustomerDetails(FinPalette p) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.cardSlateBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.slateBorder),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'fin_step_1_title'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'recipient_advertiser_corp_reg'.tr,
                style: TextStyle(color: p.textSecondary, fontSize: 11),
              ),
              Divider(color: p.slateBorder, height: 24),
              _buildInputField(
                p,
                label: 'customer_company_name_star'.tr,
                controller: controller.customerNameCtrl,
                hintText: 'eg_customer_name'.tr,
              ),
              const SizedBox(height: 12),
              _buildInputField(
                p,
                label: 'client_gstin_star'.tr,
                controller: controller.gstinCtrl,
                hintText: 'eg_gstin'.tr,
                isMono: true,
              ),
              const SizedBox(height: 12),
              _buildInputField(
                p,
                label: 'po_work_order_ref'.tr,
                controller: controller.poReferenceCtrl,
                hintText: 'eg_po_number'.tr,
                isMono: true,
              ),
              const SizedBox(height: 12),
              _buildInputField(
                p,
                label: 'billing_address_star'.tr,
                controller: controller.billingAddressCtrl,
                hintText: 'eg_billing_address'.tr,
                maxLines: 2,
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'next_add_line_items'.tr,
                onTap: () => controller.goToStep(2),
                height: 48,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- STEP 2: Line Items ----------------
  Widget _buildStep2LineItems(FinPalette p) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.cardSlateBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.slateBorder),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'fin_step_2_title'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'fin_step_2_sub'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: controller.addItem,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.gradientPink.withValues(alpha: 0.25),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add, size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            'add_item'.tr,
                            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Divider(color: p.slateBorder, height: 24),
              Obx(
                () => Column(
                  children: controller.items.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final it = entry.value;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: p.darkSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.slateBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${'fin_item_upper'.tr} #${idx + 1}',
                                style: TextStyle(
                                  color: p.textSecondary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              if (controller.items.length > 1)
                                InkWell(
                                  onTap: () => controller.removeItem(it.id),
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline, size: 14, color: p.red),
                                      const SizedBox(width: 2),
                                      Text('remove'.tr, style: TextStyle(color: p.red, fontSize: 11, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildInputField(
                            p,
                            label: 'description'.tr,
                            controller: it.descCtrl,
                            hintText: 'eg_item_desc'.tr,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: _buildInputField(
                                  p,
                                  label: 'qty_col'.tr,
                                  controller: it.qtyCtrl,
                                  hintText: '1',
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 3,
                                child: _buildInputField(
                                  p,
                                  label: 'unit_rate_inr'.tr,
                                  controller: it.rateCtrl,
                                  hintText: '85000',
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('total'.tr, style: TextStyle(color: p.textSecondary, fontSize: 10.5, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                                      decoration: BoxDecoration(
                                        color: p.cardSlateBg,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: p.slateBorder),
                                      ),
                                      child: Text(
                                        '₹${it.total.toStringAsFixed(0)}',
                                        style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w800),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 6),
              // Taxable Subtotal Box
              Obx(
                () => Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.darkSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.slateBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'fin_taxable_subtotal_colon'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '₹${controller.subtotal.value.toStringAsFixed(0)}',
                        style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: controller.previousStep,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: p.slateBorder),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('back_arrow_label'.tr, style: TextStyle(color: p.textLight70, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: CustomButton(
                      text: 'next_taxes_terms'.tr,
                      onTap: () => controller.goToStep(3),
                      height: 44,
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

  // ---------------- STEP 3: Taxes & Terms ----------------
  Widget _buildStep3TaxesAndTerms(BuildContext context, FinPalette p) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.cardSlateBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.slateBorder),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'fin_step_3_title'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'fin_step_3_sub'.tr,
                style: TextStyle(color: p.textSecondary, fontSize: 11),
              ),
              Divider(color: p.slateBorder, height: 24),
              // Place of Supply Dropdown
              Text(
                '${'place_of_supply'.tr} *',
                style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Obx(
                () => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: p.darkSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.slateBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: controller.placeOfSupply.value,
                      dropdownColor: p.cardSlateBg,
                      isExpanded: true,
                      style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
                      items: controller.placeOfSupplyOptions
                          .map(
                            (opt) => DropdownMenuItem(
                              value: opt['value'],
                              child: Text(opt['labelKey'] != null ? opt['labelKey']!.tr : opt['label']!),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) controller.placeOfSupply.value = val;
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Due Date Picker
              Text(
                'fin_payment_terms_due_star'.tr,
                style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              InkWell(
                onTap: () => controller.pickDueDate(context),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  decoration: BoxDecoration(
                    color: p.darkSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.slateBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Obx(
                        () => Text(
                          controller.dueDateFormatted,
                          style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Icon(Icons.calendar_today_outlined, color: p.textSecondary, size: 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildInputField(
                p,
                label: 'service_delivery_terms'.tr,
                controller: controller.deliveryTermsCtrl,
                hintText: 'eg_payment_terms'.tr,
              ),
              const SizedBox(height: 16),
              // Automated Tax Breakdown Card
              Obx(
                () => Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.darkSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.slateBorder),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('taxable_value_colon'.tr, style: TextStyle(color: p.textSecondary, fontSize: 12)),
                          Text('₹${controller.subtotal.value.toStringAsFixed(0)}', style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('cgst_9_colon'.tr, style: TextStyle(color: p.textSecondary, fontSize: 12)),
                          Text('₹${controller.cgst.toStringAsFixed(0)}', style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('sgst_9_colon'.tr, style: TextStyle(color: p.textSecondary, fontSize: 12)),
                          Text('₹${controller.sgst.toStringAsFixed(0)}', style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Divider(color: p.slateBorder, height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('grand_total_colon'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w800)),
                          Text(
                            '₹${controller.grandTotal.toStringAsFixed(0)}',
                            style: TextStyle(color: p.blueText, fontSize: 17, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: controller.previousStep,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: p.slateBorder),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('back_arrow_label'.tr, style: TextStyle(color: p.textLight70, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: CustomButton(
                      text: 'next_review_issue'.tr,
                      onTap: () => controller.goToStep(4),
                      height: 44,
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

  // ---------------- STEP 4: Review & Issue ----------------
  Widget _buildStep4ReviewAndIssue(FinPalette p) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.cardSlateBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.slateBorder),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'review_tax_invoice_before_dispatch'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'verify_bill_party_info'.tr,
                style: TextStyle(color: p.textSecondary, fontSize: 11),
              ),
              Divider(color: p.slateBorder, height: 24),
              // Review Details Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.darkSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.slateBorder),
                ),
                child: Column(
                  children: [
                    _buildReviewRow(
                      p,
                      label: 'recipient_party_colon'.tr,
                      value: controller.customerNameCtrl.text.trim(),
                    ),
                    Divider(color: p.border, height: 16),
                    _buildReviewRow(
                      p,
                      label: 'gstin_label'.tr,
                      value: controller.gstinCtrl.text.trim().isNotEmpty
                          ? controller.gstinCtrl.text.trim()
                          : 'not_provided'.tr,
                      isMono: true,
                    ),
                    Divider(color: p.border, height: 16),
                    _buildReviewRow(
                      p,
                      label: 'place_of_supply_colon'.tr,
                      value: controller.placeOfSupply.value,
                    ),
                    Divider(color: p.border, height: 16),
                    _buildReviewRow(
                      p,
                      label: 'payment_due_colon'.tr,
                      value: controller.dueDateFormatted,
                    ),
                    Divider(color: p.border, height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'final_invoice_total_colon'.tr,
                          style: TextStyle(color: p.textSecondary, fontSize: 12.5, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '₹${controller.grandTotal.toStringAsFixed(0)}',
                          style: TextStyle(
                            color: p.blueText,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: controller.isSubmitting.value ? null : controller.previousStep,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: p.slateBorder),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text('back_arrow_label'.tr, style: TextStyle(color: p.textLight70, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: CustomButton(
                        text: controller.isSubmitting.value ? 'issuing_ellipsis'.tr : 'issue_dispatch_invoice'.tr,
                        onTap: controller.isSubmitting.value ? () {} : controller.submitInvoice,
                        isLoading: controller.isSubmitting.value,
                        prefixIcon: controller.isSubmitting.value
                            ? null
                            : const Icon(Icons.check_circle_outline, size: 16, color: Colors.white),
                        height: 44,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- Reusable Helpers ----------------
  Widget _buildInputField(
    FinPalette p, {
    required String label,
    required TextEditingController controller,
    required String hintText,
    bool isMono = false,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: p.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 12.5,
            fontFamily: isMono ? 'monospace' : null,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(color: p.textSubtle, fontSize: 12),
            filled: true,
            fillColor: p.darkSurface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: p.slateBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: p.slateBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: p.blue),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewRow(FinPalette p, {required String label, required String value, bool isMono = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(color: p.textSecondary, fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              fontFamily: isMono ? 'monospace' : null,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
