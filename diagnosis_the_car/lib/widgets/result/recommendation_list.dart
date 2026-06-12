import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class RecommendationList extends StatelessWidget {
  const RecommendationList({
    super.key,
    required this.title,
    required this.items,
    this.bulletColor = AppColors.primary,
  });

  final String       title;
  final List<String> items;
  final Color        bulletColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.sectionLabel),
        const SizedBox(height: 6),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 5, right: 8),
                  child: Container(
                    width: 5, height: 5,
                    decoration: BoxDecoration(
                      color:  bulletColor,
                      shape:  BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(item, style: AppTextStyles.bodySmall),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
