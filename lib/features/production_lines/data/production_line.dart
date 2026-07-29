class ProductionLine {
  final String id;
  final String name;
  final bool isActive;
  final int? totalInspections;
  final int? passedInspections;
  final int? defectiveInspections;
  final Map<String, int>? defectCounts;
  final String? activeBatchReference;
  final DateTime? lastInspectionAt;
  final DateTime? updatedAt;

  const ProductionLine({
    required this.id,
    required this.name,
    this.isActive = true,
    this.totalInspections,
    this.passedInspections,
    this.defectiveInspections,
    this.defectCounts,
    this.activeBatchReference,
    this.lastInspectionAt,
    this.updatedAt,
  });

  factory ProductionLine.fromMap(Map<String, dynamic> data, String id) {
    return ProductionLine(
      id: id,
      name: data['name'] ?? '',
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'isActive': isActive};
  }
}
