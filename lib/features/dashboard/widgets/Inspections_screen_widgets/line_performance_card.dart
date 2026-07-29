import 'package:flutter/material.dart';
import 'package:quality_inspection_app/features/dashboard/data/dashboard_stats.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'card_container.dart';
import 'line_performance_tile.dart';

class LinePerformanceCard extends StatelessWidget {
  final List<LinePerformance> displayedPerformances;
  final bool hasMoreThanFourLines;
  final bool showAllRankings;
  final VoidCallback onToggleShowAll;

  const LinePerformanceCard({
    super.key,
    required this.displayedPerformances,
    required this.hasMoreThanFourLines,
    required this.showAllRankings,
    required this.onToggleShowAll,
  });

  @override
  Widget build(BuildContext context) {
    return CardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Line Performance', style: AppTextStyles.headlineMd),
          const SizedBox(height: AppDimens.gutterCard),
          ...displayedPerformances.asMap().entries.map((entry) {
            return LinePerformanceTile(
              rank: entry.key + 1,
              lineName: entry.value.lineName,
              subCategory: entry.value.subCategory,
              inspectionCount: entry.value.totalInspected,
            );
          }),
          if (hasMoreThanFourLines) ...[
            const SizedBox(height: AppDimens.gutterCard),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.actionBlue),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                  ),
                ),
                onPressed: onToggleShowAll,
                child: Text(
                  showAllRankings
                      ? 'Hide Extra Rankings'
                      : 'View Full Rankings',
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.actionBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
