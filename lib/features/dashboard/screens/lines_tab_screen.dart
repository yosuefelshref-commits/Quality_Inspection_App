// // lib/features/dashboard/screens/lines_tab_screen.dart

// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../core/theme/app_dimens.dart';
// import '../../../core/theme/app_text_styles.dart';
// import '../../inspection/data/defect.dart';
// import '../providers/dashboard_provider.dart';

// class LinesTabScreen extends StatelessWidget {
//   const LinesTabScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final stats = context.watch<DashboardProvider>().stats;
//     final lines = stats.linePerformances;

//     if (lines.isEmpty) {
//       return const Center(child: Text('No line data available.'));
//     }

//     return ListView.separated(
//       padding: const EdgeInsets.all(AppDimens.marginPage),
//       itemCount: lines.length,
//       separatorBuilder: (_, __) => const SizedBox(height: AppDimens.gutterCard),
//       itemBuilder: (context, index) {
//         final line = lines[index];

//         return Card(
//           elevation: 0,
//           color: AppColors.surfaceContainerHigh,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(AppDimens.radiusLg),
//           ),
//           child: ExpansionTile(
//             tilePadding: const EdgeInsets.symmetric(
//               horizontal: 16,
//               vertical: 8,
//             ),
//             leading: const Icon(
//               Icons.factory_outlined,
//               color: AppColors.actionBlue,
//             ),
//             title: Text(
//               line.lineName,
//               style: AppTextStyles.headlineMd.copyWith(fontSize: 16),
//             ),
//             subtitle: Text(
//               '${line.totalInspected} Inspections (${(line.rejectionRate * 100).toStringAsFixed(1)}% Rejection Rate)',
//               style: AppTextStyles.bodyMd.copyWith(
//                 color: AppColors.onSurfaceVariant,
//               ),
//             ),
//             children: [
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Divider(),
//                     const SizedBox(height: 8),
//                     Text('Defect Breakdown:', style: AppTextStyles.labelMd),
//                     const SizedBox(height: 8),
//                     // Dynamically map all predefined defect types from kDefectTypes
//                     SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: Row(
//                         children: kDefectTypes.map((defectType) {
//                           // Extract actual count per defect type, defaulting to 0
//                           final count = line.defectCounts[defectType] ?? 0;
//                           return _DefectChip(label: defectType, count: count);
//                         }).toList(),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }

// class _DefectChip extends StatelessWidget {
//   final String label;
//   final int count;

//   const _DefectChip({required this.label, required this.count});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(right: 8),
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//         color: count > 0
//             ? AppColors.defect.withValues(alpha: 0.1)
//             : AppColors.background,
//         borderRadius: BorderRadius.circular(AppDimens.radiusMd),
//         border: Border.all(
//           color: count > 0
//               ? AppColors.defect.withValues(alpha: 0.3)
//               : Colors.transparent,
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(label, style: AppTextStyles.bodyMd),
//           const SizedBox(width: 6),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//             decoration: BoxDecoration(
//               color: count > 0 ? AppColors.defect : AppColors.onSurfaceVariant,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Text(
//               '$count',
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontSize: 11,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
