enum DefectSeverity { minor, major, critical }

class Defect {
  final String type;
  final DefectSeverity severity;

  const Defect({required this.type, required this.severity});

  factory Defect.fromMap(Map<String, dynamic> map) {
    return Defect(
      type: map['type'] ?? '',
      severity: DefectSeverity.values.firstWhere(
        (s) => s.name == map['severity'],
        orElse: () => DefectSeverity.minor,
      ),
    );
  }

  Map<String, dynamic> toMap() => {'type': type, 'severity': severity.name};
}

/// Fixed list for Day 3. If this needs to be configurable per-line later,
/// move it into Firestore and load it through a repository instead.
const List<String> kDefectTypes = [
  'Scratch',
  'Dent',
  'Discoloration',
  'Missing Component',
  'Misalignment',
  'Contamination',
  'Crack',
  'Other',
];
