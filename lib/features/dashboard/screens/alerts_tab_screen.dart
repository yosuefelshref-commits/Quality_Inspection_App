// // lib/features/dashboard/screens/alerts_tab_screen.dart

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../core/theme/app_dimens.dart';
// import '../../../core/theme/app_text_styles.dart';

// class AlertsTabScreen extends StatelessWidget {
//   const AlertsTabScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<QuerySnapshot>(
//       // Listen live to alerts sorted by most recent
//       stream: FirebaseFirestore.instance
//           .collection('alerts')
//           .orderBy('createdAt', descending: true)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(
//             child: CircularProgressIndicator(color: AppColors.actionBlue),
//           );
//         }

//         if (snapshot.hasError) {
//           return Center(child: Text('Error loading alerts: ${snapshot.error}'));
//         }

//         final docs = snapshot.data?.docs ?? [];

//         if (docs.isEmpty) {
//           return Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   Icons.check_circle_outline,
//                   size: 48,
//                   color: Colors.green.shade400,
//                 ),
//                 const SizedBox(height: 12),
//                 Text(
//                   'No Active Alerts',
//                   style: AppTextStyles.headlineMd.copyWith(fontSize: 16),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   'All production lines are operating normally.',
//                   style: AppTextStyles.bodyMd.copyWith(
//                     color: AppColors.onSurfaceVariant,
//                   ),
//                 ),
//               ],
//             ),
//           );
//         }

//         return ListView.separated(
//           padding: const EdgeInsets.all(AppDimens.marginPage),
//           itemCount: docs.length,
//           separatorBuilder: (_, __) => const SizedBox(height: 12),
//           itemBuilder: (context, index) {
//             final data = docs[index].data() as Map<String, dynamic>;

//             final title = data['title'] as String? ?? 'Defect Alert';
//             final message = data['message'] as String? ?? 'Threshold exceeded';
//             final severity = data['severity'] as String? ?? 'HIGH';
//             final lineName = data['lineName'] as String? ?? '';
//             final isAcknowledged = data['isAcknowledged'] as bool? ?? false;

//             // Format timestamp nicely (e.g., "Today at 09:35 AM" or "Jul 27, 09:35 AM")
//             final Timestamp? timestamp = data['createdAt'] as Timestamp?;
//             final String formattedTime = timestamp != null
//                 ? _formatTimestamp(timestamp.toDate())
//                 : 'Just now';

//             // Visual theme based on alert severity
//             final isCritical =
//                 severity.toUpperCase() == 'CRITICAL' ||
//                 severity.toUpperCase() == 'HIGH';
//             final alertColor = isCritical
//                 ? AppColors.defect
//                 : Colors.orange.shade700;

//             return Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: isAcknowledged
//                     ? AppColors.surfaceContainerHigh
//                     : alertColor.withOpacity(0.08),
//                 borderRadius: BorderRadius.circular(AppDimens.radiusLg),
//                 border: Border.all(
//                   color: isAcknowledged
//                       ? AppColors.outline.withOpacity(0.2)
//                       : alertColor.withOpacity(0.3),
//                 ),
//               ),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Icon(
//                     isCritical
//                         ? Icons.warning_amber_rounded
//                         : Icons.info_outline,
//                     color: isAcknowledged
//                         ? AppColors.onSurfaceVariant
//                         : alertColor,
//                     size: 28,
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             Expanded(
//                               child: Text(
//                                 title,
//                                 style: AppTextStyles.headlineMd.copyWith(
//                                   fontSize: 15,
//                                   color: isAcknowledged
//                                       ? AppColors.onSurfaceVariant
//                                       : alertColor,
//                                 ),
//                               ),
//                             ),
//                             if (lineName.isNotEmpty)
//                               Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 8,
//                                   vertical: 2,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   color: alertColor.withOpacity(0.12),
//                                   borderRadius: BorderRadius.circular(6),
//                                 ),
//                                 child: Text(
//                                   lineName,
//                                   style: AppTextStyles.labelMd.copyWith(
//                                     color: alertColor,
//                                     fontSize: 11,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                           ],
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           message,
//                           style: AppTextStyles.bodyMd.copyWith(
//                             color: isAcknowledged
//                                 ? AppColors.onSurfaceVariant
//                                 : AppColors.onSurface,
//                           ),
//                         ),
//                         const SizedBox(height: 6),
//                         Text(
//                           formattedTime,
//                           style: AppTextStyles.labelMd.copyWith(
//                             color: AppColors.onSurfaceVariant,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   static String _formatTimestamp(DateTime dateTime) {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final alertDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

//     final timeString = DateFormat('hh:mm a').format(dateTime);

//     if (alertDate == today) {
//       return 'Today at $timeString';
//     } else if (alertDate == today.subtract(const Duration(days: 1))) {
//       return 'Yesterday at $timeString';
//     } else {
//       return DateFormat('MMM d, hh:mm a').format(dateTime);
//     }
//   }
// }
