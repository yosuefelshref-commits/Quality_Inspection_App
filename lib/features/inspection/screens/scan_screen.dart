import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../production_lines/providers/production_line_provider.dart';
import '../providers/inspection_form_provider.dart';
import '../widgets/active_line_card.dart';

import '../widgets/account_menu_sheet.dart';
import '../widgets/detected_product_preview.dart';
import '../widgets/line_picker_sheet.dart';
import '../widgets/manual_entry_section.dart';
import '../widgets/scan_header.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyDefaultLine());
  }

  void _applyDefaultLine() {
    if (!mounted) return;
    final form = context.read<InspectionFormProvider>();
    if (form.line != null) return;

    final linesProvider = context.read<ProductionLineProvider>();
    final fallback =
        linesProvider.selectedLine ??
        (linesProvider.lines.isNotEmpty ? linesProvider.lines.first : null);
    if (fallback != null) {
      form.setLine(fallback);
      linesProvider.selectLine(fallback);
    }
  }

  Future<void> _openCameraScanner(InspectionFormProvider form) async {
    final scannedCode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScanCameraScreen()),
    );

    if (scannedCode != null && scannedCode.isNotEmpty) {
      form.setScannedCode(scannedCode);
    }
  }

  void _proceed(BuildContext context, InspectionFormProvider form) {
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
                  child: OutlinedButton.icon(
                    onPressed: () => _openCameraScanner(form),
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Scan Code'),
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.gutterCard),
              Expanded(
                child: SizedBox(
                  height: AppDimens.buttonHeight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    onPressed: (form.line != null && form.hasProductCode)
                        ? () => _proceed(context, form)
                        : null,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Proceed'),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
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
