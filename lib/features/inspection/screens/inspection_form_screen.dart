import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/inspection_form_provider.dart';
import '../widgets/defect_type_selector.dart';
import '../widgets/photo_capture_grid.dart';
import 'submission_success_screen.dart';

class InspectionFormScreen extends StatelessWidget {
  const InspectionFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final form = context.watch<InspectionFormProvider>();

    // One-shot error surfacing, same pattern as TaskFormBody: schedule the
    // SnackBar, then clear immediately so it isn't re-shown on rebuild.
    if (form.saveError != null) {
      final error = form.saveError!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
        context.read<InspectionFormProvider>().clearSaveError();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Inspection')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimens.marginPage),
          children: [
            const _SectionHeader('PRODUCTION LINE'),
            const SizedBox(height: 4),
            Text(form.line!.name, style: AppTextStyles.headlineMd),
            const SizedBox(height: AppDimens.paddingElement),

            const _SectionHeader('PRODUCT CODE'),
            const SizedBox(height: 4),
            Text(form.productCode, style: AppTextStyles.dataMono),
            if (form.productName.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(form.productName, style: AppTextStyles.bodyMd),
            ],
            if (form.batchReference.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                'Batch: ${form.batchReference}',
                style: AppTextStyles.bodyMd,
              ),
            ],
            const SizedBox(height: AppDimens.paddingElement),

            const _SectionHeader('DEFECTS'),
            const SizedBox(height: AppDimens.stackGap),
            DefectTypeSelector(
              selectedDefects: form.defects,
              onToggle: form.toggleDefectType,
            ),
            const SizedBox(height: AppDimens.paddingElement),

            const _SectionHeader('PHOTOS'),
            const SizedBox(height: AppDimens.stackGap),
            PhotoCaptureGrid(
              photoUrls: form.photoUrls,
              uploadingPaths: form.uploadingPaths,
              onAddPhoto: form.addPhoto,
              onRemovePhoto: form.removePhoto,
            ),
            const SizedBox(height: AppDimens.paddingElement),

            const _SectionHeader('NOTES'),
            const SizedBox(height: AppDimens.stackGap),
            TextField(
              controller: form.notesController,
              maxLines: 3,
              style: AppTextStyles.bodyLg,
              decoration: const InputDecoration(
                hintText: 'Add extra context or details...',
              ),
            ),
            const SizedBox(height: AppDimens.paddingElement * 2),

            SizedBox(
              width: double.infinity,
              height: AppDimens.buttonHeight,
              child: ElevatedButton(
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
                child: form.isSaving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text('Submit Inspection'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTextStyles.labelMd);
}
