import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../data/dashboard_stats.dart';
import 'metric_card.dart';

class DashboardMetricsSection extends StatelessWidget {
  final DashboardStats stats;

  const DashboardMetricsSection({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final diff = stats.defectsAverageDiffPercent;
    final diffPrefix = diff > 0 ? '+' : '';
    final diffSubText = '$diffPrefix${diff.toStringAsFixed(0)}% from avg';
    final diffTextColor = diff > 0
        ? AppColors.defect
        : (diff < 0 ? AppColors.pass : AppColors.onSurfaceVariant);

    final formattedTotalInspected = stats.totalInspected
        .toString()
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );

    return Column(
      children: [
        MetricCard(
          title: 'Defects',
          value: '${stats.defectsToday}',
          subText: diffSubText,
          subTextColor: diffTextColor,
          icon: Icons.error_outline,
          iconColor: AppColors.defect,
        ),
        const SizedBox(height: AppDimens.gutterCard),
        MetricCard(
          title: 'Total Inspected',
          value: formattedTotalInspected,
          subText: '✓ ${stats.yieldPercentage.toStringAsFixed(1)}% yield',
          subTextColor: AppColors.actionBlue,
          icon: Icons.assignment_outlined,
          iconColor: AppColors.actionBlue,
        ),
        const SizedBox(height: AppDimens.gutterCard),
        MetricCard(
          title: 'Top Defect',
          value: stats.topDefectName ?? '—',
          subText:
              'Occurs in ${stats.topDefectOccurrencePercent.toStringAsFixed(0)}% of rejects',
          subTextColor: AppColors.onSurfaceVariant,
          icon: Icons.warning_amber_rounded,
          iconColor: AppColors.onSurface,
        ),
      ],
    );
  }
}
