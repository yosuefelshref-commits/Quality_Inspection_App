import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';

class LinePerformanceTile extends StatelessWidget {
  final int rank;
  final String lineName;
  final String subCategory;
  final double rejectionRate;

  const LinePerformanceTile({
    super.key,
    required this.rank,
    required this.lineName,
    required this.subCategory,
    required this.rejectionRate,
  });

  @override
  Widget build(BuildContext context) {
    final isHighRejection = rejectionRate >= 0.03;
    final rateFormatted = '${(rejectionRate * 100).toStringAsFixed(1)}%';

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.stackGap),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isHighRejection
            ? AppColors.defectContainer
            : AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.surfaceContainerHigh,
            child: Text(
              '$rank',
              style: AppTextStyles.labelMd.copyWith(
                color: AppColors.actionBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: AppDimens.gutterCard),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lineName,
                  style: AppTextStyles.bodyMd.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(subCategory, style: AppTextStyles.labelMd),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                rateFormatted,
                style: AppTextStyles.bodyLg.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isHighRejection
                      ? AppColors.defect
                      : AppColors.onSurface,
                ),
              ),
              Text(
                'REJECTION',
                style: AppTextStyles.labelMd.copyWith(fontSize: 9),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
