import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class DashboardBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const DashboardBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        border: Border(
          top: BorderSide(color: AppColors.onSurface.withValues(alpha: 0.08)),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.surfaceContainerHigh,
        selectedItemColor: AppColors.actionBlue,
        unselectedItemColor: AppColors.onSurfaceVariant,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: const [
          // const BottomNavigationBarItem(
          //   icon: Icon(Icons.factory_outlined),
          //   activeIcon: Icon(Icons.factory),
          //   label: 'Lines',
          // ),
          BottomNavigationBarItem(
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
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}
