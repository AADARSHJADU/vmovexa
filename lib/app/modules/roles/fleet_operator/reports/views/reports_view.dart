import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../../../../../theme/app_theme.dart';
import '../../utils/fleet_l10n_helper.dart';

class ReportsView extends StatelessWidget {
  const ReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Container(
      color: p.bg,
      child: Column(
        children: [
          // Top Header Bar
          _buildHeaderBar(p),

          // Scrollable Reports Dashboard
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Metric Stats counters
                  _buildMetricStatsGrid(p),
                  const SizedBox(height: 18),

                  // Performance Trend line chart
                  _buildPerformanceTrendCard(p),
                  const SizedBox(height: 18),

                  // QR Reports Overview section
                  _buildQrReportsOverviewCard(p),
                  const SizedBox(height: 18),

                  // Charts Row: QR Scans Trend & QR Scans by Location
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildQrScansTrendCard(p),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQrLocationDonutCard(p),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Top QR Performing Campaigns list
                  _buildTopPerformingCampaignsCard(p),
                  const SizedBox(height: 18),

                  // Bottom Export Report Banner
                  _buildExportReportBanner(p),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // HEADER BAR
  // ==========================================
  Widget _buildHeaderBar(FleetOpPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'reports'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'reports_sub'.tr,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 10,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: p.cardBorder,
                width: 1.2,
              ),
              boxShadow: p.cardShadows,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  color: p.iconPrimary,
                  size: 11,
                ),
                const SizedBox(width: 6),
                Text(
                  'sample_date_range_reports'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: p.iconPrimary,
                  size: 12,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // METRICS STATS GRID
  // ==========================================
  Widget _buildMetricStatsGrid(FleetOpPalette p) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 0.85,
      children: [
        _buildMetricCell(p, 'impressions'.tr, '24,560', '↑ 15.2%', p.blueText),
        _buildMetricCell(p, 'reach'.tr, '18,430', '↑ 11.6%', p.greenText),
        _buildMetricCell(p, 'clicks'.tr, '3,248', '↑ 9.3%', p.purpleText),
        _buildMetricCell(p, 'engagement'.tr, '6.24%', '↑ 4.7%', p.amberText),
      ],
    );
  }

  Widget _buildMetricCell(FleetOpPalette p, String label, String val, String inc, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder, width: 1),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: TextStyle(color: p.textMuted, fontSize: 8.5)),
          const SizedBox(height: 4),
          Text(val, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(inc, style: TextStyle(color: color, fontSize: 8.5, fontWeight: FontWeight.bold)),
          Text('vs_last_7_days'.tr, style: TextStyle(color: p.textMuted, fontSize: 7)),
        ],
      ),
    );
  }

  // ==========================================
  // PERFORMANCE TREND CARD
  // ==========================================
  Widget _buildPerformanceTrendCard(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(14),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('performance_trend'.tr, style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  _buildChartLegendItem(p, 'impressions'.tr, p.blueText),
                  const SizedBox(width: 8),
                  _buildChartLegendItem(p, 'reach'.tr, p.greenText),
                  const SizedBox(width: 8),
                  _buildMiniDropdown(p, 'filter_daily'.tr),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Double Line graph trend painter
          SizedBox(
            height: 140,
            width: double.infinity,
            child: CustomPaint(
              painter: ReportsPerformanceTrendPainter(
                gridColor: p.divider,
                labelColor: p.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartLegendItem(FleetOpPalette p, String name, Color color) {
    return Row(
      children: [
        Container(width: 5, height: 5, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(name, style: TextStyle(color: p.textMuted, fontSize: 8)),
      ],
    );
  }

  Widget _buildMiniDropdown(FleetOpPalette p, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: p.cardBorder, width: 1),
      ),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: p.textPrimary, fontSize: 8.5)),
          const SizedBox(width: 2),
          Icon(Icons.keyboard_arrow_down_rounded, color: p.iconPrimary, size: 10),
        ],
      ),
    );
  }

  // ==========================================
  // QR REPORTS OVERVIEW
  // ==========================================
  Widget _buildQrReportsOverviewCard(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(14),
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
              SvgPicture.asset(
                'assets/icons/fleet_operator_icons/qr-code-scan.svg',
                colorFilter: ColorFilter.mode(p.iconPrimary, BlendMode.srcIn),
              ),
              const SizedBox(width: 8),
              Text('qr_reports_overview'.tr, style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 14),

          // QR Metrics sub grid
          Row(
            children: [
              Expanded(child: _buildQrOverviewCell(p, 'total_qr_scans'.tr, '8,642', '↑ 18.4%', p.greenText)),
              const SizedBox(width: 8),
              Expanded(child: _buildQrOverviewCell(p, 'unique_qr_scans'.tr, '6,231', '↑ 15.2%', p.blueText)),
              const SizedBox(width: 8),
              Expanded(child: _buildQrOverviewCell(p, 'qr_scan_rate'.tr, '2.35%', '↑ 10.1%', p.purpleText)),
              const SizedBox(width: 8),
              Expanded(child: _buildQrOverviewCell(p, 'avg_scans_day'.tr, '1,234', '↑ 8.7%', p.amberText)),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.cardBorder, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('top_location'.tr, style: TextStyle(color: p.textMuted, fontSize: 7.5)),
                      const SizedBox(height: 4),
                      Text('bhopal_city'.tr, style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text('scans_count_value'.trParams({'count': '1,842'}), style: TextStyle(color: p.textSecondary, fontSize: 7.5)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQrOverviewCell(FleetOpPalette p, String label, String value, String inc, Color color) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: p.textMuted, fontSize: 7.5), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(inc, style: TextStyle(color: color, fontSize: 7.5, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // ==========================================
  // QR SCANS TREND (Image 3 Left side-by-side)
  // ==========================================
  Widget _buildQrScansTrendCard(FleetOpPalette p) {
    return Container(
      height: 190,
      padding: const EdgeInsets.all(12),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('qr_scans_trend'.tr, style: TextStyle(color: p.textPrimary, fontSize: 9.5, fontWeight: FontWeight.bold)),
              _buildMiniDropdown(p, 'filter_daily'.tr),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildChartLegendItem(p, 'total_scans_col'.tr, p.blueText),
              const SizedBox(width: 6),
              _buildChartLegendItem(p, 'unique_col'.tr, p.greenText),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: CustomPaint(
              painter: ReportsQrScansTrendPainter(gridColor: p.divider),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // QR SCANS BY LOCATION (Image 3 Right side-by-side)
  // ==========================================
  Widget _buildQrLocationDonutCard(FleetOpPalette p) {
    return Container(
      height: 190,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('qr_scans_by_location'.tr, style: TextStyle(color: p.textPrimary, fontSize: 9.5, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: CustomPaint(
                    painter: ReportsQrLocationDonutPainter(centerTextColor: p.textPrimary),
                  ),
                ),
                const SizedBox(width: 6),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDonutLegendItem(p, 'city_bhopal'.tr, '21.3%', p.blueText),
                    const SizedBox(height: 4),
                    _buildDonutLegendItem(p, 'city_indore'.tr, '17.8%', p.greenText),
                    const SizedBox(height: 4),
                    _buildDonutLegendItem(p, 'city_jabalpur'.tr, '15.3%', p.purpleText),
                    const SizedBox(height: 4),
                    _buildDonutLegendItem(p, 'city_gwalior'.tr, '12.9%', p.amberText),
                    const SizedBox(height: 4),
                    _buildDonutLegendItem(p, 'city_ujjain'.tr, '9.5%', p.redText),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonutLegendItem(FleetOpPalette p, String name, String percentage, Color color) {
    return Row(
      children: [
        Container(width: 5, height: 5, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(name, style: TextStyle(color: p.textMuted, fontSize: 7)),
        const SizedBox(width: 4),
        Text(percentage, style: TextStyle(color: p.textPrimary, fontSize: 7, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // ==========================================
  // TOP QR PERFORMING CAMPAIGNS LIST
  // ==========================================
  Widget _buildTopPerformingCampaignsCard(FleetOpPalette p) {
    final List<Map<String, dynamic>> items = [
      {
        'rank': 1,
        'title': 'campaign_road_safety'.tr,
        'scans': '2,152',
        'unique': '1,542',
        'rate': '2.85%',
        'avg': '307',
        'image': 'https://images.unsplash.com/photo-1547683905-f686c993aae5?q=80&w=200',
      },
      {
        'rank': 2,
        'title': 'campaign_monsoon_prep'.tr,
        'scans': '1,842',
        'unique': '1,321',
        'rate': '2.42%',
        'avg': '263',
        'image': 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=200',
      },
      {
        'rank': 3,
        'title': 'campaign_clean_city'.tr,
        'scans': '1,596',
        'unique': '1,134',
        'rate': '2.18%',
        'avg': '228',
        'image': 'https://images.unsplash.com/photo-1473448912268-2022ce9509d8?q=80&w=200',
      },
      {
        'rank': 4,
        'title': 'campaign_dengue_drive'.tr,
        'scans': '1,254',
        'unique': '964',
        'rate': '1.95%',
        'avg': '179',
        'image': 'https://images.unsplash.com/photo-1438029071396-1e831a7fa6d8?q=80&w=200',
      },
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('top_qr_campaigns'.tr, style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),

          // Table Header
          Row(
            children: [
              const SizedBox(width: 24),
              Expanded(
                flex: 3,
                child: Text('campaign_col'.tr, style: TextStyle(color: p.textMuted, fontSize: 8.5)),
              ),
              Expanded(
                child: Text('total_scans_col'.tr, style: TextStyle(color: p.textMuted, fontSize: 8.5), textAlign: TextAlign.right),
              ),
              Expanded(
                child: Text('unique_col'.tr, style: TextStyle(color: p.textMuted, fontSize: 8.5), textAlign: TextAlign.right),
              ),
              Expanded(
                child: Text('scan_rate_col'.tr, style: TextStyle(color: p.textMuted, fontSize: 8.5), textAlign: TextAlign.right),
              ),
              Expanded(
                child: Text('avg_day_col'.tr, style: TextStyle(color: p.textMuted, fontSize: 8.5), textAlign: TextAlign.right),
              ),
            ],
          ),
          Divider(color: p.divider, height: 16),

          // Items rows
          Column(
            children: items.map((i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      child: Text('${i['rank']}', style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      flex: 3,
                      child: Row(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              image: DecorationImage(
                                image: NetworkImage(i['image'] as String),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              i['title'] as String,
                              style: TextStyle(color: p.textPrimary, fontSize: 10, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(i['scans'] as String, style: TextStyle(color: p.textPrimary, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.right),
                    ),
                    Expanded(
                      child: Text(i['unique'] as String, style: TextStyle(color: p.textSecondary, fontSize: 9.5), textAlign: TextAlign.right),
                    ),
                    Expanded(
                      child: Text(i['rate'] as String, style: TextStyle(color: p.greenText, fontSize: 9.5, fontWeight: FontWeight.bold), textAlign: TextAlign.right),
                    ),
                    Expanded(
                      child: Text(i['avg'] as String, style: TextStyle(color: p.textSecondary, fontSize: 9.5), textAlign: TextAlign.right),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // EXPORT REPORT BANNER
  // ==========================================
  Widget _buildExportReportBanner(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.bluePillBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: p.blue.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                SvgPicture.asset('assets/icons/fleet_operator_icons/privacyPolicyA.svg'),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'export_report_title'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'download_report_pdf_excel'.tr,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 9,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Container(
            height: 36,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ElevatedButton.icon(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              icon: Text(
                'export_action'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              label: const Icon(
                Icons.download_rounded,
                color: Colors.white,
                size: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// REPORTS CUSTOM GRAPH PAINTERS
// ==========================================
class ReportsPerformanceTrendPainter extends CustomPainter {
  final Color gridColor;
  final Color labelColor;

  const ReportsPerformanceTrendPainter({
    required this.gridColor,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double chartHeight = size.height - 24;
    final double chartWidth = size.width - 24;

    final may = FleetL10n.shortMonth(5);
    final List<String> dates = ['12 $may', '13 $may', '14 $may', '15 $may', '16 $may', '17 $may', '18 $may', '19 $may', '20 $may'];
    final double stepX = chartWidth / (dates.length - 1);

    // Impressions (blue)
    final List<double> impressions = [7500, 9000, 12500, 11000, 14000, 16000, 17500, 17800, 24560];
    // Reach (green)
    final List<double> reach = [4000, 4800, 5200, 5000, 7000, 8000, 9000, 9200, 18430];

    // Grid lines
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.45)
      ..strokeWidth = 1;

    for (int i = 0; i <= 5; i++) {
      final y = chartHeight - (i * chartHeight / 5) + 6;
      canvas.drawLine(Offset(10, y), Offset(size.width, y), gridPaint);
    }

    void drawTrend(List<double> data, Color color) {
      final path = Path();
      final linePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2;

      final pointPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      for (int i = 0; i < data.length; i++) {
        final x = 12 + (i * stepX);
        final y = chartHeight - (data[i] / 25000 * chartHeight) + 6;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
        canvas.drawCircle(Offset(x, y), 3, pointPaint);
        canvas.drawCircle(Offset(x, y), 5.5, Paint()..color = color.withValues(alpha: 0.18));
      }
      canvas.drawPath(path, linePaint);
    }

    drawTrend(impressions, const Color(0xFF3B82F6));
    drawTrend(reach, const Color(0xFF10B981));

    // Bottom dates labels
    for (int i = 0; i < dates.length; i++) {
      final x = 12 + (i * stepX);
      if (i % 2 == 0 || i == dates.length - 1) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: dates[i],
            style: TextStyle(color: labelColor, fontSize: 8),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        textPainter.paint(canvas, Offset(x - 14, chartHeight + 10));
      }
    }
  }

  @override
  bool shouldRepaint(covariant ReportsPerformanceTrendPainter oldDelegate) =>
      oldDelegate.gridColor != gridColor || oldDelegate.labelColor != labelColor;
}

class ReportsQrScansTrendPainter extends CustomPainter {
  final Color gridColor;

  const ReportsQrScansTrendPainter({required this.gridColor});

  @override
  void paint(Canvas canvas, Size size) {
    const double leftPadding = 10;
    const double rightPadding = 10;
    const double topPadding = 6;
    const double bottomPadding = 6;

    final double chartWidth =
        size.width - leftPadding - rightPadding;

    final double chartHeight =
        size.height - topPadding - bottomPadding;

    final List<double> total = [
      800,
      1400,
      1200,
      1600,
      2200,
    ];

    final List<double> unique = [
      400,
      800,
      700,
      950,
      1400,
    ];

    final double stepX =
        chartWidth / (total.length - 1);

    // Grid
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.45)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final double y =
          topPadding +
              (i * chartHeight / 4);

      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(size.width - rightPadding, y),
        gridPaint,
      );
    }

    // Draw chart line
    void drawLine(
        List<double> data,
        Color color,
        ) {
      final Path path = Path();

      final Paint linePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final Paint pointPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      for (int i = 0; i < data.length; i++) {
        final double x =
            leftPadding + (i * stepX);

        final double y =
            topPadding +
                chartHeight -
                ((data[i] / 2500) * chartHeight);

        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }

        canvas.drawCircle(
          Offset(x, y),
          2.5,
          pointPaint,
        );
      }

      canvas.drawPath(path, linePaint);
    }

    drawLine(
      total,
      const Color(0xFF3B82F6),
    );

    drawLine(
      unique,
      const Color(0xFF10B981),
    );
  }

  @override
  bool shouldRepaint(
      covariant ReportsQrScansTrendPainter oldDelegate,
      ) {
    return oldDelegate.gridColor != gridColor;
  }
}
/*class ReportsQrScansTrendPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double chartHeight = size.height - 20;
    final double chartWidth = size.width - 20;

    final List<String> dates = ['12 May', '14 May', '16 May', '18 May', '20 May'];
    final double stepX = chartWidth / (dates.length - 1);

    // Total: 800, 1.4K, 1.2K, 1.6K, 2.2K
    final List<double> total = [800, 1400, 1200, 1600, 2200];
    // Unique: 400, 800, 700, 950, 1400];
    final List<double> unique = [400, 800, 700, 950, 1400];

    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = chartHeight - (i * chartHeight / 4) + 6;
      canvas.drawLine(Offset(10, y), Offset(size.width, y), gridPaint);
    }

    void drawLine(List<double> data, Color color) {
      final path = Path();
      final linePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      final pointPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      for (int i = 0; i < data.length; i++) {
        final x = 12 + (i * stepX);
        final y = chartHeight - (data[i] / 2500 * chartHeight) + 6;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
        canvas.drawCircle(Offset(x, y), 3, pointPaint);
      }
      canvas.drawPath(path, linePaint);
    }

    drawLine(total, const Color(0xFF3B82F6));
    drawLine(unique, const Color(0xFF10B981));

    // Bottom dates labels
    for (int i = 0; i < dates.length; i++) {
      final x = 12 + (i * stepX);
      final textPainter = TextPainter(
        text: TextSpan(
          text: dates[i],
          style: const TextStyle(color: AppColors.textMuted, fontSize: 8),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset(x - 14, chartHeight + 10));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}*/

class ReportsQrLocationDonutPainter extends CustomPainter {
  final Color centerTextColor;

  const ReportsQrLocationDonutPainter({required this.centerTextColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2.3;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    double startAngle = -3.14159 / 2;

    void drawSegment(double percentage, Color color) {
      final sweepAngle = (percentage / 100) * 2 * 3.14159;
      paint.color = color;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle, sweepAngle, false, paint,
      );
      startAngle += sweepAngle;
    }

    drawSegment(21.3, const Color(0xFF3B82F6));
    drawSegment(17.8, const Color(0xFF10B981));
    drawSegment(15.3, const Color(0xFF8B5CF6));
    drawSegment(12.9, const Color(0xFFF59E0B));
    drawSegment(9.5, const Color(0xFFEF4444));

    // Draw center total Scans
    final countPainter = TextPainter(
      text: TextSpan(
        text: '8,642\n${'total'.tr}',
        style: TextStyle(color: centerTextColor, fontSize: 9, fontWeight: FontWeight.bold, height: 1.2),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    countPainter.paint(canvas, Offset(center.dx - countPainter.width / 2, center.dy - countPainter.height / 2));
  }

  @override
  bool shouldRepaint(covariant ReportsQrLocationDonutPainter oldDelegate) =>
      oldDelegate.centerTextColor != centerTextColor;
}
