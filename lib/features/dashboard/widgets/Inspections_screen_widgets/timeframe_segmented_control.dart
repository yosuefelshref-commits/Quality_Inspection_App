import 'package:flutter/material.dart';
import 'package:quality_inspection_app/features/dashboard/data/dashboard_repository.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimens.dart';
import '../../../../../core/theme/app_text_styles.dart';

class TimeframeSegmentedControl extends StatelessWidget {
  final TimeframeFilter selected;
  final ValueChanged<TimeframeFilter> onSelected;

  const TimeframeSegmentedControl({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _buildButton('Today', TimeframeFilter.today),
          _buildButton('7 Days', TimeframeFilter.sevenDays),
          _buildButton('30 Days', TimeframeFilter.thirtyDays),
        ],
      ),
    );
  }

  Widget _buildButton(String label, TimeframeFilter filter) {
    final isSelected = selected == filter;
    return Expanded(
      child: GestureDetector(
        onTap: () => onSelected(filter),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: AppDimens.stackGap),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.actionBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(
              color: isSelected ? AppColors.onPrimary : AppColors.onSurface,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
