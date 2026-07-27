// lib/features/inspection/data/defect.dart

enum DefectSeverity { minor, major, critical }

class Defect {
  final String type;
  final DefectSeverity severity;

  const Defect({required this.type, required this.severity});

  factory Defect.fromMap(Map<String, dynamic> map) {
    final severityString = (map['severity'] ?? '').toString().toLowerCase();

    return Defect(
      type: map['type'] ?? '',
      severity: DefectSeverity.values.firstWhere(
        (s) => s.name.toLowerCase() == severityString,
        orElse: () => DefectSeverity.minor,
      ),
    );
  }

  Map<String, dynamic> toMap() => {'type': type, 'severity': severity.name};
}

/// Global list of supported defect types
const List<String> kDefectTypes = [
  'Scratch',
  'Dent',
  'Discoloration',
  'Missing Component',
  'Misalignment',
  'Crack',
];
