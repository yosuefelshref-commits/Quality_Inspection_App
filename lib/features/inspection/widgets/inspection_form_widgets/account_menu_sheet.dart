// account_menu_sheet.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../production_lines/screens/add_line_screen.dart';

void showAccountMenuSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppDimens.radiusLg),
      ),
    ),
    builder: (sheetContext) {
      return Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final isManager = auth.isManager;
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.actionBlue,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(
                    auth.currentUser?.email ?? '',
                    style: AppTextStyles.bodyLg,
                  ),
                  subtitle: Text(
                    isManager ? 'Manager' : 'Inspector',
                    style: AppTextStyles.bodyMd,
                  ),
                ),
                const Divider(height: 1, color: AppColors.cardBorder),
                if (isManager) ...[
                  ListTile(
                    leading: const Icon(
                      Icons.dashboard_outlined,
                      color: AppColors.actionBlue,
                    ),
                    title: const Text('Manager Dashboard'),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      Navigator.pushNamed(context, AppRoutes.dashboard);
                    },
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.add_business_outlined,
                      color: AppColors.actionBlue,
                    ),
                    title: const Text('Add Production Line'),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddLineScreen(),
                        ),
                      );
                    },
                  ),
                ],
                ListTile(
                  leading: const Icon(Icons.logout, color: AppColors.defect),
                  title: const Text(
                    'Sign Out',
                    style: TextStyle(color: AppColors.defect),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.read<AuthProvider>().signOut();
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
