// lib/features/dashboard/screens/history_tab_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../inspection/data/defect.dart';
import '../../inspection/data/inspection.dart';

class HistoryTabScreen extends StatefulWidget {
  const HistoryTabScreen({super.key});

  @override
  State<HistoryTabScreen> createState() => _HistoryTabScreenState();
}

class _HistoryTabScreenState extends State<HistoryTabScreen> {
  DateTime _selectedDate = DateTime.now();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatted = DateFormat('yyyy-MM-dd').format(_selectedDate);

    final startOfDay = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return Padding(
      padding: const EdgeInsets.all(AppDimens.marginPage),
      child: Column(
        children: [
          // Date Filter Bar
          InkWell(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                border: Border.all(
                  color: AppColors.actionBlue.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        color: AppColors.actionBlue,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Selected Date: $dateFormatted',
                        style: AppTextStyles.headlineMd.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                  const Icon(Icons.arrow_drop_down, color: AppColors.onSurface),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Real-time Firestore List Stream
          Expanded(
            child: StreamBuilder<QuerySnapshot<Inspection>>(
              stream: FirebaseFirestore.instance
                  .collection('inspections')
                  .where('createdAt', isGreaterThanOrEqualTo: startOfDay)
                  .where('createdAt', isLessThan: endOfDay)
                  .orderBy('createdAt', descending: true)
                  .withConverter<Inspection>(
                    fromFirestore: (snapshot, _) =>
                        Inspection.fromMap(snapshot.data()!, snapshot.id),
                    toFirestore: (inspection, _) => inspection.toMap(),
                  )
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.actionBlue,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error loading inspections: ${snapshot.error}'),
                  );
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return const Center(
                    child: Text('No inspections recorded on this date.'),
                  );
                }

                return ListView.separated(
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final inspection = docs[index].data();
                    return InspectionCard(item: inspection);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Extracted Card Widget for improved rebuild performance
class InspectionCard extends StatelessWidget {
  final Inspection item;

  const InspectionCard({super.key, required this.item});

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
    final timeFormatted = DateFormat('HH:mm').format(item.createdAt);

    return Card(
      color: AppColors.surfaceContainerHigh,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Product Info & Time
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${item.productName} (${item.productCode})',
                    style: AppTextStyles.headlineMd.copyWith(fontSize: 15),
                  ),
                ),
                Text(
                  timeFormatted,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Batch Ref: ${item.batchReference}',
              style: AppTextStyles.bodyMd,
            ),
            Text('Line: ${item.lineName}', style: AppTextStyles.bodyMd),

            // Inspector Badge
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.person_outline,
                  size: 16,
                  color: AppColors.actionBlue,
                ),
                const SizedBox(width: 4),
                Text(
                  'Inspector: ${item.inspectorEmail.isNotEmpty ? item.inspectorEmail : "Unknown"}',
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            if (item.notes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Notes: ${item.notes}', style: AppTextStyles.bodyMd),
            ],
            const SizedBox(height: 8),

            // Overall Status & Detailed Defect Chips
            Row(
              children: [
                const Text(
                  'Status: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  item.hasDefects
                      ? 'DEFECT DETECTED (${item.defects.length})'
                      : 'PASSED',
                  style: TextStyle(
                    color: item.hasDefects ? AppColors.defect : AppColors.pass,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            // Render defect chips with severity tags
            if (item.hasDefects) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6.0,
                runSpacing: 6.0,
                children: item.defects.map((defect) {
                  final color = _getSeverityColor(defect.severity);
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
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
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
