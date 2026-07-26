import '../../../core/constants/firestore_paths.dart';
import '../../../core/services/firebase_service.dart';
import 'production_line.dart';

class ProductionLineRepository {
  final FirebaseService _service = FirebaseService.instance;

  Stream<List<ProductionLine>> getActiveLinesStream() {
    return _service.streamCollection<ProductionLine>(
      path: FirestorePaths.productionLines,
      fromMap: ProductionLine.fromMap,
      queryBuilder: (ref) =>
          ref.where('isActive', isEqualTo: true).orderBy('name'),
    );
  }

  /// Manager-only in the UI (gated in ScanScreen's account menu and
  /// AddLineScreen) — not enforced here or in Firestore rules yet. See
  /// SETUP.md's rules section.
  Future<void> addLine(String name) {
    return _service.addDocument(FirestorePaths.productionLines, {
      'name': name,
      'isActive': true,
    });
  }
}
