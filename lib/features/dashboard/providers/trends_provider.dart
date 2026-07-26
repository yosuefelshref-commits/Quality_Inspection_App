// import 'package:flutter/foundation.dart';
// import '../data/dashboard_repository.dart';

// class TrendsProvider extends ChangeNotifier {
//   final DashboardRepository _repository = DashboardRepository();

//   Map<DateTime, int> _trend = {};
//   bool _isLoading = true;
//   String? _error;
//   int _selectedDays = 7; // Default to 7 days to match UI design

//   Map<DateTime, int> get trend => _trend;
//   bool get isLoading => _isLoading;
//   String? get error => _error;
//   int get selectedDays => _selectedDays;

//   TrendsProvider() {
//     _load();
//   }

//   void setDays(int days) {
//     if (_selectedDays == days) return;
//     _selectedDays = days;
//     _load();
//   }

//   Future<void> _load() async {
//     _isLoading = true;
//     notifyListeners();
//     try {
//       _trend = await _repository.getDefectTrend(days: _selectedDays);
//       _isLoading = false;
//       _error = null;
//     } catch (e) {
//       _isLoading = false;
//       _error = e.toString();
//     }
//     notifyListeners();
//   }

//   Future<void> refresh() => _load();
// }
