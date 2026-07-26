import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/firestore_paths.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/services/image_upload_service.dart';
import '../../production_lines/data/production_line.dart';
import '../data/defect.dart';
import '../data/inspection.dart';
import '../data/inspection_repository.dart';

/// Owns the state of a single in-progress inspection, from the scan/select
/// screen through submit. Created once (when ScanScreen is entered) and
/// carried forward to InspectionFormScreen via ChangeNotifierProvider.value
/// — same instance, never recreated mid-flow.
///
/// Unlike the Day 2 version, [line] is no longer required at construction —
/// line selection now happens on the same screen as scanning, so it starts
/// null and is set via [setLine] once the inspector picks one (or a default
/// is applied). productCode/productName/batchReference are backed by
/// TextEditingControllers rather than plain fields, so the same value can
/// come from either a camera scan (setScannedCode) or manual typing,
/// without two separate sources of truth.
class InspectionFormProvider extends ChangeNotifier {
  final InspectionRepository _repository = InspectionRepository();
  final ImageUploadService _uploadService = ImageUploadService.instance;
  final ImagePicker _picker = ImagePicker();

  final TextEditingController productCodeController = TextEditingController();
  final TextEditingController productNameController = TextEditingController();
  final TextEditingController batchReferenceController =
      TextEditingController();
  final TextEditingController notesController = TextEditingController();

  /// Generated once, up front, so photos can be uploaded to a stable
  /// Storage folder before the inspection document exists at all.
  final String draftId = FirebaseService.instance.generateId(
    FirestorePaths.inspections,
  );

  ProductionLine? _line;
  final List<Defect> _defects = [];
  final List<String> _photoUrls = [];
  final List<String> _uploadingPaths = [];
  bool _isSaving = false;
  String? _saveError;

  InspectionFormProvider() {
    // Any of the three manual fields changing (including a programmatic
    // update from setScannedCode) should re-evaluate hasProductCode and
    // rebuild the "Detected" preview — just forward to notifyListeners.
    productCodeController.addListener(notifyListeners);
    productNameController.addListener(notifyListeners);
    batchReferenceController.addListener(notifyListeners);
  }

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

  // --- Line + scan ---

  void setLine(ProductionLine line) {
    _line = line;
    notifyListeners();
  }

  void setScannedCode(String code) {
    productCodeController.text = code; // listener above handles notifyListeners
  }

  // --- Defects ---

  void toggleDefectType(String type) {
    final existingIndex = _defects.indexWhere((d) => d.type == type);
    if (existingIndex >= 0) {
      _defects.removeAt(existingIndex);
    } else {
      _defects.add(Defect(type: type, severity: DefectSeverity.major));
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
    _uploadService.deletePhoto(url); // fire-and-forget cleanup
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
            DateTime.now(), // unused on write — server sets the real value
      );
      await _repository.submitInspection(draftId, inspection);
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
    productCodeController.dispose();
    productNameController.dispose();
    batchReferenceController.dispose();
    notesController.dispose();
    super.dispose();
  }
}
