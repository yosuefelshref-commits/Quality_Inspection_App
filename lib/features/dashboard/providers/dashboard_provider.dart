// lib/features/dashboard/providers/dashboard_provider.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/dashboard_repository.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardRepository _repository = DashboardRepository();

  DashboardStats _stats = DashboardStats.empty;
  TimeframeFilter _selectedTimeframe = .today;
  bool _isLoading = true;
  bool _showAllRankings = false;
  String? _error;

  StreamSubscription<DashboardStats>? _subscription;

  DashboardStats get stats => _stats;
  TimeframeFilter get selectedTimeframe => _selectedTimeframe;
  bool get isLoading => _isLoading;
  bool get showAllRankings => _showAllRankings;
  String? get error => _error;

  List<LinePerformance> get displayedLinePerformances {
    if (_showAllRankings || _stats.linePerformances.length <= 4) {
      return _stats.linePerformances;
    }
    return _stats.linePerformances.take(4).toList();
  }

  DashboardProvider() {
    _listenToStats();
  }

  void setTimeframe(TimeframeFilter timeframe) {
    if (_selectedTimeframe == timeframe) return;
    _selectedTimeframe = timeframe;
    _listenToStats();
  }

  void toggleShowAllRankings() {
    _showAllRankings = !_showAllRankings;
    notifyListeners();
  }

  void exportReport() {
    debugPrint('Exporting Quality Analytics Report...');
  }

  void _listenToStats() {
    _subscription?.cancel();

    _isLoading = true;
    _error = null;
    notifyListeners();

    _subscription = _repository
        .getStatsStream(_selectedTimeframe)
        .listen(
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
