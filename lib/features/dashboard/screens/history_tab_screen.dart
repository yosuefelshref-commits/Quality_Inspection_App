import 'package:flutter/material.dart';
import 'package:quality_inspection_app/features/dashboard/widgets/history_screen%20widgets/date_filter_bar.dart';
import 'package:quality_inspection_app/features/dashboard/widgets/history_screen%20widgets/inspection_list_view.dart';
import '../../../core/theme/app_dimens.dart';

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
    return Padding(
      padding: const EdgeInsets.all(AppDimens.marginPage),
      child: Column(
        children: [
          DateFilterBar(selectedDate: _selectedDate, onTap: _pickDate),
          const SizedBox(height: 16),
          Expanded(child: InspectionListView(selectedDate: _selectedDate)),
        ],
      ),
    );
  }
}
