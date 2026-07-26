import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../auth/providers/auth_provider.dart';
import '../../production_lines/data/production_line.dart';
import '../../production_lines/providers/production_line_provider.dart';
import '../../production_lines/screens/add_line_screen.dart';
import '../../production_lines/widgets/line_card.dart';
import '../providers/inspection_form_provider.dart';
import '../widgets/barcode_scanner_view.dart';
import 'inspection_form_screen.dart';

/// The app's home screen post-login. Combines what used to be two separate
/// screens (SelectLineScreen + the Day 2 ScanScreen) into one: active line
/// (tap to change via a bottom sheet), camera scan, manual entry fallback,
/// and a live "detected product" preview — all feeding into a single
/// InspectionFormProvider that's created here and carried forward.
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
  final MobileScannerController _cameraController = MobileScannerController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyDefaultLine());
  }

  /// If no line has been picked yet this session, default to whichever was
  /// last selected (ProductionLineProvider persists that across screens),
  /// or the first active line if there's no prior selection at all.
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

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture, InspectionFormProvider form) {
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final code = barcodes.first.rawValue;
    if (code == null || code.isEmpty) return;
    form.setScannedCode(code);
  }

  void _proceed(BuildContext context, InspectionFormProvider form) {
    _cameraController.stop();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: form,
          child: const InspectionFormScreen(),
        ),
      ),
    ).then((_) {
      if (mounted) _cameraController.start();
    });
  }

  void _openLinePicker(BuildContext context, InspectionFormProvider form) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimens.radiusLg),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.marginPage),
            child: Consumer<ProductionLineProvider>(
              builder: (context, linesProvider, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SELECT PRODUCTION LINE',
                      style: AppTextStyles.labelMd,
                    ),
                    const SizedBox(height: AppDimens.paddingElement),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 360),
                      child: linesProvider.lines.isEmpty
                          ? Text(
                              'No active lines yet.',
                              style: AppTextStyles.bodyMd,
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: linesProvider.lines.length,
                              itemBuilder: (context, index) {
                                final line = linesProvider.lines[index];
                                return LineCard(
                                  line: line,
                                  onTap: () {
                                    form.setLine(line);
                                    linesProvider.selectLine(line);
                                    Navigator.pop(sheetContext);
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _openAccountMenu(BuildContext context) {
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
                  if (isManager)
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
                  if (isManager)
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

  @override
  Widget build(BuildContext context) {
    final form = context.watch<InspectionFormProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _Header(onSettingsTap: () => _openAccountMenu(context)),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppDimens.marginPage),
                    child: _ActiveLineCard(
                      line: form.line,
                      onTap: () => _openLinePicker(context, form),
                    ),
                  ),
                  SizedBox(
                    height: 320,
                    child: BarcodeScannerView(
                      controller: _cameraController,
                      onDetect: (capture) => _onDetect(capture, form),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppDimens.marginPage),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _OrDivider(),
                        const SizedBox(height: AppDimens.paddingElement),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _ManualField(
                                label: 'PRODUCT CODE',
                                hint: 'e.g. P-0000-X',
                                controller: form.productCodeController,
                              ),
                            ),
                            const SizedBox(width: AppDimens.gutterCard),
                            Expanded(
                              child: _ManualField(
                                label: 'PRODUCT NAME',
                                hint: 'e.g. Turbine A1',
                                controller: form.productNameController,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimens.paddingElement),
                        _ManualField(
                          label: 'BATCH REFERENCE',
                          hint: 'e.g. BAT-Q3-2023-A4',
                          controller: form.batchReferenceController,
                        ),
                        const SizedBox(height: AppDimens.paddingElement),
                        const Divider(color: AppColors.cardBorder, height: 1),
                        const SizedBox(height: AppDimens.paddingElement),
                        if (form.hasProductCode) ...[
                          _DetectedProductPreview(form: form),
                          const SizedBox(height: AppDimens.paddingElement),
                        ],
                        SizedBox(
                          height: AppDimens.buttonHeight,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                            ),
                            onPressed:
                                (form.line != null && form.hasProductCode)
                                ? () => _proceed(context, form)
                                : null,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Proceed to Inspection'),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onSettingsTap;
  const _Header({required this.onSettingsTap});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isManager = auth.isManager;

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
          if (isManager)
            IconButton(
              icon: const Icon(
                Icons.analytics_outlined,
                color: AppColors.actionBlue,
              ),
              tooltip: 'Analytics Dashboard',
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.dashboard),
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

class _ActiveLineCard extends StatelessWidget {
  final ProductionLine? line;
  final VoidCallback onTap;
  const _ActiveLineCard({required this.line, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppDimens.paddingElement),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ACTIVE PRODUCTION LINE', style: AppTextStyles.labelMd),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.pass,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        line == null
                            ? 'Select a line'
                            : '${line!.name} - ACTIVE',
                        style: AppTextStyles.headlineMd,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              color: AppColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.cardBorder)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('OR ENTER MANUALLY', style: AppTextStyles.labelMd),
        ),
        const Expanded(child: Divider(color: AppColors.cardBorder)),
      ],
    );
  }
}

class _ManualField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  const _ManualField({
    required this.label,
    required this.hint,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMd),
        const SizedBox(height: AppDimens.stackGap),
        TextField(
          controller: controller,
          style: AppTextStyles.bodyLg,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: AppColors.surfaceContainerLow,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimens.radiusDefault),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}

class _DetectedProductPreview extends StatelessWidget {
  final InspectionFormProvider form;
  const _DetectedProductPreview({required this.form});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('DETECTED PRODUCT ID', style: AppTextStyles.labelMd),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppDimens.radiusFull),
              ),
              // No real validation yet (see chat) — this always shows once
              // there's a product code. Swap for a real check against a
              // product catalog later if that becomes a requirement.
              child: Text(
                'VALID CODE',
                style: AppTextStyles.labelMd.copyWith(
                  color: AppColors.actionBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(form.productCode, style: AppTextStyles.headlineLg),
        if (form.batchReference.isNotEmpty) ...[
          const SizedBox(height: AppDimens.paddingElement),
          Container(
            padding: const EdgeInsets.all(AppDimens.paddingElement),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.actionBlue,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Batch Reference', style: AppTextStyles.bodyMd),
                    Text(
                      form.batchReference,
                      style: AppTextStyles.dataMono.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
