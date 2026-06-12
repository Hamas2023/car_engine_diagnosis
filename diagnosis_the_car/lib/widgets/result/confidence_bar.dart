import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class ConfidenceBar extends StatelessWidget {
  const ConfidenceBar({super.key, required this.value}); // 0.0 – 1.0
  final double value;

  @override
  Widget build(BuildContext context) {
    final percent = (value * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Confidence', style: AppTextStyles.labelSmall),
            Text('$percent%',  style: AppTextStyles.confidence),
          ],
        ),
        const SizedBox(height: 6),
        Stack(
          children: [
            // Track
            Container(
              height:       7,
              width:        double.infinity,
              decoration: BoxDecoration(
                color:        const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            // Fill
            FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0),
              child: Container(
                height: 7,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
