// lib/features/dashboard/providers/dashboard_provider.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/dashboard_repository.dart';
import '../services/dashboard_pdf_export_service.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardRepository _repository = DashboardRepository();

  DashboardStats _stats = DashboardStats.empty;
  TimeframeFilter _selectedTimeframe = TimeframeFilter.today;
  bool _isLoading = true;
  bool _showAllRankings = false;
  String? _error;

  int _currentTabIndex = 1; // Default to 'Inspections' tab
  // int _unseenAlertsCount = 3; // Demo counter for unseen alerts badge

  StreamSubscription<DashboardStats>? _subscription;

  DashboardStats get stats => _stats;
  TimeframeFilter get selectedTimeframe => _selectedTimeframe;
  bool get isLoading => _isLoading;
  bool get showAllRankings => _showAllRankings;
  String? get error => _error;
  int get currentTabIndex => _currentTabIndex;
  // int get unseenAlertsCount => _unseenAlertsCount;

  List<LinePerformance> get displayedLinePerformances {
    if (_showAllRankings || _stats.linePerformances.length <= 4) {
      return _stats.linePerformances;
    }
    return _stats.linePerformances.take(4).toList();
  }

  DashboardProvider() {
    _listenToStats();
  }

  void setTabIndex(int index) {
    _currentTabIndex = index;
    if (index == 2) {
      // Clear badge count when Alerts tab is opened
      // _unseenAlertsCount = 0;
    }
    notifyListeners();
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

  Future<void> exportReport() async {
    if (_isLoading) return;

    try {
      debugPrint('Exporting Quality Analytics Report...');
      await DashboardPdfExportService.exportAnalyticsReport(
        stats: _stats,
        timeframe: _selectedTimeframe,
      );
    } catch (e) {
      debugPrint('Error exporting PDF report: $e');
    }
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
