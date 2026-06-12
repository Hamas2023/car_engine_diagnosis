import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

enum ScanStatus { normal, warning, critical, pending }

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final ScanStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = switch (status) {
      ScanStatus.normal   => ('Normal',   AppColors.normalGreen,  AppColors.normalBg),
      ScanStatus.warning  => ('Issue',    AppColors.warningAmber, AppColors.warningBg),
      ScanStatus.critical => ('Critical', AppColors.criticalRed,  AppColors.criticalBg),
      ScanStatus.pending  => ('Pending',  AppColors.textSecondary,AppColors.surfaceElevated),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color:        bg,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(label, style: AppTextStyles.badge.copyWith(color: fg)),
    );
  }
}
