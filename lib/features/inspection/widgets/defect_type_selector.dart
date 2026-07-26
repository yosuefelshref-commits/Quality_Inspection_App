import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/defect.dart';

class DefectTypeSelector extends StatelessWidget {
  final List<Defect> selectedDefects;
  final ValueChanged<String> onToggle;

  const DefectTypeSelector({
    super.key,
    required this.selectedDefects,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final selectedTypes = selectedDefects.map((d) => d.type).toSet();

    return Wrap(
      spacing: AppDimens.stackGap,
      runSpacing: AppDimens.stackGap,
      children: kDefectTypes.map((type) {
        final isSelected = selectedTypes.contains(type);
        return FilterChip(
          label: Text(
            type,
            style: AppTextStyles.bodyMd.copyWith(
              color: isSelected ? Colors.white : AppColors.onSurface,
            ),
          ),
          selected: isSelected,
          onSelected: (_) => onToggle(type),
          selectedColor: AppColors.defect,
          checkmarkColor: Colors.white,
          backgroundColor: AppColors.surfaceContainerLowest,
          side: BorderSide(
            color: isSelected ? AppColors.defect : AppColors.cardBorder,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusFull),
          ),
        );
      }).toList(),
    );
  }
}
