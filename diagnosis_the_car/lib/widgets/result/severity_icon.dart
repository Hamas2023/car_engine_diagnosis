import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../common/status_badge.dart';

class SeverityIcon extends StatelessWidget {
  const SeverityIcon({super.key, required this.status});
  final ScanStatus status;

  @override
  Widget build(BuildContext context) {
    final (icon, color, label) = switch (status) {
      ScanStatus.normal   => (Icons.check_circle_outline, AppColors.normalGreen, 'All Clear'),
      ScanStatus.warning  => (Icons.warning_amber_rounded, AppColors.warningAmber, 'Possible Issue'),
      ScanStatus.critical => (Icons.error_outline,        AppColors.criticalRed,  'Critical Issue'),
      ScanStatus.pending  => (Icons.hourglass_empty,      AppColors.textSecondary,'Pending'),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width:  52,
          height: 52,
          decoration: BoxDecoration(
            color:        color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 30),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTextStyles.headingSmall.copyWith(color: color),
        ),
      ],
    );
  }
}
