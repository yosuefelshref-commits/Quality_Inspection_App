import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/firestore_paths.dart';
import 'inspection.dart';

class InspectionRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Writes the inspection to Firestore under [id], atomically updates the
  /// parent production line's aggregate stats, and triggers a defect alert
  /// if any defects were reported.
  Future<void> submitInspection(String id, Inspection inspection) async {
    final inspectionRef = _db.collection(FirestorePaths.inspections).doc(id);
    final lineDocRef = _db
        .collection(FirestorePaths.productionLines)
        .doc(inspection.lineId);

    final data = inspection.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();

    await _db.runTransaction((transaction) async {
      // All reads must happen before any writes in a Firestore transaction.
      final lineSnap = await transaction.get(lineDocRef);

      transaction.set(inspectionRef, data);

      if (lineSnap.exists) {
        final lineData = lineSnap.data() as Map<String, dynamic>;

        final currentTotal =
            (lineData['totalInspections'] as num?)?.toInt() ?? 0;
        final currentPassed =
            (lineData['passedInspections'] as num?)?.toInt() ?? 0;
        final currentDefective =
            (lineData['defectiveInspections'] as num?)?.toInt() ?? 0;

        final newTotal = currentTotal + 1;
        final newDefective = inspection.hasDefects
            ? currentDefective + 1
            : currentDefective;
        final newPassed = inspection.hasDefects
            ? currentPassed
            : currentPassed + 1;
        final newYieldRate = (newPassed / newTotal) * 100;

        final currentDefects = Map<String, dynamic>.from(
          lineData['defectCounts'] ?? {},
        );
        if (inspection.hasDefects) {
          for (final defect in inspection.defects) {
            currentDefects[defect.type] =
                (currentDefects[defect.type] as int? ?? 0) + 1;
          }
        }

        transaction.update(lineDocRef, {
          'totalInspections': newTotal,
          'passedInspections': newPassed,
          'defectiveInspections': newDefective,
          'yieldRate': double.parse(newYieldRate.toStringAsFixed(1)),
          'defectCounts': currentDefects,
          'activeBatchReference': inspection.batchReference,
          'lastInspectionAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });

    if (inspection.hasDefects && inspection.defects.isNotEmpty) {
      await _createDefectAlert(inspection);
    }
  }

  /// Creates a document in the 'alerts' collection for a defective inspection.
  Future<void> _createDefectAlert(Inspection inspection) async {
    final primaryDefect = inspection.defects.first.type;
    final defectCount = inspection.defects.length;

    await _db.collection(FirestorePaths.alerts).add({
      'title': 'Defect Detected on ${inspection.lineName}',
      'message':
          '$defectCount defect(s) logged ($primaryDefect) for Batch ${inspection.batchReference}.',
      'lineName': inspection.lineName,
      'lineId': inspection.lineId,
      'severity': 'HIGH', // HIGH, CRITICAL, WARNING
      'isAcknowledged': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Real-time stream of inspections filtered by a specific date.
  ///
  /// Uses only range + orderBy on `createdAt`, so no composite index is
  /// required — Firestore's automatic single-field index covers this.
  Stream<List<Inspection>> streamInspectionsByDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _db
        .collection(FirestorePaths.inspections)
        .where(
          'createdAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
        )
        .where('createdAt', isLessThan: Timestamp.fromDate(endOfDay))
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Inspection.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  /// Real-time stream of the most recent inspections, unfiltered by date.
  Stream<List<Inspection>> streamRecentInspections({int limit = 50}) {
    return _db
        .collection(FirestorePaths.inspections)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Inspection.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }
}
