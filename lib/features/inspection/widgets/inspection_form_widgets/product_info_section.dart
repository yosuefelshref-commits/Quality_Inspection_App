import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../providers/inspection_form_provider.dart';
import 'section_card.dart';

class ProductInfoSection extends StatelessWidget {
  final InspectionFormProvider form;

  const ProductInfoSection({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                ),
                child: Text(
                  'PRODUCT CODE',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.stackGap),
              Text(
                form.productCode.isNotEmpty ? form.productCode : 'P-7724-B',
                style: AppTextStyles.dataMono.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.stackGap),
          Row(
            children: [
              const Icon(
                Icons.precision_manufacturing_outlined,
                size: 18,
                color: AppColors.outline,
              ),
              const SizedBox(width: 6),
              Text(
                form.line != null ? form.line!.name : 'Line 4',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppDimens.paddingElement),
            child: Divider(height: 1, color: AppColors.cardBorder),
          ),
          Text(
            'INSPECTION TIMESTAMP',
            style: AppTextStyles.labelMd.copyWith(color: AppColors.outline),
          ),
          const SizedBox(height: 2),
          Text(
            'Jul 21 • 2026, 05:01:22',
            style: AppTextStyles.bodyMd.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
