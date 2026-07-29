import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';

class InspectionFormAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const InspectionFormAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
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
          icon: const Icon(Icons.settings_outlined, color: AppColors.onSurface),
          onPressed: () {},
        ),
      ],
    );
  }
}
