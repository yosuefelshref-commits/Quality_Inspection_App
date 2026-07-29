import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../production_lines/providers/production_line_provider.dart';
import '../providers/inspection_form_provider.dart';

import '../widgets/inspection_form_widgets/account_menu_sheet.dart';
import '../widgets/scan_screen_widgets/active_line_card.dart';
import '../widgets/scan_screen_widgets/detected_product_preview.dart';
import '../widgets/scan_screen_widgets/line_picker_sheet.dart';
import '../widgets/scan_screen_widgets/manual_entry_section.dart';
import '../widgets/scan_screen_widgets/scan_bottom_bar.dart';
import '../widgets/scan_screen_widgets/scan_header.dart';
import 'inspection_form_screen.dart';
import 'scan_camera_screen.dart';

class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => InspectionFormProvider(),
      child: const _ScanBody(),
    );
  }
}

class _ScanBody extends StatefulWidget {
  const _ScanBody();

  @override
  State<_ScanBody> createState() => _ScanBodyState();
}

class _ScanBodyState extends State<_ScanBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<InspectionFormProvider>().initDefaultLine(
        context.read<ProductionLineProvider>(),
      );
    });
  }

  Future<void> _openCameraScanner(InspectionFormProvider form) async {
    final scannedCode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScanCameraScreen()),
    );
    form.handleScannedCode(scannedCode);
  }

  void _navigateToInspectionForm(InspectionFormProvider form) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: form,
          child: const InspectionFormScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch<InspectionFormProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ScanHeader(onSettingsTap: () => showAccountMenuSheet(context)),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppDimens.marginPage),
                children: [
                  ActiveLineCard(
                    line: form.line,
                    onTap: () => showLinePickerSheet(context, form),
                  ),
                  const SizedBox(height: AppDimens.paddingElement),
                  ManualEntrySection(form: form),
                  if (form.hasProductCode) ...[
                    const SizedBox(height: AppDimens.paddingElement),
                    const Divider(color: AppColors.cardBorder, height: 1),
                    const SizedBox(height: AppDimens.paddingElement),
                    DetectedProductPreview(form: form),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ScanBottomBar(
        form: form,
        onScanPressed: () => _openCameraScanner(form),
        onProceedPressed: () => _navigateToInspectionForm(form),
      ),
    );
  }
}
