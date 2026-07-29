import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../providers/inspection_form_provider.dart';

class DetectedProductPreview extends StatelessWidget {
  final InspectionFormProvider form;

  const DetectedProductPreview({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('DETECTED PRODUCT ID', style: AppTextStyles.labelMd),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppDimens.radiusFull),
              ),
              child: Text(
                'VALID CODE',
                style: AppTextStyles.labelMd.copyWith(
                  color: AppColors.actionBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(form.productCode, style: AppTextStyles.headlineLg),
        if (form.batchReference.isNotEmpty) ...[
          const SizedBox(height: AppDimens.paddingElement),
          Container(
            padding: const EdgeInsets.all(AppDimens.paddingElement),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.actionBlue,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Batch Reference', style: AppTextStyles.bodyMd),
                    Text(
                      form.batchReference,
                      style: AppTextStyles.dataMono.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
