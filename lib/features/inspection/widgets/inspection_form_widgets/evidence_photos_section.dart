import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../providers/inspection_form_provider.dart';
import 'photo_capture_grid.dart';
import 'section_card.dart';

class EvidencePhotosSection extends StatelessWidget {
  final InspectionFormProvider form;

  const EvidencePhotosSection({super.key, required this.form});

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
                'EVIDENCE PHOTOS',
                style: AppTextStyles.labelMd.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              Text(
                '${form.photoUrls.length}/4 Photos',
                style: AppTextStyles.bodyMd.copyWith(color: AppColors.outline),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.paddingElement),
          PhotoCaptureGrid(
            photoUrls: form.photoUrls,
            uploadingPaths: form.uploadingPaths,
            onAddPhoto: form.addPhoto,
            onRemovePhoto: form.removePhoto,
          ),
        ],
      ),
    );
  }
}
