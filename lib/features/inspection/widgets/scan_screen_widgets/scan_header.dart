import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';

class ScanHeader extends StatelessWidget {
  final VoidCallback onSettingsTap;

  const ScanHeader({super.key, required this.onSettingsTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceContainerHigh,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.marginPage,
        vertical: AppDimens.stackGap,
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.actionBlue,
            child: Icon(Icons.person, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text('QUALITY CONTROL', style: AppTextStyles.headlineMd),
          ),
          IconButton(
            icon: const Icon(
              Icons.settings_outlined,
              color: AppColors.onSurface,
            ),
            onPressed: onSettingsTap,
          ),
        ],
      ),
    );
  }
}
