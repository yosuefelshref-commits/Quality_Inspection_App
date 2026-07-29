// lib/features/dashboard/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/Inspections_screen_widgets/dashboard_app_bar.dart';
import '../widgets/Inspections_screen_widgets/dashboard_bottom_navigation_bar.dart';
import '../widgets/Inspections_screen_widgets/inspection_analytics_view.dart';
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

  void _handleBackToScan(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/scan');
    }
  }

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
      appBar: DashboardAppBar(
        title: tabTitles[provider.currentTabIndex],
        onBackPressed: () => _handleBackToScan(context),
      ),
      body: IndexedStack(
        index: provider.currentTabIndex,
        children: const [
          // LinesTabScreen(),
          InspectionAnalyticsView(),
          // AlertsTabScreen(),
          HistoryTabScreen(),
        ],
      ),
      bottomNavigationBar: DashboardBottomNavigationBar(
        currentIndex: provider.currentTabIndex,
        onTap: provider.setTabIndex,
      ),
    );
  }
}
