import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../providers/inspection_form_provider.dart';

class ScanBottomBar extends StatelessWidget {
  final InspectionFormProvider form;
  final VoidCallback onScanPressed;
  final VoidCallback onProceedPressed;

  const ScanBottomBar({
    super.key,
    required this.form,
    required this.onScanPressed,
    required this.onProceedPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool canProceed = form.line != null && form.hasProductCode;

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
                child: OutlinedButton.icon(
                  onPressed: onScanPressed,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Scan Code'),
                ),
              ),
            ),
            const SizedBox(width: AppDimens.gutterCard),
            Expanded(
              child: SizedBox(
                height: AppDimens.buttonHeight,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  onPressed: canProceed ? onProceedPressed : null,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Proceed'),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
