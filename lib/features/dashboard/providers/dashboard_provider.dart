import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/dashboard_repository.dart';
import '../data/dashboard_stats.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardRepository _repository = DashboardRepository();

  DashboardStats _stats = DashboardStats.empty;
  bool _isLoading = true;
  String? _error;

  StreamSubscription<DashboardStats>? _subscription;

  DashboardStats get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  DashboardProvider() {
    _listen();
  }

  void _listen() {
    _isLoading = true;
    notifyListeners();

    _subscription = _repository.getTodayStatsStream().listen(
      (stats) {
        _stats = stats;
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

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
