import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/dashboard_stats.dart';

class RejectRateLeaderboard extends StatelessWidget {
  final List<LineRejectRate> rates;
  const RejectRateLeaderboard({super.key, required this.rates});

  @override
  Widget build(BuildContext context) {
    if (rates.isEmpty) {
      return Text('No inspections recorded today yet.', style: AppTextStyles.bodyMd);
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          for (int i = 0; i < rates.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.cardBorder),
            _RateRow(rate: rates[i]),
          ],
        ],
      ),
    );
  }
}

class _RateRow extends StatelessWidget {
  final LineRejectRate rate;
  const _RateRow({required this.rate});

  @override
  Widget build(BuildContext context) {
    final percent = (rate.rejectRate * 100).toStringAsFixed(0);
    final isHigh = rate.rejectRate >= 0.2;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingElement, vertical: 14),
      child: Row(
        children: [
          Expanded(child: Text(rate.lineName, style: AppTextStyles.bodyLg)),
          Text('${rate.defectiveInspections}/${rate.totalInspections}', style: AppTextStyles.bodyMd),
          const SizedBox(width: AppDimens.stackGap),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isHigh ? AppColors.defectContainer : AppColors.passContainer,
              borderRadius: BorderRadius.circular(AppDimens.radiusFull),
            ),
            child: Text(
              '$percent%',
              style: AppTextStyles.labelMd.copyWith(
                color: isHigh ? AppColors.defect : AppColors.pass,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
