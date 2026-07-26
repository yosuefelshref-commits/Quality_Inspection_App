import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/firestore_paths.dart';
import '../../../core/services/firebase_service.dart';
import '../../inspection/data/inspection.dart';
import 'dashboard_stats.dart';

class DashboardRepository {
  final FirebaseService _service = FirebaseService.instance;

  /// Streams today's inspections and derives stats client-side. Fine for
  /// moderate volume; if this collection gets large, replace with a Cloud
  /// Function that pre-aggregates into a `daily_stats` collection instead.
  Stream<DashboardStats> getTodayStatsStream() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    return _service
        .streamCollection<Inspection>(
          path: FirestorePaths.inspections,
          fromMap: Inspection.fromMap,
          queryBuilder: (ref) => ref.where(
            'createdAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart),
          ),
        )
        .map(_deriveStats);
  }

  /// One-time fetch for the trend chart — [days] of daily defect counts.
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

  DashboardStats _deriveStats(List<Inspection> inspections) {
    final defectCounts = <String, int>{};
    final lineTotals = <String, int>{};
    final lineDefective = <String, int>{};
    final lineNames = <String, String>{};
    int totalDefects = 0;

    for (final inspection in inspections) {
      lineTotals[inspection.lineId] = (lineTotals[inspection.lineId] ?? 0) + 1;
      lineNames[inspection.lineId] = inspection.lineName;

      if (inspection.hasDefects) {
        lineDefective[inspection.lineId] =
            (lineDefective[inspection.lineId] ?? 0) + 1;
      }

      for (final defect in inspection.defects) {
        defectCounts[defect.type] = (defectCounts[defect.type] ?? 0) + 1;
        totalDefects++;
      }
    }

    String? mostCommon;
    int mostCommonCount = 0;
    defectCounts.forEach((type, count) {
      if (count > mostCommonCount) {
        mostCommon = type;
        mostCommonCount = count;
      }
    });

    final rates = lineTotals.entries.map((entry) {
      return LineRejectRate(
        lineId: entry.key,
        lineName: lineNames[entry.key] ?? entry.key,
        totalInspections: entry.value,
        defectiveInspections: lineDefective[entry.key] ?? 0,
      );
    }).toList()..sort((a, b) => b.rejectRate.compareTo(a.rejectRate));

    return DashboardStats(
      defectsToday: totalDefects,
      mostCommonDefectType: mostCommon,
      lineRejectRates: rates,
    );
  }
}
