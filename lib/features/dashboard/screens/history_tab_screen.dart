// lib/features/dashboard/screens/history_tab_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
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
    final dateFormatted =
        "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";

    // Calculate start and end range for the chosen date query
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
                  color: AppColors.actionBlue.withOpacity(0.3),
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
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('inspections')
                  .where('createdAt', isGreaterThanOrEqualTo: startOfDay)
                  .where('createdAt', isLessThan: endOfDay)
                  .orderBy('createdAt', descending: true)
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

                final inspections = docs
                    .map(
                      (doc) => Inspection.fromMap(
                        doc.data() as Map<String, dynamic>,
                        doc.id,
                      ),
                    )
                    .toList();

                return ListView.separated(
                  itemCount: inspections.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = inspections[index];
                    final timeFormatted =
                        "${item.createdAt.hour.toString().padLeft(2, '0')}:${item.createdAt.minute.toString().padLeft(2, '0')}";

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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${item.productName} (${item.productCode})',
                                  style: AppTextStyles.headlineMd.copyWith(
                                    fontSize: 15,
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
                            Text(
                              'Line: ${item.lineName}',
                              style: AppTextStyles.bodyMd,
                            ),
                            if (item.notes.isNotEmpty)
                              Text(
                                'Notes: ${item.notes}',
                                style: AppTextStyles.bodyMd,
                              ),
                            const SizedBox(height: 8),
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
                                    color: item.hasDefects
                                        ? AppColors.defect
                                        : AppColors.pass,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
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
