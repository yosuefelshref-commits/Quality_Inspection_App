import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/production_line.dart';
import '../data/production_line_repository.dart';

class ProductionLineProvider extends ChangeNotifier {
  final ProductionLineRepository _repository = ProductionLineRepository();

  List<ProductionLine> _lines = [];
  bool _isLoading = true;
  String? _error;
  ProductionLine? _selectedLine;

  StreamSubscription<List<ProductionLine>>? _subscription;

  List<ProductionLine> get lines => _lines;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ProductionLine? get selectedLine => _selectedLine;

  ProductionLineProvider() {
    _listenToLines();
  }

  void _listenToLines() {
    _isLoading = true;
    notifyListeners();

    _subscription = _repository.getActiveLinesStream().listen(
      (lines) {
        _lines = lines;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (err) {
        _isLoading = false;
        _error = err.toString();
        notifyListeners();
      },
    );
  }

  void selectLine(ProductionLine line) {
    _selectedLine = line;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
