import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';

class PhotoCaptureGrid extends StatelessWidget {
  final List<String> photoUrls;
  final List<String> uploadingPaths;
  final Future<void> Function() onAddPhoto;
  final void Function(String url) onRemovePhoto;

  const PhotoCaptureGrid({
    super.key,
    required this.photoUrls,
    required this.uploadingPaths,
    required this.onAddPhoto,
    required this.onRemovePhoto,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: AppDimens.stackGap,
        mainAxisSpacing: AppDimens.stackGap,
      ),
      itemCount: photoUrls.length + uploadingPaths.length + 1,
      itemBuilder: (context, index) {
        if (index < photoUrls.length) {
          final url = photoUrls[index];
          return _PhotoTile(
            image: Image.network(url, fit: BoxFit.cover),
            onRemove: () => onRemovePhoto(url),
          );
        }

        final uploadIndex = index - photoUrls.length;
        if (uploadIndex < uploadingPaths.length) {
          return _PhotoTile(
            image: Image.file(
              File(uploadingPaths[uploadIndex]),
              fit: BoxFit.cover,
            ),
            uploading: true,
          );
        }

        return _AddPhotoTile(onTap: onAddPhoto);
      },
    );
  }
}

class _PhotoTile extends StatelessWidget {
  final Widget image;
  final bool uploading;
  final VoidCallback? onRemove;

  const _PhotoTile({
    required this.image,
    this.uploading = false,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimens.radiusDefault),
      child: Stack(
        fit: StackFit.expand,
        children: [
          image,
          if (uploading)
            const ColoredBox(
              color: AppColors.overlayShadow,
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: AppColors.onPrimary,
                    strokeWidth: 2,
                  ),
                ),
              ),
            ),
          if (onRemove != null)
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: onRemove,
                child: const CircleAvatar(
                  radius: 10,
                  backgroundColor: AppColors.primaryContainer,
                  child: Icon(
                    Icons.close,
                    size: 12,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  final Future<void> Function() onTap;
  const _AddPhotoTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusDefault),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppDimens.radiusDefault),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add_a_photo_outlined,
              color: AppColors.actionBlue,
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              'ADD PHOTO',
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 10,
                color: AppColors.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
