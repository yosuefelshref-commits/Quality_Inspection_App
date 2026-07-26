import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/production_line.dart';

class LineCard extends StatelessWidget {
  final ProductionLine line;
  final VoidCallback onTap;

  const LineCard({super.key, required this.line, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.gutterCard),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        onTap: onTap,
        child: Padding(
          // 44px minimum touch target (DESIGN.md "The 44px Rule")
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingElement,
            vertical: 14,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimens.touchTargetMin,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.precision_manufacturing_outlined,
                  color: AppColors.actionBlue,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('PRODUCTION LINE', style: AppTextStyles.labelMd),
                      const SizedBox(height: 2),
                      Text(line.name, style: AppTextStyles.dataMono),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.onSurfaceVariant,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
