import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:quality_inspection_app/core/theme/app_colors.dart';
import 'package:quality_inspection_app/features/inspection/data/inspection.dart';
import 'inspection_card.dart';

class InspectionListView extends StatelessWidget {
  final DateTime selectedDate;

  const InspectionListView({super.key, required this.selectedDate});

  @override
  Widget build(BuildContext context) {
    final startOfDay = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return StreamBuilder<QuerySnapshot<Inspection>>(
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
            child: CircularProgressIndicator(color: AppColors.actionBlue),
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
    );
  }
}
