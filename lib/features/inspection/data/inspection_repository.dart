import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/firestore_paths.dart';
import '../../../core/services/firebase_service.dart';
import 'inspection.dart';

class InspectionRepository {
  final FirebaseService _service = FirebaseService.instance;

  /// Writes to [id] rather than using addDocument's auto-ID, because [id]
  /// was already generated up front and used as the Storage folder name
  /// for this inspection's photos (see InspectionFormProvider.draftId).
  Future<void> submitInspection(String id, Inspection inspection) async {
    final data = inspection.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();
    await _service.setDocument(FirestorePaths.inspections, id, data);
  }
}
