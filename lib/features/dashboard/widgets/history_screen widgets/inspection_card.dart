import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:quality_inspection_app/features/inspection/data/inspection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'defect_chip.dart';

class InspectionCard extends StatelessWidget {
  final Inspection item;

  const InspectionCard({super.key, required this.item});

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
            const SizedBox(height: 6),

            // Inspector Badge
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

            // Status Label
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

            // Defect Chips List
            if (item.hasDefects) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6.0,
                runSpacing: 6.0,
                children: item.defects
                    .map((defect) => DefectChip(defect: defect))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
