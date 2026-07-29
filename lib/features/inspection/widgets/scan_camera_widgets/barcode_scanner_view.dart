import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';

/// Camera preview with a simple viewfinder frame. Deliberately undecorated
/// per DESIGN.md's "calm control" principle — the UI stays out of the way
/// until there's a defect (or here, a successful scan) to react to.
class BarcodeScannerView extends StatelessWidget {
  final MobileScannerController controller;
  final void Function(BarcodeCapture capture) onDetect;

  const BarcodeScannerView({
    super.key,
    required this.controller,
    required this.onDetect,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(controller: controller, onDetect: onDetect),
        Center(
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.actionBlue, width: 2),
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            ),
          ),
        ),
      ],
    );
  }
}
