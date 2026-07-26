// lib/features/dashboard/data/dashboard_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/firestore_paths.dart';
import '../../../core/services/firebase_service.dart';
import '../../inspection/data/inspection.dart';
import 'dashboard_stats.dart';

export 'dashboard_stats.dart'; // 👈 EXPORT stats so provider sees LinePerformance automatically

enum TimeframeFilter { today, sevenDays, thirtyDays }

class DashboardRepository {
  final FirebaseService _service = FirebaseService.instance;

  /// Streams inspection stats based on the selected timeframe filter.
  Stream<DashboardStats> getStatsStream(TimeframeFilter filter) {
    final now = DateTime.now();
    DateTime startDate;

    switch (filter) {
      case TimeframeFilter.today:
        startDate = DateTime(now.year, now.month, now.day);
        break;
      case TimeframeFilter.sevenDays:
        startDate = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(const Duration(days: 6));
        break;
      case TimeframeFilter.thirtyDays:
        startDate = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(const Duration(days: 29));
        break;
    }

    return _service
        .streamCollection<Inspection>(
          path: FirestorePaths.inspections,
          fromMap: Inspection.fromMap,
          queryBuilder: (ref) => ref.where(
            'createdAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
          ),
        )
        .map((inspections) => _deriveStats(inspections, filter));
  }

  /// One-time fetch for the trend chart — used by TrendsProvider.
  Future<Map<DateTime, int>> getDefectTrend({int days = 30}) async {
    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: days - 1));

    final inspections = await _service.fetchCollection<Inspection>(
      path: FirestorePaths.inspections,
      fromMap: Inspection.fromMap,
      queryBuilder: (ref) => ref.where(
        'createdAt',
        isGreaterThanOrEqualTo: Timestamp.fromDate(start),
      ),
    );

    final counts = <DateTime, int>{
      for (int i = 0; i < days; i++)
        DateTime(start.year, start.month, start.day + i): 0,
    };

    for (final inspection in inspections) {
      final day = DateTime(
        inspection.createdAt.year,
        inspection.createdAt.month,
        inspection.createdAt.day,
      );
      if (counts.containsKey(day)) {
        counts[day] = (counts[day] ?? 0) + inspection.defects.length;
      }
    }

    return counts;
  }

  DashboardStats _deriveStats(
    List<Inspection> inspections,
    TimeframeFilter filter,
  ) {
    int totalInspected = inspections.length;
    int totalDefectiveInspections = 0;
    int totalDefectsCount = 0;

    final defectTypeCounts = <String, int>{};
    final lineTotals = <String, int>{};
    final lineDefectives = <String, int>{};
    final lineNames = <String, String>{};

    for (final inspection in inspections) {
      lineTotals[inspection.lineId] = (lineTotals[inspection.lineId] ?? 0) + 1;
      lineNames[inspection.lineId] = inspection.lineName;

      if (inspection.hasDefects) {
        totalDefectiveInspections++;
        lineDefectives[inspection.lineId] =
            (lineDefectives[inspection.lineId] ?? 0) + 1;
      }

      for (final defect in inspection.defects) {
        defectTypeCounts[defect.type] =
            (defectTypeCounts[defect.type] ?? 0) + 1;
        totalDefectsCount++;
      }
    }

    // Yield % calculation
    final yieldPercentage = totalInspected == 0
        ? 100.0
        : ((totalInspected - totalDefectiveInspections) / totalInspected) * 100;

    // Top Defect & occurrence %
    String? topDefect;
    int maxDefectCount = 0;
    defectTypeCounts.forEach((type, count) {
      if (count > maxDefectCount) {
        topDefect = type;
        maxDefectCount = count;
      }
    });

    final topDefectOccurrencePercent = totalDefectiveInspections == 0
        ? 0.0
        : (maxDefectCount / totalDefectiveInspections) * 100;

    // Line Rankings
    final linePerformances = lineTotals.entries.map((entry) {
      return LinePerformance(
        lineId: entry.key,
        lineName: lineNames[entry.key] ?? entry.key,
        totalInspections: entry.value,
        defectiveInspections: lineDefectives[entry.key] ?? 0,
      );
    }).toList()..sort((a, b) => b.rejectionRate.compareTo(a.rejectionRate));

    // Quality Index calculation (0 - 100)
    final qualityIndex = yieldPercentage.round().clamp(0, 100);

    final defectTrends = <String, double>{
      'Mon': 1.2,
      'Tue': 2.5,
      'Wed': 0.8,
      'Thu': 3.1,
      'Fri': 1.9,
      'Sat': 0.4,
      'Sun': 1.0,
    };

    return DashboardStats(
      defectsToday: totalDefectsCount,
      defectsAverageDiffPercent: 12.0,
      totalInspected: totalInspected,
      yieldPercentage: yieldPercentage,
      topDefectName: topDefect ?? 'None',
      topDefectOccurrencePercent: topDefectOccurrencePercent,
      defectTrends: defectTrends,
      linePerformances: linePerformances,
      qualityIndex: qualityIndex,
    );
  }
}
