import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/finance/invoice/generate_invoice/controller/generate_invoice_controller.dart';
import '../../../../../../theme/app_theme.dart';
import '../../../utils/finance_palette.dart';

class InvoicePreviewView extends GetView<GenerateInvoiceController> {
  const InvoicePreviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    return Scaffold(
      backgroundColor: p.bgNavy,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: _buildHeader(p),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [_buildInvoiceCard(p)],
              ),
            ),
            _buildFooterButtons(p),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(FinPalette p) {
    return Row(
      children: [
        GestureDetector(
          onTap: controller.onBackPressed,
          child: Icon(Icons.arrow_back, color: p.iconPrimary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'invoice_preview'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'review_invoice_sub'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textSecondary, fontSize: 11.5),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: controller.onEditInvoice,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.edit_outlined, color: p.indigo, size: 14),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  'edit_invoice'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.indigo,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- Single invoice document card ----------------
  Widget _buildInvoiceCard(FinPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardSlateBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.slateBorder),
        boxShadow: p.cardShadows,
      ),
      child: Obx(() {
        final customerName = controller.customerNameCtrl.text.trim().isEmpty
            ? 'customer_company'.tr
            : controller.customerNameCtrl.text.trim();
        final billingAddr = controller.billingAddressCtrl.text.trim().isEmpty
            ? '—'
            : controller.billingAddressCtrl.text.trim();
        final gstin = controller.gstinCtrl.text.trim().isEmpty
            ? '—'
            : controller.gstinCtrl.text.trim();
        final placeOfSupply = controller.placeOfSupply.value.isEmpty
            ? '—'
            : controller.placeOfSupply.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Invoice # + date
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'invoice_num_label'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 10),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        controller.invoiceNumber.value,
                        style: TextStyle(
                          color: p.indigo,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'invoice_date'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 10),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          controller.invoiceDateText,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.calendar_today_outlined,
                          color: p.iconPrimary,
                          size: 13,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            _sectionHeader(p, Icons.person_outline, 'customer_details'.tr),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _miniLabel(p, 'customer_name'.tr),
                      _miniValue(p, customerName),
                      const SizedBox(height: 8),
                      _miniLabel(p, 'billing_address'.tr),
                      _miniValue(p, billingAddr),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _miniLabel(p, 'gstin_label'.tr),
                      _miniValue(p, gstin),
                      const SizedBox(height: 8),
                      _miniLabel(p, 'place_of_supply'.tr),
                      _miniValue(p, placeOfSupply),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: p.border, height: 1),
            const SizedBox(height: 16),
            _sectionHeader(p, Icons.description_outlined, 'invoice_details'.tr),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _miniLabel(p, 'due_date'.tr),
                      _miniValue(p, controller.dueDateText),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _miniLabel(p, 'po_reference_no'.tr),
                      _miniValue(
                        p,
                        controller.poReferenceCtrl.text.trim().isEmpty
                            ? '—'
                            : controller.poReferenceCtrl.text.trim(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _miniLabel(p, 'currency'.tr),
                      _miniValue(p, controller.currency.value.split(' - ').first),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: p.border, height: 1),
            const SizedBox(height: 16),
            _sectionHeader(p, Icons.inventory_2_outlined, 'invoice_items'.tr),
            const SizedBox(height: 10),
            _buildItemsTable(p),
            const SizedBox(height: 16),
            _buildTotalsBlock(p),
            const SizedBox(height: 16),
            Divider(color: p.border, height: 1),
            const SizedBox(height: 16),
            _sectionHeader(p, Icons.notes_outlined, 'notes_terms'.tr),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.darkSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                controller.notesCtrl.text.trim().isEmpty
                    ? 'payment_within_15_days'.tr
                    : controller.notesCtrl.text.trim(),
                style: TextStyle(color: p.textLight70, fontSize: 11.5),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _sectionHeader(FinPalette p, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: p.indigo, size: 14),
        const SizedBox(width: 7),
        Text(
          title,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _miniLabel(FinPalette p, String text) =>
      Text(text, style: TextStyle(color: p.textSecondary, fontSize: 9.5));
  Widget _miniValue(FinPalette p, String text) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Text(
      text,
      style: TextStyle(
        color: p.textPrimary,
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  // ---------------- Items table ----------------
  Widget _buildItemsTable(FinPalette p) {
    return Obx(
      () => Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'item_description'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 9.5),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'hsn_sac'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 9.5),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  'qty_col'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 9.5),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'rate_inr'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 9.5),
                  textAlign: TextAlign.right,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'amount_inr'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 9.5),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: p.border, height: 1),
          ...controller.items.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      item.description,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      item.hsnSac,
                      style: TextStyle(
                        color: p.textBody,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      item.quantity.toStringAsFixed(0),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      item.rate.toStringAsFixed(2),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 10.5,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      item.amount.toStringAsFixed(2),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Totals block ----------------
  Widget _buildTotalsBlock(FinPalette p) {
    return Obx(
      () => Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: 200,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _totalRow(p, 'subtotal'.tr, controller.subtotalText),
              const SizedBox(height: 6),
              _totalRow(p, 'cgst_9'.tr, controller.cgstText),
              const SizedBox(height: 6),
              _totalRow(p, 'sgst_9'.tr, controller.sgstText),
              const SizedBox(height: 8),
              Divider(color: p.border, height: 1),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'total_amount'.tr,
                    style: TextStyle(
                      color: p.indigo,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    controller.totalAmountText,
                    style: TextStyle(
                      color: p.indigo,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _totalRow(FinPalette p, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: p.textSecondary, fontSize: 11)),
        Text(
          value,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ---------------- Footer (Download + Edit) ----------------
  Widget _buildFooterButtons(FinPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: p.bgNavy,
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: Column(
        children: [
          Obx(
            () => GestureDetector(
              onTap: controller.isDownloading.value
                  ? null
                  : controller.onDownloadInvoice,
              child: Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: controller.isDownloading.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.4,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.download_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'download_invoice'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: controller.onEditInvoice,
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.indigo.withValues(alpha: 0.5)),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.edit_outlined, color: p.indigo, size: 16),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'edit_invoice'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.indigo,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
