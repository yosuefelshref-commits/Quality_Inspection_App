import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';

class DateFilterBar extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onTap;

  const DateFilterBar({
    super.key,
    required this.selectedDate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormatted = DateFormat('yyyy-MM-dd').format(selectedDate);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          border: Border.all(
            color: AppColors.actionBlue.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: AppColors.actionBlue,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Selected Date: $dateFormatted',
                  style: AppTextStyles.headlineMd.copyWith(fontSize: 14),
                ),
              ],
            ),
            const Icon(Icons.arrow_drop_down, color: AppColors.onSurface),
          ],
        ),
      ),
    );
  }
}
