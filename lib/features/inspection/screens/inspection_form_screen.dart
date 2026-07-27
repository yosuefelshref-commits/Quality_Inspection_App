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
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: AppBar(
          backgroundColor: AppColors.surfaceContainerHighest,
          elevation: 0,
          titleSpacing: AppDimens.marginPage,
          title: Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.surfaceDim,
                child: Icon(Icons.person, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: AppDimens.stackGap),
              Text(
                'QUALITY CONTROL',
                style: AppTextStyles.headlineMd.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(
                Icons.settings_outlined,
                color: AppColors.onSurface,
              ),
              onPressed: () {},
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimens.marginPage),
          children: [
            // 1. PRODUCT INFORMATION CARD
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusSm,
                          ),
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
                        form.productCode.isNotEmpty
                            ? form.productCode
                            : 'P-7724-B',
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
                    padding: EdgeInsets.symmetric(
                      vertical: AppDimens.paddingElement,
                    ),
                    child: Divider(height: 1, color: AppColors.cardBorder),
                  ),
                  Text(
                    'INSPECTION TIMESTAMP',
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.outline,
                    ),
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
            ),
            const SizedBox(height: AppDimens.paddingElement),

            // 2. DEFECT ENTRY CARD
            _SectionCard(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DEFECT ENTRY',
                        style: AppTextStyles.labelMd.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warningContainer,
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusFull,
                          ),
                        ),
                        child: Text(
                          'ACTION REQUIRED',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.defect,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.paddingElement),
                  DefectTypeSelector(
                    selectedDefects: form.defects,
                    onToggle: form.toggleDefectType,
                    onSeveritySelect: form.setDefectSeverity,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.paddingElement),

            // 3. EVIDENCE PHOTOS CARD
            _SectionCard(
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
                        style: AppTextStyles.bodyMd.copyWith(
                          color: AppColors.outline,
                        ),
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
            ),
            const SizedBox(height: AppDimens.paddingElement),

            // 4. INSPECTOR OBSERVATIONS CARD
            _SectionCard(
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
            ),
          ],
        ),
      ),

      // STICKY BOTTOM ACTION BAR
      bottomNavigationBar: SafeArea(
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
                                  builder: (_) =>
                                      const SubmissionSuccessScreen(),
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
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surfaceContainerLowest,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusDefault),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.marginPage),
        child: child,
      ),
    );
  }
}
