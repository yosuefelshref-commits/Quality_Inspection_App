import 'package:cloud_firestore/cloud_firestore.dart';

/// Generic Firestore access layer. Feature repositories call into this
/// instead of talking to `cloud_firestore` directly — keeps every feature's
/// repository thin and keeps Firestore-specific code in exactly one place.
class FirebaseService {
  FirebaseService._privateConstructor();
  static final FirebaseService instance = FirebaseService._privateConstructor();

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> collection(String path) {
    return firestore.collection(path);
  }

  /// Real-time stream of a collection, mapped to your model type [T].
  /// Pass [queryBuilder] to filter/order/limit (e.g. `where('isActive', isEqualTo: true)`).
  Stream<List<T>> streamCollection<T>({
    required String path,
    required T Function(Map<String, dynamic> data, String id) fromMap,
    Query<Map<String, dynamic>> Function(
      CollectionReference<Map<String, dynamic>> ref,
    )?
    queryBuilder,
  }) {
    final ref = collection(path);
    final query = queryBuilder != null ? queryBuilder(ref) : ref;
    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => fromMap(doc.data(), doc.id)).toList(),
    );
  }

  /// One-time fetch, same shape as [streamCollection].
  Future<List<T>> fetchCollection<T>({
    required String path,
    required T Function(Map<String, dynamic> data, String id) fromMap,
    Query<Map<String, dynamic>> Function(
      CollectionReference<Map<String, dynamic>> ref,
    )?
    queryBuilder,
  }) async {
    final ref = collection(path);
    final query = queryBuilder != null ? queryBuilder(ref) : ref;
    final snapshot = await query.get();
    return snapshot.docs.map((doc) => fromMap(doc.data(), doc.id)).toList();
  }

  Future<T?> getDocument<T>({
    required String path,
    required String id,
    required T Function(Map<String, dynamic> data, String id) fromMap,
  }) async {
    final doc = await collection(path).doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return fromMap(doc.data()!, doc.id);
  }

  /// Generates a Firestore-assigned ID without writing anything — lets you
  /// use the ID (e.g. as a Storage folder name) before the document exists.
  String generateId(String path) => collection(path).doc().id;

  Future<void> setDocument(
    String path,
    String id,
    Map<String, dynamic> data,
  ) async {
    await collection(path).doc(id).set(data);
  }

  Future<String> addDocument(String path, Map<String, dynamic> data) async {
    final docRef = await collection(path).add(data);
    return docRef.id;
  }

  Future<void> updateDocument(
    String path,
    String id,
    Map<String, dynamic> data,
  ) async {
    await collection(path).doc(id).update(data);
  }

  Future<void> deleteDocument(String path, String id) async {
    await collection(path).doc(id).delete();
  }
}
