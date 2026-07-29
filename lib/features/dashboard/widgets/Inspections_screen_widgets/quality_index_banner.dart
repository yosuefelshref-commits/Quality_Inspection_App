import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimens.dart';
import '../../../../../core/theme/app_text_styles.dart';

class QualityIndexBanner extends StatelessWidget {
  final int qualityIndex;
  final VoidCallback onExport;

  const QualityIndexBanner({
    super.key,
    required this.qualityIndex,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.marginPage),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppDimens.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Export Quality Analytics Report',
            style: AppTextStyles.headlineMd.copyWith(
              color: AppColors.onPrimary,
            ),
          ),
          // const SizedBox(height: AppDimens.stackGap),
          // Text(
          //   'Overall production quality is within optimal thresholds ($qualityIndex/100). No immediate interventions required on Shift A.',
          //   style: AppTextStyles.bodyMd.copyWith(
          //     color: AppColors.onPrimaryContainer,
          //   ),
          // ),
          const SizedBox(height: AppDimens.marginPage),
          Row(
            children: [
              // Container(
              //   width: 80,
              //   height: 70,
              //   decoration: BoxDecoration(
              //     border: Border.all(color: AppColors.actionBlue, width: 3),
              //     borderRadius: BorderRadius.circular(AppDimens.radiusXl),
              //   ),
              //   alignment: Alignment.center,
              //   child: Text(
              //     '$qualityIndex',
              //     style: AppTextStyles.headlineLg.copyWith(
              //       color: AppColors.onPrimary,
              //       fontSize: 28,
              //     ),
              //   ),
              // ),
              const SizedBox(width: AppDimens.marginPage),
              Expanded(
                child: SizedBox(
                  height: AppDimens.buttonHeight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.actionBlue,
                      foregroundColor: AppColors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                      ),
                    ),
                    onPressed: onExport,
                    child: Text(
                      'Export Report',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
