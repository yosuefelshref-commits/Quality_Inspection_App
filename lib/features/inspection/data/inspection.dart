// lib/features/inspection/data/inspection.dart

import 'defect.dart';

class Inspection {
  final String? id;
  final String productCode;
  final String productName;
  final String batchReference;
  final String lineId;
  final String lineName;
  final List<Defect> defects;
  final List<String> photoUrls;
  final String notes;
  final DateTime createdAt;

  // Linked Inspector Fields
  final String inspectorId;
  final String inspectorEmail;

  const Inspection({
    this.id,
    required this.productCode,
    this.productName = '',
    this.batchReference = '',
    required this.lineId,
    required this.lineName,
    this.defects = const [],
    this.photoUrls = const [],
    this.notes = '',
    required this.createdAt,
    this.inspectorId = '',
    this.inspectorEmail = '',
  });

  bool get hasDefects => defects.isNotEmpty;

  factory Inspection.fromMap(Map<String, dynamic> map, String id) {
    final rawCreatedAt = map['createdAt'];
    final createdAt = rawCreatedAt == null
        ? DateTime.now()
        : (rawCreatedAt as dynamic).toDate() as DateTime;

    return Inspection(
      id: id,
      productCode: map['productCode'] ?? '',
      productName: map['productName'] ?? '',
      batchReference: map['batchReference'] ?? '',
      lineId: map['lineId'] ?? '',
      lineName: map['lineName'] ?? '',
      defects: (map['defects'] as List<dynamic>? ?? [])
          .map((d) => Defect.fromMap(Map<String, dynamic>.from(d as Map)))
          .toList(),
      photoUrls: List<String>.from(map['photoUrls'] ?? []),
      notes: map['notes'] ?? '',
      createdAt: createdAt,
      inspectorId: map['inspectorId'] ?? '',
      inspectorEmail: map['inspectorEmail'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productCode': productCode,
      'productName': productName,
      'batchReference': batchReference,
      'lineId': lineId,
      'lineName': lineName,
      'defects': defects.map((d) => d.toMap()).toList(),
      'photoUrls': photoUrls,
      'notes': notes,
      'inspectorId': inspectorId,
      'inspectorEmail': inspectorEmail,
    };
  }
}
