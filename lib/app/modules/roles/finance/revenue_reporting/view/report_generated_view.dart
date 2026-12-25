import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import '../../../../../widgets/custom_button.dart';
import '../../utils/finance_palette.dart';
import '../controller/revenue_reporting_controller.dart';

class ReportGeneratedView extends GetView<RevenueReportingController> {
  const ReportGeneratedView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Obx(() {
          final rep = controller.generatedReport.value;
          if (rep == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.description_outlined, color: p.textFaint, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'not_available_short'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Get.back(),
                      child: Text('close'.tr, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Top close button
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    onPressed: () => Get.back(),
                    icon: Icon(Icons.arrow_back_rounded, color: p.iconPrimary, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: p.elevatedBg,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.all(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Green Success Checkmark Badge matching Admin Panel
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: p.greenPillBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: p.green.withValues(alpha: 0.5), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: p.green.withValues(alpha: 0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(Icons.check_rounded, color: p.green, size: 38),
                  ),
                ),
                const SizedBox(height: 18),

                Text(
                  'report_generated_success'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'statement_compiled_desc'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textMuted, fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 24),

                // Detailed Summary Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: p.cardBorder),
                    boxShadow: p.cardShadows,
                  ),
                  child: Column(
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
                                  'statement_title_label'.tr,
                                  style: TextStyle(color: p.textFaint, fontSize: 9.5, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  rep.title,
                                  style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: p.bluePillBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: p.blue.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              rep.id,
                              style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Divider(color: p.divider, height: 1),
                      const SizedBox(height: 16),
                      // 2x2 Details Grid
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailCell(
                              p: p,
                              label: 'reporting_period_label'.tr,
                              value: rep.period,
                              valueColor: p.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDetailCell(
                              p: p,
                              label: 'total_revenue_label'.tr,
                              value: currencyFormatter.format(rep.totalRevenue),
                              valueColor: p.blueSoftText,
                              isMono: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailCell(
                              p: p,
                              label: 'active_subscriptions_label'.tr,
                              value: 'fin_plans_rev_fmt'.trParams({
                                'n': '${rep.activeSubs}',
                                'amt': currencyFormatter.format(rep.subRevenue),
                              }),
                              valueColor: p.indigoSoftText,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDetailCell(
                              p: p,
                              label: 'campaigns_tax_label'.tr,
                              value: 'fin_ads_tax_fmt'.trParams({
                                'n': '${rep.activeCampaigns}',
                                'amt': currencyFormatter.format(rep.taxTotal),
                              }),
                              valueColor: p.greenText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Action Buttons matching Admin Panel
                CustomButton(
                  text: 'download_csv_package'.tr,
                  onTap: () {
                    controller.downloadCompiledReport(rep);
                  },
                ),
                // SizedBox(
                //   width: double.infinity,
                //   child: ElevatedButton.icon(
                //     onPressed: () => controller.downloadReportCsv(rep),
                //     icon: const Icon(Icons.download_rounded, color: Colors.white, size: 18),
                //     label: const Text(
                //       'Download CSV Package',
                //       style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                //     ),
                //     style: ElevatedButton.styleFrom(
                //       backgroundColor: const Color(0xFF3B82F6),
                //       padding: const EdgeInsets.symmetric(vertical: 14),
                //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                //       elevation: 0,
                //     ),
                //   ),
                // ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: p.border),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'back_to_reports_archive'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () => Get.offAllNamed(Routes.FINANCE_DASHBOARD),
                  child: Text(
                    'go_to_dashboard'.tr,
                    style: TextStyle(color: p.blueSoftText, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDetailCell({
    required FinPalette p,
    required String label,
    required String value,
    required Color valueColor,
    bool isMono = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: p.textFaint, fontSize: 9.5, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            fontFamily: isMono ? 'monospace' : null,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
