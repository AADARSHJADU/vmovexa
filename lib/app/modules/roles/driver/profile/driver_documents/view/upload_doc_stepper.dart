import 'package:flutter/material.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';

/// 4-step horizontal stepper: Upload -> Preview -> Submit -> Done.
class UploadDocStepper extends StatelessWidget {
  final int currentStep; // 1..4
  final List<String> stepLabels;

  const UploadDocStepper({super.key, required this.currentStep, required this.stepLabels});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Row(
      children: List.generate(stepLabels.length, (index) {
        final stepNumber = index + 1;
        final isActive = stepNumber == currentStep;
        final isCompleted = stepNumber < currentStep;
        final isLast = stepNumber == stepLabels.length;

        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: (isActive || isCompleted) ? AppTheme.primaryGradient : null,
                        color: (isActive || isCompleted) ? null : p.fieldBg,
                        border: Border.all(
                          color: isActive ? Colors.transparent : (isCompleted ? Colors.transparent : p.borderStrong),
                          width: isActive ? 2.5 : 1,
                        ),
                        boxShadow: isActive
                            ? [
                                BoxShadow(
                                  color: AppTheme.gradientBlue.withValues(alpha: 0.4),
                                  blurRadius: 8,
                                ),
                              ]
                            : null,
                      ),
                      child: isCompleted
                          ? const Icon(Icons.check, color: Colors.white, size: 15)
                          : isActive
                              ? Icon(_iconForStep(stepNumber), color: Colors.white, size: 14)
                              : Text(
                                  '$stepNumber',
                                  style: TextStyle(color: p.textSubtle, fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      stepLabels[index],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isActive ? p.textPrimary : (isCompleted ? p.textSecondary : p.textSubtle),
                        fontSize: 9.5,
                        fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: SizedBox(
                    width: 20,
                    child: Divider(color: isCompleted ? AppTheme.gradientBlue : p.borderStrong, thickness: 1.5),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  IconData _iconForStep(int step) {
    switch (step) {
      case 2:
        return Icons.remove_red_eye_outlined;
      default:
        return Icons.circle;
    }
  }
}
