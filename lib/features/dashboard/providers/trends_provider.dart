import 'package:flutter/foundation.dart';
import '../data/dashboard_repository.dart';

class TrendsProvider extends ChangeNotifier {
  final DashboardRepository _repository = DashboardRepository();

  Map<DateTime, int> _trend = {};
  bool _isLoading = true;
  String? _error;

  Map<DateTime, int> get trend => _trend;
  bool get isLoading => _isLoading;
  String? get error => _error;

  TrendsProvider() {
    _load();
  }

  Future<void> _load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _trend = await _repository.getDefectTrend(days: 30);
      _isLoading = false;
      _error = null;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
    }
    notifyListeners();
  }

  Future<void> refresh() => _load();
}
