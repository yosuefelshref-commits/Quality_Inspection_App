import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/reject_rate_leaderboard.dart';
import '../widgets/stat_card.dart';
import 'trends_screen.dart';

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
    final provider = context.watch<DashboardProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manager Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.show_chart),
            tooltip: 'Trends',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TrendsScreen()),
            ),
          ),
        ],
      ),
      body: _Body(provider: provider),
    );
  }
}

class _Body extends StatelessWidget {
  final DashboardProvider provider;
  const _Body({required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.paddingElement),
          child: Text(
            'Something went wrong: ${provider.error}',
            style: AppTextStyles.bodyMd,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.actionBlue));
    }

    final stats = provider.stats;

    return ListView(
      padding: const EdgeInsets.all(AppDimens.marginPage),
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'DEFECTS TODAY',
                value: '${stats.defectsToday}',
                icon: Icons.report_problem_outlined,
                accentColor: AppColors.defect,
              ),
            ),
            const SizedBox(width: AppDimens.gutterCard),
            Expanded(
              child: StatCard(
                label: 'TOP DEFECT',
                value: stats.mostCommonDefectType ?? '—',
                icon: Icons.warning_amber_outlined,
                accentColor: AppColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.paddingElement),
        Text('REJECT RATE BY LINE', style: AppTextStyles.labelMd),
        const SizedBox(height: AppDimens.stackGap),
        RejectRateLeaderboard(rates: stats.lineRejectRates),
      ],
    );
  }
}
