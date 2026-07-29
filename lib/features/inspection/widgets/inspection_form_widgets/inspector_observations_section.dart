import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../providers/inspection_form_provider.dart';
import 'section_card.dart';

class InspectorObservationsSection extends StatelessWidget {
  final InspectionFormProvider form;

  const InspectorObservationsSection({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'INSPECTOR OBSERVATIONS',
            style: AppTextStyles.labelMd.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: AppDimens.paddingElement),
          TextField(
            controller: form.notesController,
            maxLines: 4,
            style: AppTextStyles.bodyLg,
            decoration: const InputDecoration(
              hintText:
                  'Enter detailed observations here... (e.g., Environment temperature, line speed, suspected cause)',
            ),
          ),
        ],
      ),
    );
  }
}
