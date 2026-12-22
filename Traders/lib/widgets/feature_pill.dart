import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class FeatureItemData {
  final IconData icon;
  final String title;
  final Color iconColor;
  final Color bgColor;

  const FeatureItemData({
    required this.icon,
    required this.title,
    required this.iconColor,
    required this.bgColor,
  });
}

class FeaturePillsRow extends StatelessWidget {
  final List<FeatureItemData> items;
  final bool showDividers;

  const FeaturePillsRow({
    super.key,
    required this.items,
    this.showDividers = false,
  });

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      children.add(
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: item.bgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item.icon,
                    size: 22,
                    color: item.iconColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      if (showDividers && i < items.length - 1) {
        children.add(
          Container(
            width: 1,
            height: 38,
            margin: const EdgeInsets.only(top: 4),
            color: AppColors.pillBorder,
          ),
        );
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}
