import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimens.dart';
import '../../../../../core/theme/app_text_styles.dart';
import 'card_container.dart';
import 'trend_line_painter.dart';

class TrendLineGraph extends StatelessWidget {
  final Map<String, double> defectTrends;

  const TrendLineGraph({super.key, required this.defectTrends});

  @override
  Widget build(BuildContext context) {
    return CardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Defect Trends', style: AppTextStyles.headlineMd),
                  const SizedBox(height: 2),
                  Text(
                    'Historical rejection rates over timeframe',
                    style: AppTextStyles.labelMd,
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(
                    Icons.circle,
                    color: AppColors.actionBlue,
                    size: 10,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Rejection %',
                    style: AppTextStyles.labelMd.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppDimens.marginPage),
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(
              painter: TrendLinePainter(data: defectTrends.values.toList()),
            ),
          ),
          const SizedBox(height: AppDimens.gutterCard),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: defectTrends.keys
                .map((day) => Text(day, style: AppTextStyles.labelMd))
                .toList(),
          ),
        ],
      ),
    );
  }
}
