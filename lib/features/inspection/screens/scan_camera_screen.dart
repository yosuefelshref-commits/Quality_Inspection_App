import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_text_styles.dart';
import '../widgets/scan_camera_widgets/barcode_scanner_view.dart';

class ScanCameraScreen extends StatefulWidget {
  const ScanCameraScreen({super.key});

  @override
  State<ScanCameraScreen> createState() => _ScanCameraScreenState();
}

class _ScanCameraScreenState extends State<ScanCameraScreen> {
  final MobileScannerController _controller = MobileScannerController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final code = barcodes.first.rawValue;
    if (code != null && code.isNotEmpty) {
      Navigator.pop(context, code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Scan Product Barcode', style: AppTextStyles.headlineMd),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          BarcodeScannerView(controller: _controller, onDetect: _onDetect),
          Positioned(
            bottom: 32,
            left: 24,
            right: 24,
            child: Text(
              'Align barcode within the frame',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLg.copyWith(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}
