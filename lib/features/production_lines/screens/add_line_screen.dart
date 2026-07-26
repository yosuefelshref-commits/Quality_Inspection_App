import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/add_line_form_provider.dart';

class AddLineScreen extends StatelessWidget {
  const AddLineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AddLineFormProvider(),
      child: const _AddLineBody(),
    );
  }
}

class _AddLineBody extends StatelessWidget {
  const _AddLineBody();

  @override
  Widget build(BuildContext context) {
    final form = context.watch<AddLineFormProvider>();

    if (form.error != null) {
      final error = form.error!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
        context.read<AddLineFormProvider>().clearError();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Add Production Line')),
      body: Padding(
        padding: const EdgeInsets.all(AppDimens.marginPage),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('LINE NAME', style: AppTextStyles.labelMd),
            const SizedBox(height: AppDimens.stackGap),
            TextField(
              controller: form.nameController,
              style: AppTextStyles.bodyLg,
              decoration: const InputDecoration(
                hintText: 'e.g. Assembly Line 3',
              ),
            ),
            const SizedBox(height: AppDimens.paddingElement * 1.5),
            SizedBox(
              height: AppDimens.buttonHeight,
              child: ElevatedButton(
                onPressed: form.isSaving
                    ? null
                    : () async {
                        final success = await form.submit();
                        if (success && context.mounted) {
                          Navigator.pop(context);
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
                    : const Text('Add Line'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
