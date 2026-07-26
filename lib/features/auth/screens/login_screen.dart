import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/app_user.dart';
import '../providers/auth_provider.dart';
import '../providers/login_form_provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginFormProvider(),
      child: const _LoginBody(),
    );
  }
}

class _LoginBody extends StatelessWidget {
  const _LoginBody();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final form = context.watch<LoginFormProvider>();

    if (auth.error != null) {
      final error = auth.error!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
        context.read<AuthProvider>().clearError();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.marginPage),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.precision_manufacturing,
                  color: AppColors.actionBlue,
                  size: 48,
                ),
                const SizedBox(height: AppDimens.stackGap),
                Text(
                  'Quality Inspection',
                  style: AppTextStyles.headlineLg,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Sign in to continue',
                  style: AppTextStyles.bodyMd,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppDimens.paddingElement * 1.5),
                SegmentedButton<UserRole>(
                  segments: const [
                    ButtonSegment<UserRole>(
                      value: UserRole.inspector,
                      label: Text('Employee'),
                      icon: Icon(Icons.badge_outlined),
                    ),
                    ButtonSegment<UserRole>(
                      value: UserRole.manager,
                      label: Text('Manager'),
                      icon: Icon(Icons.admin_panel_settings_outlined),
                    ),
                  ],
                  selected: {form.selectedRole},
                  onSelectionChanged: (Set<UserRole> selection) {
                    form.setSelectedRole(selection.first);
                  },
                ),
                const SizedBox(height: AppDimens.paddingElement * 1.5),
                TextField(
                  controller: form.emailController,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  style: AppTextStyles.bodyLg,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: AppDimens.paddingElement),
                TextField(
                  controller: form.passwordController,
                  obscureText: form.obscurePassword,
                  autofillHints: const [AutofillHints.password],
                  style: AppTextStyles.bodyLg,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    suffixIcon: IconButton(
                      icon: Icon(
                        form.obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: form.toggleObscurePassword,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.paddingElement * 1.5),
                SizedBox(
                  height: AppDimens.buttonHeight,
                  child: ElevatedButton(
                    onPressed: auth.isSigningIn
                        ? null
                        : () => context.read<AuthProvider>().signIn(
                            form.emailController.text.trim(),
                            form.passwordController.text,
                            role: form.selectedRole,
                          ),
                    child: auth.isSigningIn
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Text(
                            form.selectedRole == UserRole.manager
                                ? 'Sign In as Manager'
                                : 'Sign In as Employee',
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
