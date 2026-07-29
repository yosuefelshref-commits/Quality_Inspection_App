import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/firestore_paths.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/services/image_upload_service.dart';
import '../../production_lines/data/production_line.dart';
import '../../production_lines/providers/production_line_provider.dart';
import '../data/defect.dart';
import '../data/inspection.dart';
import '../data/inspection_repository.dart';

class InspectionFormProvider extends ChangeNotifier {
  final InspectionRepository _repository = InspectionRepository();
  final ImageUploadService _uploadService = ImageUploadService.instance;
  final ImagePicker _picker = ImagePicker();

  final TextEditingController productCodeController = TextEditingController();
  final TextEditingController productNameController = TextEditingController();
  final TextEditingController batchReferenceController =
      TextEditingController();
  final TextEditingController notesController = TextEditingController();

  /// Pre-generated ID for stable Firebase Storage path referencing
  final String draftId = FirebaseService.instance.generateId(
    FirestorePaths.inspections,
  );

  ProductionLine? _line;
  final List<Defect> _defects = [];
  final List<String> _photoUrls = [];
  final List<String> _uploadingPaths = [];
  bool _isSaving = false;
  bool _hasSubmittedSuccessfully = false;
  String? _saveError;

  InspectionFormProvider() {
    productCodeController.addListener(notifyListeners);
    productNameController.addListener(notifyListeners);
    batchReferenceController.addListener(notifyListeners);
  }

  // --- Getters ---

  ProductionLine? get line => _line;
  String get productCode => productCodeController.text.trim();
  String get productName => productNameController.text.trim();
  String get batchReference => batchReferenceController.text.trim();
  bool get hasProductCode => productCode.isNotEmpty;
  List<Defect> get defects => List.unmodifiable(_defects);
  bool get hasDefects => _defects.isNotEmpty;
  List<String> get photoUrls => List.unmodifiable(_photoUrls);
  List<String> get uploadingPaths => List.unmodifiable(_uploadingPaths);
  bool get isSaving => _isSaving;
  String? get saveError => _saveError;

  // --- Line & Scan Handlers ---

  void setLine(ProductionLine line) {
    _line = line;
    notifyListeners();
  }

  void setScannedCode(String code) {
    productCodeController.text = code;
  }

  /// Evaluates and assigns default line fallback if none is currently selected
  void initDefaultLine(ProductionLineProvider linesProvider) {
    if (_line != null) return;

    final fallback =
        linesProvider.selectedLine ??
        (linesProvider.lines.isNotEmpty ? linesProvider.lines.first : null);

    if (fallback != null) {
      setLine(fallback);
      linesProvider.selectLine(fallback);
    }
  }

  /// Validates and applies scanned barcode/QR input
  void handleScannedCode(String? code) {
    if (code != null && code.isNotEmpty) {
      setScannedCode(code);
    }
  }

  // --- Defects & Severities ---

  /// Toggles defect presence. Defaults to major severity when newly added.
  void toggleDefectType(String type) {
    final existingIndex = _defects.indexWhere((d) => d.type == type);
    if (existingIndex >= 0) {
      _defects.removeAt(existingIndex);
    } else {
      _defects.add(Defect(type: type, severity: DefectSeverity.major));
    }
    notifyListeners();
  }

  /// Updates severity for a defect type. If the type isn't selected yet,
  /// it will add it automatically with the selected severity.
  void setDefectSeverity(String type, DefectSeverity severity) {
    final index = _defects.indexWhere((d) => d.type == type);
    if (index >= 0) {
      _defects[index] = Defect(type: type, severity: severity);
    } else {
      _defects.add(Defect(type: type, severity: severity));
    }
    notifyListeners();
  }

  // --- Photos ---

  Future<void> addPhoto() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    if (picked == null) return;

    _uploadingPaths.add(picked.path);
    notifyListeners();

    try {
      final url = await _uploadService.uploadInspectionPhoto(
        file: File(picked.path),
        inspectionId: draftId,
      );
      _uploadingPaths.remove(picked.path);
      _photoUrls.add(url);
      notifyListeners();
    } catch (e) {
      _uploadingPaths.remove(picked.path);
      _saveError = 'Photo upload failed: $e';
      notifyListeners();
    }
  }

  void removePhoto(String url) {
    _photoUrls.remove(url);
    notifyListeners();
    _uploadService.deletePhoto(url);
  }

  // --- Submit ---

  void clearSaveError() {
    _saveError = null;
  }

  Future<bool> submit() async {
    if (_line == null) {
      _saveError = 'Select a production line.';
      notifyListeners();
      return false;
    }
    if (!hasProductCode) {
      _saveError = 'Scan or enter a product code.';
      notifyListeners();
      return false;
    }
    if (_uploadingPaths.isNotEmpty) {
      _saveError = 'Wait for photos to finish uploading.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    notifyListeners();

    try {
      // Get logged in user from Firebase Auth
      final currentUser = FirebaseAuth.instance.currentUser;

      final inspection = Inspection(
        productCode: productCode,
        productName: productName,
        batchReference: batchReference,
        lineId: _line!.id,
        lineName: _line!.name,
        defects: _defects,
        photoUrls: _photoUrls,
        notes: notesController.text.trim(),
        createdAt:
            DateTime.now(), // Overwritten by FieldValue.serverTimestamp() in Repository
        inspectorId: currentUser?.uid ?? '',
        inspectorEmail: currentUser?.email ?? '',
      );

      await _repository.submitInspection(draftId, inspection);
      _hasSubmittedSuccessfully = true;
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isSaving = false;
      _saveError = e.toString();
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    // Clean up orphaned photos if the user navigates back without submitting
    if (!_hasSubmittedSuccessfully && _photoUrls.isNotEmpty) {
      for (final url in _photoUrls) {
        _uploadService.deletePhoto(url);
      }
    }

    productCodeController.dispose();
    productNameController.dispose();
    batchReferenceController.dispose();
    notesController.dispose();
    super.dispose();
  }
}
