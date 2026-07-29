import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/defect.dart';

class DefectTypeSelector extends StatelessWidget {
  final List<Defect> selectedDefects;
  final ValueChanged<String> onToggle;
  final void Function(String type, DefectSeverity severity) onSeveritySelect;

  const DefectTypeSelector({
    super.key,
    required this.selectedDefects,
    required this.onToggle,
    required this.onSeveritySelect,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        alignment: WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.start,
        spacing: AppDimens.stackGap,
        runSpacing: AppDimens.stackGap,
        children: kDefectTypes.map((type) {
          final selectedDefect = selectedDefects.firstWhereOrNull(
            (d) => d.type == type,
          );
          final isSelected = selectedDefect != null;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: .start,
            children: [
              // 1. DEFECT CHIP
              InkWell(
                onTap: () => onToggle(type),
                borderRadius: BorderRadius.circular(AppDimens.radiusDefault),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.surfaceContainerLow
                        : AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(
                      AppDimens.radiusDefault,
                    ),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.actionBlue
                          : AppColors.cardBorder,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_circle_outlined
                            : Icons.circle_outlined,
                        size: 18,
                        color: isSelected
                            ? AppColors.actionBlue
                            : AppColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppDimens.stackGap),
                      Text(
                        type,
                        style: AppTextStyles.bodyMd.copyWith(
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isSelected
                              ? AppColors.onSurface
                              : AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. SEVERITY PICKER (Revealed when selected)
              if (isSelected) ...[
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SeverityChip(
                      label: 'MINOR',
                      isActive: selectedDefect.severity == DefectSeverity.minor,
                      onTap: () => onSeveritySelect(type, DefectSeverity.minor),
                    ),
                    const SizedBox(width: 4),
                    _SeverityChip(
                      label: 'MAJOR',
                      isActive: selectedDefect.severity == DefectSeverity.major,
                      onTap: () => onSeveritySelect(type, DefectSeverity.major),
                    ),
                    const SizedBox(width: 4),
                    _SeverityChip(
                      label: 'CRITICAL',
                      isActive:
                          selectedDefect.severity == DefectSeverity.critical,
                      onTap: () =>
                          onSeveritySelect(type, DefectSeverity.critical),
                    ),
                  ],
                ),
              ],
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _SeverityChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SeverityChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.actionBlue.withValues(alpha: 0.12)
              : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
          border: Border.all(
            color: isActive ? AppColors.actionBlue : AppColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMd.copyWith(
            fontSize: 9,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
            color: isActive ? AppColors.actionBlue : AppColors.outline,
          ),
        ),
      ),
    );
  }
}
