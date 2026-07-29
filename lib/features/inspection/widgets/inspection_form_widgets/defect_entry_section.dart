import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../providers/inspection_form_provider.dart';
import 'defect_type_selector.dart';
import 'section_card.dart';

class DefectEntrySection extends StatelessWidget {
  final InspectionFormProvider form;

  const DefectEntrySection({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DEFECT ENTRY',
                style: AppTextStyles.labelMd.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.warningContainer,
                  borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                ),
                child: Text(
                  'ACTION REQUIRED',
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.defect,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.paddingElement),
          DefectTypeSelector(
            selectedDefects: form.defects,
            onToggle: form.toggleDefectType,
            onSeveritySelect: form.setDefectSeverity,
          ),
        ],
      ),
    );
  }
}
