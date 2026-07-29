import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/inspection_form_provider.dart';
import '../widgets/inspection_form_widgets/defect_entry_section.dart';
import '../widgets/inspection_form_widgets/evidence_photos_section.dart';
import '../widgets/inspection_form_widgets/inspection_form_app_bar.dart';
import '../widgets/inspection_form_widgets/inspection_form_bottom_bar.dart';
import '../widgets/inspection_form_widgets/inspector_observations_section.dart';
import '../widgets/inspection_form_widgets/product_info_section.dart';

class InspectionFormScreen extends StatelessWidget {
  const InspectionFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final form = context.watch<InspectionFormProvider>();

    if (form.saveError != null) {
      final error = form.saveError!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error,
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.onError),
            ),
            backgroundColor: AppColors.error,
          ),
        );
        context.read<InspectionFormProvider>().clearSaveError();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const InspectionFormAppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimens.marginPage),
          children: [
            ProductInfoSection(form: form),
            const SizedBox(height: AppDimens.paddingElement),
            DefectEntrySection(form: form),
            const SizedBox(height: AppDimens.paddingElement),
            EvidencePhotosSection(form: form),
            const SizedBox(height: AppDimens.paddingElement),
            InspectorObservationsSection(form: form),
          ],
        ),
      ),
      bottomNavigationBar: InspectionFormBottomBar(form: form),
    );
  }
}
