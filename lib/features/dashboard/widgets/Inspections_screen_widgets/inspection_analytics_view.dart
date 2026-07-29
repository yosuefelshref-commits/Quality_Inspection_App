import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../providers/dashboard_provider.dart';
import 'dashboard_header.dart';
import 'dashboard_metrics_section.dart';
import 'line_performance_card.dart';
import 'quality_index_banner.dart';
import 'timeframe_segmented_control.dart';
import 'trend_line_graph.dart';

class InspectionAnalyticsView extends StatelessWidget {
  const InspectionAnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();

    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.actionBlue),
      );
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.marginPage),
          child: Text(
            'Error loading dashboard: ${provider.error}',
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.defect),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final stats = provider.stats;
    final hasMoreThanFourLines = stats.linePerformances.length > 4;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.marginPage),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DashboardHeader(),
          const SizedBox(height: AppDimens.marginPage),
          TimeframeSegmentedControl(
            selected: provider.selectedTimeframe,
            onSelected: provider.setTimeframe,
          ),
          const SizedBox(height: AppDimens.marginPage),
          DashboardMetricsSection(stats: stats),
          const SizedBox(height: AppDimens.gutterCard),
          TrendLineGraph(defectTrends: stats.defectTrends),
          const SizedBox(height: AppDimens.gutterCard),
          LinePerformanceCard(
            displayedPerformances: provider.displayedLinePerformances,
            hasMoreThanFourLines: hasMoreThanFourLines,
            showAllRankings: provider.showAllRankings,
            onToggleShowAll: provider.toggleShowAllRankings,
          ),
          const SizedBox(height: AppDimens.gutterCard),
          QualityIndexBanner(
            qualityIndex: stats.qualityIndex,
            onExport: provider.exportReport,
          ),
        ],
      ),
    );
  }
}
