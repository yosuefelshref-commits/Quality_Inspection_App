import 'package:flutter/material.dart';
import 'package:quality_inspection_app/features/inspection/data/defect.dart';

class DefectChip extends StatelessWidget {
  final Defect defect;

  const DefectChip({super.key, required this.defect});

  Color _getSeverityColor(DefectSeverity severity) {
    switch (severity) {
      case DefectSeverity.minor:
        return Colors.orange;
      case DefectSeverity.major:
        return Colors.deepOrange;
      case DefectSeverity.critical:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getSeverityColor(defect.severity);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        '${defect.type} (${defect.severity.name.toUpperCase()})',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
