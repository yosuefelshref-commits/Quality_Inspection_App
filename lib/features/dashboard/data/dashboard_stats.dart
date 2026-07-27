// lib/features/dashboard/data/dashboard_stats.dart

class LinePerformance {
  final String lineId;
  final String lineName;
  final String subCategory;
  final int totalInspections;
  final int defectiveInspections;
  final Map<String, int> defectCounts;

  const LinePerformance({
    required this.lineId,
    required this.lineName,
    this.subCategory = 'GENERAL ASSEMBLY',
    required this.totalInspections,
    required this.defectiveInspections,
    this.defectCounts = const {},
  });

  double get rejectionRate =>
      totalInspections == 0 ? 0 : (defectiveInspections / totalInspections);

  int get totalInspected => totalInspections;

  int get defectsToday => defectiveInspections;
}

class DashboardStats {
  final int defectsToday;
  final double defectsAverageDiffPercent;
  final int totalInspected;
  final double yieldPercentage;
  final String? topDefectName;
  final double topDefectOccurrencePercent;
  final Map<String, double> defectTrends;
  final List<LinePerformance> linePerformances;
  final int qualityIndex;

  const DashboardStats({
    required this.defectsToday,
    required this.defectsAverageDiffPercent,
    required this.totalInspected,
    required this.yieldPercentage,
    required this.topDefectName,
    required this.topDefectOccurrencePercent,
    required this.defectTrends,
    required this.linePerformances,
    required this.qualityIndex,
  });

  static const empty = DashboardStats(
    defectsToday: 0,
    defectsAverageDiffPercent: 0.0,
    totalInspected: 0,
    yieldPercentage: 100.0,
    topDefectName: null,
    topDefectOccurrencePercent: 0.0,
    defectTrends: {
      'Mon': 0,
      'Tue': 0,
      'Wed': 0,
      'Thu': 0,
      'Fri': 0,
      'Sat': 0,
      'Sun': 0,
    },
    linePerformances: [],
    qualityIndex: 100,
  );
}
