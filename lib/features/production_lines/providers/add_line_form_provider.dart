import 'package:flutter/material.dart';
import '../data/production_line_repository.dart';

class AddLineFormProvider extends ChangeNotifier {
  final ProductionLineRepository _repository = ProductionLineRepository();
  final TextEditingController nameController = TextEditingController();

  bool _isSaving = false;
  String? _error;

  bool get isSaving => _isSaving;
  String? get error => _error;

  void clearError() => _error = null;

  Future<bool> submit() async {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      _error = 'Enter a line name.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    notifyListeners();

    try {
      await _repository.addLine(name);
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isSaving = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }
}
