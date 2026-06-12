import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

enum AppButtonVariant { filled, outline }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.variant    = AppButtonVariant.filled,
    this.icon,
    this.isLoading  = false,
    this.isExpanded = true,
  });

  final String           label;
  final VoidCallback?    onTap;
  final AppButtonVariant variant;
  final IconData?        icon;
  final bool             isLoading;
  final bool             isExpanded;

  @override
  Widget build(BuildContext context) {
    final isFilled = variant == AppButtonVariant.filled;

    final child = isLoading
        ? const SizedBox(
            width:  20,
            height: 20,
            child:  CircularProgressIndicator(strokeWidth: 2, color: AppColors.textPrimary),
          )
        : Row(
            mainAxisSize:     MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: isFilled ? AppColors.textPrimary : AppColors.textSecondary),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: isFilled ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
            ],
          );

    final button = GestureDetector(
      onTap: isLoading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height:   48,
        padding:  const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: isFilled ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isFilled ? AppColors.primary : AppColors.divider,
            width: 0.5,
          ),
        ),
        child: Center(child: child),
      ),
    );

    return isExpanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
