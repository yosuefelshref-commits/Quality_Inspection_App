// lib/features/dashboard/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/Inspections_screen_widgets/card_container.dart';
import '../widgets/Inspections_screen_widgets/line_performance_tile.dart';
import '../widgets/Inspections_screen_widgets/metric_card.dart';
import '../widgets/Inspections_screen_widgets/quality_index_banner.dart';
import '../widgets/Inspections_screen_widgets/settings_bottom_sheet.dart';
import '../widgets/Inspections_screen_widgets/timeframe_segmented_control.dart';
import '../widgets/Inspections_screen_widgets/trend_line_graph.dart';
// import 'alerts_tab_screen.dart';
import 'history_tab_screen.dart';
// import 'lines_tab_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DashboardProvider(),
      child: const _DashboardBody(),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody();

  @override
  Widget build(BuildContext context) {
    final isManager = context.watch<AuthProvider>().isManager;

    if (!isManager) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.surfaceContainerHigh,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.onSurface,
            ),
            tooltip: 'Back to Scan',
            onPressed: () => _handleBackToScan(context),
          ),
          title: Text('ACCESS RESTRICTED', style: AppTextStyles.headlineMd),
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(AppDimens.marginPage),
            child: Text('This area is for managers only.'),
          ),
        ),
      );
    }

    final provider = context.watch<DashboardProvider>();
    final tabTitles = [
      'PRODUCTION LINES',
      'QUALITY CONTROL',
      'SYSTEM ALERTS',
      'INSPECTION HISTORY',
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceContainerHigh,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.onSurface,
            size: 20,
          ),
          tooltip: 'Back to Scan',
          onPressed: () => _handleBackToScan(context),
        ),
        title: Text(
          tabTitles[provider.currentTabIndex],
          style: AppTextStyles.headlineLg.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.settings_outlined,
              color: AppColors.onSurface,
            ),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppDimens.radiusXl * 2),
                  ),
                ),
                builder: (context) => const SettingsBottomSheet(),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: provider.currentTabIndex,
        children: [
          // const LinesTabScreen(),
          const _InspectionsAnalyticsView(),
          // const AlertsTabScreen(),
          const HistoryTabScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh,
          border: Border(
            top: BorderSide(color: AppColors.onSurface.withOpacity(0.08)),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: provider.currentTabIndex,
          onTap: provider.setTabIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.surfaceContainerHigh,
          selectedItemColor: AppColors.actionBlue,
          unselectedItemColor: AppColors.onSurfaceVariant,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          items: [
            // const BottomNavigationBarItem(
            //   icon: Icon(Icons.factory_outlined),
            //   activeIcon: Icon(Icons.factory),
            //   label: 'Lines',
            // ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined),
              activeIcon: Icon(Icons.assignment),
              label: 'Inspections',
            ),
            // BottomNavigationBarItem(
            //   icon: Badge(
            //     isLabelVisible: provider.unseenAlertsCount > 0,
            //     label: Text('${provider.unseenAlertsCount}'),
            //     child: const Icon(Icons.warning_amber_outlined),
            //   ),
            //   activeIcon: Badge(
            //     isLabelVisible: provider.unseenAlertsCount > 0,
            //     label: Text('${provider.unseenAlertsCount}'),
            //     child: const Icon(Icons.warning_amber_rounded),
            //   ),
            //   label: 'Alerts',
            // ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.history_outlined),
              activeIcon: Icon(Icons.history),
              label: 'History',
            ),
          ],
        ),
      ),
    );
  }

  void _handleBackToScan(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/scan');
    }
  }
}

class _InspectionsAnalyticsView extends StatelessWidget {
  const _InspectionsAnalyticsView();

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

    final hasMoreThanFourLines = stats.linePerformances.length > 4;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.marginPage),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.actionBlue,
                  borderRadius: BorderRadius.circular(AppDimens.radiusXl),
                ),
                child: Text(
                  'MANAGER VIEW',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.onPrimary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.stackGap),
              Text(
                'Analytics Overview',
                style: AppTextStyles.headlineLg.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.marginPage),
          TimeframeSegmentedControl(
            selected: provider.selectedTimeframe,
            onSelected: provider.setTimeframe,
          ),
          const SizedBox(height: AppDimens.marginPage),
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
          const SizedBox(height: AppDimens.gutterCard),
          TrendLineGraph(defectTrends: stats.defectTrends),
          const SizedBox(height: AppDimens.gutterCard),
          CardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Line Performance', style: AppTextStyles.headlineMd),
                const SizedBox(height: AppDimens.gutterCard),
                ...provider.displayedLinePerformances.asMap().entries.map((
                  entry,
                ) {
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
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusLg,
                          ),
                        ),
                      ),
                      onPressed: provider.toggleShowAllRankings,
                      child: Text(
                        provider.showAllRankings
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
