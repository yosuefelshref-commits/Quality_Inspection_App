// // lib/features/inspection/services/inspection_service.dart

// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../data/inspection.dart';

// class InspectionService {
//   final FirebaseFirestore _db = FirebaseFirestore.instance;

//   /// Submits an inspection record, updates production_line totals atomically,
//   /// and triggers real-time alerts if defects are found.
//   Future<void> submitInspection(Inspection inspection) async {
//     final inspectionRef = _db.collection('inspections').doc();

//     // Find the matching production line by name (e.g., "Line 5" or "line 5")
//     final lineQuery = await _db
//         .collection('production_line')
//         .where('name', isEqualTo: inspection.lineName)
//         .limit(1)
//         .get();

//     await _db.runTransaction((transaction) async {
//       // 1. Record the new inspection document
//       transaction.set(inspectionRef, inspection.toMap());

//       // 2. Update line aggregate statistics if the line exists
//       if (lineQuery.docs.isNotEmpty) {
//         final lineDocRef = lineQuery.docs.first.reference;
//         final freshSnap = await transaction.get(
//           lineDocRef,
//         ); // read INSIDE the transaction
//         final lineData = freshSnap.data() as Map<String, dynamic>;

//         final currentTotal =
//             (lineData['totalInspections'] as num?)?.toInt() ?? 0;
//         final currentPassed =
//             (lineData['passedInspections'] as num?)?.toInt() ?? 0;
//         final currentDefective =
//             (lineData['defectiveInspections'] as num?)?.toInt() ?? 0;

//         final newTotal = currentTotal + 1;
//         final newDefective = inspection.hasDefects
//             ? currentDefective + 1
//             : currentDefective;
//         final newPassed = inspection.hasDefects
//             ? currentPassed
//             : currentPassed + 1;
//         final newYieldRate = (newPassed / newTotal) * 100;

//         final Map<String, dynamic> currentDefects = Map<String, dynamic>.from(
//           lineData['defectCounts'] ?? {},
//         );

//         if (inspection.hasDefects) {
//           for (var defect in inspection.defects) {
//             currentDefects[defect.type] =
//                 (currentDefects[defect.type] as int? ?? 0) + 1;
//           }
//         }

//         transaction.update(lineDocRef, {
//           'totalInspections': newTotal,
//           'passedInspections': newPassed,
//           'defectiveInspections': newDefective,
//           'yieldRate': double.parse(newYieldRate.toStringAsFixed(1)),
//           'defectCounts': currentDefects,
//           'activeBatchReference': inspection.batchReference,
//           'lastInspectionAt': FieldValue.serverTimestamp(),
//           'updatedAt': FieldValue.serverTimestamp(),
//         });
//       }
//     });

//     // 3. Automatically trigger a real alert if defects were reported
//     if (inspection.hasDefects && inspection.defects.isNotEmpty) {
//       await _createDefectAlert(inspection);
//     }
//   }

//   /// Helper method to create a real document in the 'alerts' collection
//   Future<void> _createDefectAlert(Inspection inspection) async {
//     final primaryDefect = inspection.defects.first.type;
//     final defectCount = inspection.defects.length;

//     await _db.collection('alerts').add({
//       'title': 'Defect Detected on ${inspection.lineName}',
//       'message':
//           '$defectCount defect(s) logged ($primaryDefect) for Batch ${inspection.batchReference}.',
//       'lineName': inspection.lineName,
//       'severity': 'HIGH', // HIGH, CRITICAL, WARNING
//       'isAcknowledged': false,
//       'createdAt': FieldValue.serverTimestamp(),
//     });
//   }

//   /// Fetch a stream of recent inspections for real-time history lists
//   Stream<List<Inspection>> getRecentInspectionsStream({int limit = 50}) {
//     return _db
//         .collection('inspections')
//         .orderBy('createdAt', descending: true)
//         .limit(limit)
//         .snapshots()
//         .map(
//           (snapshot) => snapshot.docs
//               .map((doc) => Inspection.fromMap(doc.data(), doc.id))
//               .toList(),
//         );
//   }
// }
