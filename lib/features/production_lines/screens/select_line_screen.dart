import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../auth/providers/auth_provider.dart';
import '../../inspection/providers/inspection_form_provider.dart';
import '../../inspection/screens/scan_screen.dart';
import '../providers/production_line_provider.dart';
import '../widgets/line_card.dart';
import 'add_line_screen.dart';

class SelectLineScreen extends StatelessWidget {
  const SelectLineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final linesProvider = context.watch<ProductionLineProvider>();
    final auth = context.watch<AuthProvider>();
    final isManager = auth.isManager;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Select Production Line'),
        actions: [
          // Stats are manager-only — the icon simply isn't shown to inspectors,
          // rather than being shown-then-blocked.
          if (isManager)
            IconButton(
              icon: const Icon(Icons.dashboard_outlined),
              tooltip: 'Manager Dashboard',
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.dashboard),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () => context.read<AuthProvider>().signOut(),
          ),
        ],
      ),
      floatingActionButton: isManager
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddLineScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add Line'),
              backgroundColor: AppColors.actionBlue,
            )
          : null,
      body: _Body(provider: linesProvider),
    );
  }
}

class _Body extends StatelessWidget {
  final ProductionLineProvider provider;
  const _Body({required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.paddingElement),
          child: Text(
            'Something went wrong: ${provider.error}',
            style: AppTextStyles.bodyMd,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.actionBlue),
      );
    }

    if (provider.lines.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.paddingElement),
          child: Text(
            'No active production lines found.\nAdd one to get started.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppDimens.marginPage),
      itemCount: provider.lines.length,
      itemBuilder: (context, index) {
        final line = provider.lines[index];
        return LineCard(
          line: line,
          onTap: () {
            provider.selectLine(line);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider(
                  create: (_) => InspectionFormProvider(),
                  child: const ScanScreen(),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
