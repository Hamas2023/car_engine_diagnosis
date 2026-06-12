import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class SectionDivider extends StatelessWidget {
  const SectionDivider({super.key, this.verticalPadding = 4});
  final double verticalPadding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(vertical: verticalPadding),
        child: const Divider(color: AppColors.divider, thickness: 0.5, height: 0),
      );
}
