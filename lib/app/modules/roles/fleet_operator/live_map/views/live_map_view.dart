import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../../../../routes/app_routes.dart';

class LiveMapView extends StatelessWidget {
  const LiveMapView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Container(
      color: p.bg,
      child: Column(
        children: [
          // Top Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.menu_rounded, color: p.iconPrimary, size: 28),
                  onPressed: () {},
                ),
                Text(
                  'live_map_title'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.search_rounded, color: p.iconPrimary, size: 24),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: Icon(Icons.filter_list_rounded, color: p.iconPrimary, size: 24),
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Counters Row strip
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: p.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.cardBorder, width: 1.2),
                boxShadow: p.cardShadows,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildMapStatItem(p, '156', 'active_vehicles_stat'.tr, Icons.directions_bus_rounded, p.blueText),
                  _buildVerticalDivider(p),
                  _buildMapStatItem(p, '142', 'moving_stat'.tr, Icons.directions_run_rounded, p.greenText),
                  _buildVerticalDivider(p),
                  _buildMapStatItem(p, '10', 'idle_stat'.tr, Icons.person_outline_rounded, p.amberText),
                  _buildVerticalDivider(p),
                  _buildMapStatItem(p, '4', 'offline_stat'.tr, Icons.power_settings_new_rounded, p.redText),
                ],
              ),
            ),
          ),

          // Map and Slide details Panel
          Expanded(
            child: Stack(
              children: [
                // Adaptive Map painter canvas
                Positioned.fill(
                  child: Container(
                    color: p.fieldBg,
                    child: CustomPaint(
                      painter: TrackingMapPainter(gridColor: p.divider),
                    ),
                  ),
                ),

                // Map side controls
                Positioned(
                  right: 16,
                  bottom: 240,
                  child: Column(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: p.cardBg.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: p.cardBorder, width: 1),
                          boxShadow: p.cardShadows,
                        ),
                        child: Icon(Icons.my_location_rounded, color: p.iconPrimary, size: 18),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: p.cardBg.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: p.cardBorder, width: 1),
                          boxShadow: p.cardShadows,
                        ),
                        child: Column(
                          children: [
                            SizedBox(width: 38, height: 38, child: Icon(Icons.add, color: p.iconPrimary, size: 18)),
                            Container(width: 20, height: 1, color: p.divider),
                            SizedBox(width: 38, height: 38, child: Icon(Icons.remove, color: p.iconPrimary, size: 18)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom Slide details info panel
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: _buildDetailsSlidePanel(p),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapStatItem(FleetOpPalette p, String value, String label, IconData icon, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 6),
            Text(value, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: p.textMuted, fontSize: 9)),
      ],
    );
  }

  Widget _buildVerticalDivider(FleetOpPalette p) {
    return Container(width: 1, height: 28, color: p.divider);
  }

  Widget _buildDetailsSlidePanel(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: p.indigoPillBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: SvgPicture.asset(
                        'assets/icons/bus.svg',
                        colorFilter: ColorFilter.mode(p.indigoText, BlendMode.srcIn),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('sample_bus_reg_no'.tr, style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text('city_bus_fleet'.tr, style: TextStyle(color: p.textMuted, fontSize: 11)),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Container(width: 5, height: 5, decoration: BoxDecoration(color: p.blueText, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text('moving_stat'.tr, style: TextStyle(color: p.blueText, fontSize: 9, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 12),

          // Stat parameters
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildRowStat(
                p,
                'driver'.tr,
                'sample_driver_name'.tr,
                svgPath: 'assets/icons/profile.svg',
              ),
              _buildRowStat(
                p,
                'speed'.tr,
                '42 ${'kmh_unit'.tr}',
                svgPath: 'assets/icons/speed_m.svg',
              ),
              _buildRowStat(
                p,
                'last_updated_label'.tr,
                'just_now'.tr,
                svgPath: 'assets/icons/clock.svg',
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Address Location field
          Row(
            children: [
              SvgPicture.asset('assets/icons/location.svg', height: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'live_map_sample_address'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 10, height: 1.3),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: p.textMuted, size: 16),
            ],
          ),
          const SizedBox(height: 16),
          // Action buttons
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Get.toNamed(Routes.VEHICLE_DETAILS),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.visibility_outlined, color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Text('view_details_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: p.cardBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  icon: Icon(Icons.navigation_outlined, color: p.iconPrimary, size: 14),
                  label: Text('navigate_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 11)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: p.cardBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  icon: Icon(Icons.history_rounded, color: p.iconPrimary, size: 14),
                  label: Text('trip_history_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 11)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRowStat(
      FleetOpPalette p,
      String label,
      String value, {
        String? svgPath,
        IconData? icon,
      }) {
    return Row(
      children: [
        if (svgPath != null)
          SvgPicture.asset(
            svgPath,
            width: 14,
            height: 14,
          )
        else if (icon != null)
          Icon(
            icon,
            color: p.indigo,
            size: 14,
          ),

        const SizedBox(width: 6),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: p.textMuted,
                fontSize: 8,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class TrackingMapPainter extends CustomPainter {
  final Color gridColor;

  const TrackingMapPainter({required this.gridColor});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.45)
      ..strokeWidth = 1.0;

    const double step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant TrackingMapPainter oldDelegate) => oldDelegate.gridColor != gridColor;
}
