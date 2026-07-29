// line_picker_sheet.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../production_lines/providers/production_line_provider.dart';
import '../../../production_lines/widgets/line_card.dart';
import '../../providers/inspection_form_provider.dart';

void showLinePickerSheet(BuildContext context, InspectionFormProvider form) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppDimens.radiusLg),
      ),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.marginPage),
          child: Consumer<ProductionLineProvider>(
            builder: (context, linesProvider, _) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SELECT PRODUCTION LINE', style: AppTextStyles.labelMd),
                  const SizedBox(height: AppDimens.paddingElement),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: linesProvider.lines.isEmpty
                        ? Text(
                            'No active lines yet.',
                            style: AppTextStyles.bodyMd,
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: linesProvider.lines.length,
                            itemBuilder: (context, index) {
                              final line = linesProvider.lines[index];
                              return LineCard(
                                line: line,
                                onTap: () {
                                  form.setLine(line);
                                  linesProvider.selectLine(line);
                                  Navigator.pop(sheetContext);
                                },
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      );
    },
  );
}
