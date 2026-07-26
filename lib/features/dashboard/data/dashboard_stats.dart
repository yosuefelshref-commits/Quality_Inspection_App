class LineRejectRate {
  final String lineId;
  final String lineName;
  final int totalInspections;
  final int defectiveInspections;

  const LineRejectRate({
    required this.lineId,
    required this.lineName,
    required this.totalInspections,
    required this.defectiveInspections,
  });

  double get rejectRate =>
      totalInspections == 0 ? 0 : defectiveInspections / totalInspections;
}

class DashboardStats {
  final int defectsToday;
  final String? mostCommonDefectType;
  final List<LineRejectRate> lineRejectRates;

  const DashboardStats({
    required this.defectsToday,
    required this.mostCommonDefectType,
    required this.lineRejectRates,
  });

  static const empty = DashboardStats(
    defectsToday: 0,
    mostCommonDefectType: null,
    lineRejectRates: [],
  );
}
