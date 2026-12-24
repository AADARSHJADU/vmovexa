import 'package:flutter/material.dart';
import '../../../../theme/app_colors.dart';

class Step3AnalyticsWidget extends StatelessWidget {
  const Step3AnalyticsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      height: 280,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        children: [
          // Base Dashboard Panel Card
          Container(
            width: double.infinity,
            height: 250,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.cardBorder, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: colors.shadowColor,
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                // Top Row: 2 Bar Charts
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 90,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colors.cardAltBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.cardAltBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _buildBar(40, const Color(0xFF2563EB)),
                            _buildBar(65, const Color(0xFF3B82F6)),
                            _buildBar(50, const Color(0xFF2563EB)),
                            _buildBar(80, const Color(0xFF60A5FA)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 90,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colors.cardAltBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.cardAltBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _buildBar(55, const Color(0xFF7C3AED)),
                            _buildBar(85, const Color(0xFF8B5CF6)),
                            _buildBar(45, const Color(0xFF7C3AED)),
                            _buildBar(70, const Color(0xFFA78BFA)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Bottom Row: Donut Chart & Line Chart
                Row(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.cardAltBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.cardAltBorder),
                      ),
                      child: Center(
                        child: SizedBox(
                          width: 60,
                          height: 60,
                          child: CircularProgressIndicator(
                            value: 0.75,
                            strokeWidth: 10,
                            backgroundColor: colors.indicatorInactive,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF3B82F6),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 90,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.cardAltBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.cardAltBorder),
                        ),
                        child: CustomPaint(
                          size: const Size(double.infinity, 66),
                          painter: LineChartPainter(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Floating Popup Badge ("Fleet Performance +28%") (Image 4)
          Positioned(
            right: 15,
            bottom: 10,
            child: Container(
              width: 185,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.cardBorder, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadowColor,
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Fleet Performance',
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.north_east_rounded,
                        color: colors.accentGreen,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '+28%',
                        style: TextStyle(
                          color: colors.accentGreen,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'vs last month',
                    style: TextStyle(
                      color: colors.textMuted,
                      fontSize: 11,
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

  Widget _buildBar(double height, Color color) {
    return Container(
      width: 12,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class LineChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    path.moveTo(0, size.height * 0.7);
    path.lineTo(size.width * 0.25, size.height * 0.5);
    path.lineTo(size.width * 0.45, size.height * 0.8);
    path.lineTo(size.width * 0.7, size.height * 0.3);
    path.lineTo(size.width, size.height * 0.1);

    final paint = Paint()
      ..color = const Color(0xFF8B5CF6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
