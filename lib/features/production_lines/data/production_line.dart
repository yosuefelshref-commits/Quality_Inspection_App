class ProductionLine {
  final String id;
  final String name;
  final bool isActive;

  const ProductionLine({
    required this.id,
    required this.name,
    this.isActive = true,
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
