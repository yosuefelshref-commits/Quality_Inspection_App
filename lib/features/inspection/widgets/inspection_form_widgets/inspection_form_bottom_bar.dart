import 'package:flutter/material.dart';
import 'package:quality_inspection_app/features/inspection/providers/inspection_form_provider.dart';
import 'package:quality_inspection_app/features/inspection/screens/submission_success_screen.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';

class InspectionFormBottomBar extends StatelessWidget {
  final InspectionFormProvider form;

  const InspectionFormBottomBar({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(AppDimens.marginPage),
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          border: Border(top: BorderSide(color: AppColors.cardBorder)),
        ),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: AppDimens.buttonHeight,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.tertiary,
                    foregroundColor: AppColors.onTertiary,
                  ),
                  onPressed: form.isSaving
                      ? null
                      : () async {
                          final success = await form.submit();
                          if (success && context.mounted) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SubmissionSuccessScreen(),
                              ),
                            );
                          }
                        },
                  icon: form.isSaving
                      ? const SizedBox.shrink()
                      : const Icon(Icons.send_outlined, size: 18),
                  label: form.isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: AppColors.onTertiary,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'SUBMIT INSPECTION',
                          style: AppTextStyles.bodyLg.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.onTertiary,
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(width: AppDimens.stackGap),
            SizedBox(
              height: AppDimens.buttonHeight,
              width: AppDimens.buttonHeight,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  side: const BorderSide(color: AppColors.outlineVariant),
                ),
                onPressed: () {},
                child: const Icon(
                  Icons.save_outlined,
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
