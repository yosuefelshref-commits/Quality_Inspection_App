import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../providers/inspection_form_provider.dart';

class ManualEntrySection extends StatelessWidget {
  final InspectionFormProvider form;

  const ManualEntrySection({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.cardBorder)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('MANUAL ENTRY', style: AppTextStyles.labelMd),
            ),
            const Expanded(child: Divider(color: AppColors.cardBorder)),
          ],
        ),
        const SizedBox(height: AppDimens.paddingElement),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _ManualField(
                label: 'PRODUCT CODE',
                hint: 'e.g. P-0000-X',
                controller: form.productCodeController,
              ),
            ),
            const SizedBox(width: AppDimens.gutterCard),
            Expanded(
              child: _ManualField(
                label: 'PRODUCT NAME',
                hint: 'e.g. Turbine A1',
                controller: form.productNameController,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.paddingElement),
        _ManualField(
          label: 'BATCH REFERENCE',
          hint: 'e.g. BAT-Q3-2023-A4',
          controller: form.batchReferenceController,
        ),
      ],
    );
  }
}

class _ManualField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;

  const _ManualField({
    required this.label,
    required this.hint,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMd),
        const SizedBox(height: AppDimens.stackGap),
        TextField(
          controller: controller,
          style: AppTextStyles.bodyLg,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: AppColors.surfaceContainerLow,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimens.radiusDefault),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
